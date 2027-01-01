#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }
<#
.SYNOPSIS
    Wording contract for the worktree cleanup steps of the skills, agents, and generated rule (issue #1298).

.DESCRIPTION
    Each row extracts one section, numbered step, or paragraph from a committed Markdown file,
    collapses its whitespace, and checks required or prohibited tokens, so a reflowed line still
    matches. The files are read in place; no file is written and no process starts.
#>

BeforeAll {
    $script:RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot '../../..')).Path
    $script:Helper = 'Invoke-AgentWorktreeUnlock.ps1'
    $script:Removal = '`git -c core.longpaths=true worktree remove <path>`'

    function Get-CleanupFileText {
        # The committed text of one repository file with LF line ends.
        param([string] $RelativePath)
        return (Get-Content -Raw -LiteralPath (Join-Path $script:RepoRoot $RelativePath)).Replace("`r`n", "`n")
    }

    function Get-CleanupBlock {
        # The collapsed text from the line that starts with Start to the next line that matches End.
        param([string] $Text, [string] $Start, [string] $End)
        $lines = $Text -split "`n"
        $first = [Array]::FindIndex($lines, [Predicate[string]] { param($line) $line.StartsWith($Start, [System.StringComparison]::Ordinal) })
        if ($first -lt 0) { throw "no line starts with '$Start'" }
        $body = [System.Collections.Generic.List[string]]::new()
        $body.Add($lines[$first])
        for ($i = $first + 1; $i -lt $lines.Count -and $lines[$i] -cnotmatch $End; $i++) { $body.Add($lines[$i]) }
        return ([regex]::Replace(($body -join "`n"), '\s+', ' ')).Trim()
    }

    function Get-RunClosingStep {
        # One collapsed numbered substep of the Run Closing section.
        param([string] $RelativePath, [int] $Number)
        $text = Get-CleanupFileText -RelativePath $RelativePath
        $section = $text.Substring($text.IndexOf("`n### Run Closing`n", [System.StringComparison]::Ordinal) + 1)
        return Get-CleanupBlock -Text $section -Start "$Number. **" -End '^(\d+\. |#{1,6} )'
    }

    function Get-PlannerRecordText {
        # The collapsed planner_worktrees recording text of the parallel-plan skill or agent.
        param([string] $RelativePath)
        $text = Get-CleanupFileText -RelativePath $RelativePath
        if ($RelativePath.Contains('/skills/')) { return Get-CleanupBlock -Text $text -Start '**Planning worktree records' -End '^Three residual risks' }
        return Get-CleanupBlock -Text $text -Start 'Also record the top-level `planner_worktrees[]`' -End '^$'
    }

    function Assert-CleanupTokenOrder {
        # Every token occurs, each after the one before it.
        param([string] $Text, [string[]] $Token)
        $position = 0
        foreach ($item in $Token) {
            $found = $Text.IndexOf($item, $position, [System.StringComparison]::Ordinal)
            $found | Should -BeGreaterOrEqual 0 -Because "'$item' must occur after the preceding tokens"
            $position = $found + $item.Length
        }
    }
}

