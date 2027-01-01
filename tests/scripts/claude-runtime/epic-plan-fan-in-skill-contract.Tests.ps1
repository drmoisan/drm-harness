#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }

<#
.SYNOPSIS
    Wording contract of the planning fan-in procedure (issue #1331).

.DESCRIPTION
    Reads the epic-plan skill in both dialects and both bundle copies. Each section is taken by its
    heading, its white space is collapsed, and ordered text is checked by position. The suite reads
    files only.
#>

BeforeDiscovery {
    $claudeBundle = 'extensions/drm-harness/resources/claude-customizations/'
    $codexBundle = 'extensions/drm-harness/resources/codex-and-agents-customizations/'
    $script:FanInFiles = @(
        @{ File = '.claude/skills/epic-plan/SKILL.md'; Heading = '## Fan-In to the Integration Branch'; Codex = $false }
        @{ File = "$($claudeBundle).claude/skills/epic-plan/SKILL.md"; Heading = '## Fan-In to the Integration Branch'; Codex = $false }
        @{ File = '.agents/skills/epic-plan/SKILL.md'; Heading = '## Fan-In'; Codex = $true }
        @{ File = "$($codexBundle).agents/skills/epic-plan/SKILL.md"; Heading = '## Fan-In'; Codex = $true }
    )
    $script:BriefFiles = @(
        @{ File = '.claude/skills/execution-environment/SKILL.md' }
        @{ File = "$($claudeBundle).claude/skills/execution-environment/SKILL.md" }
        @{ File = '.agents/skills/execution-environment/SKILL.md' }
        @{ File = "$($codexBundle).agents/skills/execution-environment/SKILL.md" }
    )
}

BeforeAll {
    $script:RepoRoot = (Resolve-Path "$PSScriptRoot/../../..").Path
    $script:RecordText = 'Before the merge, record in the planner checkpoint'
    $script:MergeText = 'Run exactly `git -C <absolute integration worktree> merge --no-ff --no-edit <full head sha>` as the only command of its own call.'

    function Get-FanInSection {
        # Return one section of a skill file with its white space collapsed.
        param([Parameter(Mandatory)][string] $File, [Parameter(Mandatory)][string] $Heading)
        $text = (Get-Content -Raw -LiteralPath (Join-Path $script:RepoRoot $File)) -replace "`r`n", "`n"
        $match = [regex]::Match($text, "(?ms)^$([regex]::Escape($Heading))\n(?<body>.*?)(?=^## |\z)")
        if (-not $match.Success) { throw "$File has no section $Heading." }
        return ($match.Groups['body'].Value -replace '\s+', ' ')
    }

    function Test-FanInOrder {
        # True when every text occurs and each one starts after the one before it.
        param([Parameter(Mandatory)][string] $Section, [Parameter(Mandatory)][string[]] $Text)
        $position = -1
        foreach ($item in $Text) {
            $next = $Section.IndexOf($item, $position + 1, [System.StringComparison]::Ordinal)
            if ($next -lt 0) { return $false }
            $position = $next
        }
        return $true
    }
}

AfterAll {
    foreach ($name in 'Get-FanInSection', 'Test-FanInOrder') { Remove-Item -LiteralPath "Function:\$name" -ErrorAction SilentlyContinue }
}

Describe 'epic-plan fan-in procedure in <File> (issue #1331)' -ForEach $script:FanInFiles {
    BeforeAll { $script:Section = Get-FanInSection -File $File -Heading $Heading }

    It 'STEP-PUSH-FETCH pushes and fetches before recording' {
        Test-FanInOrder -Section $script:Section -Text @('1. Push the child branch and run `git fetch origin`, so that `refs/remotes/origin/<child branch>` is the preflight-cleared commit.', "2. $($script:RecordText)") | Should -BeTrue
    }

    It 'STEP-RECORD-BEFORE-MERGE records both entries, with head_sha, before the merge' {
        Test-FanInOrder -Section $script:Section -Text @("2. $($script:RecordText)", '`planner_worktrees` entry', '`features[]` fields', '`head_sha`', "3. $($script:MergeText)") | Should -BeTrue
    }

    It 'STEP-RECORD-BEFORE-MERGE fails a text that records head_sha after the merge (negative case)' {
        # Arrange
        $changed = $script:Section.Replace('`head_sha`', '`other`').Replace($script:MergeText, "$($script:MergeText) Then record ``head_sha``.")

        # Act and Assert
        $changed.Contains('Then record `head_sha`.') | Should -BeTrue
        Test-FanInOrder -Section $changed -Text @($script:RecordText, '`head_sha`', $script:MergeText) | Should -BeFalse
    }

    It 'STEP-RECORD-FIELDS states each recorded field' {
        foreach ($text in @('(`branch`, `purpose: "preparation"`, `preparation_status: "prepared"`, `feature_folder`)', 'the same `feature_folder` with no trailing slash', '`preflight_status: "PREFLIGHT: ALL CLEAR"`', '`plan_path`',
                '`head_sha`, the full lowercase object id of the pushed, preflight-cleared preparation commit.')) {
            $script:Section.Contains($text) | Should -BeTrue -Because "$File states $text"
        }
        foreach ($text in @('`research_path`', '`preflight_evidence_path`', '`wave.<wave_id>.status.json`')) {
            $script:Section.Contains($text) | Should -Be $Codex -Because "only the Codex dialect records $text"
        }
    }

    It 'STEP-CANONICAL-COMMAND gives the one admitted command and the denied forms' {
        $script:Section.Contains("3. $($script:MergeText) The merge gate denies a branch name, a short id, a chained command, or a second child in the same command.") | Should -BeTrue
        [regex]::Matches($script:Section, 'merge --no-ff').Count | Should -Be 1
    }

    It 'STEP-BACKFILL backfills the manifest and then removes the worktree' {
        $manifest = if ($Codex) { '4. Backfill `issue_num` and `feature_folder` in `epic.md`.' } else { '4. Back-fill the child''s `issue_num` (and resolved `feature_folder`) into the epic manifest.' }
        $remove = if ($Codex) { 'Then remove the worktree' } else { 'Then remove the child worktree' }
        Test-FanInOrder -Section $script:Section -Text @($script:MergeText, $manifest, $remove, '`## Preparation Worktree Records`') | Should -BeTrue
    }

    It 'RULE-RECLEARANCE requires a new clearance and head_sha after a later commit' {
        $script:Section.Contains('A commit pushed to the child branch after clearance requires a new preflight clearance and a new `head_sha` before the merge.') | Should -BeTrue
    }

    It 'RULE-DENIAL-HALTS records a denial, halts, and never writes an execution checkpoint' {
        $script:Section.Contains('Record a merge-gate denial in the checkpoint and halt fan-in. Never write an execution checkpoint (`epic-orchestrator-state.json`) to pass the gate.') | Should -BeTrue
    }

    It 'RULE-CONFLICT-HALTS treats a conflict as a decomposition defect' {
        $conflict = if ($Codex) { 'Treat any other conflict as a decomposition defect: abort fan-in, record blocked state, and do not resolve the conflict ad hoc.' } else { 'conflicts indicate a decomposition defect; on conflict, halt fan-in and record blocked state rather than resolving ad hoc.' }
        Test-FanInOrder -Section $script:Section -Text @($script:MergeText, $conflict) | Should -BeTrue
    }

    It 'RECORDS-BEFORE-MERGE states when the worktree entry is recorded' {
        $records = Get-FanInSection -File $File -Heading '## Preparation Worktree Records'
        Test-FanInOrder -Section $records -Text @('append a `planner_worktrees` entry', 'Record the entry before the fan-in merge', 'After the branch is merged into the integration branch') | Should -BeTrue
    }
}

Describe 'planner exception of the fast-mode brief in <File> (issue #1331)' -ForEach $script:BriefFiles {
    It 'BRIEF-PLANNER-EXCEPTION follows the kept fast-mode sentence in the hook bullet' {
        # Arrange
        $lines = @(Get-Content -LiteralPath (Join-Path $script:RepoRoot $File) | Where-Object { $_.StartsWith('- Fast mode (#1246): `.claude/hooks/enforce-epic-merge-gate-direct.ps1`', [System.StringComparison]::Ordinal) })
        $kept = 'and allows it only when the epic checkpoint records `fast_mode` true and `child_ci` `integration_only`, the child checkpoint records the fast-mode child state, the pushed head is the reviewed head, and the committed local final-QC evidence holds at that head.'
        $exception = 'One exception applies during planning (#1331): when no epic checkpoint names the integration branch, `enforce-epic-merge-gate-direct-planner.ps1` admits a fan-in merge of a pushed, preflight-cleared preparation commit whose `head_sha` is recorded in `epic-planner-state.json` and whose changes stay inside the child''s feature folder, the potential folders, and `.claude/agent-memory/`.'

        # Act and Assert
        $lines.Count | Should -Be 1
        $lines[0].Contains("$kept $exception") | Should -BeTrue -Because "$File states the exception directly after the kept sentence"
    }

    It 'BRIEF-PLANNER-EXCEPTION names the planner suites in the contract-test list' {
        # Arrange
        $lines = @(Get-Content -LiteralPath (Join-Path $script:RepoRoot $File) | Where-Object { $_.StartsWith('- Fast mode (#1246): `tests/scripts/claude-runtime/fast-mode-skill-contract.Tests.ps1`', [System.StringComparison]::Ordinal) })

        # Act and Assert
        $lines.Count | Should -Be 1
        foreach ($suite in @('tests/scripts/claude-hooks/enforce-epic-merge-gate-direct-planner.Parity.Tests.ps1', 'tests/scripts/claude-runtime/epic-plan-fan-in-skill-contract.Tests.ps1')) { $lines[0].Contains($suite) | Should -BeTrue -Because "$File names $suite" }
    }
}
