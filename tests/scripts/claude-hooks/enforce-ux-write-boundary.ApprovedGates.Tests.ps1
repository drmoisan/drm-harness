#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }

<#
.SYNOPSIS
    Tests of the Claude UX write-boundary hook with four approved gates and for the receipt store (issue #1386).

.DESCRIPTION
    AC-2, AC-3, and AC-4 of issue #1386: a write target that the command text does not let the reader
    derive is not refused when G1 to G4 each have the recorded status approved, is refused in every
    other state of an active run, and is refused as a store write in every state when the text names
    the folder that holds the receipt store.

    Every envelope, state, profile, worktree root, and user profile is a synthetic fixture and
    carries the word fixture in its data. No file is created or read: the state existence test, the
    byte reader, the worktree list, and the user profile pass through scriptblock seams that serve
    in-memory fixtures. A fixture state takes one status per gate.
#>

BeforeDiscovery {
    $script:HiddenCommand = @(
        @{ Form = 'mkdir -p with a variable'; Text = 'mkdir -p "$OUT/x"'; Uncovered = $false }
        @{ Form = 'npm test with a redirection to a variable'; Text = 'npm test > "$LOG" 2>&1'; Uncovered = $true }
        @{ Form = 'rm -rf with a glob'; Text = 'rm -rf build/*.tmp'; Uncovered = $false }
        @{ Form = 'a heredoc written to a variable path'; Text = "cat > `"`$TMPDIR/a.txt`" <<'FIXTURE'`nfixture text`nFIXTURE"; Uncovered = $false }
    )
    $script:StoreText = @(
        @{ Form = 'rm of a glob in the store'; Text = 'rm -rf ~/.drm-harness/ux-approval/*' }
        @{ Form = 'rm of a store path behind a home variable'; Text = 'rm "$HOME/.drm-harness/ux-approval/x.json"' }
        @{ Form = 'rm of a variable file name in the store'; Text = 'rm ~/.drm-harness/ux-approval/$F' }
        @{ Form = 'rm of a variable that the same text sets to the store'; Text = 'S=~/.drm-harness/ux-approval; rm -rf "$S"' }
        @{ Form = 'rm after cd into the store'; Text = 'cd ~/.drm-harness/ux-approval && rm x.json' }
        @{ Form = 'rm of a glob after cd into the parent folder'; Text = 'cd ~/.drm-harness && rm -rf ux-approval/*' }
        @{ Form = 'rm of a substitution and a glob in the store'; Text = 'rm $(echo x) ~/.drm-harness/ux-approval/*.json' }
        @{ Form = 'rm of a glob in the parent folder'; Text = 'rm -rf ~/.drm-harness/*' }
        @{ Form = 'rm of a store folder name with a wildcard'; Text = 'rm -rf ~/.drm-harness/ux-approva?/x' }
        @{ Form = 'rm of a store folder name directly after a variable'; Text = 'rm -rf $H.drm-harness/x' }
        @{ Form = 'rm of a store folder name directly after a quoted variable'; Text = 'rm -rf "$H".drm-harness/x' }
    )
    $approved = @{ Base = 'approved' }
    $script:NoGateState = @{ StateCase = 'with no gate approved'; Setting = @{ Base = 'not_started' } }
    $script:FourGateState = @{ StateCase = 'with four gates approved'; Setting = $approved }
    $script:NoRunState = @{ StateCase = 'with no run'; Setting = @{ NoRun = $true } }
    $script:OtherState = @(
        foreach ($gate in 'G1', 'G2', 'G3', 'G4') {
            foreach ($status in 'not_started', 'in_review', 'stale', 'reopened') { @{ StateCase = "$gate is $status and the other gates are approved"; Setting = $approved + @{ Gate = $gate; Status = $status } } }
        }
        @{ StateCase = 'G2 has the unknown status revoked'; Setting = $approved + @{ Gate = 'G2'; Status = 'revoked' } }
        @{ StateCase = 'the state file is unreadable'; Setting = $approved + @{ State = 'unreadable' } }
        @{ StateCase = 'the state file is malformed'; Setting = $approved + @{ State = 'malformed' } }
        @{ StateCase = 'the gate evaluation throws'; Setting = $approved + @{ GateThrows = $true } }
        @{ StateCase = 'the profile is unreadable with four gates approved'; Setting = $approved + @{ Profile = 'unreadable' } }
        @{ StateCase = 'the profile holds a malformed pattern with four gates approved'; Setting = $approved + @{ Profile = 'malformed' } }
    )
    $script:RefusedRow = @(
        foreach ($command in $script:HiddenCommand) { $command + $script:NoGateState }
        foreach ($state in $script:OtherState) { $script:HiddenCommand[0] + $state }
    )
    $script:StoreRow = @(
        foreach ($text in $script:StoreText) { foreach ($state in $script:NoRunState, $script:NoGateState, $script:FourGateState) { $text + $state } }
        foreach ($state in $script:OtherState) { $script:StoreText[0] + $state }
    )
    $script:ThreeState = @($script:NoRunState, $script:NoGateState, $script:FourGateState)
    $parent = '/synthetic-profiles/fixture-user/.drm-harness'
    $script:CwdText = @(
        foreach ($text in 'rm -rf *', 'rm $F', 'rm -rf "$PWD"', 'for f in a b; do rm $f; done') { @{ Form = $text; Place = 'the store'; Cwd = "$parent/ux-approval" } }
        foreach ($text in 'rm G4.*.json', 'echo x > "G4.$ID.json"') { @{ Form = $text; Place = 'a folder below the store'; Cwd = "$parent/ux-approval/fixture-key/fixture-flow" } }
        foreach ($text in 'rm -rf *', 'rm -rf "$X"', 'rm -rf ux-approval/*') { @{ Form = $text; Place = 'the parent folder'; Cwd = $parent } }
    )
    $script:CwdRow = @(
        foreach ($text in $script:CwdText) { foreach ($state in $script:ThreeState) { $text + $state } }
        foreach ($state in $script:OtherState) { $script:CwdText[1] + $state }
    )
    $script:KeptRow = @(
        foreach ($state in $script:NoRunState, $script:FourGateState) {
            foreach ($text in 'cat $F', 'ls *', 'cat G4.a.json') { @{ Form = $text; Place = 'the store'; Cwd = "$parent/ux-approval"; Refused = $false } + $state }
            @{ Form = 'touch notes.txt'; Place = 'the parent folder'; Cwd = $parent; Refused = $false } + $state
            @{ Form = 'rm G4.a.json'; Place = 'a folder below the store'; Cwd = "$parent/ux-approval/fixture-key/fixture-flow"; Refused = $true } + $state
            @{ Form = 'rm -rf ux-approval'; Place = 'the parent folder'; Cwd = $parent; Refused = $true } + $state
        }
    )
}

BeforeAll {
    $script:RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot '../../..')).Path
    $script:HookPath = Join-Path $script:RepoRoot '.claude/hooks/enforce-ux-write-boundary.ps1'
    . $script:HookPath
    $script:FixtureRoot = '/synthetic-worktrees/fixture-app'
    $script:FixtureUserProfile = '/synthetic-profiles/fixture-user'
    $script:FixtureProfileRoot = '/synthetic-library/fixture-profiles'

    function Get-FixtureHarness {
        <#
        .SYNOPSIS
            Return in-memory seams over one fixture worktree.
        .DESCRIPTION
            Setting holds NoRun (no state file), Base (the status of every gate), Gate and Status (one
            other status), State (unreadable or malformed), and Profile (unreadable or malformed).
        #>
        param([hashtable] $Setting)
        $file = @{}
        $statePath = "$($script:FixtureRoot)/artifacts/orchestration/ux-state.json"
        $present = -not $Setting['NoRun']
        if ($present) {
            $gates = @{}
            foreach ($gate in 'G1', 'G2', 'G3', 'G4') { $gates[$gate] = @{ status = if ($gate -ceq $Setting['Gate']) { $Setting['Status'] } else { $Setting['Base'] } } }
            $state = @{ artifact_type = 'ux-state'; workflow_slug = 'fixture-flow'; repository = 'fixture-owner/fixture-app'; gates = $gates; fixture = $true }
            $file[$statePath] = switch ($Setting['State']) { 'unreadable' { $null } 'malformed' { '{fixture-not-json' } default { ConvertTo-Json -InputObject $state -Depth 6 } }
            if ($Setting['Profile'] -cne 'unreadable') {
                $selection = @{ schema_version = 1; profile_id = 'electron-react-sidecar' }
                if ($Setting['Profile'] -ceq 'malformed') { $selection.production_paths = @('src/main/**', '/fixture-malformed/**') }
                $file["$($script:FixtureRoot)/.dev/ux/application-profile.json"] = ConvertTo-Json -InputObject $selection -Depth 4
            }
        }
        $file["$($script:FixtureProfileRoot)/electron-react-sidecar.json"] = ConvertTo-Json -Depth 5 -InputObject @{
            schema_version = 1; profile_id = 'electron-react-sidecar'; description = 'Synthetic fixture profile of an Electron application.'
            production_paths = @('src/main/**', 'sidecar/**'); preview_paths = @('previews/**', 'mocks/**')
            boundary_checks = @('http', 'ipc', 'sidecar_lifecycle'); capture_window_sizes = @(@{ name = 'desktop'; width = 1440; height = 900 })
        }
        $porcelain = "worktree $($script:FixtureRoot)`nbranch refs/heads/fixture-main`n"
        $userProfile = $script:FixtureUserProfile
        return @{
            StateExists         = { param($Path) return ($present -and $Path -ceq $statePath) }.GetNewClosure()
            ByteReader          = { param($Path) if ($null -eq $file[$Path]) { return $null }; return , [System.Text.Encoding]::UTF8.GetBytes($file[$Path]) }.GetNewClosure()
            WorktreeListInvoker = { $porcelain }.GetNewClosure()
            ProfileResolver     = { $userProfile }.GetNewClosure()
            ProfileRoot         = $script:FixtureProfileRoot
        }
    }

    function Invoke-FixtureEnvelope {
        <# .SYNOPSIS Run the decision function on a fixture envelope; return the output object, the deny reason, and the context text. #>
        param([hashtable] $Envelope, [hashtable] $Setting, [string] $SessionRoot = $script:FixtureRoot)
        $argument = Get-FixtureHarness -Setting $Setting
        $output = Invoke-UxWriteBoundaryDecision -PayloadRaw (ConvertTo-Json -InputObject $Envelope -Compress -Depth 5) -SessionRoot $SessionRoot @argument
        $specific = if ($null -ne $output) { $output.hookSpecificOutput } else { @{} }
        return @{ Output = $output; Reason = [string] $specific['permissionDecisionReason']; Context = [string] $specific['additionalContext'] }
    }

    function Invoke-FixtureBoundary {
        <# .SYNOPSIS Run the decision function on a fixture Bash command; NoCwd leaves cwd out of the envelope. #>
        param([string] $Command, [hashtable] $Setting, [string] $Cwd = $script:FixtureRoot, [switch] $NoCwd, [string] $SessionRoot = $script:FixtureRoot)
        $envelope = @{ tool_name = 'Bash'; tool_input = @{ command = $Command } }
        if (-not $NoCwd) { $envelope.cwd = $Cwd }
        return Invoke-FixtureEnvelope -Setting $Setting -Envelope $envelope -SessionRoot $SessionRoot
    }
}