Describe 'worktree cleanup text contract (issue #1298)' {
    Context 'parallel-plan recording' {
        BeforeDiscovery {
            $script:PlanFiles = @(
                @{ File = '.claude/skills/parallel-plan/SKILL.md' }
                @{ File = '.claude/agents/parallel-planner.md' }
            )
        }

        It '<File> names planner_worktrees and its seven fields' -ForEach $script:PlanFiles {
            $text = Get-PlannerRecordText -RelativePath $File
            foreach ($token in 'planner_worktrees[]', '`branch`', '`path`', '`purpose`', '`preparation_status`', '`feature_folder`', '`item_branch`', '`recorded_at`') {
                $text.Contains($token) | Should -BeTrue -Because "$File must name $token"
            }
        }

        It '<File> states the null branch form, the relative path, and the purpose value' -ForEach $script:PlanFiles {
            $text = Get-PlannerRecordText -RelativePath $File
            $text | Should -Match 'JSON `null` when (its )?HEAD is detached'
            $text | Should -Match '[Rr]equired when `branch` is `null`'
            $text | Should -Match 'relative to the main checkout root'
            $text | Should -Match 'exactly `preparation`'
        }

        It '<File> states when a record is prepared or in progress' -ForEach $script:PlanFiles {
            Get-PlannerRecordText -RelativePath $File | Should -Match '`prepared` when the child returned and its item branch is pushed, `in_progress` otherwise'
        }

        It '<File> states when the record is written and where the worktree is read' -ForEach $script:PlanFiles {
            $text = Get-PlannerRecordText -RelativePath $File
            Assert-CleanupTokenOrder -Text $text -Token 'After each preparation child', 're-plan child (V1 or V2 failure)', 'combination re-plan child returns', 'before the next planning step', 'completion notification', '`git worktree list --porcelain`'
        }
    }

    Context 'run closing helper' {
        BeforeDiscovery {
            $script:RunFiles = @(
                @{ File = '.claude/skills/parallel-orchestrate/SKILL.md' }
                @{ File = '.claude/agents/parallel-orchestrator.md' }
            )
        }

        It '<File> substep 1 runs the helper before the removal and never unlocks directly' -ForEach $script:RunFiles {
            $step = Get-RunClosingStep -RelativePath $File -Number 1
            Assert-CleanupTokenOrder -Text $step -Token $script:Helper, $script:Removal
            $step.Contains('git worktree unlock') | Should -BeFalse
        }

        It '<File> substep 1 proceeds only on the two codes and defers every other result' -ForEach $script:RunFiles {
            $step = Get-RunClosingStep -RelativePath $File -Number 1
            $step.Contains('Proceed only on `AGENT_LOCK_UNLOCKED` or `AGENT_LOCK_NOT_LOCKED`; every other result is a deferral that names the code') | Should -BeTrue
        }

        It '<File> substep 4 runs the helper, then removes in its own Bash call' -ForEach $script:RunFiles {
            $step = Get-RunClosingStep -RelativePath $File -Number 4
            Assert-CleanupTokenOrder -Text $step -Token $script:Helper, '`AGENT_LOCK_UNLOCKED` or `AGENT_LOCK_NOT_LOCKED`', $script:Removal, 'in its own Bash call'
        }
    }

    It 'worktree removal gate paragraph names the parallel source' {
        $paragraph = Get-CleanupBlock -Text (Get-CleanupFileText -RelativePath '.claude/skills/parallel-orchestrate/SKILL.md') -Start '**Worktree removal gate.**' -End '^$'
        foreach ($token in '`planner_worktrees`', '`artifacts/orchestration/parallel-planner-state.json`', 'standalone branch', 'plain removal command') {
            $paragraph.Contains($token) | Should -BeTrue -Because "the paragraph must name $token"
        }
        $paragraph.Contains('reads no parallel-planner checkpoint') | Should -BeFalse
    }

    It 'gate descriptions name both planner sources (<Gate>)' -ForEach @(
        @{ Gate = '.claude/hooks/enforce-parallel-worktree-removal-gate.ps1' }
        @{ Gate = '.claude/hooks/enforce-epic-worktree-removal-gate.ps1' }
    ) {
        $ast = [System.Management.Automation.Language.Parser]::ParseInput((Get-CleanupFileText -RelativePath $Gate), [ref] $null, [ref] $null)
        $description = [regex]::Replace($ast.GetHelpContent().Description, '\s+', ' ')
        foreach ($token in 'epic-planner-state.json', 'artifacts/orchestration/parallel-planner-state.json', 'standalone') {
            $description.Contains($token) | Should -BeTrue -Because "$Gate must name $token"
        }
        $description.Contains('reads no parallel-planner checkpoint') | Should -BeFalse
    }

    Context 'orchestrate post-merge step' {
        BeforeAll {
            $script:S9Lines = (Get-CleanupFileText -RelativePath '.claude/skills/orchestrate/SKILL.md') -split "`n"
            $script:StepIndex = [Array]::FindIndex($script:S9Lines, [Predicate[string]] { param($line) $line.StartsWith('8. Post-merge worktree removal', [System.StringComparison]::Ordinal) })
            $script:Step = if ($script:StepIndex -ge 0) { $script:S9Lines[$script:StepIndex] } else { '' }
        }

        It 'stands directly after step 7 and before the CI-dependent paragraph' {
            $script:StepIndex | Should -BeGreaterThan 0
            $script:S9Lines[$script:StepIndex - 1] | Should -BeLike '7. Standalone merge-on-green*'
            $script:S9Lines[$script:StepIndex + 1] | Should -BeExactly ''
            $script:S9Lines[$script:StepIndex + 2] | Should -BeLike 'CI-dependent acceptance criteria:*'
        }

        It 'states <Rule>' -ForEach @(
            @{ Rule = 'its applicability'; Token = @('applies only when step 7 recorded `pr_merge`') }
            @{ Rule = 'the delegated-run duty'; Token = @('A delegated `Agent(orchestrator)` never removes the worktree', 'reports the worktree''s absolute path', 'main session performs the removal after the agent has returned') }
            @{ Rule = 'the main-session duty'; Token = @('main session performs the removal as its last action', 'never issued from inside the worktree') }
            @{ Rule = 'the reason'; Token = @('`.claude/hooks/validate-orchestrator-output.ps1`', '`ORCHESTRATOR_CHECKPOINT_UNRESOLVED`') }
            @{ Rule = 'the procedure'; Token = @('`git worktree list --porcelain`', 'Invoke-AgentWorktreeUnlock.ps1', '`AGENT_LOCK_UNLOCKED` or `AGENT_LOCK_NOT_LOCKED`', '`git -c core.longpaths=true worktree remove <path>`', 'in its own Bash call') }
            @{ Rule = 'the memory commit rule'; Token = @('`## Agent Memory Commit Points`', '`STANDALONE_WORKTREE_HEAD_AFTER_MERGE`') }
            @{ Rule = 'the deferral rule'; Token = @('deferral that names the code', 'final report', '`completed_steps`') }
            @{ Rule = 'the DONE rule'; Token = @('does not change what DONE requires', 'still reports DONE') }
        ) {
            Assert-CleanupTokenOrder -Text $script:Step -Token $Token
        }
    }

    Context 'epic-plan removal step' {
        It 'runs the helper first, proceeds on the two codes, and uses the long-path form' {
            $text = Get-CleanupFileText -RelativePath '.claude/skills/epic-plan/SKILL.md'
            $section = $text.Substring($text.IndexOf("`n## Preparation Worktree Records`n", [System.StringComparison]::Ordinal) + 1)
            $step = Get-CleanupBlock -Text $section -Start '3. ' -End '^(4\. |#)'
            Assert-CleanupTokenOrder -Text $step -Token $script:Helper, 'only on `AGENT_LOCK_UNLOCKED` or `AGENT_LOCK_NOT_LOCKED`', $script:Removal
        }
    }

    Context 'D form' {
        BeforeDiscovery {
            # Steps is the number of removal instructions each file carries.
            $script:RemovalFiles = @(
                @{ File = '.claude/skills/parallel-orchestrate/SKILL.md'; Steps = 2 }
                @{ File = '.claude/agents/parallel-orchestrator.md'; Steps = 2 }
                @{ File = '.claude/skills/orchestrate/SKILL.md'; Steps = 1 }
                @{ File = '.claude/skills/epic-plan/SKILL.md'; Steps = 1 }
                @{ File = '.claude/skills/cleanup-merged-worktrees/SKILL.md'; Steps = 1 }
            )
        }

        It '<File> carries no short-form removal instruction' -ForEach $script:RemovalFiles {
            $text = [regex]::Replace((Get-CleanupFileText -RelativePath $File), '\s+', ' ')
            $text.Contains('`git worktree remove <path>`') | Should -BeFalse
        }

        It '<File> uses the long-path form in each removal step' -ForEach $script:RemovalFiles {
            $text = [regex]::Replace((Get-CleanupFileText -RelativePath $File), '\s+', ' ')
            [regex]::Matches($text, [regex]::Escape($script:Removal)).Count | Should -BeGreaterOrEqual $Steps
        }

        It '<File> tells the agent to quote a path that is not a plain word' -ForEach $script:RemovalFiles {
            $text = [regex]::Replace((Get-CleanupFileText -RelativePath $File), '\s+', ' ')
            [regex]::Matches($text, '[Qq]uote a path that is not a plain word|a path that is not a plain word quoted').Count | Should -BeGreaterOrEqual $Steps
        }

        It '<File> has no removal command with a force flag' -ForEach $script:RemovalFiles {
            Get-CleanupFileText -RelativePath $File | Should -Not -Match '`git [^`]*worktree\s+remove[^`]*\s(--force|-f)\b[^`]*`'
        }

        It '<File> writes no longpaths configuration' -ForEach @(
            @{ File = '.claude/skills/parallel-orchestrate/SKILL.md' }
            @{ File = '.claude/agents/parallel-orchestrator.md' }
            @{ File = '.claude/skills/orchestrate/SKILL.md' }
            @{ File = '.claude/skills/epic-plan/SKILL.md' }
            @{ File = '.claude/skills/cleanup-merged-worktrees/SKILL.md' }
            @{ File = '.claude/skills/parallel-plan/SKILL.md' }
            @{ File = '.claude/agents/parallel-planner.md' }
            @{ File = '.claude/skills/cleanup-merged-worktrees/scripts/cleanup_worktrees_actions_lib.sh' }
        ) {
            Get-CleanupFileText -RelativePath $File | Should -Not -Match 'config\s+(--\S+\s+)*core\.longpaths'
        }
    }

    Context 'generated rule' {
        It 'describes the parallel source, the standalone branch, and the plain-command limit' {
            $line = @((Get-CleanupFileText -RelativePath '.claude/rules/parallel-orchestration.md') -split "`n" | Where-Object { $_.StartsWith('- The `PreToolUse` worktree-removal gate', [System.StringComparison]::Ordinal) })
            $line.Count | Should -Be 1
            foreach ($token in '`planner_worktrees`', '`artifacts/orchestration/parallel-planner-state.json`', 'standalone branch', 'plain', 'policy-level control') {
                $line[0].Contains($token) | Should -BeTrue -Because "the enforcement text must name $token"
            }
            $line[0].Contains('neither gate reads') | Should -BeFalse
        }
    }
}
