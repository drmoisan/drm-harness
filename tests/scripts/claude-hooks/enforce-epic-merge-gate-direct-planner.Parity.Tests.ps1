#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }

<#
.SYNOPSIS
    Parity and seam contract of enforce-epic-merge-gate-direct-planner.ps1 (issue #1331).

.DESCRIPTION
    Pins byte identity of the helper and the direct-merge leg in the four hook folders, both pack
    manifest entries, one guarded dot-source per gate after the leg line, the planner reader of the
    Codex entry point, the 700-line bounds, the seam rules, and the residual risks in the header. No
    row writes a file or starts a process.
#>

BeforeAll {
    # The suite names the merge gates by file only and loads no hook; the baseline seam mocks keep
    # the epic-state isolation guard satisfied for the read seams those names bring into scope.
    . (Join-Path $PSScriptRoot 'EpicStateIsolation.Baseline.Helpers.ps1')
    Register-EpicStateBaselineMock -Seam 'Get-WorktreeItemCheckpointText', 'Get-WorktreeItemLiveRoot', 'Get-WorktreeRunCheckpointText' -Surface 'Claude'
    if (Get-Command Get-ChildOrchestratorCheckpointContent -ErrorAction SilentlyContinue) { Register-EpicStateBaselineMock -Seam 'Get-ChildOrchestratorCheckpointContent' -Surface 'Codex' }
    if (Get-Command Get-EpicOrchestratorCheckpointContent -ErrorAction SilentlyContinue) { Register-EpicStateBaselineMock -Seam 'Get-EpicOrchestratorCheckpointContent' -Surface 'Codex' }
    if (Get-Command Get-ParallelOrchestratorCheckpointContent -ErrorAction SilentlyContinue) { Register-EpicStateBaselineMock -Seam 'Get-ParallelOrchestratorCheckpointContent' -Surface 'Codex' }
    $script:RepoRoot = (Resolve-Path "$PSScriptRoot/../../..").Path
    $script:ClaudeBundle = 'extensions/drm-harness/resources/claude-customizations'
    $script:CodexBundle = 'extensions/drm-harness/resources/codex-and-agents-customizations'
    $script:LegLeaf = 'enforce-epic-merge-gate-direct.ps1'
    $script:HelperLeaf = 'enforce-epic-merge-gate-direct-planner.ps1'

    function Get-PlannerParityText {
        # Read one repository file as text.
        param([Parameter(Mandatory)][string] $RelativePath)
        return [string](Get-Content -Raw -LiteralPath (Join-Path $script:RepoRoot $RelativePath))
    }

    function Get-PlannerParityScriptLiteral {
        # Return the quoted literals of a script that name a script or module file.
        param([Parameter(Mandatory)][string] $Text)
        $tokens = $null
        $errors = $null
        $null = [System.Management.Automation.Language.Parser]::ParseInput($Text, [ref] $tokens, [ref] $errors)
        return @($tokens | Where-Object { $_.Kind -in @('StringLiteral', 'StringExpandable', 'HereStringLiteral', 'HereStringExpandable') } | ForEach-Object { $_.Value } | Where-Object { $_ -match '\.psm?1$' })
    }
}

AfterAll {
    foreach ($name in 'Get-PlannerParityText', 'Get-PlannerParityScriptLiteral') { Remove-Item -LiteralPath "Function:\$name" -ErrorAction SilentlyContinue }
}

Describe 'planning fan-in helper parity and seam contracts (#1331)' {
    It 'baseline mock interception probe' { Invoke-EpicStateInterceptionProbe -Surface 'Claude' -Seam 'Get-WorktreeItemCheckpointText', 'Get-WorktreeItemLiveRoot', 'Get-WorktreeRunCheckpointText' }

    It 'keeps the four copies of the helper and the leg byte-identical' {
        foreach ($leaf in @($script:HelperLeaf, $script:LegLeaf)) {
            # Arrange
            $paths = @(".claude/hooks/$leaf", ".codex/hooks/$leaf", "$($script:ClaudeBundle)/.claude/hooks/$leaf", "$($script:CodexBundle)/.codex/hooks/$leaf")

            # Act
            $hashes = @($paths | ForEach-Object { (Get-FileHash -LiteralPath (Join-Path $script:RepoRoot $_) -Algorithm SHA256).Hash } | Select-Object -Unique)

            # Assert
            $hashes.Count | Should -Be 1 -Because "the four copies of $leaf are byte-identical"
        }
    }

    It 'lists the helper in both core pack manifests' {
        foreach ($row in @(@($script:ClaudeBundle, '.claude/hooks'), @($script:CodexBundle, '.codex/hooks'))) {
            # Arrange
            $paths = @((Get-PlannerParityText -RelativePath "$($row[0])/pack-manifests/core.json" | ConvertFrom-Json).paths)

            # Act
            $leg = [Array]::IndexOf($paths, "$($row[1])/$($script:LegLeaf)")
            $helper = [Array]::IndexOf($paths, "$($row[1])/$($script:HelperLeaf)")

            # Assert
            $leg | Should -BeGreaterOrEqual 0 -Because "$($row[0]) lists the leg"
            $helper | Should -Be ($leg + 1) -Because "$($row[0]) lists the helper directly after the leg"
        }
    }

    It 'dot-sources the helper once, guarded, after the leg' {
        foreach ($path in @('.claude/hooks', '.codex/hooks', "$($script:ClaudeBundle)/.claude/hooks", "$($script:CodexBundle)/.codex/hooks")) {
            # Arrange
            $lines = @((Get-PlannerParityText -RelativePath "$path/enforce-epic-merge-gate.ps1") -split "`r?`n")
            $leg, $helper = @($script:LegLeaf, $script:HelperLeaf) | ForEach-Object { "try { . (Join-Path `$PSScriptRoot '$_') } catch { Add-HookDependencyFailure -Name '$_' -ErrorRecord `$_ }" }

            # Act
            $index = [Array]::IndexOf($lines, $helper)
            $mentions = @($lines | Where-Object { $_.Contains($script:HelperLeaf) })

            # Assert
            $index | Should -BeGreaterThan 0 -Because "$path loads the helper through the dependency guard"
            $lines[$index - 1] | Should -BeExactly $leg -Because "$path loads the leg first"
            $mentions.Count | Should -Be 1 -Because "$path names the helper file only in that line"
        }
    }

    It 'passes the planner reader from the Codex entry point' {
        foreach ($path in @('.codex/hooks', "$($script:CodexBundle)/.codex/hooks")) {
            # Arrange
            $lines = @((Get-PlannerParityText -RelativePath "$path/enforce-epic-merge-gate.ps1") -split "`r?`n" | ForEach-Object { $_.Trim() })

            # Act
            $epic = @($lines | Where-Object { $_.StartsWith('$readEpic = ', [System.StringComparison]::Ordinal) })
            $planner = @($lines | Where-Object { $_.StartsWith('$readPlanner = ', [System.StringComparison]::Ordinal) })
            $calls = @($lines | Where-Object { $_.StartsWith('$decision = Invoke-CodexEpicMergeDecision ', [System.StringComparison]::Ordinal) })

            # Assert
            $planner.Count | Should -Be 1
            $planner[0] | Should -BeExactly $epic[0].Replace('$readEpic', '$readPlanner').Replace('epic-orchestrator-state.json', 'epic-planner-state.json')
            $calls.Count | Should -Be 1
            $calls[0].Contains(' -ReadPlannerCheckpointText $readPlanner') | Should -BeTrue -Because "$path passes the planner reader"
        }
    }

    It 'meets the seam and size rules' {
        # Arrange
        $helper = Get-PlannerParityText -RelativePath ".claude/hooks/$($script:HelperLeaf)"
        $leg = Get-PlannerParityText -RelativePath ".claude/hooks/$($script:LegLeaf)"

        # Act and Assert
        foreach ($text in @($helper, $leg)) { @($text.TrimEnd("`n").Split("`n")).Count | Should -BeLessThan 700 }
        foreach ($token in @('Get-Content', 'ReadAllText', 'ReadAllLines', 'OpenRead', 'artifacts/', 'Invoke-DocsOnlyGhExe', "'fetch'")) {
            $helper.IndexOf($token, [System.StringComparison]::OrdinalIgnoreCase) | Should -Be -1 -Because "the helper does not contain $token"
        }
        Get-PlannerParityScriptLiteral -Text $helper | Should -BeNullOrEmpty -Because 'the helper names no script or module file'
    }

    It 'reads properties only through its own ordinal lookup' {
        # Arrange
        $text = Get-PlannerParityText -RelativePath ".claude/hooks/$($script:HelperLeaf)"
        $tree = [System.Management.Automation.Language.Parser]::ParseInput($text, [ref] $null, [ref] $null)

        # Act
        $calls = @($tree.FindAll({ param($Node) $Node -is [System.Management.Automation.Language.CommandAst] }, $true) | ForEach-Object { $_.GetCommandName() })

        # Assert
        @($calls | Where-Object { $_ -eq 'Get-EpicMergeGateChildCiOrdinalProperty' }).Count | Should -Be 0 -Because 'the shared lookup ignores invisible characters in names'
        @($calls | Where-Object { $_ -ceq 'Get-EpicMergeGateDirectPlannerProperty' }).Count | Should -BeGreaterThan 0
    }

    It 'flags a quoted script name in in-memory text (negative case)' {
        @(Get-PlannerParityScriptLiteral -Text "`$x = 'other.ps1'").Count | Should -Be 1
    }

    It 'states each residual risk in the helper header' {
        # Arrange
        $text = Get-PlannerParityText -RelativePath ".claude/hooks/$($script:HelperLeaf)"
        $header = $text.Substring(0, $text.IndexOf('#>', [System.StringComparison]::Ordinal)) -replace '\s+', ' '
        $risks = @(
            '1. This is a policy-level control, not a security control: the planner writes its own record, and any writer in the session can author one.'
            '2. The leg does not fetch, so a remote-tracking ref can be stale; head_sha still pins the commit.'
            '3. HEAD, the refs, or the checkpoint can change between the hook and the merge.'
            '4. K8 examines the net change: a commit that adds a file and a later commit that removes it are not listed, although the merged tree is unaffected.'
            '5. branch.<name>.mergeOptions and directory-rename settings can alter the real merge.'
        )

        # Act
        $missing = @($risks | Where-Object { -not $header.Contains($_) })
        $removed = @('A cd in an earlier call', 'zero-length', 'replaced by a link', 'git merges in the link target' | Where-Object { $header.Contains($_) })

        # Assert
        $missing | Should -BeNullOrEmpty
        $removed | Should -BeNullOrEmpty -Because 'the helper now denies these cases'
    }
}
