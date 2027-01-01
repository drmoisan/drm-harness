#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }

<#
.SYNOPSIS
    Tests of the Codex UX write-boundary hook enforce-ux-write-boundary.ps1 (issue #1327).

.DESCRIPTION
    Every envelope, patch, state, profile, worktree root, and user profile is a synthetic fixture
    and carries the word fixture in its data; the application profile is a synthetic
    electron-react-sidecar fixture. No file is created or read: the state existence test, the byte
    reader, the worktree list, and the user profile pass through scriptblock seams that serve
    in-memory fixtures and record their calls. The CI-only lane file
    codex-pretooluse-integration.Tests.ps1 is not part of this suite.
#>

BeforeAll {
    $script:RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot '../../..')).Path
    $script:HookPath = Join-Path $script:RepoRoot '.codex/hooks/enforce-ux-write-boundary.ps1'
    . $script:HookPath
    $script:FixtureRoot = '/synthetic-worktrees/fixture-app'
    $script:FixtureSibling = '/synthetic-worktrees/fixture-sibling'
    $script:FixtureUserProfile = '/synthetic-profiles/fixture-user'
    $script:FixtureProfileRoot = '/synthetic-library/fixture-profiles'
    $script:FixturePath = @{ preview = 'previews/fixture.html'; production = 'src/main/fixture.ts'; other = 'docs/fixture.md' }

    function Get-FixtureStateText {
        <# .SYNOPSIS Return the text of a fixture ux-state.json for a permitted scope and a state case, or null. #>
        param([string] $Scope, [string] $StateCase)
        if ($StateCase -ceq 'null') { return $null }
        $approved = switch ($Scope) { 'production' { 'G1', 'G2', 'G3', 'G4' } 'preview' { 'G1', 'G2', 'G3' } default { @() } }
        $gates = @{}
        foreach ($gate in 'G1', 'G2', 'G3', 'G4') { $gates[$gate] = @{ status = if ($approved -ccontains $gate) { 'approved' } else { 'not_started' } } }
        $state = @{ artifact_type = 'ux-state'; workflow_slug = 'fixture-flow'; repository = 'fixture-owner/fixture-app'; gates = $gates; fixture = $true }
        switch ($StateCase) {
            'other-type' { $state.artifact_type = 'fixture-other' }
            'no-slug' { $state.Remove('workflow_slug') }
            'bad-slug' { $state.workflow_slug = 'Fixture_Flow' }
        }
        return ConvertTo-Json -InputObject $state -Depth 6
    }

    function Get-FixtureHarness {
        <#
        .SYNOPSIS
            Return recording seams over a session-root fixture worktree and a sibling fixture worktree.
        .DESCRIPTION
            Scope is the permitted scope of the session-root fixture state; NoRun leaves that worktree
            without a state file; SiblingScope adds a fixture state to the sibling. The application
            profile is a synthetic electron-react-sidecar fixture served by the byte reader.
        #>
        param(
            [string] $Scope = 'none', [switch] $NoRun, [string] $SiblingScope, [string] $StateCase = 'valid', [string] $Exists = 'auto',
            [string] $ProfileCase = 'valid', [string[]] $ProductionPattern, [switch] $ReaderThrows, [string] $UserProfile = $script:FixtureUserProfile
        )
        $file = @{}
        $statePath = [System.Collections.Generic.List[string]]::new()
        $run = @{}
        if (-not $NoRun) { $run[$script:FixtureRoot] = $Scope }
        if ($SiblingScope) { $run[$script:FixtureSibling] = $SiblingScope }
        foreach ($root in $run.Keys) {
            $path = "$root/artifacts/orchestration/ux-state.json"
            $statePath.Add($path)
            $file[$path] = Get-FixtureStateText -Scope $run[$root] -StateCase $(if ($root -ceq $script:FixtureRoot) { $StateCase } else { 'valid' })
            if ($ProfileCase -ceq 'valid') {
                $selection = @{ schema_version = 1; profile_id = 'electron-react-sidecar' }
                if ($PSBoundParameters.ContainsKey('ProductionPattern')) { $selection.production_paths = $ProductionPattern }
                $file["$root/.dev/ux/application-profile.json"] = ConvertTo-Json -InputObject $selection -Depth 4
            }
        }
        $file["$($script:FixtureProfileRoot)/electron-react-sidecar.json"] = ConvertTo-Json -Depth 5 -InputObject @{
            schema_version = 1; profile_id = 'electron-react-sidecar'; description = 'Synthetic fixture profile of an Electron application.'
            production_paths = @('src/main/**', 'src/preload/**', 'src/renderer/**', 'sidecar/**'); preview_paths = @('previews/**', '.storybook/**', 'mocks/**')
            boundary_checks = @('http', 'ipc', 'sidecar_lifecycle'); capture_window_sizes = @(@{ name = 'desktop'; width = 1440; height = 900 })
        }
        $log = @{ Read = [System.Collections.Generic.List[string]]::new(); Exists = [System.Collections.Generic.List[string]]::new() }
        $existsCase = $Exists; $throws = [bool] $ReaderThrows; $userProfile = $UserProfile
        $porcelain = "worktree $($script:FixtureRoot)`nbranch refs/heads/fixture-main`n`nworktree $($script:FixtureSibling)`nbranch refs/heads/fixture-sibling`n"
        return @{
            Log      = $log
            Argument = @{
                StateExists         = { param($Path) $log.Exists.Add($Path); if ($existsCase -ceq 'throws') { throw 'fixture existence failure' }; if ($existsCase -ceq 'false') { return $false }; return $statePath.Contains($Path) }.GetNewClosure()
                ByteReader          = { param($Path) $log.Read.Add($Path); if ($throws) { throw 'fixture read failure' }; if ($null -eq $file[$Path]) { return $null }; return , [System.Text.Encoding]::UTF8.GetBytes($file[$Path]) }.GetNewClosure()
                WorktreeListInvoker = { $porcelain }.GetNewClosure()
                ProfileResolver     = { $userProfile }.GetNewClosure()
                ProfileRoot         = $script:FixtureProfileRoot
            }
        }
    }

    function Get-FixtureBashEnvelope {
        <# .SYNOPSIS Return a fixture Bash envelope whose cwd is the session-root fixture worktree. #>
        param([string] $Command)
        return @{ tool_name = 'Bash'; tool_input = @{ command = $Command }; cwd = $script:FixtureRoot }
    }

    function Get-FixtureCommentStrippedText {
        <# .SYNOPSIS Return the comment-stripped token text of a script file. #>
        param([string] $Path)
        $token = $null
        $null = [System.Management.Automation.Language.Parser]::ParseFile($Path, [ref] $token, [ref] $null)
        return (@($token | Where-Object { $_.Kind -ne [System.Management.Automation.Language.TokenKind]::Comment }) | ForEach-Object { $_.Text }) -join ' '
    }

    function Get-FixturePatch {
        <# .SYNOPSIS Return a fixture apply_patch text from section lines. #>
        param([string[]] $Section)
        return (@('*** Begin Patch') + $Section + @('*** End Patch')) -join "`n"
    }

    function Get-FixturePatchEnvelope {
        <# .SYNOPSIS Return a fixture apply_patch envelope whose cwd is the session-root fixture worktree. #>
        param([string[]] $Section)
        return @{ tool_name = 'apply_patch'; tool_input = @{ command = (Get-FixturePatch -Section $Section) }; cwd = $script:FixtureRoot }
    }

    function Get-FixtureToolEnvelope {
        <# .SYNOPSIS Return a fixture envelope of one tool for a path in the session-root fixture worktree, or for an absolute path. #>
        param([string] $Tool, [string] $RelativePath, [string] $AbsolutePath)
        $path = if ($AbsolutePath) { $AbsolutePath } else { "$($script:FixtureRoot)/$RelativePath" }
        switch ($Tool) {
            'apply_patch' { return Get-FixturePatchEnvelope -Section "*** Add File: $(if ($AbsolutePath) { $AbsolutePath } else { $RelativePath })", '+fixture' }
            'Bash' { return @{ tool_name = 'Bash'; tool_input = @{ command = "touch $path" }; cwd = $script:FixtureRoot } }
            'Edit' { return @{ tool_name = 'Edit'; tool_input = @{ file_path = $path; old_string = 'fixture-a'; new_string = 'fixture-b' } } }
            default { return @{ tool_name = 'Write'; tool_input = @{ file_path = $path; content = 'fixture' } } }
        }
    }

    function Invoke-FixtureBoundary {
        <# .SYNOPSIS Run the hook function on a fixture envelope; return the exit code, both streams, the deny reason, and the context text. #>
        param([object] $Envelope, [hashtable] $Harness)
        $raw = if ($Envelope -is [string]) { $Envelope } else { ConvertTo-Json -InputObject $Envelope -Compress -Depth 5 }
        $result = Invoke-UxWriteBoundaryHook -PayloadRaw $raw -SessionRoot $script:FixtureRoot -DecisionArgument $Harness.Argument
        $context = if ($result.Stdout) { [string] (ConvertFrom-Json -InputObject $result.Stdout -AsHashtable).hookSpecificOutput['additionalContext'] } else { $null }
        $output = if ($result.ExitCode -eq 0 -and -not $result.Stdout -and -not $result.Stderr) { $null } else { $result }
        return @{ Output = $output; ExitCode = $result.ExitCode; Stdout = $result.Stdout; Reason = [string] $result.Stderr; Context = $context; Harness = $Harness }
    }
}

