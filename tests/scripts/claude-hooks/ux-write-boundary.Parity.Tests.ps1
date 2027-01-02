#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }

<#
.SYNOPSIS
    Parity contracts of the UX write boundary twins, the pack manifests, and the brief (issue #1327).

.DESCRIPTION
    Hashes and reads committed files only, located from $PSScriptRoot; no hook is loaded. The rows
    cover the hash identity and line bound of ux-write-boundary-policy.ps1,
    ux-write-boundary-command.ps1, ux-write-boundary-command-scan.ps1,
    ux-write-boundary-command-structure.ps1, and ux-write-boundary-command-words.ps1 across both hook
    trees and both bundle hook folders, the core.json
    listing of every new hook, library module, and skill path, and the capture, boundary, and
    typed-invocation statements of the four brief copies (AC-41, AC-47, AC-49). No row writes a file
    or starts a process.
#>

BeforeDiscovery {
    $script:Twin = @(
        @{ Twin = 'ux-write-boundary-policy.ps1' }
        @{ Twin = 'ux-write-boundary-command.ps1' }
        @{ Twin = 'ux-write-boundary-command-scan.ps1' }
        @{ Twin = 'ux-write-boundary-command-structure.ps1' }
        @{ Twin = 'ux-write-boundary-command-words.ps1' }
    )
    $claudeManifest = 'extensions/drm-harness/resources/claude-customizations/pack-manifests/core.json'
    $codexManifest = 'extensions/drm-harness/resources/codex-and-agents-customizations/pack-manifests/core.json'
    $script:ManifestRow = @(
        foreach ($leaf in 'record-ux-approval.ps1', 'ux-write-boundary-policy.ps1', 'ux-write-boundary-command.ps1', 'ux-write-boundary-command-scan.ps1', 'ux-write-boundary-command-structure.ps1', 'ux-write-boundary-command-words.ps1', 'enforce-ux-write-boundary.ps1', 'enforce-ux-approve-typed-invocation.ps1') { @{ Path = ".claude/hooks/$leaf"; Manifest = $claudeManifest } }
        foreach ($leaf in 'UxApprovalReceipt.psm1', 'UxApprovalReceiptLookup.psm1') { @{ Path = ".claude/lib/ux-approval/$leaf"; Manifest = $claudeManifest } }
        @{ Path = '.claude/skills/ux-approve/SKILL.md'; Manifest = $claudeManifest }
        foreach ($leaf in 'record-ux-approval.ps1', 'ux-write-boundary-policy.ps1', 'ux-write-boundary-command.ps1', 'ux-write-boundary-command-scan.ps1', 'ux-write-boundary-command-structure.ps1', 'ux-write-boundary-command-words.ps1', 'enforce-ux-write-boundary.ps1') { @{ Path = ".codex/hooks/$leaf"; Manifest = $codexManifest } }
        foreach ($leaf in 'UxApprovalReceipt.psm1', 'UxApprovalReceiptLookup.psm1') { @{ Path = ".codex/lib/ux-approval/$leaf"; Manifest = $codexManifest } }
        @{ Path = '.agents/skills/ux-approve/SKILL.md'; Manifest = $codexManifest }
    )
    $line = @(
        @{ Line = 'the capture hook file name'; Token = 'record-ux-approval.ps1' }
        @{ Line = 'the Claude capture event'; Token = 'on Claude the accepted capture event is UserPromptExpansion' }
        @{ Line = 'the Codex capture event'; Token = 'on Codex the accepted capture event is UserPromptSubmit' }
        @{ Line = 'the handler-side check on Claude'; Token = 'the Claude capture hook checks expansion_type and command_name in the handler' }
        @{ Line = 'that the receipt store is outside the workspace'; Token = 'the receipt store is outside the workspace' }
        @{ Line = 'that the capture hooks never block'; Token = 'the capture hooks never block' }
        @{ Line = 'the boundary hook file name'; Token = 'enforce-ux-write-boundary.ps1' }
        @{ Line = 'the scan file name'; Token = 'ux-write-boundary-command-scan.ps1' }
        @{ Line = 'the structure file name'; Token = 'ux-write-boundary-command-structure.ps1' }
        @{ Line = 'the words file name'; Token = 'ux-write-boundary-command-words.ps1' }
        @{ Line = 'that the boundary hook is inert without ux-state.json'; Token = 'the boundary hook is inert without ux-state.json' }
        @{ Line = 'the boundary deny prefix'; Token = 'UX_WRITE_BOUNDARY_BLOCKED:' }
        @{ Line = 'the typed-invocation hook file name'; Token = 'enforce-ux-approve-typed-invocation.ps1' }
        @{ Line = 'the Skill group'; Token = 'a group with matcher Skill' }
        @{ Line = 'that the dispatcher matcher admits Skill'; Token = 'the dispatcher matcher admits Skill' }
        @{ Line = 'the typed-invocation deny prefix'; Token = 'UX_APPROVE_MODEL_INVOCATION_BLOCKED:' }
        @{ Line = 'that the typed-invocation hook is Claude only'; Token = 'the typed-invocation hook is Claude only' }
        @{ Line = 'the twin parity suite line'; Token = 'tests/scripts/claude-hooks/ux-write-boundary.Parity.Tests.ps1' }
        @{ Line = 'the registration suite line'; Token = 'tests/scripts/claude-hooks/ux-hooks.Registration.Tests.ps1' }
        @{ Line = 'the skill contract suite line'; Token = 'tests/scripts/claude-runtime/ux-approve-skill-contract.Tests.ps1' }
    )
    $brief = @(
        @{ Copy = 'the brief source'; Path = '.agents/skills/execution-environment/SKILL.md' }
        @{ Copy = 'the Codex bundle brief copy'; Path = 'extensions/drm-harness/resources/codex-and-agents-customizations/.agents/skills/execution-environment/SKILL.md' }
        @{ Copy = 'the Claude brief copy'; Path = '.claude/skills/execution-environment/SKILL.md' }
        @{ Copy = 'the Claude bundle brief copy'; Path = 'extensions/drm-harness/resources/claude-customizations/.claude/skills/execution-environment/SKILL.md' }
    )
    $script:BriefRow = @(foreach ($copy in $brief) { foreach ($item in $line) { @{ Line = $item.Line; Token = $item.Token; Copy = $copy.Copy; Path = $copy.Path } } })
}

BeforeAll {
    $script:RepoRoot = (Resolve-Path "$PSScriptRoot/../../..").Path
    $script:HookRootPaths = @(
        '.claude/hooks'
        '.codex/hooks'
        'extensions/drm-harness/resources/claude-customizations/.claude/hooks'
        'extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks'
    )

    function Get-UxBoundaryParityText {
        # Read one committed file as text.
        param([Parameter(Mandatory)] [string] $RelativePath)
        return [string](Get-Content -Raw -LiteralPath (Join-Path $script:RepoRoot $RelativePath))
    }

    function Test-UxBoundaryParityIdentical {
        # True when every text has the SHA-256 hash of the first one.
        param([Parameter(Mandatory)] [string[]] $Text)
        $hashes = @($Text | ForEach-Object {
                $bytes = [System.Text.Encoding]::UTF8.GetBytes($_)
                [System.Convert]::ToHexString([System.Security.Cryptography.SHA256]::HashData($bytes))
            })
        return @($hashes | Select-Object -Unique).Count -eq 1
    }
}

Describe 'UX write boundary parity contracts (issue #1327)' {
    It 'AC-41 has one hash for <Twin> in every location' -ForEach $script:Twin {
        $hashes = @($script:HookRootPaths | ForEach-Object { (Get-FileHash -LiteralPath (Join-Path $script:RepoRoot "$_/$Twin") -Algorithm SHA256).Hash })
        $texts = @($script:HookRootPaths | ForEach-Object { Get-UxBoundaryParityText -RelativePath "$_/$Twin" })

        $hashes.Count | Should -Be 4
        @($hashes | Select-Object -Unique).Count | Should -Be 1 -Because "every copy of $Twin has the hash of .claude/hooks/$Twin"
        Test-UxBoundaryParityIdentical -Text $texts | Should -BeTrue
    }

    It 'AC-41 fails for a mutated copy' {
        # Fixture: an in-memory copy with one appended character.
        $source = Get-UxBoundaryParityText -RelativePath '.claude/hooks/ux-write-boundary-policy.ps1'
        $mutated = $source + ' '

        Test-UxBoundaryParityIdentical -Text @($source, $source, $source, $source) | Should -BeTrue
        Test-UxBoundaryParityIdentical -Text @($source, $source, $mutated, $source) | Should -BeFalse
    }

    It 'keeps <Twin> below 500 lines' -ForEach $script:Twin {
        foreach ($root in $script:HookRootPaths) {
            @(Get-Content -LiteralPath (Join-Path $script:RepoRoot "$root/$Twin")).Count | Should -BeLessThan 500 -Because "$root/$Twin stays below 500 lines"
        }
    }

    It 'lists <Path> in <Manifest>' -ForEach $script:ManifestRow {
        $paths = @((Get-UxBoundaryParityText -RelativePath $Manifest | ConvertFrom-Json).paths)

        @($paths | Where-Object { $_ -ceq $Path }).Count | Should -Be 1 -Because "$Manifest lists $Path once"
    }

    It 'lists the typed-invocation hook in the Claude manifest only' {
        $paths = @((Get-UxBoundaryParityText -RelativePath 'extensions/drm-harness/resources/codex-and-agents-customizations/pack-manifests/core.json' | ConvertFrom-Json).paths)

        @($paths | Where-Object { $_ -clike '*enforce-ux-approve-typed-invocation*' }).Count | Should -Be 0 -Because 'the Codex manifest lists no typed-invocation hook'
    }

    It 'states <Line> in brief copy <Copy>' -ForEach $script:BriefRow {
        $text = ((Get-UxBoundaryParityText -RelativePath $Path) -replace '`', '') -replace '\s+', ' '

        ($text.IndexOf($Token, [System.StringComparison]::OrdinalIgnoreCase) -ge 0) | Should -BeTrue -Because "$Path must state: $Token"
    }
}
