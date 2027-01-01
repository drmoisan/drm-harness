<#
.SYNOPSIS
    Pester tests for the access-aware scheduling additions of issue #1164.

.DESCRIPTION
    Covers the optional separable weight of Get-ConfigConflictTolerance in
    .claude/lib/blast-radius/BlastRadiusScheduling.psm1, and the two exports of
    .claude/lib/blast-radius/BlastRadiusAccess.psm1: the access-aware path-pair
    weight (spec section B2) and the read-only path derivation from plan text
    (spec B5.2), including its plan write-set branch (issue #1288). Mirrors
    tests/scripts/dev_tools/test_blast_radius_access_weights.py for the issue #1164 cases.
    Every configuration and plan text is built in memory; no file is read or
    created.
#>

BeforeAll {
    $script:SchedulingPath = (Resolve-Path "$PSScriptRoot/../../../../.claude/lib/blast-radius/BlastRadiusScheduling.psm1").Path
    $script:AccessPath = (Resolve-Path "$PSScriptRoot/../../../../.claude/lib/blast-radius/BlastRadiusAccess.psm1").Path
    Import-Module $script:SchedulingPath -Force
    Import-Module $script:AccessPath -Force

    # A truth table carrying the recalibrated committed minutes; Weight adds or
    # replaces weight names.
    function Get-AccessTestConfig {
        param([hashtable] $Weight = @{})
        $weights = @{ same_file = 90; possible_overlap = 20; append_only = 10; module = 10; contract = 90 }
        foreach ($name in $Weight.Keys) { $weights[$name] = $Weight[$name] }
        return @{
            version            = 1
            mergeable_paths    = @()
            conflict_tolerance = @{
                tolerance_percent = 100
                weights           = $weights
                band_durations    = @{ C1 = 30; C2 = 45; C3 = 90; C4 = 180 }
                default_band      = 'C1'
                append_only_paths = @('**/CHANGELOG.md')
            }
        }
    }
}

Describe 'Separable weight reader' {
    It 'reads a table without separable' {
        $tolerance = Get-ConfigConflictTolerance -Config (Get-AccessTestConfig)

        $tolerance['weights'].ContainsKey('separable') | Should -BeFalse
        $tolerance['weights']['same_file'] | Should -Be 90
    }

    It 'accepts a separable weight of 15' {
        $tolerance = Get-ConfigConflictTolerance -Config (Get-AccessTestConfig -Weight @{ separable = 15 })

        $tolerance['weights']['separable'] | Should -Be 15
    }

    It 'rejects a separable weight of 0' {
        { Get-ConfigConflictTolerance -Config (Get-AccessTestConfig -Weight @{ separable = 0 }) } |
            Should -Throw -ExpectedMessage '*separable*must be >= 1, got 0.'
    }

    It 'rejects a negative separable weight' {
        { Get-ConfigConflictTolerance -Config (Get-AccessTestConfig -Weight @{ separable = -3 }) } |
            Should -Throw -ExpectedMessage '*separable*must be >= 1, got -3.'
    }

    It 'rejects a boolean separable weight' {
        { Get-ConfigConflictTolerance -Config (Get-AccessTestConfig -Weight @{ separable = $true }) } |
            Should -Throw -ExpectedMessage '*separable*must be an integer, got Boolean.'
    }

    It 'rejects a string separable weight' {
        { Get-ConfigConflictTolerance -Config (Get-AccessTestConfig -Weight @{ separable = '15' }) } |
            Should -Throw -ExpectedMessage '*separable*must be an integer, got String.'
    }
}

Describe 'Access-aware path pair weight' {
    BeforeAll {
        $script:Tolerance = Get-ConfigConflictTolerance -Config (Get-AccessTestConfig -Weight @{ separable = 15 })
        $script:ToleranceWithoutSeparable = Get-ConfigConflictTolerance -Config (Get-AccessTestConfig)
    }

    It 'weighs a read-only entry on side A at 0' {
        Get-BlastRadiusAccessPathPairWeight -EntryA 'src/app.py' -EntryB 'src/app.py' -Tolerance $script:Tolerance -AccessA @{ read_paths = @('src/app.py') } |
            Should -Be 0
    }

    It 'weighs a read-only entry on side B at 0' {
        Get-BlastRadiusAccessPathPairWeight -EntryA 'src/**' -EntryB 'src/app.py' -Tolerance $script:Tolerance -AccessB @{ read_paths = @('src/app.py') } |
            Should -Be 0
    }

    It 'keeps append-only ahead of separable' {
        $both = @{ separable_paths = @('CHANGELOG.md') }
        Get-BlastRadiusAccessPathPairWeight -EntryA 'CHANGELOG.md' -EntryB 'CHANGELOG.md' -Tolerance $script:Tolerance -AccessA $both -AccessB $both |
            Should -Be 10
    }

    It 'weighs a both-side separable entry at the separable weight' {
        $both = @{ separable_paths = @('src/app.py') }
        Get-BlastRadiusAccessPathPairWeight -EntryA 'src/app.py' -EntryB 'src/app.py' -Tolerance $script:Tolerance -AccessA $both -AccessB $both |
            Should -Be 15
    }

    It 'falls through to same_file for a one-side separable entry' {
        Get-BlastRadiusAccessPathPairWeight -EntryA 'src/app.py' -EntryB 'src/app.py' -Tolerance $script:Tolerance -AccessA @{ separable_paths = @('src/app.py') } -AccessB @{ separable_paths = @() } |
            Should -Be 90
    }

    It 'falls through when the separable weight is absent' {
        $both = @{ separable_paths = @('src/app.py') }
        Get-BlastRadiusAccessPathPairWeight -EntryA 'src/app.py' -EntryB 'src/app.py' -Tolerance $script:ToleranceWithoutSeparable -AccessA $both -AccessB $both |
            Should -Be 90
    }

    It 'weighs a glob overlap as possible_overlap' {
        Get-BlastRadiusAccessPathPairWeight -EntryA 'src/**' -EntryB 'src/app.py' -Tolerance $script:Tolerance |
            Should -Be 20
    }

    It 'matches the legacy weight without access lists' {
        # The former Get-PathPairWeight rows: append-only first, then same file, then possible overlap.
        $legacy = @(
            @{ A = 'CHANGELOG.md'; B = 'CHANGELOG.md'; Weight = 10 },
            @{ A = 'docs'; B = 'docs/CHANGELOG.md'; Weight = 10 },
            @{ A = 'src/app.py'; B = 'src/app.py'; Weight = 90 },
            @{ A = 'scripts/dev_tools'; B = 'scripts/dev_tools/x.py'; Weight = 20 },
            @{ A = 'src/**'; B = 'src/app.py'; Weight = 20 }
        )
        foreach ($row in $legacy) {
            Get-BlastRadiusAccessPathPairWeight -EntryA $row.A -EntryB $row.B -Tolerance $script:Tolerance | Should -Be $row.Weight -Because "$($row.A) with $($row.B) and no access lists"
            Get-BlastRadiusAccessPathPairWeight -EntryA $row.A -EntryB $row.B -Tolerance $script:Tolerance -AccessA @{} -AccessB @{} | Should -Be $row.Weight -Because "$($row.A) with $($row.B) and empty access lists"
        }
    }
}

Describe 'Read-only path derivation' {
    It 'derives a path named only by Read and Run tasks' {
        $plan = @(
            '### Phase 0 - Baselines',
            '- [ ] [P0-T1] Read `docs/rule.md` before the baseline.',
            '- [ ] [P6-T5] Run the gate; the record cites `docs/rule.md`.',
            '- [ ] [P1-T1] Update `src/app.py`.'
        ) -join "`n"

        Get-BlastRadiusReadOnlyPath -PlanText $plan -RadiusPath @('docs/rule.md', 'src/app.py') | Should -Be @('docs/rule.md')
    }

    It 'rejects a path named by an Update task' {
        $plan = @(
            '- [ ] [P0-T1] Read `src/app.py`.',
            '- [ ] [P1-T1] Update the parser.',
            '  - Design: the parser lives in `src/app.py`.'
        ) -join "`n"

        @(Get-BlastRadiusReadOnlyPath -PlanText $plan -RadiusPath @('src/app.py')).Count | Should -Be 0
    }

    It 'rejects a path whose read title carries a write verb' {
        $plan = '- [ ] [P2-T1] Run the formatter and fix `src/app.ps1`.'

        @(Get-BlastRadiusReadOnlyPath -PlanText $plan -RadiusPath @('src/app.ps1')).Count | Should -Be 0
    }

    It 'rejects a path whose read title carries the write form <Form>' -ForEach @(
        @{ Form = 'writes' }, @{ Form = 'updates' }, @{ Form = 'adds' }, @{ Form = 'fixes' }, @{ Form = 'copies' },
        @{ Form = 'added' }, @{ Form = 'fixed' }, @{ Form = 'copied' }, @{ Form = 'updated' }, @{ Form = 'adding' },
        @{ Form = 'updating' }, @{ Form = 'Regenerate' }, @{ Form = 'regenerates' }, @{ Form = 'Overwrite' }, @{ Form = 'overwriting' },
        @{ Form = 'wrote' }, @{ Form = 'written' }, @{ Form = 'rewrote' }, @{ Form = 'rewritten' }, @{ Form = 'overwrote' },
        @{ Form = 'overwritten' }
    ) {
        $plan = "- [ ] [P2-T1] Run the generator that $Form ``docs/out.json``."

        @(Get-BlastRadiusReadOnlyPath -PlanText $plan -RadiusPath @('docs/out.json')).Count | Should -Be 0 -Because "'$Form' marks a write"
    }

    It 'keeps a read path whose title word only begins like a write verb' {
        $plan = '- [ ] [P0-T1] Review the address table in `docs/rule.md`.'

        Get-BlastRadiusReadOnlyPath -PlanText $plan -RadiusPath @('docs/rule.md') | Should -Be @('docs/rule.md')
    }

    It 'never derives a created path' {
        $plan = @(
            '- [ ] [P1-T1] Create `src/new.ps1` with the helper.',
            '- [ ] [P6-T5] Verify `src/new.ps1` in the gate.'
        ) -join "`n"

        @(Get-BlastRadiusReadOnlyPath -PlanText $plan -RadiusPath @('src/new.ps1')).Count | Should -Be 0
    }

    It 'returns nothing for empty plan text' {
        @(Get-BlastRadiusReadOnlyPath -PlanText '' -RadiusPath @('docs/rule.md')).Count | Should -Be 0
    }
}

Describe 'Write-set read-only derivation' {
    BeforeAll {
        <#
        .SYNOPSIS
            Join plan lines into one plan text with the given line terminator.
        .PARAMETER Line
            The plan lines in order.
        .PARAMETER Terminator
            The line terminator; LF by default.
        .OUTPUTS
            [string] The plan text.
        #>
        function Join-WriteSetPlanLine {
            param([string[]] $Line, [string] $Terminator = "`n")
            return ($Line -join $Terminator)
        }

        # A plan whose write set declares src/app.py and whose Update task body cites docs/rule.md.
        $script:UpdateBodyPlanLine = @(
            '# Plan',
            '',
            '## Write Set',
            '',
            '- `src/app.py` (modify)',
            '',
            '## Pre-Mortem',
            '',
            '- Coverage: covered by the new cases.',
            '',
            '### Phase 1 - Fix',
            '',
            '- [ ] [P1-T1] Update `src/app.py`.',
            '  - Design: the parser reads `docs/rule.md`.'
        )
    }

    It 'derives a path cited only in an Update task body' {
        $plan = Join-WriteSetPlanLine -Line $script:UpdateBodyPlanLine

        Get-BlastRadiusReadOnlyPath -PlanText $plan -RadiusPath @('docs/rule.md', 'src/app.py') | Should -Be @('docs/rule.md')
    }

    It 'derives a path cited only in plan prose' {
        $plan = Join-WriteSetPlanLine -Line @(
            '## Write Set',
            '',
            '<!-- Every path this plan creates, modifies, or deletes. -->',
            '- `src/app.py` (modify)',
            '* `src/lib.py` (create)',
            '',
            '## Pre-Mortem',
            '',
            '- Coverage: the gate reads `config/gate.json`.',
            '',
            '### Phase 1 - Fix',
            '',
            '- [ ] [P1-T1] Update `src/app.py` and `src/lib.py`.'
        )

        Get-BlastRadiusReadOnlyPath -PlanText $plan -RadiusPath @('config/gate.json', 'src/app.py', 'src/lib.py') | Should -Be @('config/gate.json')
    }

    It 'ends the section at a level-1 heading' {
        $plan = Join-WriteSetPlanLine -Line @(
            '## Write Set',
            '',
            '- `src/app.py` (modify)',
            '',
            '# Appendix',
            '',
            'The appendix cites `docs/extra.md`.',
            '',
            '- [ ] [P1-T1] Update `src/app.py`.'
        )

        Get-BlastRadiusReadOnlyPath -PlanText $plan -RadiusPath @('docs/extra.md', 'src/app.py') | Should -Be @('docs/extra.md')
    }

    It 'ends the section at end of text' {
        $plan = Join-WriteSetPlanLine -Line @(
            'The plan cites `docs/extra.md` before any task.',
            '',
            '- [ ] [P1-T1] Update `src/app.py`.',
            '',
            '## Write Set',
            '',
            '- `src/app.py` (modify)'
        )

        foreach ($text in @($plan, "$plan`n")) {
            Get-BlastRadiusReadOnlyPath -PlanText $text -RadiusPath @('docs/extra.md', 'src/app.py') |
                Should -Be @('docs/extra.md') -Because 'a write set that is the last section applies with and without a trailing newline'
        }
    }

    It 'keeps a path equal to a write-set entry written' {
        $plan = Join-WriteSetPlanLine -Line @(
            '## Write Set',
            '',
            '- `src/app.py` (modify)',
            '',
            '## Pre-Mortem',
            '',
            '- Evidence: the record cites `docs/rule.md` and `src/app.py`.'
        )

        Get-BlastRadiusReadOnlyPath -PlanText $plan -RadiusPath @('docs/rule.md', 'src/app.py') | Should -Be @('docs/rule.md')
    }

    It 'keeps a glob radius entry that overlaps a literal write-set entry written' {
        $plan = Join-WriteSetPlanLine -Line @(
            '## Write Set',
            '',
            '- `src/app.py` (modify)',
            '',
            '## Pre-Mortem',
            '',
            '- Coverage: the tests under `src/**` read `docs/rule.md`.'
        )

        Get-BlastRadiusReadOnlyPath -PlanText $plan -RadiusPath @('docs/rule.md', 'src/**') | Should -Be @('docs/rule.md')
    }

    It 'keeps a literal radius path covered by a glob write-set entry written' {
        $plan = Join-WriteSetPlanLine -Line @(
            '## Write Set',
            '',
            '- `src/**` (modify)',
            '',
            '## Pre-Mortem',
            '',
            '- Coverage: `src/app.py` reads `docs/rule.md`.'
        )

        Get-BlastRadiusReadOnlyPath -PlanText $plan -RadiusPath @('docs/rule.md', 'src/app.py') | Should -Be @('docs/rule.md')
    }

    It 'never derives the feature-folder glob' {
        $plan = Join-WriteSetPlanLine -Line @(
            '## Write Set',
            '',
            '- `src/app.py` (modify)',
            '',
            '## Pre-Mortem',
            '',
            '- Evidence: records go to `.dev/active/sample-item/**`; the rule `docs/rule.md` is read.'
        )

        Get-BlastRadiusReadOnlyPath -PlanText $plan -RadiusPath @('.dev/active/sample-item/**', 'docs/rule.md', 'src/app.py') |
            Should -Be @('docs/rule.md')
    }

    It 'falls back to the title heuristic for <Shape>' -ForEach @(
        @{ Shape = 'an absent section'; Section = @() },
        @{ Shape = 'an empty section'; Section = @('## Write Set', '') },
        @{ Shape = 'a duplicated Write Set heading'; Section = @('## Write Set', '- `src/app.py` (modify)', '', '## Write Set', '- `src/app.py` (modify)', '') },
        @{ Shape = 'an entry token containing whitespace'; Section = @('## Write Set', '- `src/my app.py` (modify)', '- `src/app.py` (modify)', '') },
        @{ Shape = 'a non-entry line in the section'; Section = @('## Write Set', 'The plan writes these files:', '- `src/app.py` (modify)', '') },
        @{ Shape = 'a level-3 Write Set heading'; Section = @('### Write Set', '- `src/app.py` (modify)', '') },
        @{ Shape = 'a suffixed Write Set heading'; Section = @('## Write Set (draft)', '- `src/app.py` (modify)', '') },
        @{ Shape = 'an empty entry token'; Section = @('## Write Set', '- `` (modify)', '- `src/app.py` (modify)', '') }
    ) {
        $plan = Join-WriteSetPlanLine -Line (@($Section) + @(
                '## Pre-Mortem',
                '',
                '- Coverage: the gate reads `docs/prose.md`.',
                '',
                '### Phase 1 - Fix',
                '',
                '- [ ] [P0-T1] Read `docs/rule.md`.',
                '- [ ] [P1-T1] Update `src/app.py`.'
            ))

        Get-BlastRadiusReadOnlyPath -PlanText $plan -RadiusPath @('docs/prose.md', 'docs/rule.md', 'src/app.py') |
            Should -Be @('docs/rule.md') -Because "$Shape selects the title heuristic"
    }

    It 'ignores a trailing create, modify, or delete parenthetical' {
        $plan = Join-WriteSetPlanLine -Line @(
            '## Write Set',
            '',
            '- `src/new.py` (create)',
            '- `src/app.py` (modify)',
            '- `src/old.py` (delete)',
            '- `src/plain.py`',
            '',
            '## Pre-Mortem',
            '',
            '- Coverage: every module reads `docs/rule.md`.'
        )

        Get-BlastRadiusReadOnlyPath -PlanText $plan -RadiusPath @('docs/rule.md', 'src/app.py', 'src/new.py', 'src/old.py', 'src/plain.py') |
            Should -Be @('docs/rule.md')
    }

    It 'parses CRLF plan text the same as LF text' {
        $lf = Join-WriteSetPlanLine -Line $script:UpdateBodyPlanLine
        $crlf = Join-WriteSetPlanLine -Line $script:UpdateBodyPlanLine -Terminator "`r`n"

        $lfResult = Get-BlastRadiusReadOnlyPath -PlanText $lf -RadiusPath @('docs/rule.md', 'src/app.py')
        $crlfResult = Get-BlastRadiusReadOnlyPath -PlanText $crlf -RadiusPath @('docs/rule.md', 'src/app.py')

        $crlfResult | Should -Be @('docs/rule.md')
        $crlfResult | Should -Be $lfResult
    }

    It 'returns write-set paths in RadiusPath order without repeats' {
        $plan = Join-WriteSetPlanLine -Line @(
            '## Write Set',
            '',
            '- `src/app.py` (modify)',
            '',
            '## Pre-Mortem',
            '',
            '- Coverage: the module reads `docs/a.md` and `docs/b.md`.'
        )

        Get-BlastRadiusReadOnlyPath -PlanText $plan -RadiusPath @('docs/b.md', 'src/app.py', 'docs/a.md', 'docs/b.md') |
            Should -Be @('docs/b.md', 'docs/a.md')
    }
}