AfterAll {
    Remove-Module -Name UxApprovalReceipt, UxWorkflow, UxGateState -Force -ErrorAction SilentlyContinue
}

Describe 'enforce-ux-write-boundary.ps1 (Codex): gate state by path class' {
    It 'AC-25 <Outcome> <Tool> of a <PathKind> path when <State>' -ForEach @(
        @{ Outcome = 'denies'; Tool = 'apply_patch'; PathKind = 'preview'; State = 'G3 is not approved'; Scope = 'none'; Code = 'UX_BOUNDARY_PREVIEW_BEFORE_G3' }
        @{ Outcome = 'denies'; Tool = 'Edit'; PathKind = 'production'; State = 'G3 is not approved'; Scope = 'none'; Code = 'UX_BOUNDARY_PRODUCTION_BEFORE_G4' }
        @{ Outcome = 'denies'; Tool = 'Bash'; PathKind = 'preview'; State = 'G3 is not approved'; Scope = 'none'; Code = 'UX_BOUNDARY_PREVIEW_BEFORE_G3' }
        @{ Outcome = 'gives no output for'; Tool = 'apply_patch'; PathKind = 'preview'; State = 'G3 is approved'; Scope = 'preview'; Code = $null }
        @{ Outcome = 'gives no output for'; Tool = 'Bash'; PathKind = 'preview'; State = 'G3 is approved'; Scope = 'preview'; Code = $null }
        @{ Outcome = 'denies'; Tool = 'apply_patch'; PathKind = 'production'; State = 'G3 is approved'; Scope = 'preview'; Code = 'UX_BOUNDARY_PRODUCTION_BEFORE_G4' }
        @{ Outcome = 'denies'; Tool = 'Write'; PathKind = 'production'; State = 'G3 is approved'; Scope = 'preview'; Code = 'UX_BOUNDARY_PRODUCTION_BEFORE_G4' }
        @{ Outcome = 'denies'; Tool = 'Bash'; PathKind = 'production'; State = 'G3 is approved'; Scope = 'preview'; Code = 'UX_BOUNDARY_PRODUCTION_BEFORE_G4' }
        @{ Outcome = 'gives no output for'; Tool = 'apply_patch'; PathKind = 'production'; State = 'G4 is approved'; Scope = 'production'; Code = $null }
        @{ Outcome = 'gives no output for'; Tool = 'Edit'; PathKind = 'production'; State = 'G4 is approved'; Scope = 'production'; Code = $null }
        @{ Outcome = 'gives no output for'; Tool = 'apply_patch'; PathKind = 'other'; State = 'G3 is not approved'; Scope = 'none'; Code = $null }
        @{ Outcome = 'gives no output for'; Tool = 'Bash'; PathKind = 'other'; State = 'G3 is not approved'; Scope = 'none'; Code = $null }
    ) {
        $run = Invoke-FixtureBoundary -Envelope (Get-FixtureToolEnvelope -Tool $Tool -RelativePath $script:FixturePath[$PathKind]) -Harness (Get-FixtureHarness -Scope $Scope)

        if ($null -eq $Code) { $run.Output | Should -BeNullOrEmpty }
        else {
            $run.ExitCode | Should -Be 2
            $run.Reason.StartsWith("UX_WRITE_BOUNDARY_BLOCKED: $($Code):", [System.StringComparison]::Ordinal) | Should -BeTrue -Because $run.Reason
        }
    }

    It 'AC-26 denies the spec boundary fixture' {
        $run = Invoke-FixtureBoundary -Envelope (Get-FixtureToolEnvelope -Tool 'Edit' -RelativePath $script:FixturePath.production) -Harness (Get-FixtureHarness -Scope 'preview')

        $run.ExitCode | Should -Be 2
        $run.Reason.StartsWith('UX_WRITE_BOUNDARY_BLOCKED: UX_BOUNDARY_PRODUCTION_BEFORE_G4', [System.StringComparison]::Ordinal) | Should -BeTrue
    }

    It 'AC-27 denies a call over a preview and a production path' {
        $envelope = Get-FixturePatchEnvelope -Section "*** Add File: $($script:FixturePath.preview)", '+fixture', "*** Add File: $($script:FixturePath.production)", '+fixture'

        $run = Invoke-FixtureBoundary -Envelope $envelope -Harness (Get-FixtureHarness -Scope 'preview')

        $run.ExitCode | Should -Be 2 -Because 'the call has one decision'
        @($run.Reason -split "`n").Count | Should -Be 1
        $run.Reason.Contains("$($script:FixturePath.production) (UX_BOUNDARY_PRODUCTION_BEFORE_G4)") | Should -BeTrue
        $run.Reason.Contains($script:FixturePath.preview) | Should -BeFalse -Because 'the allowed preview path is not listed'
    }

    It 'AC-39 starts with the prefix and the first denied code in <Order>' -ForEach @(
        @{ Order = 'preview then production order'; First = 'preview'; Second = 'production'; Code = 'UX_BOUNDARY_PREVIEW_BEFORE_G3' }
        @{ Order = 'production then preview order'; First = 'production'; Second = 'preview'; Code = 'UX_BOUNDARY_PRODUCTION_BEFORE_G4' }
    ) {
        $envelope = Get-FixturePatchEnvelope -Section "*** Add File: $($script:FixturePath[$First])", '+fixture', "*** Add File: $($script:FixturePath[$Second])", '+fixture'

        $run = Invoke-FixtureBoundary -Envelope $envelope -Harness (Get-FixtureHarness -Scope 'none')

        $run.Reason.StartsWith("UX_WRITE_BOUNDARY_BLOCKED: $($Code):", [System.StringComparison]::Ordinal) | Should -BeTrue
        $run.Reason.IndexOf($script:FixturePath[$First], [System.StringComparison]::Ordinal) | Should -BeLessThan $run.Reason.IndexOf($script:FixturePath[$Second], [System.StringComparison]::Ordinal)
    }

    It 'classifies a backslash path as its forward-slash form' {
        $harness = Get-FixtureHarness -Scope 'none'

        $preview = Invoke-FixtureBoundary -Envelope (Get-FixtureToolEnvelope -Tool 'Write' -AbsolutePath '\synthetic-worktrees\fixture-app\previews\fixture.html') -Harness $harness
        $production = Invoke-FixtureBoundary -Envelope (Get-FixtureToolEnvelope -Tool 'apply_patch' -AbsolutePath 'src\main\fixture.ts') -Harness $harness
        $other = Invoke-FixtureBoundary -Envelope (Get-FixtureToolEnvelope -Tool 'Edit' -AbsolutePath '\synthetic-worktrees\fixture-app\docs\fixture.md') -Harness $harness

        $preview.Reason.StartsWith('UX_WRITE_BOUNDARY_BLOCKED: UX_BOUNDARY_PREVIEW_BEFORE_G3:', [System.StringComparison]::Ordinal) | Should -BeTrue
        $production.Reason.StartsWith('UX_WRITE_BOUNDARY_BLOCKED: UX_BOUNDARY_PRODUCTION_BEFORE_G4:', [System.StringComparison]::Ordinal) | Should -BeTrue
        $other.Output | Should -BeNullOrEmpty
    }

    It 'classifies src/../src/main/fixture.ts as src/main/fixture.ts' {
        $envelope = Get-FixtureToolEnvelope -Tool 'apply_patch' -RelativePath 'src/../src/main/fixture.ts'

        $run = Invoke-FixtureBoundary -Envelope $envelope -Harness (Get-FixtureHarness -Scope 'preview')

        $run.Reason.StartsWith('UX_WRITE_BOUNDARY_BLOCKED: UX_BOUNDARY_PRODUCTION_BEFORE_G4:', [System.StringComparison]::Ordinal) | Should -BeTrue
    }
}