AfterAll {
    Remove-Module -Name UxApprovalReceipt, UxWorkflow, UxGateState, HookTargetWorktree, HookPayload -Force -ErrorAction SilentlyContinue
}

Describe 'enforce-ux-write-boundary.ps1 (Claude): approved gates and the receipt store' {
    It 'AC-2 does not refuse <Form> with four gates approved' -ForEach $script:HiddenCommand {
        $run = Invoke-FixtureBoundary -Command $Text -Setting @{ Base = 'approved' }

        $run.Reason | Should -BeNullOrEmpty -Because 'each of G1 to G4 is approved in the fixture state'
        if ($Uncovered) { $run.Context | Should -Match '^UX_WRITE_BOUNDARY_UNCOVERED:' } else { $run.Context | Should -BeNullOrEmpty }
    }

    It 'AC-3 refuses <Form> when <StateCase>' -ForEach $script:RefusedRow {
        if ($Setting['GateThrows']) { Mock Get-UxGateState { throw 'fixture gate failure' } }

        $run = Invoke-FixtureBoundary -Command $Text -Setting $Setting

        $run.Reason | Should -Match '^UX_WRITE_BOUNDARY_BLOCKED: UX_BOUNDARY_TARGET_NOT_DERIVABLE:'
    }

    It 'AC-3 gives no output with no run for <Form>' -ForEach $script:HiddenCommand {
        $run = Invoke-FixtureBoundary -Command $Text -Setting @{ NoRun = $true }

        $run.Output | Should -BeNullOrEmpty
    }

    It 'AC-3 refuses a file tool without a path with four gates approved' {
        $run = Invoke-FixtureEnvelope -Envelope @{ tool_name = 'Write'; tool_input = @{ content = 'fixture' } } -Setting @{ Base = 'approved' }

        $run.Reason | Should -Match '^UX_WRITE_BOUNDARY_BLOCKED: UX_BOUNDARY_PATH_FIELD_MISSING:'
    }

    It 'AC-4 refuses <Form> as a store write <StateCase>' -ForEach $script:StoreRow {
        if ($Setting['GateThrows']) { Mock Get-UxGateState { throw 'fixture gate failure' } }

        $run = Invoke-FixtureBoundary -Command $Text -Setting $Setting

        $run.Reason | Should -Match '^UX_WRITE_BOUNDARY_BLOCKED: UX_BOUNDARY_RECEIPT_STORE_WRITE:'
    }

    It 'AC-4 does not refuse the near miss <Form> with four gates approved' -ForEach @(
        @{ Form = '.drm-harness-other'; Text = 'rm ~/.drm-harness-other/$F' }
        @{ Form = 'drm-harness'; Text = 'rm ~/drm-harness/$F' }
        @{ Form = '.claude/lib/ux-approval/'; Text = 'cp .claude/lib/ux-approval/fixture.psm1 "$OUT/x"' }
    ) {
        $run = Invoke-FixtureBoundary -Command $Text -Setting @{ Base = 'approved' }

        $run.Output | Should -BeNullOrEmpty -Because 'the text does not name the folder that holds the fixture store'
    }

    It 'AC-4 gives no output for a readable text that only reads the store <StateCase>' -ForEach $script:ThreeState {
        $run = Invoke-FixtureBoundary -Command 'cat ~/.drm-harness/fixture.txt > docs/fixture.txt' -Setting $Setting

        $run.Output | Should -BeNullOrEmpty -Because 'the only target is derivable and is in no path list'
    }

    It 'decides <Form> as store named <Expected>' -ForEach @(
        @{ Form = 'a quoted name'; Text = 'rm "$X"/''.drm-harness''/$F'; Expected = $true }
        @{ Form = 'a name split by quotes'; Text = 'rm ~/.drm-"har"ness/$F'; Expected = $true }
        @{ Form = 'a name split by a line continuation'; Text = "rm ~/.drm-\`nharness/`$F"; Expected = $true }
        @{ Form = 'a name with an escaped character'; Text = 'rm ~/.drm-h\arness/$F'; Expected = $true }
        @{ Form = 'a path with backslashes'; Text = 'rm "$USERPROFILE\.drm-harness\ux-approval\$F"'; Expected = $true }
        @{ Form = 'a name directly after a variable'; Text = 'rm $H.drm-harness/x'; Expected = $true }
        @{ Form = 'a name directly after a quoted variable'; Text = 'rm "$H".drm-harness/x'; Expected = $true }
        @{ Form = 'a name directly after a variable in braces'; Text = 'rm ${H}.drm-harness/x'; Expected = $true }
        @{ Form = 'a name directly after a variable with a digit and an underscore'; Text = 'rm $H_1.drm-harness/x'; Expected = $true }
        @{ Form = 'the near miss .drm-harness-other'; Text = 'rm ~/.drm-harness-other/$F'; Expected = $false }
        @{ Form = 'the near miss .drm-harness-other directly after a variable'; Text = 'rm $H.drm-harness-other/x'; Expected = $false }
        @{ Form = 'the near miss drm-harness'; Text = 'rm ~/drm-harness/$F'; Expected = $false }
        @{ Form = 'the near miss x.drm-harness'; Text = 'rm $H/x.drm-harness/$F'; Expected = $false }
        @{ Form = 'the near miss .claude/lib/ux-approval/'; Text = 'cp .claude/lib/ux-approval/fixture.psm1 $H/x'; Expected = $false }
        @{ Form = 'an empty store root'; Text = 'rm ~/.drm-harness/$F'; Root = ''; Expected = $false }
    ) {
        $storeRoot = if ($_.ContainsKey('Root')) { $Root } else { "$($script:FixtureUserProfile)/.drm-harness/ux-approval" }

        Test-UxWriteBoundaryEntryStoreNamed -CommandText $Text -StoreRoot $storeRoot | Should -Be $Expected
    }

    It 'AC-4 refuses <Form> from <Place> as a store write <StateCase>' -ForEach $script:CwdRow {
        if ($Setting['GateThrows']) { Mock Get-UxGateState { throw 'fixture gate failure' } }

        $run = Invoke-FixtureBoundary -Command $Form -Setting $Setting -Cwd $Cwd

        $run.Reason | Should -Match '^UX_WRITE_BOUNDARY_BLOCKED: UX_BOUNDARY_RECEIPT_STORE_WRITE:'
    }

    It 'AC-4 refuses a hidden target from a working directory written as <Form>' -ForEach @(
        @{ Form = 'the parent folder with a trailing slash'; Cwd = '/synthetic-profiles/fixture-user/.drm-harness/' }
        @{ Form = 'the store with backslashes'; Cwd = '\synthetic-profiles\fixture-user\.drm-harness\ux-approval' }
        @{ Form = 'the store reached through . and .. segments'; Cwd = '/synthetic-profiles/./fixture-user/fixture-folder/../.drm-harness/ux-approval' }
        @{ Form = 'a folder beside the store'; Cwd = '/synthetic-profiles/fixture-user/.drm-harness/fixture-folder' }
    ) {
        $run = Invoke-FixtureBoundary -Command 'rm $F' -Setting @{ Base = 'approved' } -Cwd $Cwd

        $run.Reason | Should -Match '^UX_WRITE_BOUNDARY_BLOCKED: UX_BOUNDARY_RECEIPT_STORE_WRITE:'
    }

    It 'AC-4 refuses a hidden target with <CwdCase> when the session root lies below the parent folder' -ForEach @(
        @{ CwdCase = 'an envelope without cwd'; Argument = @{ NoCwd = $true } }
        @{ CwdCase = 'a blank cwd'; Argument = @{ Cwd = '  ' } }
    ) {
        $run = Invoke-FixtureBoundary -Command 'rm $F' -Setting @{ NoRun = $true } -SessionRoot "$($script:FixtureUserProfile)/.drm-harness/fixture-session" @Argument

        $run.Reason | Should -Match '^UX_WRITE_BOUNDARY_BLOCKED: UX_BOUNDARY_RECEIPT_STORE_WRITE:'
    }

    It 'names the working directory as the store in the reason' {
        $run = Invoke-FixtureBoundary -Command 'rm $F' -Setting @{ NoRun = $true } -Cwd "$($script:FixtureUserProfile)/.drm-harness/ux-approval"

        $run.Reason | Should -Match 'the receipt store of the working directory'
    }

    It 'AC-4 does not refuse a hidden target from <Place> with four gates approved' -ForEach @(
        @{ Place = '.drm-harness-other beside the parent folder'; Argument = @{ Cwd = '/synthetic-profiles/fixture-user/.drm-harness-other' } }
        @{ Place = 'a folder reached through .. out of the parent folder'; Argument = @{ Cwd = '/synthetic-profiles/fixture-user/.drm-harness/../fixture-folder' } }
        @{ Place = 'a folder named .drm-harness in the worktree'; Argument = @{ Cwd = '/synthetic-worktrees/fixture-app/.drm-harness' } }
        @{ Place = 'the user profile'; Argument = @{ Cwd = '/synthetic-profiles/fixture-user' } }
        @{ Place = 'an envelope without cwd'; Argument = @{ NoCwd = $true } }
    ) {
        $run = Invoke-FixtureBoundary -Command 'rm $F' -Setting @{ Base = 'approved' } @Argument

        $run.Output | Should -BeNullOrEmpty -Because 'the working directory is not the parent folder of the fixture store or below it'
    }

    It 'AC-4 keeps the result of <Form> from <Place> <StateCase>' -ForEach $script:KeptRow {
        $run = Invoke-FixtureBoundary -Command $Form -Setting $Setting -Cwd $Cwd

        if ($Refused) { $run.Reason | Should -Match '^UX_WRITE_BOUNDARY_BLOCKED: UX_BOUNDARY_RECEIPT_STORE_WRITE:' } else { $run.Output | Should -BeNullOrEmpty }
    }

    It 'decides the working directory <Form> as a store folder <Expected>' -ForEach @(
        @{ Form = 'the parent folder'; Cwd = '/fixture-user/.drm-harness'; Expected = $true }
        @{ Form = 'the store'; Cwd = '/fixture-user/.drm-harness/ux-approval'; Expected = $true }
        @{ Form = 'a folder below the store'; Cwd = '/fixture-user/.drm-harness/ux-approval/fixture-key'; Expected = $true }
        @{ Form = 'with a trailing slash'; Cwd = '/fixture-user/.drm-harness/'; Expected = $true }
        @{ Form = 'with a trailing backslash'; Cwd = '/fixture-user/.drm-harness\'; Expected = $true }
        @{ Form = 'with . and .. segments'; Cwd = '/fixture-user/./other/../.drm-harness/.'; Expected = $true }
        @{ Form = 'with mixed separators'; Cwd = '/fixture-user\.drm-harness/ux-approval\fixture-key'; Expected = $true }
        @{ Form = 'with a drive letter and backslashes'; Cwd = 'C:\fixture-user\.drm-harness\ux-approval'; Root = 'C:/fixture-user/.drm-harness/ux-approval'; Expected = $true }
        @{ Form = 'in a profile path with a blank'; Cwd = '/fixture user/.drm-harness/ux-approval'; Root = '/fixture user/.drm-harness/ux-approval'; Expected = $true }
        @{ Form = '.drm-harness-other'; Cwd = '/fixture-user/.drm-harness-other'; Expected = $false }
        @{ Form = '.drm-harness in another folder'; Cwd = '/fixture-app/.drm-harness'; Expected = $false }
        @{ Form = 'above the parent folder'; Cwd = '/fixture-user'; Expected = $false }
        @{ Form = 'with .. out of the parent folder'; Cwd = '/fixture-user/.drm-harness/../other'; Expected = $false }
        @{ Form = 'in another letter case'; Cwd = '/fixture-user/.DRM-harness'; Expected = $false }
        @{ Form = 'with the drive letter in another letter case'; Cwd = 'c:/fixture-user/.drm-harness'; Root = 'C:/fixture-user/.drm-harness/ux-approval'; Expected = $false }
        @{ Form = 'as a relative path'; Cwd = '.drm-harness'; Expected = $false }
        @{ Form = 'as an empty text'; Cwd = ''; Expected = $false }
        @{ Form = 'with an empty store root'; Cwd = '/fixture-user/.drm-harness'; Root = ''; Expected = $false }
        @{ Form = 'with a store root of one segment'; Cwd = '/fixture-user/.drm-harness'; Root = '/ux-approval'; Expected = $false }
    ) {
        $storeRoot = if ($_.ContainsKey('Root')) { $Root } else { '/fixture-user/.drm-harness/ux-approval' }

        Test-UxWriteBoundaryEntryStoreCwd -Cwd $Cwd -StoreRoot $storeRoot | Should -Be $Expected
    }

    It 'passes EveryGateApproved <Expected> explicitly for <StateCase>' -ForEach @(
        @{ StateCase = 'four gates approved'; Expected = $true; Setting = @{ Base = 'approved' } }
        @{ StateCase = 'no run'; Expected = $false; Setting = @{ NoRun = $true } }
        @{ StateCase = 'G1 not approved'; Expected = $false; Setting = @{ Base = 'approved'; Gate = 'G1'; Status = 'in_review' } }
        @{ StateCase = 'G2 not approved'; Expected = $false; Setting = @{ Base = 'approved'; Gate = 'G2'; Status = 'in_review' } }
        @{ StateCase = 'G3 not approved'; Expected = $false; Setting = @{ Base = 'approved'; Gate = 'G3'; Status = 'in_review' } }
        @{ StateCase = 'G4 not approved'; Expected = $false; Setting = @{ Base = 'approved'; Gate = 'G4'; Status = 'in_review' } }
        @{ StateCase = 'an empty gate table'; Expected = $false; Setting = @{ Base = 'approved'; EmptyGateTable = $true } }
        @{ StateCase = 'an invalid state'; Expected = $false; Setting = @{ Base = 'approved'; State = 'malformed' } }
        @{ StateCase = 'the error path'; Expected = $false; Setting = @{ Base = 'approved'; TargetThrows = $true } }
    ) {
        $script:PolicyCall = [System.Collections.Generic.List[object]]::new()
        Mock Get-UxWriteBoundaryDecision {
            $script:PolicyCall.Add(@{ Bound = $PesterBoundParameters.ContainsKey('EveryGateApproved'); Value = [bool] $EveryGateApproved; StateStatus = $StateStatus })
            return [pscustomobject]@{ Decision = 'none'; Reason = $null; Denied = @() }
        }
        if ($Setting['EmptyGateTable']) { Mock Get-UxGateState { [pscustomobject]@{ PermittedScope = 'production'; Gates = @{} } } }
        if ($Setting['TargetThrows']) { Mock Get-UxWriteBoundaryEntryTarget { throw 'fixture target failure' } }

        $null = Invoke-FixtureBoundary -Command 'mkdir -p "$OUT/x"' -Setting $Setting

        $script:PolicyCall.Count | Should -Be 1
        $script:PolicyCall[0].Bound | Should -BeTrue -Because 'every call names the switch with a value'
        $script:PolicyCall[0].Value | Should -Be $Expected
        if ($Setting['TargetThrows']) { $script:PolicyCall[0].StateStatus | Should -BeExactly 'internal-error' }
    }

    It 'both entry files hold one function text of Test-UxWriteBoundaryEntryStoreNamed' {
        $text = foreach ($folder in '.claude/hooks', '.codex/hooks') {
            $ast = [System.Management.Automation.Language.Parser]::ParseFile((Join-Path $script:RepoRoot "$folder/enforce-ux-write-boundary.ps1"), [ref] $null, [ref] $null)
            @($ast.FindAll({ param($node) $node -is [System.Management.Automation.Language.FunctionDefinitionAst] -and $node.Name -ceq 'Test-UxWriteBoundaryEntryStoreNamed' }, $true)).Extent.Text
        }

        @($text).Count | Should -Be 2
        $text[0] | Should -BeExactly $text[1]
    }

    It 'both entry files hold one function text of Test-UxWriteBoundaryEntryStoreCwd' {
        $text = foreach ($folder in '.claude/hooks', '.codex/hooks') {
            $ast = [System.Management.Automation.Language.Parser]::ParseFile((Join-Path $script:RepoRoot "$folder/enforce-ux-write-boundary.ps1"), [ref] $null, [ref] $null)
            @($ast.FindAll({ param($node) $node -is [System.Management.Automation.Language.FunctionDefinitionAst] -and $node.Name -ceq 'Test-UxWriteBoundaryEntryStoreCwd' }, $true)).Extent.Text
        }

        @($text).Count | Should -Be 2
        $text[0] | Should -Not -BeNullOrEmpty -Because 'a missing function gives an empty text in both files'
        $text[0] | Should -BeExactly $text[1]
    }
}
