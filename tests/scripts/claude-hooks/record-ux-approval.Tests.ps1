#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }

<#
.SYNOPSIS
    Tests of the Claude approval capture hook record-ux-approval.ps1 (issue #1327).

.DESCRIPTION
    Every envelope, prompt, state, profile, and worktree root is a synthetic fixture and carries the
    word fixture in its data. No file is created: the worktree resolver, the state existence test,
    the byte reader, the clock, the profile path, directory creation, file existence, and the file
    write pass through scriptblock seams that record their arguments. Every call asserts exit code 0
    and the absence of a block decision (AC-12).

    Split point (AC-57): the groups after the ones below are in record-ux-approval.StateAndWorktree.Tests.ps1,
    which holds the same BeforeAll fixtures.
#>

BeforeAll {
    $script:RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot '../../..')).Path
    $script:HookPath = Join-Path $script:RepoRoot '.claude/hooks/record-ux-approval.ps1'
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
        <# .SYNOPSIS Return the Claude envelope fixture of the spec; Edit sets fields and Remove deletes them. #>
        param([hashtable] $Edit = @{}, [string[]] $Remove = @())
        $envelope = [ordered]@{
            hook_event_name = 'UserPromptExpansion'; expansion_type = 'slash_command'; command_name = 'ux-approve'
            command_args = 'G2 fixture-option-b'; prompt = '/ux-approve G2 fixture-option-b'
            session_id = 'fixture-session-1'; cwd = "$($script:FixtureRoot)/src"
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
        $result = Invoke-UxApprovalCaptureHook -PayloadRaw $raw @argument

        $result.ExitCode | Should -Be 0 -Because 'the capture hook never blocks'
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
    Remove-Module -Name UxApprovalReceipt, UxGateState, HookTargetWorktree -Force -ErrorAction SilentlyContinue
}