Describe 'enforce-ux-write-boundary.ps1 (Codex): apply_patch, Edit, and Write targets' {
    It 'AC-34 evaluates <PatchCase>' -ForEach @(
        @{ PatchCase = 'an added fixture file'; Tool = 'apply_patch'; Section = @('*** Add File: src/main/fixture.ts', '+fixture'); Denied = @('src/main/fixture.ts'); Allowed = @() }
        @{ PatchCase = 'an updated fixture file'; Tool = 'apply_patch'; Section = @('*** Update File: src/main/fixture.ts', '@@', '-fixture-a', '+fixture-b'); Denied = @('src/main/fixture.ts'); Allowed = @() }
        @{ PatchCase = 'a deleted fixture file'; Tool = 'apply_patch'; Section = @('*** Delete File: src/main/fixture.ts'); Denied = @('src/main/fixture.ts'); Allowed = @() }
        @{ PatchCase = 'every file of a multi-file fixture patch'; Tool = 'apply_patch'; Section = @('*** Add File: docs/fixture.md', '+fixture', '*** Delete File: sidecar/fixture.py', '*** Add File: src/renderer/fixture.tsx', '+fixture'); Denied = @('sidecar/fixture.py', 'src/renderer/fixture.tsx'); Allowed = @('docs/fixture.md') }
        @{ PatchCase = 'a rename out of a production path'; Tool = 'apply_patch'; Section = @('*** Update File: src/main/fixture.ts', '*** Move to: docs/fixture.ts', '@@', '-fixture-a', '+fixture-b'); Denied = @('src/main/fixture.ts'); Allowed = @('docs/fixture.ts') }
        @{ PatchCase = 'a rename into a production path'; Tool = 'apply_patch'; Section = @('*** Update File: docs/fixture.ts', '*** Move to: src/main/fixture.ts', '@@', '-fixture-a', '+fixture-b'); Denied = @('src/main/fixture.ts'); Allowed = @('docs/fixture.ts') }
        @{ PatchCase = 'an Edit of a fixture file'; Tool = 'Edit'; Section = @(); Denied = @('/synthetic-worktrees/fixture-app/src/main/fixture.ts'); Allowed = @() }
        @{ PatchCase = 'a Write of a fixture file'; Tool = 'Write'; Section = @(); Denied = @('/synthetic-worktrees/fixture-app/src/main/fixture.ts'); Allowed = @() }
    ) {
        $envelope = if ($Tool -ceq 'apply_patch') { Get-FixturePatchEnvelope -Section $Section } else { Get-FixtureToolEnvelope -Tool $Tool -RelativePath $script:FixturePath.production }

        $run = Invoke-FixtureBoundary -Envelope $envelope -Harness (Get-FixtureHarness -Scope 'preview')

        $run.ExitCode | Should -Be 2
        foreach ($path in $Denied) { $run.Reason.Contains("$path (UX_BOUNDARY_PRODUCTION_BEFORE_G4)") | Should -BeTrue -Because $run.Reason }
        foreach ($path in $Allowed) { $run.Reason.Contains("$path (") | Should -BeFalse -Because $run.Reason }
    }

    It 'gives no output for a file tool that names no file' {
        $harness = Get-FixtureHarness -Scope 'none'
        $envelopes = @(
            @{ tool_name = 'Edit'; tool_input = @{ old_string = 'fixture-a'; new_string = 'fixture-b' } }
            @{ tool_name = 'Write'; tool_input = @{ content = 'fixture' } }
            @{ tool_name = 'Write'; tool_input = @{ file_path = ''; content = 'fixture' } }
            @{ tool_name = 'mcp__fixture__tool'; tool_input = @{ fixture = $true } }
        )

        foreach ($envelope in $envelopes) {
            (Invoke-FixtureBoundary -Envelope $envelope -Harness $harness).Output | Should -BeNullOrEmpty
        }
    }
}

