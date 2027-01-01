#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }

<#
.SYNOPSIS
    Root-grant record, precondition and exclusive-write tests for `DiscoveryRootGrant.psm1` (issue #980).
.DESCRIPTION
    Proves the record shape against the committed schema, the capability precondition
    over the in-memory start store (absent, expired, unsupported and current
    attestations), the exclusive write through the store seam and the atomic store file
    writer (issue #1007). No file is written, no process, network or clock is touched;
    the schema is read as a committed fixture. The writer's default file seams run only
    against a directory that does not exist, where each one fails and creates nothing.
#>

BeforeAll {
    $script:RepoRoot = (Resolve-Path "$PSScriptRoot/../../../..").Path
    $lib = Join-Path $script:RepoRoot '.claude/lib/discovery-validation'
    # Leaf modules are imported last so no nested import replaces a visible one.
    Import-Module (Join-Path $lib 'DiscoveryRootGrant.psm1') -Force
    Import-Module (Join-Path $lib 'DiscoveryStartRecord.psm1') -Force
    Import-Module (Join-Path $lib 'DiscoveryAuthority.psm1') -Force
    Import-Module (Join-Path $lib 'DiscoveryEncoding.psm1') -Force
    . (Join-Path $PSScriptRoot 'DiscoveryGate.TestSupport.ps1')
    . (Join-Path $PSScriptRoot 'DiscoveryStart.TestSupport.ps1')

    $script:RootPrincipal = [pscustomobject]@{ HostName = 'claude-code'; SessionId = 'session-alpha'; ParentAgentId = 'root'; AgentId = $null; Role = $null; IsRoot = $true; Attributed = $true; Reason = $null }

    function Get-RootGrantRecord {
        [CmdletBinding()]
        [OutputType([System.Collections.Specialized.OrderedDictionary])]
        param([Parameter(Mandatory = $false)][AllowNull()][string]$ToolUseId = 'tool-use-alpha')
        return ConvertTo-DiscoveryRootGrantRecord -Principal $script:RootPrincipal -Tool 'prepare_discovery_agent' -Operation 'prepare-agent' `
            -InputSha256 ('a' * 64) -ToolUseId $ToolUseId -HandlerSha256 ('ab' * 32) -Now $script:GateNow -Nonce $script:GateNonce
    }
}

Describe 'ConvertTo-DiscoveryRootGrantRecord' {
    It 'carries exactly the keys the root-grant schema requires' {
        $schema = Get-Content -Raw -LiteralPath (Join-Path $script:RepoRoot 'schemas/discovery/v2/root-grant.schema.json') | ConvertFrom-Json
        $record = Get-RootGrantRecord
        @($record.Keys | Sort-Object) | Should -Be @($schema.required | Sort-Object)
        $record['$schema'] | Should -Be 'urn:drm-copilot:discovery:2.0.0:root-grant'
        $record['artifact_kind'] | Should -Be 'root-grant'
        $record['grant_ref'] | Should -Be "grant-$($script:GateNonce)"
        $record['host'] | Should -Be 'claude-code'
        $record['parent_agent_id'] | Should -Be 'root'
        $record['tool_use_id'] | Should -Be 'tool-use-alpha'
        $record['issued_at'] | Should -Be '2026-10-22T12:00:00Z'
        $record['expires_at'] | Should -Be '2026-10-22T12:05:00Z'
        $record['state'] | Should -Be 'issued'
    }

    It 'records a null tool-call identifier when the host supplies none' {
        (Get-RootGrantRecord -ToolUseId $null)['tool_use_id'] | Should -BeNullOrEmpty
        (Get-RootGrantRecord -ToolUseId '')['tool_use_id'] | Should -BeNullOrEmpty
    }
}

Describe 'Write-DiscoveryRootGrant' {
    It 'writes the record exclusively under root-grants and refuses a second write to the same path' {
        $store = Get-GateStore
        $path = Write-DiscoveryRootGrant -Location $script:GateLocation -Record (Get-RootGrantRecord) -Store $store
        $path | Should -Be "$(Get-DiscoveryRootGrantDirectory -Location $script:GateLocation)/grant-$($script:GateNonce).json"
        $path | Should -BeLike "$($script:GateLocation.Directory)/root-grants/*"
        $store.Writes | Should -Be @($path)
        $store.Directories | Should -Contain (Get-DiscoveryRootGrantDirectory -Location $script:GateLocation)
        ($store.Files[$path] | ConvertFrom-Json).tool | Should -Be 'prepare_discovery_agent'
        { Write-DiscoveryRootGrant -Location $script:GateLocation -Record (Get-RootGrantRecord) -Store $store } | Should -Throw
        $store.Writes.Count | Should -Be 1
    }
}

Describe 'Write-DiscoveryStoreFileAtomic' {
    BeforeAll {
        $script:AtomicFinal = '/store/root-grants/grant-x.json'
        $script:AtomicStage = "$($script:AtomicFinal).staging-0123456789abcdef0123"
        # No default seam can create anything here, because the directory never exists.
        $script:AbsentDirectory = Join-Path $PSScriptRoot 'does-not-exist-1007'
        $script:AbsentFinal = "$($script:AbsentDirectory)/grant-x.json"
        $script:AbsentStage = "$($script:AbsentFinal).staging-0123456789abcdef0123"

        function Get-AtomicSeam {
            # In-memory seams that record each call in order and then optionally throw.
            [CmdletBinding()]
            [OutputType([hashtable])]
            param(
                [Parameter(Mandatory = $true)][AllowEmptyCollection()][System.Collections.Generic.List[object]]$Calls,
                [Parameter(Mandatory = $false)][hashtable]$Files = @{},
                [Parameter(Mandatory = $false)][string]$CreateError = '',
                [Parameter(Mandatory = $false)][string]$MoveError = '',
                [Parameter(Mandatory = $false)][string]$RemoveError = ''
            )
            $state = @{ Calls = $Calls; Files = $Files; CreateError = $CreateError; MoveError = $MoveError; RemoveError = $RemoveError }
            return @{
                CreateNew     = {
                    param([string]$Path, [byte[]]$Bytes)
                    $state.Calls.Add([pscustomobject]@{ Kind = 'create'; Path = $Path; Destination = $null; Bytes = $Bytes })
                    if ($state.CreateError) { throw $state.CreateError }
                    $state.Files[$Path] = [System.Text.Encoding]::UTF8.GetString($Bytes)
                }.GetNewClosure()
                MoveNoReplace = {
                    param([string]$Source, [string]$Destination)
                    $state.Calls.Add([pscustomobject]@{ Kind = 'move'; Path = $Source; Destination = $Destination; Bytes = $null })
                    if ($state.MoveError) { throw $state.MoveError }
                    if ($state.Files.ContainsKey($Destination)) { throw "exists $Destination" }
                    $state.Files[$Destination] = $state.Files[$Source]
                    $state.Files.Remove($Source)
                }.GetNewClosure()
                Remove        = {
                    param([string]$Path)
                    $state.Calls.Add([pscustomobject]@{ Kind = 'remove'; Path = $Path; Destination = $null; Bytes = $null })
                    if ($state.RemoveError) { throw $state.RemoveError }
                    $state.Files.Remove($Path)
                }.GetNewClosure()
            }
        }

        function Get-AtomicDefaultAst {
            # The syntax tree of one seam's default script block; the default is not run.
            [CmdletBinding()]
            [OutputType([System.Management.Automation.Language.ScriptBlockExpressionAst])]
            param([Parameter(Mandatory = $true)][string]$Name)
            $parameters = (Get-Command Write-DiscoveryStoreFileAtomic).ScriptBlock.Ast.Body.ParamBlock.Parameters
            return @($parameters | Where-Object { $_.Name.VariablePath.UserPath -eq $Name })[0].DefaultValue
        }

        function Get-AtomicMemberCall {
            # Every method call below a syntax tree node, as its target, member and argument text.
            [CmdletBinding()]
            [OutputType([pscustomobject])]
            param([Parameter(Mandatory = $true)][System.Management.Automation.Language.Ast]$Ast)
            $calls = $Ast.FindAll({ param($node) $node -is [System.Management.Automation.Language.InvokeMemberExpressionAst] }, $true)
            foreach ($call in $calls) {
                $arguments = @($call.Arguments | Where-Object { $null -ne $_ } | ForEach-Object { $_.Extent.Text })
                [pscustomobject]@{ Method = "$($call.Expression.Extent.Text).$($call.Member.Extent.Text)"; Arguments = $arguments }
            }
        }

        function Test-AbsentTarget {
            # True when the absent directory, the final path and the staging path do not exist.
            [CmdletBinding()]
            [OutputType([bool])]
            param()
            $present = @($script:AbsentDirectory, $script:AbsentFinal, $script:AbsentStage | Where-Object { Test-Path -LiteralPath $_ })
            return $present.Count -eq 0
        }

        function Get-AtomicOutcome {
            # Runs the writer with -Verbose and returns its raised errors and its verbose text.
            [CmdletBinding()]
            [OutputType([pscustomobject])]
            param([Parameter(Mandatory = $true)][hashtable]$Arguments)
            $records = @(try { Write-DiscoveryStoreFileAtomic @Arguments -Verbose 4>&1 } catch { $_ })
            $messages = @($records | Where-Object { $_ -is [System.Management.Automation.VerboseRecord] } | ForEach-Object { $_.Message })
            return [pscustomobject]@{
                Raised  = @($records | Where-Object { $_ -is [System.Management.Automation.ErrorRecord] })
                Verbose = $messages -join "`n"
            }
        }
    }

    It 'creates the staging file before publishing it to the final path' {
        $calls = [System.Collections.Generic.List[object]]::new()
        $seams = Get-AtomicSeam -Calls $calls
        $output = Write-DiscoveryStoreFileAtomic -Path $script:AtomicFinal -Text 'x' -StagingPath $script:AtomicStage @seams
        $output | Should -BeNullOrEmpty
        @($calls.Kind) | Should -Be @('create', 'move')
        $calls[0].Path | Should -BeExactly $script:AtomicStage
        $calls[1].Path | Should -BeExactly $script:AtomicStage
        $calls[1].Destination | Should -BeExactly $script:AtomicFinal
    }

    It 'stages the UTF-8 bytes of the text without a byte-order mark: <Name>' -ForEach @(
        @{ Name = 'two characters'; Text = "a$([char]0x00E9)"; Expected = '61C3A9' }
        @{ Name = 'an empty text'; Text = ''; Expected = '' }
    ) {
        $calls = [System.Collections.Generic.List[object]]::new()
        $seams = Get-AtomicSeam -Calls $calls
        Write-DiscoveryStoreFileAtomic -Path $script:AtomicFinal -Text $Text -StagingPath $script:AtomicStage @seams
        $calls[0].Kind | Should -Be 'create'
        [System.Convert]::ToHexString($calls[0].Bytes) | Should -BeExactly $Expected
    }

    It 'throws when the destination already exists and removes the stage' {
        $calls = [System.Collections.Generic.List[object]]::new()
        $files = @{ $script:AtomicFinal = 'first' }
        $seams = Get-AtomicSeam -Calls $calls -Files $files
        { Write-DiscoveryStoreFileAtomic -Path $script:AtomicFinal -Text 'second' -StagingPath $script:AtomicStage @seams } | Should -Throw "exists $($script:AtomicFinal)"
        $files[$script:AtomicFinal] | Should -BeExactly 'first'
        @($files.Keys) | Should -Be @($script:AtomicFinal)
        @($calls | Where-Object { $_.Kind -eq 'remove' } | ForEach-Object { $_.Path }) | Should -Be @($script:AtomicStage)
    }

    It 'removes the stage and rethrows the original error when publishing fails' {
        $calls = [System.Collections.Generic.List[object]]::new()
        $seams = Get-AtomicSeam -Calls $calls -MoveError 'publish refused'
        $outcome = Get-AtomicOutcome -Arguments ($seams + @{ Path = $script:AtomicFinal; Text = 'x'; StagingPath = $script:AtomicStage })
        $outcome.Raised.Count | Should -Be 1
        $outcome.Raised[0].Exception.Message | Should -BeExactly 'publish refused'
        @($calls.Kind) | Should -Be @('create', 'move', 'remove')
        $calls[2].Path | Should -BeExactly $script:AtomicStage
    }

    It 'removes the stage and rethrows the original error when staging fails' {
        $calls = [System.Collections.Generic.List[object]]::new()
        $seams = Get-AtomicSeam -Calls $calls -CreateError 'stage refused'
        $outcome = Get-AtomicOutcome -Arguments ($seams + @{ Path = $script:AtomicFinal; Text = 'x'; StagingPath = $script:AtomicStage })
        $outcome.Raised.Count | Should -Be 1
        $outcome.Raised[0].Exception.Message | Should -BeExactly 'stage refused'
        @($calls.Kind) | Should -Be @('create', 'remove')
        $calls[1].Path | Should -BeExactly $script:AtomicStage
    }

    It 'raises the original error when removing the stage also fails: <Name>' -ForEach @(
        @{ Name = 'after a create failure'; Failure = @{ CreateError = 'original failure' } }
        @{ Name = 'after a publish failure'; Failure = @{ MoveError = 'original failure' } }
    ) {
        $calls = [System.Collections.Generic.List[object]]::new()
        $seams = Get-AtomicSeam -Calls $calls -RemoveError 'removal refused' @Failure
        $outcome = Get-AtomicOutcome -Arguments ($seams + @{ Path = $script:AtomicFinal; Text = 'x'; StagingPath = $script:AtomicStage })
        $outcome.Raised.Count | Should -Be 1
        $outcome.Raised[0].Exception.Message | Should -BeExactly 'original failure'
        $outcome.Verbose | Should -BeLike '*removal refused*'
    }

    It 'performs no seam call under WhatIf' {
        $calls = [System.Collections.Generic.List[object]]::new()
        $seams = Get-AtomicSeam -Calls $calls
        Write-DiscoveryStoreFileAtomic -Path $script:AtomicFinal -Text 'x' -StagingPath $script:AtomicStage @seams -WhatIf
        $calls.Count | Should -Be 0
    }

    It 'defaults to an exclusive write-only stage, a non-replacing move, and a stage delete' {
        $create = Get-AtomicDefaultAst -Name 'CreateNew'
        $opened = @(Get-AtomicMemberCall -Ast $create | Where-Object { $_.Method -like '*.Open' })
        $opened.Count | Should -Be 1
        $opened[0].Method | Should -BeExactly '[System.IO.File].Open'
        $opened[0].Arguments | Should -BeExactly @('$Path', '[System.IO.FileMode]::CreateNew', '[System.IO.FileAccess]::Write', '[System.IO.FileShare]::None')
        $tries = @($create.FindAll({ param($node) $node -is [System.Management.Automation.Language.TryStatementAst] }, $true))
        $tries.Count | Should -Be 1
        $written = @(Get-AtomicMemberCall -Ast $tries[0].Body)
        @($written.Method) | Should -BeExactly @('$stream.Write')
        $written[0].Arguments | Should -BeExactly @('$Bytes', '0', '$Bytes.Length')
        @((Get-AtomicMemberCall -Ast $tries[0].Finally).Method) | Should -BeExactly @('$stream.Dispose')

        $move = Get-AtomicDefaultAst -Name 'MoveNoReplace'
        $moved = @(Get-AtomicMemberCall -Ast $move)
        @($moved.Method) | Should -BeExactly @('[System.IO.File].Move')
        $moved[0].Arguments | Should -BeExactly @('$Source', '$Destination', '$false')

        $remove = Get-AtomicDefaultAst -Name 'Remove'
        $deleted = @(Get-AtomicMemberCall -Ast $remove)
        @($deleted.Method) | Should -BeExactly @('[System.IO.File].Delete')
        $deleted[0].Arguments | Should -BeExactly @('$Path')

        foreach ($default in @($create, $move, $remove)) { $default.Extent.EndLineNumber | Should -Be $default.Extent.StartLineNumber }
    }

    It 'runs the stage and delete defaults against an absent directory and creates nothing' {
        Test-AbsentTarget | Should -BeTrue
        $outcome = Get-AtomicOutcome -Arguments @{ Path = $script:AbsentFinal; Text = 'x'; StagingPath = $script:AbsentStage }
        $outcome.Raised.Count | Should -Be 1
        $outcome.Raised[0].Exception.GetBaseException() | Should -BeOfType ([System.IO.DirectoryNotFoundException])
        $outcome.Raised[0].Exception.Message | Should -BeLike '*"Open"*'
        $outcome.Raised[0].Exception.Message | Should -Not -BeLike '*"Delete"*'
        $outcome.Verbose | Should -BeLike '*"Delete"*'
        Test-AbsentTarget | Should -BeTrue
    }

    It 'runs the move default on an absent source and creates nothing' {
        Test-AbsentTarget | Should -BeTrue
        $calls = [System.Collections.Generic.List[object]]::new()
        $create = (Get-AtomicSeam -Calls $calls).CreateNew
        $outcome = Get-AtomicOutcome -Arguments @{ Path = $script:AbsentFinal; Text = 'x'; StagingPath = $script:AbsentStage; CreateNew = $create }
        @($calls.Kind) | Should -Be @('create')
        $outcome.Raised.Count | Should -Be 1
        $outcome.Raised[0].Exception.GetBaseException() | Should -BeOfType ([System.IO.FileNotFoundException])
        $outcome.Raised[0].Exception.Message | Should -BeLike '*"Move"*'
        Test-AbsentTarget | Should -BeTrue
    }
}