Describe 'record-ux-approval.ps1 (Claude): receipt of a matching envelope' {
    It 'AC-01 writes one receipt for the Claude envelope fixture' {
        $run = Invoke-FixtureHook

        $written = Get-FixtureWrittenReceipt -Run $run
        $key = Get-UxApprovalRepositoryKey -RepositoryRoot $script:FixtureRoot
        $written.Path | Should -BeExactly "$($script:FixtureProfile)/.drm-harness/ux-approval/$key/fixture-flow/G2.$($written.Sha256).json"
        $expected = @(
            'schema_version', 'gate', 'option', 'repository_root', 'repository_sha256', 'workflow', 'prompt_sha256'
            'session_id', 'runtime', 'capture_event', 'created_at', 'expires_at'
        )
        @($written.Receipt.Keys) | Should -Be $expected
        $written.Receipt.gate | Should -BeExactly 'G2'
        $written.Receipt.option | Should -BeExactly 'fixture-option-b'
        $written.Receipt.runtime | Should -BeExactly 'claude'
        $written.Receipt.capture_event | Should -BeExactly 'UserPromptExpansion'
        $written.Receipt.session_id | Should -BeExactly 'fixture-session-1'
        $written.Receipt.created_at | Should -BeExactly '2027-01-01T10:00:00.0000000Z'
        $run.Harness.Log.Directory | Should -Be @("$($script:FixtureProfile)/.drm-harness/ux-approval/$key/fixture-flow")
    }

    It 'records prompt_id only when the envelope carries it' {
        $with = Get-FixtureWrittenReceipt -Run (Invoke-FixtureHook -Envelope (Get-FixtureEnvelope -Edit @{ prompt_id = 'fixture-prompt-1' }))
        $without = Get-FixtureWrittenReceipt -Run (Invoke-FixtureHook)

        $with.Receipt.prompt_id | Should -BeExactly 'fixture-prompt-1'
        $without.Receipt.Contains('prompt_id') | Should -BeFalse
        $without.Receipt.Contains('turn_id') | Should -BeFalse
    }

    It 'hashes the delivered prompt without trimming' {
        $trailing = "/ux-approve G2 fixture-option-b  `n"
        $padded = Get-FixtureWrittenReceipt -Run (Invoke-FixtureHook -Envelope (Get-FixtureEnvelope -Edit @{ prompt = $trailing }))
        $plain = Get-FixtureWrittenReceipt -Run (Invoke-FixtureHook)

        $padded.Receipt.prompt_sha256 | Should -BeExactly (Get-FixtureSha256 -Text $trailing)
        $plain.Receipt.prompt_sha256 | Should -BeExactly (Get-FixtureSha256 -Text '/ux-approve G2 fixture-option-b')
        $padded.Receipt.prompt_sha256 | Should -Not -Be $plain.Receipt.prompt_sha256
    }

    It 'AC-14 names the gate, the option, and the hash without the store path' {
        $run = Invoke-FixtureHook

        $written = Get-FixtureWrittenReceipt -Run $run
        $run.Context | Should -Match 'gate G2\b'
        $run.Context | Should -Match 'option fixture-option-b\b'
        $run.Context.Contains("receipt_sha256 $($written.Sha256)") | Should -BeTrue
        foreach ($hidden in $script:FixtureProfile, '.drm-harness', $written.Path, (Get-UxApprovalRepositoryKey -RepositoryRoot $script:FixtureRoot)) {
            $run.Context.Contains($hidden) | Should -BeFalse -Because "the context text must not hold '$hidden'"
        }
    }

    It 'emits context JSON with no decision key' {
        foreach ($harness in (Get-FixtureHarness), (Get-FixtureHarness -Exists 'false'), (Get-FixtureHarness -State $null)) {
            $run = Invoke-FixtureHook -Harness $harness

            $output = ConvertFrom-Json -InputObject $run.Result.Output -AsHashtable
            @($output.hookSpecificOutput.Keys) | Should -Be @('hookEventName', 'additionalContext')
            $output.hookSpecificOutput.hookEventName | Should -BeExactly 'UserPromptExpansion'
            $output.hookSpecificOutput.additionalContext | Should -Not -BeNullOrEmpty
        }
    }

    It 'mints the receipt through the library functions' {
        Mock ConvertFrom-UxApprovalPrompt { [pscustomobject]@{ Matched = $true; Gate = 'G4'; Option = 'fixture-option-z' } }
        Mock Get-UxApprovalReceiptStoreRoot { '/synthetic-profiles/fixture-mock/fixture-store' }
        Mock New-UxApprovalReceipt { [ordered]@{ fixture = $true } }
        Mock Write-UxApprovalReceipt { 'f' * 64 }

        $run = Invoke-FixtureHook

        $run.Context | Should -BeExactly "UX approval receipt recorded: gate G4, option fixture-option-z, receipt_sha256 $('f' * 64)."
        Should -Invoke ConvertFrom-UxApprovalPrompt -Times 1 -Exactly -ParameterFilter { $Text -ceq '/ux-approve G2 fixture-option-b' -and $Runtime -ceq 'claude' -and $EventName -ceq 'UserPromptExpansion' }
        Should -Invoke Get-UxApprovalReceiptStoreRoot -Times 1 -Exactly -ParameterFilter { $RepositoryRoot -ceq $script:FixtureRoot }
        Should -Invoke New-UxApprovalReceipt -Times 1 -Exactly -ParameterFilter { $Gate -ceq 'G4' -and $Option -ceq 'fixture-option-z' -and $Workflow -ceq 'fixture-flow' }
        Should -Invoke Write-UxApprovalReceipt -Times 1 -Exactly -ParameterFilter { $StoreRoot -ceq '/synthetic-profiles/fixture-mock/fixture-store' -and $Receipt['fixture'] }
        $run.Harness.Log.Path.Count | Should -Be 0 -Because 'the hook has no write path of its own'
        $run.Harness.Log.Directory.Count | Should -Be 0
    }
}