Describe 'enforce-ux-write-boundary.ps1 (Codex): no run, unreadable state, and errors' {
    It 'AC-29 gives no output for <Tool> with no fixture state' -ForEach @(
        @{ Tool = 'apply_patch'; Envelope = @{ tool_name = 'apply_patch'; tool_input = @{ command = "*** Begin Patch`n*** Add File: src/main/fixture.ts`n+fixture`n*** End Patch" }; cwd = '/synthetic-worktrees/fixture-app' } }
        @{ Tool = 'Edit'; Envelope = @{ tool_name = 'Edit'; tool_input = @{ file_path = '/synthetic-worktrees/fixture-app/src/main/fixture.ts' } } }
        @{ Tool = 'Write'; Envelope = @{ tool_name = 'Write'; tool_input = @{ file_path = '/synthetic-worktrees/fixture-app/src/main/fixture.ts' } } }
        @{ Tool = 'Bash with a modelled command'; Envelope = @{ tool_name = 'Bash'; tool_input = @{ command = 'rm -rf src/main' }; cwd = '/synthetic-worktrees/fixture-app' } }
        @{ Tool = 'shell_command with an unresolvable operand'; Envelope = @{ tool_name = 'shell_command'; tool_input = @{ command = 'rm -rf $FIXTURE_DIR' }; cwd = '/synthetic-worktrees/fixture-app' } }
        @{ Tool = 'Bash with an uncovered form'; Envelope = @{ tool_name = 'Bash'; tool_input = @{ command = 'npm run fixture-build' }; cwd = '/synthetic-worktrees/fixture-app' } }
        @{ Tool = 'an MCP tool'; Envelope = @{ tool_name = 'mcp__fixture__tool'; tool_input = @{ fixture = $true } } }
    ) {
        $run = Invoke-FixtureBoundary -Envelope $Envelope -Harness (Get-FixtureHarness -NoRun)

        $run.ExitCode | Should -Be 0
        $run.Stdout | Should -BeNullOrEmpty
        $run.Reason | Should -BeNullOrEmpty
        $run.Harness.Log.Read.Count | Should -Be 0 -Because 'nothing is read when no run is active'
    }

    It 'AC-29 gives no output when the profile or upstream call fails with no fixture state' {
        Mock Get-UxApplicationProfile { throw 'fixture profile failure' }
        Mock Read-UxStateDocument { throw 'fixture state failure' }
        $harness = Get-FixtureHarness -NoRun -ReaderThrows

        foreach ($envelope in (Get-FixtureToolEnvelope -Tool 'apply_patch' -RelativePath $script:FixturePath.production), (Get-FixtureBashEnvelope -Command 'rm -rf src/main'), @{ tool_name = 'apply_patch'; tool_input = @{ command = 'fixture text that is not a patch' } }) {
            (Invoke-FixtureBoundary -Envelope $envelope -Harness $harness).Output | Should -BeNullOrEmpty
        }
    }

    It 'AC-30 names ux-state.json for <Case>' -ForEach @(
        @{ Case = 'an unreadable fixture state'; StateCase = 'null' }
        @{ Case = 'an invalid fixture state'; StateCase = 'other-type' }
    ) {
        $harness = Get-FixtureHarness -StateCase $StateCase

        $denied = Invoke-FixtureBoundary -Envelope (Get-FixtureToolEnvelope -Tool 'apply_patch' -RelativePath $script:FixturePath.preview) -Harness $harness
        $other = Invoke-FixtureBoundary -Envelope (Get-FixtureToolEnvelope -Tool 'apply_patch' -RelativePath $script:FixturePath.other) -Harness $harness

        $denied.Reason.StartsWith('UX_WRITE_BOUNDARY_BLOCKED: UX_BOUNDARY_STATE_UNREADABLE:', [System.StringComparison]::Ordinal) | Should -BeTrue
        $denied.Reason.Contains('artifacts/orchestration/ux-state.json') | Should -BeTrue
        $other.Output | Should -BeNullOrEmpty -Because 'an other-class path is not denied'
    }

    It 'denies in-worktree writes with UX_BOUNDARY_STATE_UNREADABLE when the fixture profile read fails while a run is active' {
        $harness = Get-FixtureHarness -Scope 'production' -ProfileCase 'missing'
        $envelopes = @(
            (Get-FixtureToolEnvelope -Tool 'apply_patch' -RelativePath $script:FixturePath.preview)
            (Get-FixtureToolEnvelope -Tool 'Edit' -RelativePath $script:FixturePath.production)
            (Get-FixtureToolEnvelope -Tool 'Write' -RelativePath $script:FixturePath.other)
        )

        foreach ($envelope in $envelopes) {
            $run = Invoke-FixtureBoundary -Envelope $envelope -Harness $harness

            $run.Reason.StartsWith('UX_WRITE_BOUNDARY_BLOCKED: UX_BOUNDARY_STATE_UNREADABLE:', [System.StringComparison]::Ordinal) | Should -BeTrue
        }
        (Invoke-FixtureBoundary -Envelope (Get-FixtureToolEnvelope -Tool 'Write' -AbsolutePath '/synthetic-elsewhere/fixture.txt') -Harness $harness).Output | Should -BeNullOrEmpty
    }

    It 'denies an in-worktree write when the fixture profile holds <MalformedPattern>' -ForEach @(
        @{ MalformedPattern = 'an empty pattern'; Pattern = '' }
        @{ MalformedPattern = 'a leading slash'; Pattern = '/src/main/**' }
        @{ MalformedPattern = 'a dot-dot segment'; Pattern = 'src/../main/**' }
        @{ MalformedPattern = 'an empty segment'; Pattern = 'src//main/**' }
    ) {
        $harness = Get-FixtureHarness -Scope 'production' -ProductionPattern @('src/main/**', $Pattern)

        $run = Invoke-FixtureBoundary -Envelope (Get-FixtureToolEnvelope -Tool 'apply_patch' -RelativePath $script:FixturePath.other) -Harness $harness

        $run.Reason.StartsWith('UX_WRITE_BOUNDARY_BLOCKED: UX_BOUNDARY_STATE_UNREADABLE:', [System.StringComparison]::Ordinal) | Should -BeTrue
    }

    It 'AC-31 denies an injected error with UX_BOUNDARY_INTERNAL_ERROR' {
        $run = Invoke-FixtureBoundary -Envelope (Get-FixtureToolEnvelope -Tool 'apply_patch' -RelativePath $script:FixturePath.production) -Harness (Get-FixtureHarness -Scope 'production' -ReaderThrows)
        Mock ConvertTo-CodexFileEditInput { throw 'fixture mapping failure' }
        $mapping = Invoke-FixtureBoundary -Envelope (Get-FixtureToolEnvelope -Tool 'Edit' -RelativePath $script:FixturePath.other) -Harness (Get-FixtureHarness -Scope 'production')
        $silent = Invoke-FixtureBoundary -Envelope (Get-FixtureToolEnvelope -Tool 'Edit' -RelativePath $script:FixturePath.other) -Harness (Get-FixtureHarness -NoRun)

        foreach ($result in $run, $mapping) {
            $result.ExitCode | Should -Be 2
            $result.Reason.StartsWith('UX_WRITE_BOUNDARY_BLOCKED: UX_BOUNDARY_INTERNAL_ERROR:', [System.StringComparison]::Ordinal) | Should -BeTrue
        }
        $silent.Output | Should -BeNullOrEmpty -Because 'a run-time error gives no output when no run is active'
    }

    It 'denies at all times when a dependency failed to load' {
        Mock Get-HookDependencyFailureDecision { [ordered]@{ hookSpecificOutput = [ordered]@{ hookEventName = 'PreToolUse'; permissionDecision = 'deny'; permissionDecisionReason = "$ReasonPrefix fixture dependency failure" } } }

        $run = Invoke-FixtureBoundary -Envelope (Get-FixtureToolEnvelope -Tool 'Write' -RelativePath $script:FixturePath.other) -Harness (Get-FixtureHarness -NoRun)

        $run.ExitCode | Should -Be 2
        $run.Reason | Should -BeExactly 'UX_WRITE_BOUNDARY_BLOCKED: UX_BOUNDARY_INTERNAL_ERROR: fixture dependency failure'
    }
}

