#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }

<#
.SYNOPSIS
    Tests of the UX record path leg of the Codex preimplementation gate (issue #1327, DD-15).

.DESCRIPTION
    Dot-sources .codex/hooks/enforce-orchestration-preimplementation-gate.ps1, which loads the
    helper enforce-orchestration-preimplementation-gate-ux-records.ps1. The rows drive
    Test-ImplementationCommand with fixture apply_patch texts and Test-ImplementationPath with
    fixture paths. Every patch and path is a synthetic fixture. The BeforeAll follows the Codex
    epic-state isolation pattern of enforce-orchestration-preimplementation-gate-classify.Tests.ps1.
    No row creates a file, reads a clock, starts git, or touches the network.
#>

Describe 'enforce-orchestration-preimplementation-gate-ux-records.ps1 (Codex gate)' {
    BeforeAll {
        $script:RepoRoot = (Resolve-Path "$PSScriptRoot/../../..").Path
        . (Join-Path $script:RepoRoot '.codex/hooks/enforce-orchestration-preimplementation-gate.ps1')
        . (Join-Path $PSScriptRoot '../claude-hooks/EpicStateIsolation.Baseline.Helpers.ps1')
        Register-EpicStateBaselineMock -Seam 'Get-EpicScopeCheckpointText', 'Get-WorktreeItemCheckpointText', 'Get-WorktreeItemLiveRoot', 'Get-WorktreeRunCheckpointText' -Surface 'Claude'
        Register-EpicStateBaselineMock -Seam 'Get-CheckpointContent', 'Get-EpicCheckpointContent', 'Get-EpicScopeCheckpointText', 'Get-ParallelCheckpointContent', 'Get-WorktreeResolutionGitFileText' -Surface 'Codex'

        function Get-FixturePatch {
            <# .SYNOPSIS Return a fixture apply_patch text from section lines. #>
            param([string[]] $Section)
            return (@('*** Begin Patch') + $Section + @('*** End Patch')) -join "`n"
        }
    }

    It 'baseline mock interception probe' { Invoke-EpicStateInterceptionProbe -Surface 'Codex' -Seam 'Get-EpicScopeCheckpointText' }

    It 'classifies the record form <Form> as not an implementation path' -ForEach @(
        @{ Form = 'the profile selection'; Path = '.dev/ux/application-profile.json' }
        @{ Form = 'an approval record'; Path = '.dev/ux/fixture-flow/approvals/G1-1.json' }
        @{ Form = 'an approval manifest'; Path = '.dev/ux/fixture-flow/approvals/G4-12.manifest.json' }
        @{ Form = 'the handoff input'; Path = '.dev/ux/fixture-flow/handoff/handoff-input.json' }
    ) {
        Test-ImplementationPath -NormalizedPath $Path | Should -BeFalse
        Test-ImplementationPath -NormalizedPath "/synthetic-worktrees/fixture-item/$Path" | Should -BeFalse
    }

    It 'classifies <Condition> as an implementation path' -ForEach @(
        @{ Condition = 'a code file'; Path = '.dev/ux/fixture-tool.ps1' }
        @{ Condition = 'an unknown JSON name'; Path = '.dev/ux/fixture-flow/fixture-notes.json' }
        @{ Condition = 'a look-alike folder'; Path = '.dev/ux-old/application-profile.json' }
        @{ Condition = 'a .. segment'; Path = '.dev/ux/../ux/application-profile.json' }
        @{ Condition = 'a slug that is not kebab-case'; Path = '.dev/ux/Fixture-Flow/approvals/G1-1.json' }
        @{ Condition = 'a gate outside G1 to G4'; Path = '.dev/ux/fixture-flow/approvals/G5-1.json' }
        @{ Condition = 'a sequence with a leading zero'; Path = '.dev/ux/fixture-flow/approvals/G1-01.json' }
        @{ Condition = 'an extra folder level'; Path = '.dev/ux/fixture-flow/fixture-sub/approvals/G1-1.json' }
        @{ Condition = 'a case variant'; Path = '.dev/UX/application-profile.json' }
        @{ Condition = 'a doubled suffix'; Path = '.dev/ux/fixture-flow/approvals/G1-1.manifest.manifest.json' }
        @{ Condition = 'the handoff citations file'; Path = '.dev/ux/fixture-flow/handoff/handoff-citations.json' }
        @{ Condition = 'another file name in the handoff folder'; Path = '.dev/ux/fixture-flow/handoff/fixture-notes.json' }
        @{ Condition = 'the handoff input with another extension'; Path = '.dev/ux/fixture-flow/handoff/handoff-input.yaml' }
        @{ Condition = 'a case variant of the handoff input name'; Path = '.dev/ux/fixture-flow/handoff/Handoff-Input.json' }
        @{ Condition = 'a case variant of the handoff folder'; Path = '.dev/ux/fixture-flow/Handoff/handoff-input.json' }
        @{ Condition = 'a handoff input under a slug that is not kebab-case'; Path = '.dev/ux/fixture_flow/handoff/handoff-input.json' }
        @{ Condition = 'a handoff input with an extra folder level'; Path = '.dev/ux/fixture-flow/handoff/fixture-sub/handoff-input.json' }
        @{ Condition = 'a handoff input with a .. segment'; Path = '.dev/ux/fixture-flow/handoff/../handoff/handoff-input.json' }
    ) {
        Test-ImplementationPath -NormalizedPath $Path | Should -BeTrue -Because "the fixture path keeps its classification by extension: $Condition"
    }

    It 'AC-79 does not classify a patch with only exempt <Marker> markers' -ForEach @(
        @{ Marker = 'add'; Section = @('*** Add File: .dev/ux/application-profile.json', '+{"fixture": true}') }
        @{ Marker = 'update'; Section = @('*** Update File: .dev/ux/fixture-flow/approvals/G1-1.json', '@@', '-{"fixture": 1}', '+{"fixture": 2}') }
        @{ Marker = 'move-to'; Section = @('*** Update File: .dev/ux/fixture-flow/approvals/G1-1.manifest.json', '*** Move to: .dev/ux/fixture-flow/approvals/G1-2.manifest.json', '@@', '-{"fixture": 1}', '+{"fixture": 2}') }
        @{ Marker = 'handoff input add'; Section = @('*** Add File: .dev/ux/fixture-flow/handoff/handoff-input.json', '+{"fixture": true}') }
        @{ Marker = 'add, update, and move-to'; Section = @('*** Add File: .dev/ux/application-profile.json', '+{"fixture": true}', '*** Update File: .dev/ux/fixture-flow/approvals/G2-1.json', '*** Move to: .dev/ux/fixture-flow/approvals/G2-2.json', '@@', '-{"fixture": 1}', '+{"fixture": 2}') }
    ) {
        Test-ImplementationCommand -Command (Get-FixturePatch -Section $Section) | Should -BeFalse -Because 'every marker names an exempt record path'
    }

    It 'AC-79 classifies a mixed patch as an implementation command' {
        $mixed = Get-FixturePatch -Section '*** Add File: .dev/ux/application-profile.json', '+{"fixture": true}', '*** Add File: .dev/ux/fixture-tool.ps1', '+# fixture'
        $unknown = Get-FixturePatch -Section '*** Add File: .dev/ux/fixture-flow/fixture-notes.json', '+{"fixture": true}'

        Test-ImplementationCommand -Command $mixed | Should -BeTrue -Because 'one marker names a code file'
        Test-ImplementationCommand -Command $unknown | Should -BeTrue -Because 'the only marker names an unknown JSON file'
    }

    It 'classifies a backslash marker path as its forward-slash spelling' {
        $exempt = Get-FixturePatch -Section '*** Add File: .dev\ux\fixture-flow\approvals\G1-1.json', '+{"fixture": true}'
        $other = Get-FixturePatch -Section '*** Add File: .dev\ux\fixture-flow\fixture-notes.json', '+{"fixture": true}'

        Test-ImplementationCommand -Command $exempt | Should -BeFalse
        Test-ImplementationCommand -Command $other | Should -BeTrue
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
