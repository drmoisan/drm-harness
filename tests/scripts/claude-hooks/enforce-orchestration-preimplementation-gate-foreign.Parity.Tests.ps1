#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }

<#
.SYNOPSIS
    Surface parity of the foreign-repository sibling of the preimplementation gate (issue #1292).

.DESCRIPTION
    enforce-orchestration-preimplementation-gate-foreign.ps1 ships on four surfaces: the Claude and
    Codex hook trees and their two bundled push-down payloads. These rows compare SHA256 hashes, so
    a byte-order-mark or line-ending difference is detected, and read the pack manifests and the
    dot-source statement as text. The suite loads no hook, registers no mock, and writes no file.
#>

BeforeDiscovery {
    $claudeBundle = 'extensions/drm-harness/resources/claude-customizations'
    $codexBundle = 'extensions/drm-harness/resources/codex-and-agents-customizations'
    $gateStem = 'enforce-orchestration-preimplementation-gate'
    $script:ManifestRow = @(
        @{ Surface = 'Claude'; Bundle = $claudeBundle; Entry = ".claude/hooks/$gateStem-foreign.ps1" }
        @{ Surface = 'Codex'; Bundle = $codexBundle; Entry = ".codex/hooks/$gateStem-foreign.ps1" }
    )
    $script:RootRow = @(
        @{ Root = '.claude/hooks' }
        @{ Root = '.codex/hooks' }
        @{ Root = "$claudeBundle/.claude/hooks" }
        @{ Root = "$codexBundle/.codex/hooks" }
    )
    $script:BundleRow = @(foreach ($file in "$gateStem.ps1", "$gateStem-epic-scope.ps1") {
            @{ Surface = 'Claude'; File = $file; Root = '.claude/hooks'; BundleRoot = "$claudeBundle/.claude/hooks" }
            @{ Surface = 'Codex'; File = $file; Root = '.codex/hooks'; BundleRoot = "$codexBundle/.codex/hooks" }
        })
}

Describe 'preimplementation gate foreign-repository sibling surface parity (issue #1292)' {
    BeforeAll {
        $script:RepoRoot = (Resolve-Path "$PSScriptRoot/../../..").Path
        $script:GateStem = 'enforce-orchestration-preimplementation-gate'
        $script:SiblingName = "$($script:GateStem)-foreign.ps1"

        function Get-RepositoryFilePath {
            # Join a repository-relative forward-slash path to the repository root one segment at a time.
            param([Parameter(Mandatory)][string] $RelativePath)
            $path = $script:RepoRoot
            foreach ($segment in $RelativePath.Split('/')) { $path = Join-Path $path $segment }
            return $path
        }
    }

    It 'keeps the four copies of the foreign-repository sibling byte-identical and at most 500 lines' -ForEach @(
        @{ Roots = $script:RootRow.Root }
    ) {
        # Act
        $paths = @(foreach ($root in $Roots) { Join-Path (Get-RepositoryFilePath -RelativePath $root) $script:SiblingName })
        $hashes = @(foreach ($path in $paths) { (Get-FileHash -LiteralPath $path -Algorithm SHA256).Hash })

        # Assert
        $hashes.Count | Should -Be 4
        @($hashes | Sort-Object -Unique).Count | Should -Be 1 -Because "the four copies must not drift: $($paths -join ', ')"
        foreach ($path in $paths) { @(Get-Content -LiteralPath $path).Count | Should -BeLessOrEqual 500 -Because $path }
    }

    It 'lists <Entry> in the <Surface> core.json pack manifest' -ForEach $script:ManifestRow {
        # Act
        $manifest = Get-Content -Raw -LiteralPath (Get-RepositoryFilePath -RelativePath "$Bundle/pack-manifests/core.json") | ConvertFrom-Json

        # Assert
        @($manifest.paths | Where-Object { $_ -ceq $Entry }).Count | Should -Be 1
    }

    It 'dot-sources the foreign-repository sibling in the guarded form in the -epic-scope copy under <Root>' -ForEach $script:RootRow {
        # Arrange
        $expected = "try { . (Join-Path `$PSScriptRoot '$($script:SiblingName)') } catch { Add-HookDependencyFailure -Name '$($script:SiblingName)' -ErrorRecord `$_ }"

        # Act
        $lines = @(Get-Content -LiteralPath (Join-Path (Get-RepositoryFilePath -RelativePath $Root) "$($script:GateStem)-epic-scope.ps1"))

        # Assert
        @($lines | Where-Object { $_ -ceq $expected }).Count | Should -Be 1
    }

    It 'keeps the <Surface> <File> byte-identical to its bundle copy' -ForEach $script:BundleRow {
        # Act
        $source = (Get-FileHash -LiteralPath (Join-Path (Get-RepositoryFilePath -RelativePath $Root) $File) -Algorithm SHA256).Hash
        $bundle = (Get-FileHash -LiteralPath (Join-Path (Get-RepositoryFilePath -RelativePath $BundleRoot) $File) -Algorithm SHA256).Hash

        # Assert
        $bundle | Should -Be $source
    }
}