Describe 'record-ux-approval.ps1 (Claude): handler-side check' {
    It 'AC-66 rejects expansion_type <Value>' -ForEach @(
        @{ Value = 'mcp_prompt'; Edit = @{ expansion_type = 'mcp_prompt' }; Remove = @() }
        @{ Value = 'SLASH_COMMAND'; Edit = @{ expansion_type = 'SLASH_COMMAND' }; Remove = @() }
        @{ Value = 'that is absent'; Edit = @{}; Remove = @('expansion_type') }
    ) {
        $run = Invoke-FixtureHook -Envelope (Get-FixtureEnvelope -Edit $Edit -Remove $Remove)

        $run.Result.Output | Should -BeNullOrEmpty
        $run.Harness.Log.Path.Count | Should -Be 0
        $run.Harness.Log.Exists.Count | Should -Be 0
    }

    It 'AC-66 rejects command_name <Value>' -ForEach @(
        @{ Value = 'that is absent'; Edit = @{}; Remove = @('command_name') }
        @{ Value = 'fixture-plugin:ux-approve'; Edit = @{ command_name = 'fixture-plugin:ux-approve' }; Remove = @() }
        @{ Value = 'ux-approve-fixture'; Edit = @{ command_name = 'ux-approve-fixture' }; Remove = @() }
        @{ Value = 'fixture-ux-approve'; Edit = @{ command_name = 'fixture-ux-approve' }; Remove = @() }
        @{ Value = 'in upper case'; Edit = @{ command_name = 'UX-APPROVE' }; Remove = @() }
    ) {
        $run = Invoke-FixtureHook -Envelope (Get-FixtureEnvelope -Edit $Edit -Remove $Remove)

        $run.Result.Output | Should -BeNullOrEmpty
        $run.Harness.Log.Path.Count | Should -Be 0
        $run.Harness.Log.Exists.Count | Should -Be 0
    }

    It 'AC-66 rejects command_args <Case>' -ForEach @(
        @{ Case = 'that is empty'; Arguments = '' }
        @{ Case = 'starting with a space'; Arguments = ' G2 fixture-option-b' }
        @{ Case = 'holding a doubled space'; Arguments = 'G2  fixture-option-b' }
        @{ Case = 'holding a second line'; Arguments = "G2 fixture-option-b`nfixture second line" }
    ) {
        $run = Invoke-FixtureHook -Envelope (Get-FixtureEnvelope -Edit @{ command_args = $Arguments })

        $run.Result.Output | Should -BeNullOrEmpty
        $run.Harness.Log.Path.Count | Should -Be 0
    }

    It 'AC-66 rejects an envelope without command_args' {
        $run = Invoke-FixtureHook -Envelope (Get-FixtureEnvelope -Remove @('command_args'))

        $run.Result.Output | Should -BeNullOrEmpty
        $run.Harness.Log.Path.Count | Should -Be 0
    }

    It 'AC-66 accepts command_args with trailing whitespace' {
        $run = Invoke-FixtureHook -Envelope (Get-FixtureEnvelope -Edit @{ command_args = "G2 fixture-option-b  `n" })

        (Get-FixtureWrittenReceipt -Run $run).Receipt.option | Should -BeExactly 'fixture-option-b'
    }

    It 'matches from command_name and command_args when the prompt carries leading text' {
        $prompt = "fixture leading text`n/ux-approve G2 fixture-option-b"
        $run = Invoke-FixtureHook -Envelope (Get-FixtureEnvelope -Edit @{ prompt = $prompt })

        $written = Get-FixtureWrittenReceipt -Run $run
        $written.Receipt.gate | Should -BeExactly 'G2'
        $written.Receipt.prompt_sha256 | Should -BeExactly (Get-FixtureSha256 -Text $prompt)
    }

    It 'gives the same result for every command_source value' {
        $absent = Get-FixtureWrittenReceipt -Run (Invoke-FixtureHook)
        foreach ($source in 'plugin', 'fixture-project') {
            $written = Get-FixtureWrittenReceipt -Run (Invoke-FixtureHook -Envelope (Get-FixtureEnvelope -Edit @{ command_source = $source }))

            $written.Sha256 | Should -BeExactly $absent.Sha256 -Because "command_source '$source' is not read"
            $written.Path | Should -BeExactly $absent.Path
        }
    }
}

