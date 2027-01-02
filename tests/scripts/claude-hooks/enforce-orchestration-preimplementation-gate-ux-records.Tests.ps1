#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }

<#
.SYNOPSIS
    Tests of the UX record path leg of the Claude preimplementation gate (issue #1327, DD-15).

.DESCRIPTION
    Dot-sources .claude/hooks/enforce-orchestration-preimplementation-gate.ps1, which loads the
    helper enforce-orchestration-preimplementation-gate-ux-records.ps1. Every path, envelope, and
    checkpoint is a synthetic fixture and carries the word fixture in its data or in the case name.
    The BeforeAll follows the isolation pattern of enforce-orchestration-preimplementation-gate.Tests.ps1.
    No row creates a file, reads a clock, starts git, or touches the network.
#>

Describe 'enforce-orchestration-preimplementation-gate-ux-records.ps1 (Claude gate)' {
    BeforeAll {
        $script:RepoRoot = (Resolve-Path "$PSScriptRoot/../../..").Path
        $script:HelperPath = Join-Path $script:RepoRoot '.claude/hooks/enforce-orchestration-preimplementation-gate-ux-records.ps1'
        . (Join-Path $script:RepoRoot '.claude/hooks/enforce-orchestration-preimplementation-gate.ps1')
        . (Join-Path $PSScriptRoot 'EpicStateIsolation.Baseline.Helpers.ps1')
        if (Get-Command Get-WorktreeResolutionGitFileText -ErrorAction SilentlyContinue) { Mock Get-WorktreeResolutionGitFileText { $null } }
        Register-EpicStateBaselineMock -Seam 'Get-WorktreeItemCheckpointText', 'Get-WorktreeItemLiveRoot', 'Get-EpicScopeCheckpointText' -Surface 'Claude'
        Register-EpicStateBaselineMock -Seam 'Get-CheckpointContent', 'Get-EpicCheckpointContent', 'Get-ParallelCheckpointContent' -Surface 'Codex'
        Import-Module (Resolve-Path "$PSScriptRoot/../../../.claude/lib/worktree-resolution/EpicScopeResolution.psm1").Path
        Mock Get-EpicScopeCheckpointText -ModuleName EpicScopeResolution { $null }
        Mock Resolve-OrchestrationGateTarget { [pscustomobject]@{ Status = 'SessionRoot'; WorktreeRoot = '/synthetic-worktrees/default-session'; ReasonCode = $null; Detail = 'fixture SessionRoot target' } }
        Import-Module (Resolve-Path "$PSScriptRoot/../../../.claude/lib/worktree-resolution/WorktreeRunResolution.psm1").Path
        Mock Get-WorktreeRunCheckpointText -ModuleName WorktreeRunResolution { $null }
        Mock Get-WorktreeItemLiveRoot -ModuleName WorktreeRunResolution { , [string[]] @() }

        function Get-FixtureFileToolDecision {
            <# .SYNOPSIS Return the gate decision for a fixture file-tool call with no ready checkpoint. #>
            param([string] $Tool, [string] $FilePath)
            $toolInput = if ($Tool -ceq 'Edit') { @{ file_path = $FilePath; old_string = 'fixture-a'; new_string = 'fixture-b' } } else { @{ file_path = $FilePath; content = '{"fixture": true}' } }
            $json = @{ tool_name = $Tool; tool_input = $toolInput } | ConvertTo-Json -Compress -Depth 5
            $checkpoint = @{ 'issue-num' = '1327'; 'feature-folder' = '.dev/active/fixture-feature-1327'; route_id = ''; lifecycle_ready = $false } | ConvertTo-Json -Compress
            return Invoke-OrchestrationPreimplementationGateDecision -ToolInputRaw $json -CheckpointRaw $checkpoint
        }

        function Get-FixtureCommentStrippedText {
            <# .SYNOPSIS Return the comment-stripped token text of a script file. #>
            param([string] $Path)
            $token = $null
            $null = [System.Management.Automation.Language.Parser]::ParseFile($Path, [ref] $token, [ref] $null)
            return (@($token | Where-Object { $_.Kind -ne [System.Management.Automation.Language.TokenKind]::Comment }) | ForEach-Object { $_.Text }) -join ' '
        }
    }

    It 'baseline mock interception probe' { Invoke-EpicStateInterceptionProbe -Surface 'Claude' -Seam 'Get-EpicScopeCheckpointText', 'Get-WorktreeItemCheckpointText', 'Get-WorktreeItemLiveRoot', 'Get-WorktreeRunCheckpointText' }

    Context 'Test-OrchestrationGateUxRecordPath' {
        It 'exempts <Form>' -ForEach @(
            @{ Form = 'the profile selection in repository-relative spelling'; Path = '.dev/ux/application-profile.json' }
            @{ Form = 'the profile selection in absolute spelling'; Path = '/synthetic-worktrees/fixture-item/.dev/ux/application-profile.json' }
            @{ Form = 'an approval record in repository-relative spelling'; Path = '.dev/ux/fixture-flow/approvals/G1-1.json' }
            @{ Form = 'an approval record in absolute spelling'; Path = '/synthetic-worktrees/fixture-item/.dev/ux/fixture-flow/approvals/G1-1.json' }
            @{ Form = 'an approval manifest in repository-relative spelling'; Path = '.dev/ux/fixture-flow/approvals/G4-12.manifest.json' }
            @{ Form = 'an approval manifest in absolute spelling'; Path = '/synthetic-worktrees/fixture-item/.dev/ux/fixture-flow/approvals/G4-12.manifest.json' }
            @{ Form = 'the G2-1.json record of the gate classification fixtures'; Path = '.dev/ux/fixture-flow/approvals/G2-1.json' }
            @{ Form = 'the G2-1.manifest.json manifest of the gate classification fixtures'; Path = '.dev/ux/fixture-flow/approvals/G2-1.manifest.json' }
            @{ Form = 'the handoff input in repository-relative spelling'; Path = '.dev/ux/fixture-flow/handoff/handoff-input.json' }
            @{ Form = 'the handoff input in absolute spelling'; Path = '/synthetic-worktrees/fixture-item/.dev/ux/fixture-flow/handoff/handoff-input.json' }
        ) {
            Test-OrchestrationGateUxRecordPath -NormalizedPath $Path | Should -BeTrue -Because "$Path is an exempt record path"
            Test-ImplementationPath -NormalizedPath $Path | Should -BeFalse -Because "$Path is not an implementation path"
        }

        It 'does not exempt <Condition>' -ForEach @(
            @{ Condition = 'a code file'; Path = '.dev/ux/fixture-flow/approvals/G1-1.ps1' }
            @{ Condition = 'an unknown JSON name'; Path = '.dev/ux/fixture-flow/approvals/fixture-notes.json' }
            @{ Condition = 'a look-alike folder'; Path = '.dev/uxx/application-profile.json' }
            @{ Condition = 'a .. segment before the .dev/ux/ segments'; Path = 'fixture/../.dev/ux/application-profile.json' }
            @{ Condition = 'a .. segment inside the .dev/ux/ segments'; Path = '.dev/ux/../ux/application-profile.json' }
            @{ Condition = 'a .. segment after the .dev/ux/ segments'; Path = '.dev/ux/fixture-flow/approvals/../approvals/G1-1.json' }
            @{ Condition = 'a slug that is not kebab-case'; Path = '.dev/ux/fixture_flow/approvals/G1-1.json' }
            @{ Condition = 'a gate outside G1 to G4'; Path = '.dev/ux/fixture-flow/approvals/G5-1.json' }
            @{ Condition = 'a sequence of zero'; Path = '.dev/ux/fixture-flow/approvals/G1-0.json' }
            @{ Condition = 'a sequence with a leading zero'; Path = '.dev/ux/fixture-flow/approvals/G1-01.json' }
            @{ Condition = 'a missing sequence'; Path = '.dev/ux/fixture-flow/approvals/G1.json' }
            @{ Condition = 'an extra folder level'; Path = '.dev/ux/fixture-flow/fixture-sub/approvals/G1-1.json' }
            @{ Condition = 'a case variant of the folder'; Path = '.dev/UX/application-profile.json' }
            @{ Condition = 'a case variant of the file name'; Path = '.dev/ux/Application-Profile.json' }
            @{ Condition = 'a doubled suffix'; Path = '.dev/ux/fixture-flow/approvals/G1-1.manifest.manifest.json' }
            @{ Condition = 'a path with a trailing line break'; Path = ".dev/ux/fixture-flow/approvals/G1-1.json`n" }
            @{ Condition = 'the handoff citations file'; Path = '.dev/ux/fixture-flow/handoff/handoff-citations.json' }
            @{ Condition = 'another file name in the handoff folder'; Path = '.dev/ux/fixture-flow/handoff/fixture-notes.json' }
            @{ Condition = 'the handoff input with another extension'; Path = '.dev/ux/fixture-flow/handoff/handoff-input.yaml' }
            @{ Condition = 'a case variant of the handoff input name'; Path = '.dev/ux/fixture-flow/handoff/Handoff-Input.json' }
            @{ Condition = 'a case variant of the handoff folder'; Path = '.dev/ux/fixture-flow/Handoff/handoff-input.json' }
            @{ Condition = 'a handoff input under a slug that is not kebab-case'; Path = '.dev/ux/fixture_flow/handoff/handoff-input.json' }
            @{ Condition = 'a handoff input with an extra folder level'; Path = '.dev/ux/fixture-flow/handoff/fixture-sub/handoff-input.json' }
            @{ Condition = 'a handoff input with a .. segment'; Path = '.dev/ux/fixture-flow/handoff/../handoff/handoff-input.json' }
        ) {
            Test-OrchestrationGateUxRecordPath -NormalizedPath $Path | Should -BeFalse -Because "the fixture path is not an exempt record path: $Condition"
        }

        It 'imports nothing and performs no I/O' {
            $code = Get-FixtureCommentStrippedText -Path $script:HelperPath
            $ast = [System.Management.Automation.Language.Parser]::ParseFile($script:HelperPath, [ref] $null, [ref] $null)

            foreach ($forbidden in 'Set-Content', 'Add-Content', 'Out-File', 'New-Item', 'WriteAllText', 'WriteAllBytes', 'Import-Module', 'Get-Content', 'ReadAllText') {
                $code.Contains($forbidden) | Should -BeFalse -Because "the helper must not use $forbidden"
            }
            @($ast.FindAll({ param($node) $node -is [System.Management.Automation.Language.CommandAst] -and $node.InvocationOperator -eq [System.Management.Automation.Language.TokenKind]::Dot }, $true)).Count | Should -Be 0 -Because 'the helper dot-sources nothing'
            @($ast.FindAll({ param($node) $node -is [System.Management.Automation.Language.FunctionDefinitionAst] }, $true)).Name | Should -Be @('Test-OrchestrationGateUxRecordPath')
        }

        It 'reads no environment variable for the store location' {
            $code = Get-FixtureCommentStrippedText -Path $script:HelperPath

            foreach ($forbidden in '$env:', 'Env:', 'GetEnvironmentVariable') {
                $code.Contains($forbidden) | Should -BeFalse -Because "the helper must not read the environment ($forbidden)"
            }
        }
    }

    Context 'gate decision with no ready checkpoint (AC-79)' {
        It 'AC-79 does not deny <Tool> of <Form> with no ready checkpoint' -ForEach @(
            @{ Tool = 'Write'; Form = 'the profile selection'; Path = '.dev/ux/application-profile.json' }
            @{ Tool = 'Edit'; Form = 'the profile selection'; Path = '.dev/ux/application-profile.json' }
            @{ Tool = 'Write'; Form = 'an approval record'; Path = '.dev/ux/fixture-flow/approvals/G1-1.json' }
            @{ Tool = 'Edit'; Form = 'an approval record'; Path = '.dev/ux/fixture-flow/approvals/G1-1.json' }
            @{ Tool = 'Write'; Form = 'an approval manifest'; Path = '.dev/ux/fixture-flow/approvals/G4-12.manifest.json' }
            @{ Tool = 'Edit'; Form = 'an approval manifest'; Path = '.dev/ux/fixture-flow/approvals/G4-12.manifest.json' }
            @{ Tool = 'Write'; Form = 'the handoff input'; Path = '.dev/ux/fixture-flow/handoff/handoff-input.json' }
            @{ Tool = 'Edit'; Form = 'the handoff input'; Path = '.dev/ux/fixture-flow/handoff/handoff-input.json' }
        ) {
            $decision = Get-FixtureFileToolDecision -Tool $Tool -FilePath $Path

            $decision.hookSpecificOutput.permissionDecision | Should -Not -Be 'deny' -Because "a $Tool of $Path is not an implementation operation"
        }

        It 'AC-79 denies a Write of <Path> with PREIMPLEMENTATION_GATE_BLOCKED' -ForEach @(
            @{ Path = '.dev/ux/fixture-flow/approvals/G1-1.ps1' }
            @{ Path = '.dev/ux/fixture-flow/notes.json' }
            @{ Path = '.dev/ux/fixture-flow/handoff/handoff-citations.json' }
            @{ Path = '.dev/ux/fixture-flow/handoff/fixture-notes.json' }
            @{ Path = '.dev/ux/fixture-flow/handoff/handoff-input.yaml' }
            @{ Path = '.dev/ux/fixture-flow/handoff/Handoff-Input.json' }
            @{ Path = '.dev/ux/fixture-flow/Handoff/handoff-input.json' }
            @{ Path = '.dev/ux/fixture_flow/handoff/handoff-input.json' }
            @{ Path = '.dev/ux/fixture-flow/handoff/fixture-sub/handoff-input.json' }
            @{ Path = '.dev/ux/fixture-flow/handoff/../handoff/handoff-input.json' }
        ) {
            $decision = Get-FixtureFileToolDecision -Tool 'Write' -FilePath $Path

            $decision.hookSpecificOutput.permissionDecision | Should -Be 'deny'
            $decision.hookSpecificOutput.permissionDecisionReason | Should -Match 'PREIMPLEMENTATION_GATE_BLOCKED'
        }

        It 'AC-77 decides the backslash spelling of <Path> as its forward-slash spelling' -ForEach @(
            @{ Form = 'the profile selection'; Path = '.dev/ux/application-profile.json'; Denied = $false }
            @{ Form = 'an approval record'; Path = '.dev/ux/fixture-flow/approvals/G1-1.json'; Denied = $false }
            @{ Form = 'an approval manifest'; Path = '.dev/ux/fixture-flow/approvals/G4-12.manifest.json'; Denied = $false }
            @{ Form = 'a non-exempt fixture path'; Path = '.dev/ux/fixture-flow/fixture-notes.json'; Denied = $true }
        ) {
            $forward = Get-FixtureFileToolDecision -Tool 'Write' -FilePath $Path
            $backslash = Get-FixtureFileToolDecision -Tool 'Write' -FilePath ($Path -replace '/', '\')

            [string] $backslash.hookSpecificOutput.permissionDecision | Should -BeExactly ([string] $forward.hookSpecificOutput.permissionDecision)
            ([string] $backslash.hookSpecificOutput.permissionDecision -ceq 'deny') | Should -Be $Denied
        }

        It 'AC-80 classifies <Command> as an implementation command' -ForEach @(
            @{ Command = 'git add .dev/ux/application-profile.json' }
            @{ Command = 'git add .dev/ux/fixture-flow/approvals/G1-1.json' }
            @{ Command = 'git commit -m fixture -- .dev/ux/fixture-flow/approvals/G1-1.json' }
            @{ Command = 'git add .dev/ux/fixture-flow/handoff/handoff-input.json' }
            @{ Command = 'git commit -m fixture -- .dev/ux/fixture-flow/handoff/handoff-input.json' }
        ) {
            Test-ImplementationCommand -Command $Command | Should -BeTrue -Because 'git add and git commit are not exempted'
        }
    }
}
