#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }

<#
.SYNOPSIS
    Tests of the Codex approval capture hook record-ux-approval.ps1 (issue #1327).

.DESCRIPTION
    Every envelope, prompt, state, profile, and worktree root is a synthetic fixture and carries the
    word fixture in its data. No file is created: the worktree resolver, the state existence test,
    the byte reader, the clock, the profile path, directory creation, file existence, and the file
    write pass through scriptblock seams that record their arguments. Every call asserts exit code 0
    never 2, no error record, and the absence of a block decision (AC-12).

    Split point (AC-57): this file holds the groups moved out of record-ux-approval.Tests.ps1 and the
    same BeforeAll fixtures.
#>

BeforeAll {
    $script:RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot '../../..')).Path
    $script:HookPath = Join-Path $script:RepoRoot '.codex/hooks/record-ux-approval.ps1'
    . $script:HookPath

    $script:FixtureRoot = '/synthetic-worktrees/fixture-app'
    $script:FixtureSessionRoot = '/synthetic-worktrees/fixture-session'
    $script:FixtureProfile = '/synthetic-profiles/fixture-user'
    $script:StateRelativePath = 'artifacts/orchestration/ux-state.json'
    $script:FixtureNow = [datetime]::new(2027, 1, 1, 10, 0, 0, [System.DateTimeKind]::Utc)
    $script:NotWritten = 'No UX approval receipt was written'

    function Get-FixtureState {
        <# .SYNOPSIS Return a fixture ux-state table; Edit sets fields and Remove deletes them. #>
        param([hashtable] $Edit = @{}, [string[]] $Remove = @())
        $gates = @{}
        foreach ($gate in 'G1', 'G2', 'G3', 'G4') { $gates[$gate] = @{ status = 'not_started' } }
        $state = @{ artifact_type = 'ux-state'; workflow_slug = 'fixture-flow'; repository = 'fixture-owner/fixture-app'; gates = $gates; fixture = $true }
        foreach ($name in $Edit.Keys) { $state[$name] = $Edit[$name] }
        foreach ($name in $Remove) { $state.Remove($name) }
        return $state
    }

    function Get-FixtureEnvelope {
        <# .SYNOPSIS Return the Codex envelope fixture of the spec, with a fixture working directory; Edit sets fields and Remove deletes them. #>
        param([hashtable] $Edit = @{}, [string[]] $Remove = @())
        $envelope = [ordered]@{
            prompt = '$ux-approve G3 fixture-option-a'; session_id = 'fixture-session-2'; turn_id = 'fixture-turn-1'
            cwd = "$($script:FixtureRoot)/src"
        }
        foreach ($name in $Edit.Keys) { $envelope[$name] = $Edit[$name] }
        foreach ($name in $Remove) { $envelope.Remove($name) }
        return $envelope
    }

    function Get-FixtureHarness {
        <#
        .SYNOPSIS
            Return recording seams over one fixture worktree.
        .DESCRIPTION
            State is a table, raw text, or null (the byte reader returns null). Exists is true, false,
            or throws. FileCase is absent, present (every file exists), or throws (the writer fails).
        #>
        param(
            [AllowNull()] [object] $State = (Get-FixtureState), [string] $Exists = 'true', [string] $ProfilePath = $script:FixtureProfile,
            [string] $FileCase = 'absent', [string] $Worktree = $script:FixtureRoot
        )
        $log = @{}
        foreach ($name in 'Exists', 'Read', 'Directory', 'FileExists', 'Path') { $log[$name] = [System.Collections.Generic.List[string]]::new() }
        $log.Byte = [System.Collections.Generic.List[object]]::new()
        $stateByte = $null
        if ($State -is [string]) { $stateByte = [System.Text.Encoding]::UTF8.GetBytes($State) }
        elseif ($null -ne $State) { $stateByte = [System.Text.Encoding]::UTF8.GetBytes((ConvertTo-Json -InputObject $State -Depth 6)) }
        $existsCase = $Exists; $userProfile = $ProfilePath; $files = $FileCase; $root = $Worktree; $now = $script:FixtureNow
        return @{
            Log      = $log
            Argument = @{
                SessionRoot      = $script:FixtureSessionRoot
                WorktreeResolver = { $root }.GetNewClosure()
                StateExists      = { param($Path) $log.Exists.Add($Path); if ($existsCase -ceq 'throws') { throw 'fixture existence failure' }; return ($existsCase -ceq 'true') }.GetNewClosure()
                ByteReader       = { param($Path) $log.Read.Add($Path); if ($null -eq $stateByte) { return $null }; return , $stateByte }.GetNewClosure()
                Clock            = { $now }.GetNewClosure()
                ProfileResolver  = { $userProfile }.GetNewClosure()
                DirectoryCreator = { param($Path) $log.Directory.Add($Path) }.GetNewClosure()
                FileExists       = { param($Path) $log.FileExists.Add($Path); return ($files -ceq 'present') }.GetNewClosure()
                FileWriter       = { param($Path, $Byte) if ($files -ceq 'throws') { throw 'fixture write failure' }; $log.Path.Add($Path); $log.Byte.Add($Byte) }.GetNewClosure()
            }
        }
    }

    function Invoke-FixtureHook {
        <#
        .SYNOPSIS
            Run the hook function on a fixture envelope and return the result, the context text, and the harness.
        .DESCRIPTION
            Asserts for every call that the exit code is 0 and that the output, when present, is context
            JSON with no decision, permissionDecision, or continue key (AC-12).
        #>
        param([object] $Envelope = (Get-FixtureEnvelope), [hashtable] $Harness = (Get-FixtureHarness), [hashtable] $Extra = @{})
        $raw = if ($Envelope -is [string]) { $Envelope } else { ConvertTo-Json -InputObject $Envelope -Compress -Depth 4 }
        $argument = $Harness.Argument.Clone()
        foreach ($name in $Extra.Keys) { $argument[$name] = $Extra[$name] }
        $stream = @(Invoke-UxApprovalCaptureHook -PayloadRaw $raw @argument 2>&1)
        $result = @($stream | Where-Object { $_ -isnot [System.Management.Automation.ErrorRecord] })[0]

        @($stream | Where-Object { $_ -is [System.Management.Automation.ErrorRecord] }).Count | Should -Be 0 -Because 'the capture hook writes nothing to stderr'
        $result.ExitCode | Should -Be 0 -Because 'the capture hook never blocks and never exits 2'
        $context = $null
        if ($result.Output) {
            $output = ConvertFrom-Json -InputObject $result.Output -AsHashtable
            @($output.Keys) | Should -Be @('hookSpecificOutput')
            foreach ($key in 'decision', 'permissionDecision', 'continue') {
                $output.hookSpecificOutput.Contains($key) | Should -BeFalse -Because "the output must hold no $key key"
            }
            $context = [string] $output.hookSpecificOutput.additionalContext
        }
        return @{ Result = $result; Context = $context; Harness = $Harness }
    }

    function Get-FixtureWrittenReceipt {
        <# .SYNOPSIS Return the one receipt the write seam received, parsed, with its path and hash. #>
        param([hashtable] $Run)
        $Run.Harness.Log.Path.Count | Should -Be 1 -Because 'exactly one receipt is written'
        $byte = [byte[]] $Run.Harness.Log.Byte[0]
        return @{
            Path    = $Run.Harness.Log.Path[0]
            Sha256  = [System.Convert]::ToHexString([System.Security.Cryptography.SHA256]::HashData($byte)).ToLowerInvariant()
            Receipt = ConvertFrom-Json -InputObject ([System.Text.Encoding]::UTF8.GetString($byte)) -AsHashtable -DateKind String
        }
    }

    function Get-FixtureSha256 {
        <# .SYNOPSIS Return the lowercase hexadecimal SHA-256 of the UTF-8 bytes of a text. #>
        param([AllowEmptyString()] [string] $Text)
        return [System.Convert]::ToHexString([System.Security.Cryptography.SHA256]::HashData([System.Text.Encoding]::UTF8.GetBytes($Text))).ToLowerInvariant()
    }
}