Describe 'record-ux-approval.ps1 (Claude): accepted capture event' {
    It 'AC-07 writes nothing for another hook_event_name' {
        $run = Invoke-FixtureHook -Envelope (Get-FixtureEnvelope -Edit @{ hook_event_name = 'UserPromptSubmit' })

        $run.Result.Output | Should -BeNullOrEmpty
        $run.Harness.Log.Path.Count | Should -Be 0
    }

    It 'AC-07 writes nothing for an absent hook_event_name' {
        $run = Invoke-FixtureHook -Envelope (Get-FixtureEnvelope -Remove @('hook_event_name'))

        $run.Result.Output | Should -BeNullOrEmpty
        $run.Harness.Log.Path.Count | Should -Be 0
    }

    It 'accepts the event the library constant names' {
        $module = Get-Module -Name UxApprovalReceipt
        & $module { $script:AcceptedCaptureEvent['claude'] = 'FixtureCaptureEvent' }
        try {
            $renamed = Invoke-FixtureHook -Envelope (Get-FixtureEnvelope -Edit @{ hook_event_name = 'FixtureCaptureEvent' })
            $former = Invoke-FixtureHook
        } finally {
            & $module { $script:AcceptedCaptureEvent['claude'] = 'UserPromptExpansion' }
        }

        (Get-FixtureWrittenReceipt -Run $renamed).Receipt.capture_event | Should -BeExactly 'FixtureCaptureEvent'
        $former.Result.Output | Should -BeNullOrEmpty
        $former.Harness.Log.Path.Count | Should -Be 0
        (Get-UxApprovalReceiptPolicy).AcceptedCaptureEvent['claude'] | Should -BeExactly 'UserPromptExpansion'
    }
}

