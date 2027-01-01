<#
.SYNOPSIS
    Reproduction of issue #1288: read-only citations of shared files serialize unrelated items.

.DESCRIPTION
    Derives the radii of three unrelated items with Get-BlastRadius under the
    committed truth table config/blast-radius.json, derives each item's
    read_paths with Get-BlastRadiusReadOnlyPath, and schedules the items with
    Get-BlastRadiusConflictEdge. Each plan cites the same three shared files only
    in a write-task body or in prose. Without a write set every pair is an edge;
    with a write set the cited files are read-only and no edge remains. The
    committed truth table is read once and never written; every plan is built in
    memory, and no file is created.
#>

BeforeAll {
    $script:RepoRoot = (Resolve-Path "$PSScriptRoot/../../../..").Path
    $libraryRoot = Join-Path -Path $script:RepoRoot -ChildPath '.claude/lib/blast-radius'
    Import-Module (Join-Path -Path $libraryRoot -ChildPath 'BlastRadius.psm1') -Force
    Import-Module (Join-Path -Path $libraryRoot -ChildPath 'BlastRadiusAccess.psm1') -Force
    $script:ConflictRelation = ${function:Test-BlastRadiusConflict}
    $script:Config = Get-Content -LiteralPath (Join-Path -Path $script:RepoRoot -ChildPath 'config/blast-radius.json') -Raw |
        ConvertFrom-Json -AsHashtable

    # The three shared files every plan cites without writing them.
    $script:SharedRead = @('.claude/lib/docs/Invoke-DocsCommand.ps1', 'config/ci-docs-only-paths.json', 'config/poshqc-coverage.json')

    # The three unrelated items of the issue: key, feature folder, and the one file each writes.
    $script:ItemSpec = @(
        @{ Key = 1; Folder = 'alpha-item'; Write = '.claude/lib/alpha/Alpha.psm1' },
        @{ Key = 2; Folder = 'beta-item'; Write = '.github/workflows/beta.yml' },
        @{ Key = 3; Folder = 'gamma-item'; Write = '.dev/potential/gamma.md' }
    )

    <#
    .SYNOPSIS
        Build the plan text of one item, optionally carrying a write set.
    .PARAMETER Write
        The one path the item writes.
    .PARAMETER WithWriteSet
        Whether the plan carries a well-formed write set naming that path.
    .OUTPUTS
        [string] The plan text.
    #>
    function Get-ReproductionPlanText {
        param([string] $Write, [switch] $WithWriteSet)
        $section = if ($WithWriteSet) { @('## Write Set', '', "- ``$Write`` (modify)", '') } else { @() }
        return (@('# Plan', '') + $section + @(
                '## Pre-Mortem',
                '',
                '- Coverage: the coverage population in `config/poshqc-coverage.json` is unchanged.',
                '',
                '### Phase 1 - Fix',
                '',
                "- [ ] [P1-T1] Update ``$Write``.",
                '  - Design: the change is listed against `config/ci-docs-only-paths.json` and calls `.claude/lib/docs/Invoke-DocsCommand.ps1`.'
            )) -join "`n"
    }

    <#
    .SYNOPSIS
        Derive the scheduling items of the three plans.
    .PARAMETER WithWriteSet
        Whether each plan carries a write set.
    .OUTPUTS
        [object[]] One scheduling item per plan, with key, radius, band, and read_paths.
    #>
    function Get-ReproductionItem {
        param([switch] $WithWriteSet)
        foreach ($spec in $script:ItemSpec) {
            $plan = Get-ReproductionPlanText -Write $spec.Write -WithWriteSet:$WithWriteSet
            $radius = Get-BlastRadius -PlanText $plan -SpecText '' -FeatureFolder $spec.Folder -Config $script:Config -ComputedAt '2026-12-31T00-00'
            $readPath = [string[]]@(Get-BlastRadiusReadOnlyPath -PlanText $plan -RadiusPath ([string[]]$radius['paths']))
            @{ key = $spec.Key; radius = $radius; band = 'C1'; read_paths = $readPath }
        }
    }
}

Describe 'Write-set reproduction of issue 1288' {
    It 'serializes the three items when no plan carries a write set' {
        $item = @(Get-ReproductionItem)

        $result = Get-BlastRadiusConflictEdge -Item $item -Config $script:Config -Relation $script:ConflictRelation

        @($result['edges'] | ForEach-Object { '{0}:{1}' -f $_['a'], $_['b'] }) | Should -Be @('1:2', '1:3', '2:3')
    }

    It 'schedules the three items without an edge when each plan carries a write set' {
        $item = @(Get-ReproductionItem -WithWriteSet)

        foreach ($record in $item) {
            @($record['read_paths']) | Should -Be $script:SharedRead -Because "item $($record['key']) only reads the shared files"
        }
        $result = Get-BlastRadiusConflictEdge -Item $item -Config $script:Config -Relation $script:ConflictRelation

        @($result['edges']).Count | Should -Be 0 -Because 'no pair costs more than its gain, so cohort coloring places all three items in one cohort'
    }

    It 'keeps blast_radius.paths unchanged when a write set is added' {
        $spec = $script:ItemSpec[0]
        $without = Get-BlastRadius -PlanText (Get-ReproductionPlanText -Write $spec.Write) -SpecText '' -FeatureFolder $spec.Folder -Config $script:Config -ComputedAt '2026-12-31T00-00'
        $with = Get-BlastRadius -PlanText (Get-ReproductionPlanText -Write $spec.Write -WithWriteSet) -SpecText '' -FeatureFolder $spec.Folder -Config $script:Config -ComputedAt '2026-12-31T00-00'

        @($with['paths']) | Should -Be @($without['paths'])
        @($with['paths']) | Should -Contain $spec.Write
        foreach ($shared in $script:SharedRead) { @($with['paths']) | Should -Contain $shared }
    }
}