AfterAll {
    Remove-Module -Name UxApprovalReceipt, UxGateState -Force -ErrorAction SilentlyContinue
}

Describe 'record-ux-approval.ps1 (Codex): state existence seam and state read' {
    It 'AC-84 <Outcome> when <StateCase>' -ForEach @(
        @{ Outcome = 'states that no UX run is active'; StateCase = 'StateExists returns false'; Exists = 'false'; State = 'valid'; Expect = 'inactive' }
        @{ Outcome = 'emits the internal-failure text'; StateCase = 'StateExists returns true and the byte reader returns null'; Exists = 'true'; State = 'null'; Expect = 'failure' }
        @{ Outcome = 'emits the internal-failure text'; StateCase = 'the fixture state text is not a JSON object'; Exists = 'true'; State = 'array'; Expect = 'failure' }
        @{ Outcome = 'emits the internal-failure text'; StateCase = 'the fixture state has another artifact_type'; Exists = 'true'; State = 'other-type'; Expect = 'failure' }
        @{ Outcome = 'emits the internal-failure text'; StateCase = 'the fixture state has no workflow_slug'; Exists = 'true'; State = 'no-slug'; Expect = 'failure' }
        @{ Outcome = 'emits the internal-failure text'; StateCase = 'the fixture workflow_slug is Fixture_Flow'; Exists = 'true'; State = 'bad-slug'; Expect = 'failure' }
        @{ Outcome = 'writes the receipt'; StateCase = 'StateExists throws and the fixture state is valid'; Exists = 'throws'; State = 'valid'; Expect = 'write' }
        @{ Outcome = 'emits the internal-failure text'; StateCase = 'StateExists throws and the byte reader returns null'; Exists = 'throws'; State = 'null'; Expect = 'failure' }
    ) {
        $stateValue = switch ($State) {
            'null' { $null }
            'array' { '["fixture", "not an object"]' }
            'other-type' { Get-FixtureState -Edit @{ artifact_type = 'fixture-other' } }
            'no-slug' { Get-FixtureState -Remove @('workflow_slug') }
            'bad-slug' { Get-FixtureState -Edit @{ workflow_slug = 'Fixture_Flow' } }
            default { Get-FixtureState }
        }

        $run = Invoke-FixtureHook -Harness (Get-FixtureHarness -State $stateValue -Exists $Exists)

        $statePath = "$($script:FixtureRoot)/$($script:StateRelativePath)"
        $run.Harness.Log.Exists | Should -Be @($statePath)
        switch ($Expect) {
            'inactive' {
                $run.Context | Should -Match 'no UX run is active'
                $run.Harness.Log.Read.Count | Should -Be 0 -Because 'the byte reader is not called when no state file exists'
                $run.Harness.Log.Path.Count | Should -Be 0
            }
            'failure' {
                $run.Context | Should -Match ([regex]::Escape($script:NotWritten))
                $run.Context | Should -Not -Match 'no UX run is active'
                $run.Harness.Log.Read | Should -Be @($statePath)
                $run.Harness.Log.Path.Count | Should -Be 0
            }
            'write' {
                $run.Harness.Log.Path.Count | Should -Be 1
                $run.Context | Should -Match 'receipt_sha256 [0-9a-f]{64}'
            }
        }
    }

    It 'rejects a fixture workflow_slug that is not a string' {
        $run = Invoke-FixtureHook -Harness (Get-FixtureHarness -State (Get-FixtureState -Edit @{ workflow_slug = 7 }))

        $run.Context | Should -Match ([regex]::Escape($script:NotWritten))
        $run.Harness.Log.Path.Count | Should -Be 0
    }

    It 'reads the state through Read-UxStateDocument once' {
        Mock Read-UxStateDocument { [pscustomobject]@{ State = @{ workflow_slug = 'fixture-mocked-flow'; fixture = $true }; ReasonCode = $null; Detail = $null } }

        $run = Invoke-FixtureHook

        Should -Invoke Read-UxStateDocument -Times 1 -Exactly
        Should -Invoke Read-UxStateDocument -Times 1 -Exactly -ParameterFilter { $StatePath -ceq "$($script:FixtureRoot)/$($script:StateRelativePath)" }
        (Get-FixtureWrittenReceipt -Run $run).Receipt.workflow | Should -BeExactly 'fixture-mocked-flow'
    }

    It 'uses workflow_slug of the fixture state as the store path segment' {
        $run = Invoke-FixtureHook -Harness (Get-FixtureHarness -State (Get-FixtureState -Edit @{ workflow_slug = 'fixture-other-flow' }))

        $written = Get-FixtureWrittenReceipt -Run $run
        $key = Get-UxApprovalRepositoryKey -RepositoryRoot $script:FixtureRoot
        $written.Receipt.workflow | Should -BeExactly 'fixture-other-flow'
        $written.Path | Should -BeExactly "$($script:FixtureProfile)/.drm-harness/ux-approval/$key/fixture-other-flow/G3.$($written.Sha256).json"
    }

    It 'treats a directory at the state path as no run' {
        # Fixture: the production default of -StateExists asks for a leaf file, so a container is not a state file.
        Mock Test-Path { $false } -ParameterFilter { $PathType -eq 'Leaf' }
        $harness = Get-FixtureHarness
        $harness.Argument.Remove('StateExists')

        $run = Invoke-FixtureHook -Harness $harness

        $run.Context | Should -Match 'no UX run is active'
        $run.Harness.Log.Read.Count | Should -Be 0
        $run.Harness.Log.Path.Count | Should -Be 0
        Should -Invoke Test-Path -Times 1 -Exactly -ParameterFilter { $PathType -eq 'Leaf' -and $LiteralPath -ceq "$($script:FixtureRoot)/$($script:StateRelativePath)" }
    }

    It 'uses the production defaults of the read-only seams for an absent fixture path' {
        # Fixture paths under /synthetic-worktrees/ and /synthetic-profiles/ do not exist, so the defaults read nothing.
        $unreadable = Get-FixtureHarness
        $unreadable.Argument.Remove('ByteReader')
        $written = Get-FixtureHarness
        foreach ($name in 'FileExists', 'Clock') { $written.Argument.Remove($name) }

        $first = Invoke-FixtureHook -Harness $unreadable
        $second = Invoke-FixtureHook -Harness $written

        $first.Context | Should -Match ([regex]::Escape($script:NotWritten))
        $first.Harness.Log.Path.Count | Should -Be 0
        $receipt = (Get-FixtureWrittenReceipt -Run $second).Receipt
        [datetime]::Parse($receipt.created_at, [cultureinfo]::InvariantCulture, [System.Globalization.DateTimeStyles]::AdjustToUniversal) | Should -BeGreaterThan $script:FixtureNow
    }
}

