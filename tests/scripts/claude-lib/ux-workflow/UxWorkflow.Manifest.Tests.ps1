#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }

<#
.SYNOPSIS
    Bundle, pack-manifest, and tier tests of the UX workflow library files (issue #1326).

.DESCRIPTION
    Asserts that every file of .claude/lib/ux-workflow has a byte-identical bundled copy, is listed
    exactly once in the core pack manifest, is classified T3, and has no parity-matrix entry. The
    file list comes from disk, so a file added later cannot escape the checks. Files are read only.
#>

BeforeDiscovery {
    $root = (Resolve-Path "$PSScriptRoot/../../../..").Path
    $library = Join-Path $root '.claude/lib/ux-workflow'
    $script:LibraryFile = @(Get-ChildItem -LiteralPath $library -File -Recurse | ForEach-Object { [System.IO.Path]::GetRelativePath($root, $_.FullName).Replace([char]92, [char]47) })
}

BeforeAll {
    $script:RepoRoot = (Resolve-Path "$PSScriptRoot/../../../..").Path
    $script:BundleRoot = Join-Path $script:RepoRoot 'extensions/drm-harness/resources/claude-customizations'
    $script:ListedPath = @((Get-Content -LiteralPath (Join-Path $script:BundleRoot 'pack-manifests/core.json') -Raw | ConvertFrom-Json).paths)

    function Get-LibraryFile {
        # Return the library file paths under one root, relative to that root.
        param([string] $Root)
        $files = Get-ChildItem -LiteralPath (Join-Path $Root '.claude/lib/ux-workflow') -File -Recurse
        return @($files | ForEach-Object { [System.IO.Path]::GetRelativePath($Root, $_.FullName).Replace([char]92, [char]47) } | Sort-Object)
    }
}

Describe 'UxWorkflow manifest' {
    Context 'bundle' {
        It '<_>' -ForEach $script:LibraryFile {
            $primary = Get-FileHash -LiteralPath (Join-Path $script:RepoRoot $_) -Algorithm SHA256
            $mirror = Get-FileHash -LiteralPath (Join-Path $script:BundleRoot $_) -Algorithm SHA256
            $mirror.Hash | Should -BeExactly $primary.Hash
        }

        It 'holds-the-same-file-set' {
            $repository = Get-LibraryFile -Root $script:RepoRoot
            $repository | Should -Contain '.claude/lib/ux-workflow/UxWorkflow.psm1'
            $repository | Should -Contain '.claude/lib/ux-workflow/profiles/web-react.json'
            Get-LibraryFile -Root $script:BundleRoot | Should -BeExactly $repository
        }
    }

    Context 'manifest' {
        It '<_>' -ForEach $script:LibraryFile {
            $path = $_
            @($script:ListedPath | Where-Object { $_ -ceq $path }).Count | Should -Be 1
        }

        It 'lists-no-absent-file' {
            $listed = @($script:ListedPath | Where-Object { $_ -clike '.claude/lib/ux-workflow/*' } | Sort-Object)
            $listed | Should -BeExactly (Get-LibraryFile -Root $script:RepoRoot)
        }
    }

    Context 'tiers' {
        It 'ux-workflow-T3' {
            $text = Get-Content -LiteralPath (Join-Path $script:RepoRoot 'quality-tiers.yml') -Raw
            $entry = [regex]::Matches($text, '(?m)^  - path: "\.claude/lib/ux-workflow"\r?\n    tier: (?<tier>T[1-4])\r?\n    rationale: "(?<rationale>[^"]+)"')
            $entry.Count | Should -Be 1
            $entry[0].Groups['tier'].Value | Should -BeExactly 'T3'
            $entry[0].Groups['rationale'].Value | Should -Match '\S'
        }
    }

    Context 'parity-matrix' {
        It 'no-ux-workflow-entry' {
            Get-Content -LiteralPath (Join-Path $script:RepoRoot 'config/harness-parity-matrix.json') -Raw | Should -Not -Match 'ux-workflow'
        }
    }
}
