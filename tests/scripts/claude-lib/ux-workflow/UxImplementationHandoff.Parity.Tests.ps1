#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }

<#
.SYNOPSIS
    Parity tests of the UX implementation handoff writer files across their published copies (issue #1330).
#>

BeforeDiscovery {
    $script:ParityRow = @(
        foreach ($name in 'UxImplementationHandoff.psm1', 'UxHandoffDocument.psm1', 'Invoke-UxImplementationHandoff.ps1') {
            @{ Case = "$name in the Claude bundle"; Name = $name; Copy = 'claude-customizations/.claude/lib/ux-workflow' }
            @{ Case = "$name in the stored Codex copy"; Name = $name; Copy = 'lib/ux-workflow' }
        }
    )
    $script:ListingRow = @(
        foreach ($name in 'UxImplementationHandoff.psm1', 'UxHandoffDocument.psm1', 'Invoke-UxImplementationHandoff.ps1') {
            @{ Case = "$name in the Claude core manifest"; Manifest = 'claude-customizations/pack-manifests/core.json'; Listed = ".claude/lib/ux-workflow/$name" }
            @{ Case = "$name in the Codex core manifest"; Manifest = 'codex-and-agents-customizations/pack-manifests/core.json'; Listed = ".codex/lib/ux-workflow/$name" }
        }
    )
}

BeforeAll {
    $script:RepoRoot = (Resolve-Path "$PSScriptRoot/../../../..").Path
    $script:ResourceRoot = Join-Path $script:RepoRoot 'extensions/drm-harness/resources'
}

Describe 'UX implementation handoff writer copies' {
    It 'writer file <Case> is byte-identical in each copy' -ForEach $script:ParityRow {
        $source = Join-Path $script:RepoRoot ".claude/lib/ux-workflow/$Name"
        $copy = Join-Path $script:ResourceRoot "$Copy/$Name"

        (Get-FileHash -LiteralPath $copy -Algorithm SHA256).Hash | Should -BeExactly (Get-FileHash -LiteralPath $source -Algorithm SHA256).Hash
    }

    It 'lists <Case> exactly once' -ForEach $script:ListingRow {
        $path = @((Get-Content -LiteralPath (Join-Path $script:ResourceRoot $Manifest) -Raw | ConvertFrom-Json).paths)

        @($path | Where-Object { $_ -ceq $Listed }).Count | Should -Be 1
    }
}