Describe 'record-ux-approval.ps1 (Codex): worktree rule of DD-6' {
    BeforeAll {
        $script:FixturePorcelain = "worktree /synthetic-worktrees/fixture-session`nbranch refs/heads/fixture-main`n`nworktree /synthetic-worktrees/fixture-item`nbranch refs/heads/fixture-item`n"
        $script:FixtureListResolver = {
            param($SessionRoot, $Cwd)
            (Resolve-HookTargetWorktree -SessionRoot $SessionRoot -FilePath @($Cwd) -WorktreeListInvoker { $script:FixturePorcelain }).WorktreeRoot
        }
    }

    It 'uses the enclosing fixture worktree for the state read and the repository key' {
        $item = '/synthetic-worktrees/fixture-item'
        $envelope = Get-FixtureEnvelope -Edit @{ cwd = "$item/src/fixture-feature" }

        $run = Invoke-FixtureHook -Envelope $envelope -Extra @{ WorktreeResolver = $script:FixtureListResolver }

        $statePath = "$item/$($script:StateRelativePath)"
        $run.Harness.Log.Exists | Should -Be @($statePath)
        $run.Harness.Log.Read | Should -Be @($statePath)
        $written = Get-FixtureWrittenReceipt -Run $run
        $key = Get-UxApprovalRepositoryKey -RepositoryRoot $item
        # The fixture state holds repository fixture-owner/fixture-app, which the hook does not read.
        $written.Receipt.repository_sha256 | Should -BeExactly $key
        $written.Receipt.repository_sha256 | Should -Not -Be 'fixture-owner/fixture-app'
        $written.Path | Should -BeExactly "$($script:FixtureProfile)/.drm-harness/ux-approval/$key/fixture-flow/G3.$($written.Sha256).json"
        $written.Receipt.repository_root | Should -BeExactly ((New-UxApprovalReceipt -Gate G1 -Option fixture-option-a -RepositoryRoot $item -Workflow fixture-flow -Prompt 'fixture' -SessionId fixture-session-2 -Runtime codex -CaptureEvent UserPromptSubmit -Now $script:FixtureNow).repository_root)
    }

    It 'uses the fixture session root when no worktree encloses cwd' {
        foreach ($envelope in (Get-FixtureEnvelope -Edit @{ cwd = '/synthetic-elsewhere/fixture-folder' }), (Get-FixtureEnvelope -Remove @('cwd'))) {
            $run = Invoke-FixtureHook -Envelope $envelope -Extra @{ WorktreeResolver = $script:FixtureListResolver }

            $run.Harness.Log.Exists | Should -Be @("$($script:FixtureSessionRoot)/$($script:StateRelativePath)")
            (Get-FixtureWrittenReceipt -Run $run).Receipt.repository_sha256 | Should -BeExactly (Get-UxApprovalRepositoryKey -RepositoryRoot $script:FixtureSessionRoot)
        }
    }

    It 'uses the fixture session root when the resolver fails or returns nothing' {
        foreach ($resolver in { throw 'fixture resolver failure' }, { $null }) {
            $run = Invoke-FixtureHook -Extra @{ WorktreeResolver = $resolver }

            $run.Harness.Log.Exists | Should -Be @("$($script:FixtureSessionRoot)/$($script:StateRelativePath)")
        }
    }

    It 'resolves the worktree through Resolve-HookTargetWorktree by default' {
        Mock Resolve-HookTargetWorktree { [pscustomobject]@{ WorktreeRoot = '/synthetic-worktrees/fixture-default' } }
        $harness = Get-FixtureHarness
        $harness.Argument.Remove('WorktreeResolver')

        $run = Invoke-FixtureHook -Harness $harness

        $run.Harness.Log.Exists | Should -Be @("/synthetic-worktrees/fixture-default/$($script:StateRelativePath)")
        Should -Invoke Resolve-HookTargetWorktree -Times 1 -Exactly -ParameterFilter { $SessionRoot -ceq $script:FixtureSessionRoot -and $FilePath[0] -ceq "$($script:FixtureRoot)/src" }
    }
}