Describe 'record-ux-approval.ps1 (Claude): outcome table of DD-6' {
    It 'AC-12 exits 0 with no block decision for <Case>' -ForEach @(
        @{ Case = 'a non-matching prompt'; Envelope = @{ command_args = 'fixture text' }; Raw = $null; State = 'valid'; FileCase = 'absent' }
        @{ Case = 'a matching prompt'; Envelope = @{}; Raw = $null; State = 'valid'; FileCase = 'absent' }
        @{ Case = 'an unparseable envelope'; Envelope = @{}; Raw = '{fixture-not-json'; State = 'valid'; FileCase = 'absent' }
        @{ Case = 'an unreadable state'; Envelope = @{}; Raw = $null; State = 'null'; FileCase = 'absent' }
        @{ Case = 'an invalid state'; Envelope = @{}; Raw = $null; State = 'other-type'; FileCase = 'absent' }
        @{ Case = 'a write failure'; Envelope = @{}; Raw = $null; State = 'valid'; FileCase = 'throws' }
    ) {
        $stateValue = switch ($State) { 'null' { $null } 'other-type' { Get-FixtureState -Edit @{ artifact_type = 'fixture-other' } } default { Get-FixtureState } }
        $envelopeValue = if ($Raw) { $Raw } else { Get-FixtureEnvelope -Edit $Envelope }

        # Invoke-FixtureHook asserts exit code 0 and the absence of a decision key.
        $run = Invoke-FixtureHook -Envelope $envelopeValue -Harness (Get-FixtureHarness -State $stateValue -FileCase $FileCase)

        $run.Result.ExitCode | Should -Be 0
        $run.Result.PSObject.Properties.Name | Should -Be @('ExitCode', 'Output')
    }

    It 'AC-13 gives no output for a non-matching prompt' {
        foreach ($arguments in 'fixture text', 'G5 fixture-option-b', 'G2 Fixture-Option') {
            $run = Invoke-FixtureHook -Envelope (Get-FixtureEnvelope -Edit @{ command_args = $arguments })

            $run.Result.Output | Should -BeNullOrEmpty -Because "'$arguments' is not the fixed form"
            $run.Harness.Log.Path.Count | Should -Be 0
            $run.Harness.Log.Exists.Count | Should -Be 0
        }
    }

    It 'AC-13 states that no UX run is active and writes nothing' {
        $run = Invoke-FixtureHook -Harness (Get-FixtureHarness -Exists 'false')

        $run.Context | Should -Match ([regex]::Escape($script:NotWritten))
        $run.Context | Should -Match 'no UX run is active'
        $run.Harness.Log.Path.Count | Should -Be 0
        $run.Harness.Log.Directory.Count | Should -Be 0
    }

    It 'AC-13 states that no receipt was written for <Condition>' -ForEach @(
        @{ Condition = 'an unparseable envelope'; Raw = '{fixture-not-json'; State = 'valid'; FileCase = 'absent'; ProfileInside = $false }
        @{ Condition = 'an unreadable state'; Raw = $null; State = 'null'; FileCase = 'absent'; ProfileInside = $false }
        @{ Condition = 'an invalid state'; Raw = $null; State = 'other-type'; FileCase = 'absent'; ProfileInside = $false }
        @{ Condition = 'a store assertion failure'; Raw = $null; State = 'valid'; FileCase = 'absent'; ProfileInside = $true }
        @{ Condition = 'a write failure'; Raw = $null; State = 'valid'; FileCase = 'throws'; ProfileInside = $false }
        @{ Condition = 'a create-new collision'; Raw = $null; State = 'valid'; FileCase = 'present'; ProfileInside = $false }
    ) {
        $stateValue = switch ($State) { 'null' { $null } 'other-type' { Get-FixtureState -Edit @{ artifact_type = 'fixture-other' } } default { Get-FixtureState } }
        $profilePath = if ($ProfileInside) { $script:FixtureRoot } else { $script:FixtureProfile }
        $envelopeValue = if ($Raw) { $Raw } else { Get-FixtureEnvelope }

        $run = Invoke-FixtureHook -Envelope $envelopeValue -Harness (Get-FixtureHarness -State $stateValue -FileCase $FileCase -ProfilePath $profilePath)

        $run.Context | Should -Match ([regex]::Escape($script:NotWritten))
        $run.Context | Should -Not -Match 'no UX run is active'
        $run.Harness.Log.Path.Count | Should -Be 0
    }

    It 'AC-13 returns the internal-failure text for an envelope that is not a JSON object' {
        foreach ($raw in '', '   ', '[1, 2]', '"fixture text"') {
            $run = Invoke-FixtureHook -Envelope $raw

            $run.Context | Should -Match ([regex]::Escape($script:NotWritten)) -Because "'$raw' is not a JSON object"
        }
    }

    It 'emits the internal-failure text when a library load failed' {
        $run = Invoke-FixtureHook -Extra @{ DependencyFailure = @('UxApprovalReceipt.psm1') }
        $other = Invoke-FixtureHook -Envelope (Get-FixtureEnvelope -Edit @{ command_name = 'fixture-other-command' }) -Extra @{ DependencyFailure = @('UxApprovalReceipt.psm1') }

        $run.Context | Should -Match ([regex]::Escape($script:NotWritten))
        $run.Context | Should -Match 'UxApprovalReceipt\.psm1'
        $run.Harness.Log.Path.Count | Should -Be 0
        $other.Result.Output | Should -BeNullOrEmpty -Because 'another command produces no output'
    }

    It 'AC-09 reports a create-new collision without writing bytes' {
        $run = Invoke-FixtureHook -Harness (Get-FixtureHarness -FileCase 'present')

        $run.Harness.Log.FileExists.Count | Should -Be 1
        $run.Harness.Log.Byte.Count | Should -Be 0
        $run.Harness.Log.Directory.Count | Should -Be 0
        $run.Context | Should -Match ([regex]::Escape($script:NotWritten))
    }
}