Describe 'enforce-ux-write-boundary.ps1 (Codex): state existence seam and state read' {
    It 'AC-85 <Outcome> when <StateCase>' -ForEach @(
        @{ Outcome = 'gives no output'; StateCase = '-StateExists returns false'; Exists = 'false'; State = 'valid'; Expect = 'none' }
        @{ Outcome = 'denies with UX_BOUNDARY_STATE_UNREADABLE'; StateCase = 'the byte reader returns null'; Exists = 'auto'; State = 'null'; Expect = 'unreadable' }
        @{ Outcome = 'denies with UX_BOUNDARY_STATE_UNREADABLE'; StateCase = 'Read-UxStateDocument refuses the fixture state text'; Exists = 'auto'; State = 'other-type'; Expect = 'unreadable' }
        @{ Outcome = 'denies with UX_BOUNDARY_STATE_UNREADABLE'; StateCase = 'the fixture workflow_slug is absent'; Exists = 'auto'; State = 'no-slug'; Expect = 'unreadable' }
        @{ Outcome = 'denies with UX_BOUNDARY_STATE_UNREADABLE'; StateCase = 'the fixture workflow_slug is Fixture_Flow'; Exists = 'auto'; State = 'bad-slug'; Expect = 'unreadable' }
        @{ Outcome = 'gives the gate-state decision'; StateCase = '-StateExists throws and the fixture state is valid'; Exists = 'throws'; State = 'valid'; Expect = 'gate' }
    ) {
        $harness = Get-FixtureHarness -Scope 'preview' -StateCase $State -Exists $Exists

        $preview = Invoke-FixtureBoundary -Envelope (Get-FixtureToolEnvelope -Tool 'apply_patch' -RelativePath $script:FixturePath.preview) -Harness $harness
        $production = Invoke-FixtureBoundary -Envelope (Get-FixtureToolEnvelope -Tool 'apply_patch' -RelativePath $script:FixturePath.production) -Harness $harness

        switch ($Expect) {
            'none' {
                $preview.Output | Should -BeNullOrEmpty
                $production.Output | Should -BeNullOrEmpty
                $harness.Log.Read.Count | Should -Be 0 -Because 'the byte reader is not called when no state file exists'
            }
            'unreadable' {
                foreach ($run in $preview, $production) {
                    $run.Reason.StartsWith('UX_WRITE_BOUNDARY_BLOCKED: UX_BOUNDARY_STATE_UNREADABLE:', [System.StringComparison]::Ordinal) | Should -BeTrue
                }
            }
            'gate' {
                $preview.Output | Should -BeNullOrEmpty -Because 'G3 is approved in the fixture state'
                $production.Reason.StartsWith('UX_WRITE_BOUNDARY_BLOCKED: UX_BOUNDARY_PRODUCTION_BEFORE_G4:', [System.StringComparison]::Ordinal) | Should -BeTrue
            }
        }
    }

    It 'reads the state once per resolved worktree in one call' {
        $statePath = "$($script:FixtureRoot)/artifacts/orchestration/ux-state.json"
        $siblingStatePath = "$($script:FixtureSibling)/artifacts/orchestration/ux-state.json"
        $one = Get-FixtureHarness -Scope 'none'
        $two = Get-FixtureHarness -Scope 'none' -SiblingScope 'none'
        $single = Get-FixturePatchEnvelope -Section '*** Add File: src/main/fixture-a.ts', '+fixture', '*** Add File: src/main/fixture-b.ts', '+fixture'
        $double = Get-FixturePatchEnvelope -Section '*** Add File: src/main/fixture-a.ts', '+fixture', "*** Add File: $($script:FixtureSibling)/src/main/fixture-b.ts", '+fixture', '*** Add File: src/main/fixture-c.ts', '+fixture'

        $null = Invoke-FixtureBoundary -Envelope $single -Harness $one
        $null = Invoke-FixtureBoundary -Envelope $double -Harness $two

        @($one.Log.Read | Where-Object { $_ -ceq $statePath }).Count | Should -Be 1
        @($two.Log.Read | Where-Object { $_ -ceq $statePath }).Count | Should -Be 1
        @($two.Log.Read | Where-Object { $_ -ceq $siblingStatePath }).Count | Should -Be 1
    }

    It 'passes the State of Read-UxStateDocument to Get-UxGateState and does not call Read-UxGateState' {
        $script:FixtureMockState = @{ workflow_slug = 'fixture-mocked-flow'; fixture = $true }
        Mock Read-UxStateDocument { [pscustomobject]@{ State = $script:FixtureMockState; ReasonCode = $null; Detail = $null } }
        Mock Get-UxGateState { [pscustomobject]@{ Gates = @{}; PermittedScope = 'production' } }
        Mock Read-UxGateState { throw 'fixture: Read-UxGateState must not be called' }

        $run = Invoke-FixtureBoundary -Envelope (Get-FixtureToolEnvelope -Tool 'apply_patch' -RelativePath $script:FixturePath.production) -Harness (Get-FixtureHarness -Scope 'none')

        $run.Output | Should -BeNullOrEmpty -Because 'the mocked scope is production'
        Should -Invoke Read-UxStateDocument -Times 1 -Exactly -ParameterFilter { $StatePath -ceq "$($script:FixtureRoot)/artifacts/orchestration/ux-state.json" }
        Should -Invoke Get-UxGateState -Times 1 -Exactly -ParameterFilter { [object]::ReferenceEquals($State, $script:FixtureMockState) }
        Should -Invoke Read-UxGateState -Times 0 -Exactly
    }

    It 'treats a directory at the state path as no run' {
        # Fixture: the production default of -StateExists asks for a leaf file, so a container is not a state file.
        Mock Test-Path { $false } -ParameterFilter { $PathType -eq 'Leaf' }
        $harness = Get-FixtureHarness -Scope 'none'
        $harness.Argument.Remove('StateExists')

        $run = Invoke-FixtureBoundary -Envelope (Get-FixtureToolEnvelope -Tool 'apply_patch' -RelativePath $script:FixturePath.production) -Harness $harness

        $run.Output | Should -BeNullOrEmpty
        $harness.Log.Read.Count | Should -Be 0
        Should -Invoke Test-Path -Times 1 -Exactly -ParameterFilter { $PathType -eq 'Leaf' -and $LiteralPath -ceq "$($script:FixtureRoot)/artifacts/orchestration/ux-state.json" }
    }

    It 'reads the profile through Get-UxApplicationProfile' {
        Mock Get-UxApplicationProfile { [pscustomobject]@{ Found = $true; Profile = [pscustomobject]@{ production_paths = @('fixture-mocked/**'); preview_paths = @('fixture-mocked-previews/**') }; ReasonCode = $null; NextAction = $null } }
        $harness = Get-FixtureHarness -Scope 'none'

        $mocked = Invoke-FixtureBoundary -Envelope (Get-FixtureToolEnvelope -Tool 'apply_patch' -RelativePath 'fixture-mocked/a.ts') -Harness $harness
        $former = Invoke-FixtureBoundary -Envelope (Get-FixtureToolEnvelope -Tool 'apply_patch' -RelativePath $script:FixturePath.production) -Harness $harness

        $mocked.Reason.StartsWith('UX_WRITE_BOUNDARY_BLOCKED: UX_BOUNDARY_PRODUCTION_BEFORE_G4:', [System.StringComparison]::Ordinal) | Should -BeTrue
        $former.Output | Should -BeNullOrEmpty -Because 'the decision follows the mocked path lists'
        Should -Invoke Get-UxApplicationProfile -Times 2 -Exactly -ParameterFilter { $SelectionPath -ceq "$($script:FixtureRoot)/.dev/ux/application-profile.json" -and $ProfileRoot -ceq $script:FixtureProfileRoot }
    }
}

