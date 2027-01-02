#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }

<#
.SYNOPSIS
    Parity contracts of the UX record path leg of the preimplementation gates (issue #1327, DD-15).

.DESCRIPTION
    Hashes and reads committed files only, located from $PSScriptRoot; no hook is loaded. The rows
    cover the byte identity and size of the four copies of
    enforce-orchestration-preimplementation-gate-ux-records.ps1, its listing in both core.json pack
    manifests, the guarded dot-source line in each gate copy, the equality of each gate with its
    bundle copy, the gate size bound, the files that name the helper, the statements of the helper
    help block, and the statements of the four brief copies. No row writes a file or starts a
    process.
#>

BeforeDiscovery {
    $script:HookRoots = @(
        @{ Root = '.claude/hooks' }
        @{ Root = '.codex/hooks' }
        @{ Root = 'extensions/drm-harness/resources/claude-customizations/.claude/hooks' }
        @{ Root = 'extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks' }
    )
    $statement = @(
        @{ Statement = 'the profile selection path form'; Token = '.dev/ux/application-profile.json' }
        @{ Statement = 'the approval record path form'; Token = '.dev/ux/<workflow-slug>/approvals/<gate>-<sequence>.json' }
        @{ Statement = 'the approval manifest path form'; Token = '.dev/ux/<workflow-slug>/approvals/<gate>-<sequence>.manifest.json' }
        @{ Statement = 'the handoff input path form'; Token = '.dev/ux/<workflow-slug>/handoff/handoff-input.json' }
        @{ Statement = 'that a .. segment is never exempt'; Token = 'a .. segment is never exempt' }
        @{ Statement = 'that the exemption gives no approval authority'; Token = 'the exemption gives no approval authority' }
        @{ Statement = 'that git add and git commit are not exempted'; Token = 'git add and git commit are not exempted' }
    )
    $briefOnly = @(
        @{ Statement = 'the helper file name'; Token = 'enforce-orchestration-preimplementation-gate-ux-records.ps1' }
        @{ Statement = 'the helper parity suite line'; Token = 'tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-ux-records.Parity.Tests.ps1' }
        @{ Statement = 'the Claude gate suite line'; Token = 'tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-ux-records.Tests.ps1' }
        @{ Statement = 'the Codex gate suite line'; Token = 'tests/scripts/codex-hooks/enforce-orchestration-preimplementation-gate-ux-records.Tests.ps1' }
    )
    $brief = @(
        @{ Copy = 'the brief source'; Path = '.agents/skills/execution-environment/SKILL.md' }
        @{ Copy = 'the Codex bundle brief copy'; Path = 'extensions/drm-harness/resources/codex-and-agents-customizations/.agents/skills/execution-environment/SKILL.md' }
        @{ Copy = 'the Claude brief copy'; Path = '.claude/skills/execution-environment/SKILL.md' }
        @{ Copy = 'the Claude bundle brief copy'; Path = 'extensions/drm-harness/resources/claude-customizations/.claude/skills/execution-environment/SKILL.md' }
    )
    $script:HelpRow = $statement
    # Issue #1391: the skills state the admitted write in every copy.
    $script:SkillRow = @(foreach ($root in '.agents/skills', '.claude/skills', 'extensions/drm-harness/resources/claude-customizations/.claude/skills', 'extensions/drm-harness/resources/codex-and-agents-customizations/.agents/skills') {
            @{ Label = 'Denied write'; Path = "$root/ux-implementation-handoff/SKILL.md" }
            @{ Label = 'Preview and production code'; Path = "$root/ux-orchestrate/SKILL.md" }
        })
    $script:BriefRow = @(foreach ($copy in $brief) { foreach ($item in ($statement + $briefOnly)) { @{ Statement = $item.Statement; Token = $item.Token; Copy = $copy.Copy; Path = $copy.Path } } })
}

BeforeAll {
    $script:RepoRoot = (Resolve-Path "$PSScriptRoot/../../..").Path
    $script:Leaf = 'enforce-orchestration-preimplementation-gate-ux-records.ps1'
    $script:GateLeaf = 'enforce-orchestration-preimplementation-gate.ps1'
    $script:HookRootPaths = @(
        '.claude/hooks'
        '.codex/hooks'
        'extensions/drm-harness/resources/claude-customizations/.claude/hooks'
        'extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks'
    )

    function Get-UxRecordsParityText {
        # Read one committed file as text.
        param([Parameter(Mandatory)] [string] $RelativePath)
        return [string](Get-Content -Raw -LiteralPath (Join-Path $script:RepoRoot $RelativePath))
    }

    function Get-UxRecordsParityLineCount {
        # Count the lines of one committed file.
        param([Parameter(Mandatory)] [string] $RelativePath)
        return @(Get-Content -LiteralPath (Join-Path $script:RepoRoot $RelativePath)).Count
    }

    function Test-UxRecordsParityIdentical {
        # True when every text has the SHA-256 hash of the first one.
        param([Parameter(Mandatory)] [string[]] $Text)
        $hashes = @($Text | ForEach-Object {
                $bytes = [System.Text.Encoding]::UTF8.GetBytes($_)
                [System.Convert]::ToHexString([System.Security.Cryptography.SHA256]::HashData($bytes))
            })
        return @($hashes | Select-Object -Unique).Count -eq 1
    }

    function Get-UxRecordsParityCollapsedText {
        # Text with backticks removed and whitespace runs collapsed; the help block only for a script.
        param([Parameter(Mandatory)] [string] $RelativePath)
        $text = Get-UxRecordsParityText -RelativePath $RelativePath
        if ($RelativePath -match '\.ps1$') { $text = $text.Substring(0, $text.IndexOf('#>', [System.StringComparison]::Ordinal)) }
        return (($text -replace '`', '') -replace '\s+', ' ')
    }

    function Get-UxRecordsParityBullet {
        # The one list item of a document that starts with a label.
        param([Parameter(Mandatory)] [string] $RelativePath, [Parameter(Mandatory)] [string] $Label)
        $bullets = @((Get-UxRecordsParityText -RelativePath $RelativePath) -split '\r?\n' | Where-Object { $_.StartsWith("- ${Label}:", [System.StringComparison]::Ordinal) })
        $bullets.Count | Should -Be 1 -Because "$RelativePath has one $Label item"
        return $bullets[0]
    }
}

Describe 'UX record path leg parity contracts (issue #1327)' {
    It 'keeps the four copies of the ux-records helper byte-identical' {
        $texts = @($script:HookRootPaths | ForEach-Object { Get-UxRecordsParityText -RelativePath "$_/$($script:Leaf)" })

        $texts.Count | Should -Be 4
        Test-UxRecordsParityIdentical -Text $texts | Should -BeTrue -Because "every copy must equal .claude/hooks/$($script:Leaf)"
    }

    It 'fails the comparison for a mutated copy' {
        # Fixture: an in-memory copy with one changed character.
        $source = Get-UxRecordsParityText -RelativePath ".claude/hooks/$($script:Leaf)"
        $mutated = $source.Replace('G[1-4]', 'G[1-5]')

        $mutated | Should -Not -BeExactly $source
        Test-UxRecordsParityIdentical -Text @($source, $source, $mutated, $source) | Should -BeFalse
    }

    It 'keeps the helper at most 500 lines in every location' {
        $lineCounts = @($script:HookRootPaths | ForEach-Object { Get-UxRecordsParityLineCount -RelativePath "$_/$($script:Leaf)" })

        @($lineCounts | Where-Object { $_ -gt 500 }).Count | Should -Be 0 -Because "each copy stays at or below 500 lines ($($lineCounts -join ', '))"
    }

    It 'lists <Entry> in the <Surface> core.json pack manifest' -ForEach @(
        @{ Surface = 'Claude'; Manifest = 'extensions/drm-harness/resources/claude-customizations/pack-manifests/core.json'; Entry = '.claude/hooks/enforce-orchestration-preimplementation-gate-ux-records.ps1' }
        @{ Surface = 'Codex'; Manifest = 'extensions/drm-harness/resources/codex-and-agents-customizations/pack-manifests/core.json'; Entry = '.codex/hooks/enforce-orchestration-preimplementation-gate-ux-records.ps1' }
    ) {
        $paths = @((Get-UxRecordsParityText -RelativePath $Manifest | ConvertFrom-Json).paths)

        @($paths | Where-Object { $_ -ceq $Entry }).Count | Should -Be 1 -Because "$Manifest lists $Entry once"
    }

    It 'dot-sources the ux-records helper in the guarded form in the copy under <Root>' -ForEach $script:HookRoots {
        $guarded = "try { . (Join-Path `$PSScriptRoot '$($script:Leaf)') } catch { Add-HookDependencyFailure -Name '$($script:Leaf)' -ErrorRecord `$_ }"

        $text = Get-UxRecordsParityText -RelativePath "$Root/$($script:GateLeaf)"

        $text.Contains($guarded) | Should -BeTrue -Because 'the helper loads through the dependency guard'
        ([regex]::Matches($text, [regex]::Escape("'$($script:Leaf)')"))).Count | Should -Be 1 -Because 'one dot-source of the helper'
        $text.IndexOf($guarded, [System.StringComparison]::Ordinal) | Should -BeGreaterThan $text.IndexOf("'enforce-orchestration-preimplementation-gate-records.ps1')", [System.StringComparison]::Ordinal) -Because 'the line follows the records leg line'
    }

    It 'keeps the bundle copy of the <Surface> gate equal to its source' -ForEach @(
        @{ Surface = 'Claude'; Source = '.claude/hooks'; Bundle = 'extensions/drm-harness/resources/claude-customizations/.claude/hooks' }
        @{ Surface = 'Codex'; Source = '.codex/hooks'; Bundle = 'extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks' }
    ) {
        $texts = @((Get-UxRecordsParityText -RelativePath "$Source/$($script:GateLeaf)"), (Get-UxRecordsParityText -RelativePath "$Bundle/$($script:GateLeaf)"))

        Test-UxRecordsParityIdentical -Text $texts | Should -BeTrue -Because "the bundle copy of the $Surface gate equals its source"
    }

    It 'keeps the <Surface> gate below 700 lines' -ForEach @(
        @{ Surface = 'Claude'; Source = '.claude/hooks' }
        @{ Surface = 'Codex'; Source = '.codex/hooks' }
    ) {
        Get-UxRecordsParityLineCount -RelativePath "$Source/$($script:GateLeaf)" | Should -BeLessThan 700
    }

    It 'names the helper in the gate files only' {
        $folders = $script:HookRootPaths + @('.claude/lib')
        $allowed = @($script:Leaf, $script:GateLeaf)

        $naming = @(foreach ($folder in $folders) {
                Get-ChildItem -LiteralPath (Join-Path $script:RepoRoot $folder) -Recurse -File | Where-Object {
                    $text = [System.IO.File]::ReadAllText($_.FullName)
                    $text.Contains('enforce-orchestration-preimplementation-gate-ux-records') -or $text.Contains('Test-OrchestrationGateUxRecordPath')
                } | ForEach-Object { [System.IO.Path]::GetRelativePath($script:RepoRoot, $_.FullName) -replace '\\', '/' }
            })

        $naming.Count | Should -Be 8 -Because "the helper and the gate name it in each of the four hook folders ($($naming -join ', '))"
        @($naming | Where-Object { $allowed -cnotcontains (Split-Path $_ -Leaf) }).Count | Should -Be 0 -Because "no other file names the helper ($($naming -join ', '))"
    }

    It 'states <Statement> in the helper help block' -ForEach $script:HelpRow {
        $text = Get-UxRecordsParityCollapsedText -RelativePath ".claude/hooks/$($script:Leaf)"

        ($text.IndexOf($Token, [System.StringComparison]::OrdinalIgnoreCase) -ge 0) | Should -BeTrue -Because "the help block must state: $Token"
    }

    It 'states <Statement> in brief copy <Copy>' -ForEach $script:BriefRow {
        $text = Get-UxRecordsParityCollapsedText -RelativePath $Path

        ($text.IndexOf($Token, [System.StringComparison]::OrdinalIgnoreCase) -ge 0) | Should -BeTrue -Because "$Path must state: $Token"
    }

    It 'states the admitted handoff input write in the <Label> bullet of <Path>' -ForEach $script:SkillRow {
        Get-UxRecordsParityBullet -RelativePath $Path -Label $Label | Should -BeLike '*handoff/handoff-input.json*'
    }

    It 'states that staging stays gated in the docs Handoff input bullet' {
        $bullet = Get-UxRecordsParityBullet -RelativePath 'docs/ux-gated-workflow.md' -Label 'Handoff input'

        foreach ($token in 'handoff-input.json', 'git add', 'git commit') {
            $bullet.Contains($token) | Should -BeTrue -Because "the item must name $token"
        }
    }
}