Describe 'record-ux-approval.ps1 (Codex): store location' {
    It 'reads no environment variable for the store location' {
        $token = $null
        $null = [System.Management.Automation.Language.Parser]::ParseFile($script:HookPath, [ref] $token, [ref] $null)
        $code = (@($token | Where-Object { $_.Kind -ne [System.Management.Automation.Language.TokenKind]::Comment }) | ForEach-Object { $_.Text }) -join ' '
        foreach ($forbidden in '$env:', 'Env:', 'GetEnvironmentVariable') {
            $code.Contains($forbidden) | Should -BeFalse -Because "the capture hook must not read the environment ($forbidden)"
        }
        foreach ($forbidden in 'codex-authority-store.ps1', 'CODEX_HOME') {
            $code.Contains($forbidden) | Should -BeFalse -Because "the capture hook must not use the Codex authority store ($forbidden)"
        }

        foreach ($profilePath in '/synthetic-profiles/fixture-user-a', '/synthetic-profiles/fixture-user-b') {
            $run = Invoke-FixtureHook -Harness (Get-FixtureHarness -ProfilePath $profilePath)

            (Get-FixtureWrittenReceipt -Run $run).Path.StartsWith("$profilePath/.drm-harness/ux-approval/", [System.StringComparison]::Ordinal) | Should -BeTrue
        }
    }
}