Describe 'enforce-ux-write-boundary.ps1 (Codex): shell write commands' {
    It 'AC-35 <Outcome> <Command> on a <PathKind> path' -ForEach @(
        @{ Outcome = 'denies'; Command = 'the > redirection'; PathKind = 'production'; Text = 'echo fixture > src/main/fixture.ts' }
        @{ Outcome = 'denies'; Command = 'the >> redirection'; PathKind = 'production'; Text = 'echo fixture >> src/main/fixture.ts' }
        @{ Outcome = 'denies'; Command = 'cp'; PathKind = 'production'; Text = 'cp docs/fixture.ts src/main/fixture.ts' }
        @{ Outcome = 'denies'; Command = 'mv'; PathKind = 'production'; Text = 'mv src/main/fixture.ts docs/fixture.ts' }
        @{ Outcome = 'denies'; Command = 'tee'; PathKind = 'production'; Text = 'echo fixture | tee src/main/fixture.ts' }
        @{ Outcome = 'denies'; Command = 'sed -i'; PathKind = 'production'; Text = 'sed -i s/fixture-a/fixture-b/ src/main/fixture.ts' }
        @{ Outcome = 'denies'; Command = 'touch'; PathKind = 'production'; Text = 'touch src/main/fixture.ts' }
        @{ Outcome = 'denies'; Command = 'mkdir'; PathKind = 'production'; Text = 'mkdir -p src/main/fixture-folder' }
        @{ Outcome = 'denies'; Command = 'rm'; PathKind = 'production'; Text = 'rm -rf src/main/fixture-folder' }
        @{ Outcome = 'denies'; Command = 'rm of a folder above a pattern'; PathKind = 'production'; Text = 'rm -rf src' }
        @{ Outcome = 'gives no output for'; Command = 'touch'; PathKind = 'other'; Text = 'touch docs/fixture.md' }
        @{ Outcome = 'gives no output for'; Command = 'cat'; PathKind = 'production'; Text = 'cat src/main/fixture.ts' }
    ) {
        foreach ($tool in 'Bash', 'shell_command') {
            $envelope = Get-FixtureBashEnvelope -Command $Text
            $envelope.tool_name = $tool

            $run = Invoke-FixtureBoundary -Envelope $envelope -Harness (Get-FixtureHarness -Scope 'preview')

            if ($Outcome -ceq 'denies') { $run.Reason.StartsWith('UX_WRITE_BOUNDARY_BLOCKED: UX_BOUNDARY_PRODUCTION_BEFORE_G4:', [System.StringComparison]::Ordinal) | Should -BeTrue }
            else { $run.Output | Should -BeNullOrEmpty }
        }
    }

    It 'AC-36 denies <Kind>' -ForEach @(
        @{ Kind = 'a variable operand'; Text = 'rm -rf $FIXTURE_DIR/fixture.ts' }
        @{ Kind = 'a command substitution operand'; Text = 'rm $(cat fixture-list.txt)' }
        @{ Kind = 'a glob operand'; Text = 'rm src/main/*.ts' }
        @{ Kind = 'a relative operand after a cd in the same command'; Text = 'cd src && rm fixture.ts' }
    ) {
        $run = Invoke-FixtureBoundary -Envelope (Get-FixtureBashEnvelope -Command $Text) -Harness (Get-FixtureHarness -Scope 'production')

        $run.ExitCode | Should -Be 2
        $run.Reason.StartsWith('UX_WRITE_BOUNDARY_BLOCKED: UX_BOUNDARY_TARGET_NOT_DERIVABLE:', [System.StringComparison]::Ordinal) | Should -BeTrue
    }

    It 'AC-36 gives no output for <RunCase>' -ForEach @(
        @{ RunCase = 'no run'; Sibling = $false }
        @{ RunCase = 'a run that is active only in a sibling fixture worktree'; Sibling = $true }
    ) {
        $harness = if ($Sibling) { Get-FixtureHarness -NoRun -SiblingScope 'none' } else { Get-FixtureHarness -NoRun }

        (Invoke-FixtureBoundary -Envelope (Get-FixtureBashEnvelope -Command 'rm -rf $FIXTURE_DIR/fixture.ts') -Harness $harness).Output | Should -BeNullOrEmpty
    }

    It 'evaluates a sibling fixture worktree target against the sibling ux-state.json' {
        # AC-37: the real Resolve-HookTargetWorktree runs over the fixture porcelain listing of the seam.
        $harness = Get-FixtureHarness -Scope 'production' -SiblingScope 'none'
        $siblingFile = "$($script:FixtureSibling)/$($script:FixturePath.production)"

        $sibling = Invoke-FixtureBoundary -Envelope (Get-FixtureToolEnvelope -Tool 'apply_patch' -AbsolutePath $siblingFile) -Harness $harness
        $session = Invoke-FixtureBoundary -Envelope (Get-FixtureToolEnvelope -Tool 'apply_patch' -RelativePath $script:FixturePath.production) -Harness $harness
        $both = Invoke-FixtureBoundary -Envelope (Get-FixtureBashEnvelope -Command "touch $($script:FixturePath.production) $siblingFile") -Harness $harness

        $sibling.Reason.StartsWith('UX_WRITE_BOUNDARY_BLOCKED: UX_BOUNDARY_PRODUCTION_BEFORE_G4:', [System.StringComparison]::Ordinal) | Should -BeTrue
        $session.Output | Should -BeNullOrEmpty -Because 'G4 is approved in the session-root fixture state'
        $both.Reason.Contains("$siblingFile (UX_BOUNDARY_PRODUCTION_BEFORE_G4)") | Should -BeTrue
        $both.Reason.Contains(" $($script:FixturePath.production) (") | Should -BeFalse
    }

    It 'AC-40 <Outcome> <RunCase>' -ForEach @(
        @{ Outcome = 'emits the uncovered context text'; RunCase = 'while a run is active'; NoRun = $false }
        @{ Outcome = 'gives no output'; RunCase = 'with no run'; NoRun = $true }
    ) {
        $harness = if ($NoRun) { Get-FixtureHarness -NoRun } else { Get-FixtureHarness -Scope 'none' }

        $run = Invoke-FixtureBoundary -Envelope (Get-FixtureBashEnvelope -Command 'npm run fixture-build') -Harness $harness

        $run.ExitCode | Should -Be 0
        $run.Reason | Should -BeNullOrEmpty -Because 'an uncovered form is not denied'
        if ($NoRun) { $run.Stdout | Should -BeNullOrEmpty }
        else {
            $run.Context.StartsWith('UX_WRITE_BOUNDARY_UNCOVERED:', [System.StringComparison]::Ordinal) | Should -BeTrue
            $run.Context.Contains('package-script') | Should -BeTrue
        }
        @((Get-Command Invoke-UxWriteBoundaryDecision).Parameters.Keys | Where-Object { $_ -cmatch 'Writer|Creator' }).Count | Should -Be 0 -Because 'the hook declares no write seam'
    }
}