Describe 'Test-DiscoveryRootGrantPrecondition' {
    It 'reports a deficiency when <Name>' -ForEach @(
        @{ Name = 'no capability attestation exists'; Store = { Get-StartStore -NoCapability }; Now = $null; Reason = 'no readable' }
        @{ Name = 'the attestation is expired'; Store = { Get-StartStore }; Now = [datetime]::new(2026, 10, 22, 14, 0, 0, [System.DateTimeKind]::Utc); Reason = 'not a current supported' }
        @{ Name = 'the attestation is unsupported'; Store = { Get-StartStore -CapabilityOverrides @{ status = 'unsupported' } }; Now = $null; Reason = 'not a current supported' }
        @{ Name = 'the attestation names another session'; Store = { Get-StartStore -CapabilityOverrides @{ session_id = 'session-beta' } }; Now = $null; Reason = 'another host, session or workspace' }
        @{ Name = 'the attestation lacks a status'; Store = { Get-StartStore -CapabilityOverrides @{ status = $null } }; Now = $null; Reason = 'not a current supported' }
    ) {
        $now = $(if ($null -ne $Now) { $Now } else { $script:GateNow })
        $deficiency = Test-DiscoveryRootGrantPrecondition -Location $script:GateLocation -Principal $script:RootPrincipal -Store (& $Store) -Now $now
        $deficiency | Should -BeLike "*$Reason*"
    }

    It 'returns nothing for a current supported attestation bound to this session and workspace' {
        Test-DiscoveryRootGrantPrecondition -Location $script:GateLocation -Principal $script:RootPrincipal -Store (Get-StartStore) -Now $script:GateNow | Should -BeNullOrEmpty
    }

    It 'reports an unreadable attestation as a deficiency' {
        $store = Get-StartStore
        $store.Files["$($script:StartSessionDirectory)/capability-attestation.json"] = '{'
        Test-DiscoveryRootGrantPrecondition -Location $script:GateLocation -Principal $script:RootPrincipal -Store $store -Now $script:GateNow | Should -BeLike '*not readable JSON*'
    }
}
