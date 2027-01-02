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

    Split point (AC-57): this file holds the groups moved out of enforce-ux-write-boundary.Tests.ps1 and the
    same BeforeAll fixtures.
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
        @{ Outcome = 'denies'; Command = 'rm of the fixture worktree root'; PathKind = 'production'; Text = 'rm -rf /synthetic-worktrees/fixture-app' }
        @{ Outcome = 'gives no output for'; Command = 'touch'; PathKind = 'other'; Text = 'touch docs/fixture.md' }
        @{ Outcome = 'gives no output for'; Command = 'cat'; PathKind = 'production'; Text = 'cat src/main/fixture.ts' }
        @{ Outcome = 'denies'; Command = 'the attached > redirection'; PathKind = 'production'; Text = 'echo fixture>src/main/fixture.ts' }
        @{ Outcome = 'denies'; Command = 'the attached >> redirection'; PathKind = 'production'; Text = 'echo fixture>>src/main/fixture.ts' }
        @{ Outcome = 'denies'; Command = 'rm behind env with the unset option'; PathKind = 'production'; Text = 'env -u FIXTURE_NAME rm -rf src/main/fixture-folder' }
        @{ Outcome = 'denies'; Command = 'rm behind sudo with the user option'; PathKind = 'production'; Text = 'sudo -u fixture-user rm -rf src/main/fixture-folder' }
        @{ Outcome = 'denies'; Command = 'rm behind time with the portability option'; PathKind = 'production'; Text = 'time -p rm src/main/fixture.ts' }
        @{ Outcome = 'gives no output for'; Command = 'the attached > redirection'; PathKind = 'other'; Text = 'echo fixture>docs/fixture.md' }
        @{ Outcome = 'gives no output for'; Command = 'a quoted argument that holds >'; PathKind = 'production'; Text = 'echo "fixture>src/main/fixture.ts"' }
        @{ Outcome = 'gives no output for'; Command = 'cat behind env with the unset option'; PathKind = 'production'; Text = 'env -u FIXTURE_NAME cat src/main/fixture.ts' }
        @{ Outcome = 'gives no output for'; Command = 'touch behind env with the unset option'; PathKind = 'other'; Text = 'env -u FIXTURE_NAME touch docs/fixture.md' }
        @{ Outcome = 'denies'; Command = 'rm after the reserved word then'; PathKind = 'production'; Text = 'if true; then rm src/main/fixture.ts; fi' }
        @{ Outcome = 'denies'; Command = 'touch after the reserved word do'; PathKind = 'production'; Text = 'for fixture in a; do touch src/main/fixture.ts; done' }
        @{ Outcome = 'denies'; Command = 'rm after a leading redirection with a descriptor'; PathKind = 'production'; Text = '2>/dev/null rm -rf src/main/fixture-folder' }
        @{ Outcome = 'gives no output for'; Command = 'touch after the reserved word then'; PathKind = 'other'; Text = 'if true; then touch docs/fixture.md; fi' }
        @{ Outcome = 'gives no output for'; Command = 'cat after the reserved word then'; PathKind = 'production'; Text = 'if true; then cat src/main/fixture.ts; fi' }
        @{ Outcome = 'gives no output for'; Command = 'a loop header that names rm'; PathKind = 'production'; Text = 'for fixture in rm src/main/fixture.ts; do true; done' }
        @{ Outcome = 'denies'; Command = 'rm after an appending assignment'; PathKind = 'production'; Text = 'FIXTURE+=1 rm src/main/fixture.ts' }
        @{ Outcome = 'denies'; Command = 'rm behind exec'; PathKind = 'production'; Text = 'exec rm src/main/fixture.ts' }
        @{ Outcome = 'denies'; Command = 'rm behind exec with the name option'; PathKind = 'production'; Text = 'exec -a fixture-name rm src/main/fixture.ts' }
        @{ Outcome = 'denies'; Command = 'rm behind nice with the adjustment option'; PathKind = 'production'; Text = 'nice -n 5 rm -rf src/main/fixture-folder' }
        @{ Outcome = 'denies'; Command = 'rm behind builtin'; PathKind = 'production'; Text = 'builtin rm src/main/fixture.ts' }
        @{ Outcome = 'gives no output for'; Command = 'ls behind exec'; PathKind = 'production'; Text = 'exec ls src/main' }
        @{ Outcome = 'denies'; Command = 'the descriptor-join operator before a file name'; PathKind = 'production'; Text = 'echo fixture >&src/main/fixture.ts' }
        @{ Outcome = 'gives no output for'; Command = 'the descriptor-join operator before a file name'; PathKind = 'other'; Text = 'echo fixture >&docs/fixture.log' }
        @{ Outcome = 'denies'; Command = 'mv with the target directory option'; PathKind = 'production'; Text = 'mv -t src/main/fixture-folder docs/fixture.ts' }
        @{ Outcome = 'denies'; Command = 'cp with an inline target directory'; PathKind = 'production'; Text = 'cp --target-directory=src/main/fixture-folder docs/fixture.ts' }
        @{ Outcome = 'denies'; Command = 'cp with an attached target directory'; PathKind = 'production'; Text = 'cp -tsrc/main/fixture-folder docs/fixture.ts' }
        @{ Outcome = 'denies'; Command = 'cp with a cluster that ends in the target directory option'; PathKind = 'production'; Text = 'cp -rt src/main/fixture-folder docs/fixture-folder' }
        @{ Outcome = 'denies'; Command = 'cp with an abbreviated target directory option'; PathKind = 'production'; Text = 'cp --target=src/main/fixture-folder docs/fixture.ts' }
        @{ Outcome = 'denies'; Command = 'sed with an inline long script option'; PathKind = 'production'; Text = 'sed -i --expression=s/fixture-a/fixture-b/ src/main/fixture.ts' }
        @{ Outcome = 'denies'; Command = 'sed with an attached script option'; PathKind = 'production'; Text = 'sed -i -es/fixture-a/fixture-b/ src/main/fixture.ts' }
        @{ Outcome = 'denies'; Command = 'sed with an abbreviated in-place option'; PathKind = 'production'; Text = 'sed --in s/fixture-a/fixture-b/ src/main/fixture.ts' }
        @{ Outcome = 'denies'; Command = 'rm behind a prefix word named by its path'; PathKind = 'production'; Text = '/usr/bin/env rm src/main/fixture.ts' }
        @{ Outcome = 'denies'; Command = 'a redirection written against a descriptor duplication'; PathKind = 'production'; Text = 'echo fixture 2>&1>src/main/fixture.ts' }
        @{ Outcome = 'denies'; Command = 'a redirection written against an input duplication'; PathKind = 'production'; Text = 'cat <&3>src/main/fixture.ts' }
        @{ Outcome = 'denies'; Command = 'sed with a suffix after a cluster that ends in the in-place letter'; PathKind = 'production'; Text = 'sed -rni.bak s/fixture-a/fixture-b/ src/main/fixture.ts' }
        @{ Outcome = 'gives no output for'; Command = 'cp from a production path into an other folder by option'; PathKind = 'other'; Text = 'cp -t docs src/main/fixture.ts' }
        @{ Outcome = 'gives no output for'; Command = 'cp with a suffix value that holds the letter t'; PathKind = 'other'; Text = 'cp -Stmp src/main/fixture.ts docs/fixture.ts' }
        @{ Outcome = 'denies'; Command = 'rm after a comment that holds an apostrophe'; PathKind = 'production'; Text = "true # fixture's note`nrm src/main/fixture.ts" }
        @{ Outcome = 'gives no output for'; Command = 'cat in a quoted substitution'; PathKind = 'production'; Text = 'FIXTURE="$(cat src/main/fixture.ts)"' }
        @{ Outcome = 'gives no output for'; Command = 'a message heredoc that names rm'; PathKind = 'production'; Text = "git commit -m `"`$(cat <<'FIXTURE'`nrm src/main/fixture.ts`nFIXTURE`n)`"" }
        @{ Outcome = 'gives no output for'; Command = 'single-quoted text that holds a substitution'; PathKind = 'production'; Text = 'echo ''$(rm src/main/fixture.ts)''' }
        @{ Outcome = 'gives no output for'; Command = 'a comment that names rm'; PathKind = 'production'; Text = 'true # rm src/main/fixture.ts' }
    ) {
        foreach ($tool in 'Bash', 'shell_command') {
            $envelope = Get-FixtureBashEnvelope -Command $Text
            $envelope.tool_name = $tool

            $run = Invoke-FixtureBoundary -Envelope $envelope -Harness (Get-FixtureHarness -Scope 'preview')

            if ($Outcome -ceq 'denies') { $run.Reason.StartsWith('UX_WRITE_BOUNDARY_BLOCKED: UX_BOUNDARY_PRODUCTION_BEFORE_G4:', [System.StringComparison]::Ordinal) | Should -BeTrue }
            else { $run.Output | Should -BeNullOrEmpty }
        }
    }

    It 'AC-35 denies <Form> under a file-name pattern' -ForEach @(
        @{ Form = 'a heredoc operator after the operand'; Text = "cat >src/main/fixture.ts<<FIXTURE`nfixture text`nFIXTURE" }
        @{ Form = 'an attached input redirection'; Text = 'cat >src/main/fixture.ts<fixture-in.txt' }
        @{ Form = 'an attached here-string beside tee'; Text = 'tee src/main/fixture.ts<<<fixture' }
        @{ Form = 'rm with an escaped space in the file name'; Text = 'rm src/main/fixture\ file.ts' }
    ) {
        $run = Invoke-FixtureBoundary -Envelope (Get-FixtureBashEnvelope -Command $Text) -Harness (Get-FixtureHarness -Scope 'preview' -ProductionPattern @('src/main/*.ts'))

        $run.ExitCode | Should -Be 2
        $run.Reason.StartsWith('UX_WRITE_BOUNDARY_BLOCKED: UX_BOUNDARY_PRODUCTION_BEFORE_G4:', [System.StringComparison]::Ordinal) | Should -BeTrue
    }

    It 'AC-36 denies <Kind>' -ForEach @(
        @{ Kind = 'a variable operand'; Text = 'rm -rf $FIXTURE_DIR/fixture.ts' }
        @{ Kind = 'a command substitution operand'; Text = 'rm $(cat fixture-list.txt)' }
        @{ Kind = 'a glob operand'; Text = 'rm src/main/*.ts' }
        @{ Kind = 'a relative operand after a cd in the same command'; Text = 'cd src && rm fixture.ts' }
        @{ Kind = 'an attached redirection to a variable'; Text = 'echo fixture>$FIXTURE_OUT' }
        @{ Kind = 'an option of a prefix word that is not modelled'; Text = 'sudo -s rm -rf src/main/fixture-folder' }
        @{ Kind = 'a relative operand behind env with the directory option'; Text = 'env -C src rm fixture.ts' }
        @{ Kind = 'a variable operand after the reserved word then'; Text = 'if true; then rm $FIXTURE_DIR/fixture.ts; fi' }
        @{ Kind = 'a variable after the descriptor-join operator'; Text = 'echo fixture >&$FIXTURE_FD' }
        @{ Kind = 'the descriptor-join operator before a substitution'; Text = 'echo fixture >&$(echo fixture-name)' }
        @{ Kind = 'a relative operand after a cd inside a quoted substitution'; Text = 'FIXTURE="$(cd src && rm fixture.ts)"' }
        @{ Kind = 'rm on the line after an arithmetic shift'; Text = "echo `$((1<<2))`nrm src/main/fixture.ts" }
        # Texts outside the plain forms of the Bash reader: a write command in them cannot be derived.
        @{ Kind = 'rm after a line continuation'; Text = "true && \`n rm src/main/fixture.ts" }
        @{ Kind = 'touch in a quoted substitution value'; Text = 'FIXTURE="$(touch src/main/fixture.ts)"' }
        @{ Kind = 'mkdir before cd in a quoted substitution'; Text = 'FIXTURE="$(mkdir -p src/main/fixture-folder && cd src/main/fixture-folder && pwd)"' }
        @{ Kind = 'rm in a quoted argument'; Text = 'echo "fixture $(rm src/main/fixture.ts) text"' }
        @{ Kind = 'tee in a quoted backtick body'; Text = 'echo "`echo fixture | tee src/main/fixture.ts`"' }
        @{ Kind = 'a redirection in a nested quoted substitution'; Text = 'echo "$(echo $(echo fixture > src/main/fixture.ts))"' }
        @{ Kind = 'touch in an expanded heredoc body'; Text = "cat <<FIXTURE`nfixture `$(touch src/main/fixture.ts) text`nFIXTURE" }
        @{ Kind = 'rm after a subscript assignment'; Text = 'FIXTURE[0]=1 rm src/main/fixture.ts' }
        @{ Kind = 'rm behind sudo with backslashes before both names'; Text = '\sudo -u fixture-user \rm -rf src/main/fixture-folder' }
        @{ Kind = 'touch in a quoted substitution'; Text = 'FIXTURE="$(touch docs/fixture.md)"' }
        @{ Kind = 'rm after a quoted body that holds the word case'; Text = 'FIXTURE="$(echo case)"; rm src/main/fixture.ts' }
        @{ Kind = 'touch in a substitution inside a parameter expansion'; Text = 'FIXTURE="${FIXTURE:-$(touch src/main/fixture.ts)}"' }
        @{ Kind = 'rm after an ANSI-C string with an escaped apostrophe'; Text = 'echo $''fixture\''s''; rm src/main/fixture.ts' }
        @{ Kind = 'rm after a hash that follows an escaped blank'; Text = 'echo fixture\ #name; rm src/main/fixture.ts' }
        @{ Kind = 'rm behind a variable as the command word'; Text = '$FIXTURE rm src/main/fixture.ts' }
        @{ Kind = 'rm after a subscript assignment with a blank in the subscript'; Text = 'FIXTURE[1 + 1]=1 rm src/main/fixture.ts' }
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
        @{ Tool = 'Bash with an attached redirection'; StateCase = 'with no run'; NoRun = $true; Envelope = @{ tool_name = 'Bash'; tool_input = @{ command = 'echo fixture>~/.drm-harness/ux-approval/fixture.json' }; cwd = '/synthetic-worktrees/fixture-app' } }
        @{ Tool = 'Bash with rm after a reserved word'; StateCase = 'with no run'; NoRun = $true; Envelope = @{ tool_name = 'Bash'; tool_input = @{ command = 'if true; then rm -rf ~/.drm-harness/ux-approval; fi' }; cwd = '/synthetic-worktrees/fixture-app' } }
        @{ Tool = 'Bash with the descriptor-join operator'; StateCase = 'with no run'; NoRun = $true; Envelope = @{ tool_name = 'Bash'; tool_input = @{ command = 'echo fixture >&~/.drm-harness/ux-approval/fixture.json' }; cwd = '/synthetic-worktrees/fixture-app' } }
        @{ Tool = 'Bash with rm in a quoted substitution'; StateCase = 'with no run'; NoRun = $true; Envelope = @{ tool_name = 'Bash'; tool_input = @{ command = 'FIXTURE="$(rm -rf ~/.drm-harness/ux-approval)"' }; cwd = '/synthetic-worktrees/fixture-app' } }
        @{ Tool = 'Bash with rm of the store folder after a quoted body that holds the word case'; StateCase = 'with no run'; NoRun = $true; Envelope = @{ tool_name = 'Bash'; tool_input = @{ command = 'FIXTURE="$(echo case)"; rm -rf ~/.drm-harness/ux-approval' }; cwd = '/synthetic-worktrees/fixture-app' } }
        @{ Tool = 'Bash with rm, a quoted substitution, and a store path'; StateCase = 'with no run'; NoRun = $true; Envelope = @{ tool_name = 'Bash'; tool_input = @{ command = 'rm "$(echo fixture-name)" ~/.drm-harness/ux-approval/fixture.json' }; cwd = '/synthetic-worktrees/fixture-app' } }
        @{ Tool = 'Bash with rm, a U+0001 word, and a store path'; StateCase = 'with no run'; NoRun = $true; Envelope = @{ tool_name = 'Bash'; tool_input = @{ command = "rm fixture$([char] 1)name ~/.drm-harness/ux-approval/fixture.json" }; cwd = '/synthetic-worktrees/fixture-app' } }
        @{ Tool = 'Bash with rm of the store folder behind a variable as the command word'; StateCase = 'with no run'; NoRun = $true; Envelope = @{ tool_name = 'Bash'; tool_input = @{ command = '$FIXTURE rm -rf ~/.drm-harness/ux-approval' }; cwd = '/synthetic-worktrees/fixture-app' } }
        @{ Tool = 'Bash with rm of the store folder behind a variable as the command word'; StateCase = 'with a run'; NoRun = $false; Envelope = @{ tool_name = 'Bash'; tool_input = @{ command = '$FIXTURE rm -rf ~/.drm-harness/ux-approval' }; cwd = '/synthetic-worktrees/fixture-app' } }
        @{ Tool = 'Bash with rm of the store folder on continued lines after a comment and an ANSI-C string'; StateCase = 'with no run'; NoRun = $true; Envelope = @{ tool_name = 'Bash'; tool_input = @{ command = "echo `$'fixture' # fixture note\`nrm -rf \`n~/.drm-harness/ux-approval" }; cwd = '/synthetic-worktrees/fixture-app' } }
        @{ Tool = 'Bash with rm, a quoted hash, and a store path split by a line continuation, after a comment that ends in a backslash'; StateCase = 'with no run'; NoRun = $true; Envelope = @{ tool_name = 'Bash'; tool_input = @{ command = "# fixture note\`nrm `"fixture #name`" \`n~/.drm-harness/ux-approval/fixture.json" }; cwd = '/synthetic-worktrees/fixture-app' } }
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

Describe 'enforce-ux-write-boundary.ps1 (Codex): texts outside the plain forms of the Bash reader' {
    BeforeDiscovery {
        . (Join-Path $PSScriptRoot '../claude-hooks/ux-write-boundary-command.ProbeTable.Cases.ps1')
        $script:FragmentRow = @(Get-UxBoundaryProbeExcludedForm | ForEach-Object { @{ Fragment = $_.Label; Text = $_.Text } })
        $script:FragmentStoreRow = @(foreach ($row in $script:FragmentRow) { foreach ($case in 'with no run', 'with a run') { @{ Fragment = $row.Fragment; Text = $row.Text; StateCase = $case } } })
    }

    It 'denies rm on a production path after <Fragment> during a run' -ForEach $script:FragmentRow {
        $run = Invoke-FixtureBoundary -Envelope (Get-FixtureBashEnvelope -Command "echo $Text; rm src/main/fixture.ts") -Harness (Get-FixtureHarness -Scope 'production')

        $run.Reason.StartsWith('UX_WRITE_BOUNDARY_BLOCKED: UX_BOUNDARY_TARGET_NOT_DERIVABLE:', [System.StringComparison]::Ordinal) | Should -BeTrue -Because $run.Reason
    }

    It 'gives no output with no run for rm on a production path after <Fragment>' -ForEach $script:FragmentRow {
        (Invoke-FixtureBoundary -Envelope (Get-FixtureBashEnvelope -Command "echo $Text; rm src/main/fixture.ts") -Harness (Get-FixtureHarness -NoRun)).Output | Should -BeNullOrEmpty
    }

    It 'denies rm of the fixture store after <Fragment> <StateCase>' -ForEach $script:FragmentStoreRow {
        $harness = if ($StateCase -ceq 'with no run') { Get-FixtureHarness -NoRun } else { Get-FixtureHarness -Scope 'production' }

        $run = Invoke-FixtureBoundary -Envelope (Get-FixtureBashEnvelope -Command "echo $Text; rm -rf ~/.drm-harness/ux-approval") -Harness $harness

        $run.Reason.StartsWith('UX_WRITE_BOUNDARY_BLOCKED: UX_BOUNDARY_RECEIPT_STORE_WRITE:', [System.StringComparison]::Ordinal) | Should -BeTrue -Because $run.Reason
    }

    It 'gives no output during a run for cat of a production path after <Fragment>' -ForEach $script:FragmentRow {
        (Invoke-FixtureBoundary -Envelope (Get-FixtureBashEnvelope -Command "echo $Text; cat src/main/fixture.ts") -Harness (Get-FixtureHarness -Scope 'preview')).Output | Should -BeNullOrEmpty
    }

    It 'gives no output during a run for <Form> behind a variable as the command word' -ForEach @(
        @{ Form = 'cat of a production path'; Text = '$FIXTURE cat src/main/fixture.ts' }
        @{ Form = 'a version option'; Text = '$FIXTURE --version' }
    ) {
        (Invoke-FixtureBoundary -Envelope (Get-FixtureBashEnvelope -Command $Text) -Harness (Get-FixtureHarness -Scope 'preview')).Output | Should -BeNullOrEmpty
    }

    It 'gives no output during a run for cat in a substitution inside a parameter expansion' {
        (Invoke-FixtureBoundary -Envelope (Get-FixtureBashEnvelope -Command 'echo "${FIXTURE:-$(cat src/main/fixture.ts)}"') -Harness (Get-FixtureHarness -Scope 'preview')).Output | Should -BeNullOrEmpty
    }

    It 'denies <Form> in an unresolvable text when the fixture profile path holds a blank' -ForEach @(
        @{ Form = 'rm of a quoted absolute store path'; Text = 'echo $''fixture\''s''; rm "/synthetic profiles/fixture user/.drm-harness/ux-approval/fixture.json"' }
        @{ Form = 'rm of a ~/ store path'; Text = 'echo $''fixture\''s''; rm ~/.drm-harness/ux-approval/fixture.json' }
    ) {
        $run = Invoke-FixtureBoundary -Envelope (Get-FixtureBashEnvelope -Command $Text) -Harness (Get-FixtureHarness -NoRun -UserProfile '/synthetic profiles/fixture user')

        $run.Reason.StartsWith('UX_WRITE_BOUNDARY_BLOCKED: UX_BOUNDARY_RECEIPT_STORE_WRITE:', [System.StringComparison]::Ordinal) | Should -BeTrue -Because $run.Reason
    }
}