Describe 'record-ux-approval.ps1 (Codex): library imports' {
    It 'holds the two-branch import form for <Module>' -ForEach @(
        @{ Module = 'UxApprovalReceipt.psm1'; Folder = 'ux-approval' }
        @{ Module = 'UxGateState.psm1'; Folder = 'ux-workflow' }
    ) {
        $ast = [System.Management.Automation.Language.Parser]::ParseFile($script:HookPath, [ref] $null, [ref] $null)
        $statement = @($ast.FindAll({
                    param($node)
                    $node -is [System.Management.Automation.Language.IfStatementAst] -and $node.Clauses[0].Item1.Extent.Text.Contains($Module)
                }, $true))

        $statement.Count | Should -Be 1 -Because "one if statement imports $Module"
        $published = "'../lib/$Folder/$Module'"
        $selfHosted = "'.claude/lib/$Folder/$Module'"
        $statement[0].Clauses.Count | Should -Be 1
        $statement[0].Clauses[0].Item1.Extent.Text | Should -Match '^Test-Path\b'
        $statement[0].Clauses[0].Item1.Extent.Text.Contains($published) | Should -BeTrue
        $statement[0].Clauses[0].Item2.Extent.Text | Should -Match 'Import-Module'
        $statement[0].Clauses[0].Item2.Extent.Text.Contains($published) | Should -BeTrue
        $statement[0].ElseClause | Should -Not -BeNullOrEmpty
        $statement[0].ElseClause.Extent.Text | Should -Match 'Import-Module'
        $statement[0].ElseClause.Extent.Text.Contains($selfHosted) | Should -BeTrue
        $statement[0].ElseClause.Extent.Text.Contains($published) | Should -BeFalse
    }
}