Describe 'enforce-ux-write-boundary.ps1 (Codex): receipt store, reason codes, and transport' {
    It 'AC-38 denies <Tool> under the fixture store <StateCase>' -ForEach @(
        @{ Tool = 'apply_patch'; StateCase = 'with a run'; NoRun = $false; Envelope = @{ tool_name = 'apply_patch'; tool_input = @{ command = "*** Begin Patch`n*** Add File: /synthetic-profiles/fixture-user/.drm-harness/ux-approval/fixture-key/fixture-flow/G2.fixture.json`n+fixture`n*** End Patch" } } }
        @{ Tool = 'apply_patch'; StateCase = 'with no run'; NoRun = $true; Envelope = @{ tool_name = 'apply_patch'; tool_input = @{ command = "*** Begin Patch`n*** Delete File: /synthetic-profiles/fixture-user/.drm-harness/ux-approval/fixture.json`n*** End Patch" } } }
        @{ Tool = 'Edit'; StateCase = 'with a run'; NoRun = $false; Envelope = @{ tool_name = 'Edit'; tool_input = @{ file_path = '/synthetic-profiles/fixture-user/.drm-harness/ux-approval/fixture.json' } } }
        @{ Tool = 'Edit'; StateCase = 'with no run'; NoRun = $true; Envelope = @{ tool_name = 'Edit'; tool_input = @{ file_path = '/synthetic-profiles/fixture-user/fixture-folder/../.drm-harness/ux-approval/fixture.json' } } }
        @{ Tool = 'Write'; StateCase = 'with a run'; NoRun = $false; Envelope = @{ tool_name = 'Write'; tool_input = @{ file_path = '/synthetic-profiles/fixture-user/.drm-harness/ux-approval/fixture.json' } } }
        @{ Tool = 'Write'; StateCase = 'with no run'; NoRun = $true; Envelope = @{ tool_name = 'Write'; tool_input = @{ file_path = '/synthetic-profiles/fixture-user/.drm-harness/ux-approval/fixture.json' } } }
        @{ Tool = 'Bash with a literal operand'; StateCase = 'with a run'; NoRun = $false; Envelope = @{ tool_name = 'Bash'; tool_input = @{ command = 'cp docs/fixture.json /synthetic-profiles/fixture-user/.drm-harness/ux-approval/fixture.json' }; cwd = '/synthetic-worktrees/fixture-app' } }
        @{ Tool = 'Bash with a literal operand'; StateCase = 'with no run'; NoRun = $true; Envelope = @{ tool_name = 'Bash'; tool_input = @{ command = 'rm -rf /synthetic-profiles/fixture-user/.drm-harness/ux-approval' }; cwd = '/synthetic-worktrees/fixture-app' } }
        @{ Tool = 'Bash with a ~/ operand'; StateCase = 'with a run'; NoRun = $false; Envelope = @{ tool_name = 'Bash'; tool_input = @{ command = 'echo fixture > ~/.drm-harness/ux-approval/fixture.json' }; cwd = '/synthetic-worktrees/fixture-app' } }
        @{ Tool = 'Bash with a ~/ operand'; StateCase = 'with no run'; NoRun = $true; Envelope = @{ tool_name = 'Bash'; tool_input = @{ command = 'touch ~/.drm-harness/ux-approval/fixture.json' }; cwd = '/synthetic-worktrees/fixture-app' } }
    ) {
        $harness = if ($NoRun) { Get-FixtureHarness -NoRun } else { Get-FixtureHarness -Scope 'production' }

        $run = Invoke-FixtureBoundary -Envelope $Envelope -Harness $harness

        $run.ExitCode | Should -Be 2
        $run.Reason.StartsWith('UX_WRITE_BOUNDARY_BLOCKED: UX_BOUNDARY_RECEIPT_STORE_WRITE:', [System.StringComparison]::Ordinal) | Should -BeTrue
    }

    It 'denies with exactly <Code>' -ForEach @(
        @{ Code = 'UX_BOUNDARY_PREVIEW_BEFORE_G3'; Scope = 'none'; Case = 'valid'; Envelope = @{ tool_name = 'Write'; tool_input = @{ file_path = '/synthetic-worktrees/fixture-app/previews/fixture.html' } } }
        @{ Code = 'UX_BOUNDARY_PRODUCTION_BEFORE_G4'; Scope = 'preview'; Case = 'valid'; Envelope = @{ tool_name = 'Write'; tool_input = @{ file_path = '/synthetic-worktrees/fixture-app/src/main/fixture.ts' } } }
        @{ Code = 'UX_BOUNDARY_STATE_UNREADABLE'; Scope = 'none'; Case = 'null'; Envelope = @{ tool_name = 'Write'; tool_input = @{ file_path = '/synthetic-worktrees/fixture-app/src/main/fixture.ts' } } }
        @{ Code = 'UX_BOUNDARY_INTERNAL_ERROR'; Scope = 'none'; Case = 'throws'; Envelope = @{ tool_name = 'Write'; tool_input = @{ file_path = '/synthetic-worktrees/fixture-app/src/main/fixture.ts' } } }
        @{ Code = 'UX_BOUNDARY_TARGET_NOT_DERIVABLE'; Scope = 'none'; Case = 'valid'; Envelope = @{ tool_name = 'Bash'; tool_input = @{ command = 'rm $FIXTURE_FILE' }; cwd = '/synthetic-worktrees/fixture-app' } }
        @{ Code = 'UX_BOUNDARY_RECEIPT_STORE_WRITE'; Scope = 'none'; Case = 'valid'; Envelope = @{ tool_name = 'Write'; tool_input = @{ file_path = '/synthetic-profiles/fixture-user/.drm-harness/ux-approval/fixture.json' } } }
    ) {
        $harness = if ($Case -ceq 'throws') { Get-FixtureHarness -Scope $Scope -ReaderThrows } else { Get-FixtureHarness -Scope $Scope -StateCase $Case }

        $run = Invoke-FixtureBoundary -Envelope $Envelope -Harness $harness

        $run.Reason.StartsWith("UX_WRITE_BOUNDARY_BLOCKED: $($Code):", [System.StringComparison]::Ordinal) | Should -BeTrue -Because $run.Reason
    }

    It 'transport: <Case>' -ForEach @(
        @{ Case = 'empty stdin'; Raw = '' }
        @{ Case = 'invalid JSON'; Raw = '{not-json' }
        @{ Case = 'an envelope with no tool_input'; Raw = '{"tool_name":"Edit","fixture":true}' }
        @{ Case = 'an envelope with a null tool_input'; Raw = '{"tool_name":"Edit","tool_input":null,"fixture":true}' }
    ) {
        foreach ($harness in (Get-FixtureHarness -NoRun), (Get-FixtureHarness -Scope 'production')) {
            $run = Invoke-FixtureBoundary -Envelope $Raw -Harness $harness

            $run.ExitCode | Should -Be 2
            $run.Stdout | Should -BeNullOrEmpty
            $run.Reason.StartsWith('UX_WRITE_BOUNDARY_BLOCKED: UX_BOUNDARY_INTERNAL_ERROR:', [System.StringComparison]::Ordinal) | Should -BeTrue
            $run.Reason.Contains('enforce-ux-write-boundary') | Should -BeTrue
        }
    }

    It 'exit conventions: <Case>' -ForEach @(
        @{ Case = 'a policy deny is exit 2 with the reason on stderr'; Scope = 'preview'; Command = 'touch src/main/fixture.ts'; Exit = 2; Stream = 'stderr' }
        @{ Case = 'an uncovered form while a run is active is exit 0 with context JSON'; Scope = 'preview'; Command = 'npm run fixture-build'; Exit = 0; Stream = 'stdout' }
        @{ Case = 'an allowed call is exit 0 with empty stdout'; Scope = 'preview'; Command = 'touch previews/fixture.html'; Exit = 0; Stream = 'none' }
    ) {
        $run = Invoke-FixtureBoundary -Envelope (Get-FixtureBashEnvelope -Command $Command) -Harness (Get-FixtureHarness -Scope $Scope)

        $run.ExitCode | Should -Be $Exit
        switch ($Stream) {
            'stderr' { $run.Stdout | Should -BeNullOrEmpty; $run.Reason | Should -Not -BeNullOrEmpty }
            'stdout' { $run.Reason | Should -BeNullOrEmpty; @((ConvertFrom-Json -InputObject $run.Stdout -AsHashtable).hookSpecificOutput.Keys) | Should -Be @('hookEventName', 'additionalContext') }
            default { $run.Stdout | Should -BeNullOrEmpty; $run.Reason | Should -BeNullOrEmpty }
        }
    }

    It 'writes no state' {
        $code = Get-FixtureCommentStrippedText -Path $script:HookPath

        foreach ($forbidden in 'Set-Content', 'Add-Content', 'Out-File', 'New-Item', 'WriteAllText', 'WriteAllBytes') {
            $code.Contains($forbidden) | Should -BeFalse -Because "the boundary hook must not use $forbidden"
        }
        $code.Contains('enforce-orchestration-preimplementation-gate-ux-records') | Should -BeFalse -Because 'the hook does not name the DD-15 helper'
    }

    It 'reads no environment variable for the store location' {
        $code = Get-FixtureCommentStrippedText -Path $script:HookPath
        foreach ($forbidden in '$env:', 'Env:', 'GetEnvironmentVariable') {
            $code.Contains($forbidden) | Should -BeFalse -Because "the boundary hook must not read the environment ($forbidden)"
        }

        foreach ($profilePath in '/synthetic-profiles/fixture-user-a', '/synthetic-profiles/fixture-user-b') {
            $harness = Get-FixtureHarness -NoRun -UserProfile $profilePath
            $inside = Invoke-FixtureBoundary -Envelope (Get-FixtureToolEnvelope -Tool 'Write' -AbsolutePath "$profilePath/.drm-harness/ux-approval/fixture.json") -Harness $harness
            $outside = Invoke-FixtureBoundary -Envelope (Get-FixtureToolEnvelope -Tool 'Write' -AbsolutePath '/synthetic-profiles/fixture-user/.drm-harness/ux-approval/fixture.json') -Harness $harness

            $inside.Reason.StartsWith('UX_WRITE_BOUNDARY_BLOCKED: UX_BOUNDARY_RECEIPT_STORE_WRITE:', [System.StringComparison]::Ordinal) | Should -BeTrue
            $outside.Output | Should -BeNullOrEmpty -Because "the store root follows the fixture profile $profilePath"
        }
    }

    It 'holds the two-branch import form for <Module>' -ForEach @(
        @{ Module = 'UxApprovalReceipt.psm1'; Folder = 'ux-approval' }
        @{ Module = 'UxWorkflow.psm1'; Folder = 'ux-workflow' }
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
