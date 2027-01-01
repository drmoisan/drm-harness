#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }

<#
.SYNOPSIS
    Content checks for the coordinator event loop of the parallel-orchestrate skill and the
    parallel-orchestrator agent, and their bundle copies (issue #1287).

.DESCRIPTION
    Each skill copy must carry ### Coordinator Event Loop (issue #1287) and each agent copy
    ### Event Loop, with the tokens of the loop rules R1 to R10 of the issue #1287 spec. The
    per-item merge, merge-conflict, slot-filling, and startup sections must refer to the loop
    instead of prescribing an inline wait on one item.

    Tokens are matched ordinally after whitespace is collapsed, so a wrapped phrase still
    matches. Each It block checks every copy and lists each missing token with its copy name.

    The suite reads committed repository files only. It creates or writes no file, reads no
    wall clock, starts no process, and touches no network.
#>

BeforeAll {
    $repoRoot = (Resolve-Path "$PSScriptRoot/../../..").Path
    $bundle = Join-Path $repoRoot 'extensions/drm-harness/resources/claude-customizations/.claude'
    $script:LoopHeading = '### Coordinator Event Loop (issue #1287)'
    $script:LifecycleHeading = '## Per-Item Branch and Worktree Lifecycle'
    $script:ResumeHeading = '### Resuming a Stopped Item (issue #1274)'
    $script:MergeHeading = '## Per-Item Merge to Main (Merge-on-Green)'
    $script:ConflictHeading = '## Per-Item Merge-Conflict Handling'
    $script:SlotHeading = '## Cohort Barrier and Max-Concurrency Slot Filling'

    # The text of one heading's section, up to the next heading of the same or a higher
    # level, or an empty string when the heading is absent.
    function Get-MarkdownSection {
        param([string] $Text, [string] $Heading)
        $lines = $Text -split "\r?\n"
        $level = ($Heading -split ' ')[0].Length
        $start = [array]::IndexOf($lines, $Heading)
        if ($start -lt 0) { return '' }
        $end = $lines.Count
        for ($index = $start + 1; $index -lt $lines.Count; $index++) {
            if ($lines[$index] -match ('^#{1,' + $level + '} ')) { $end = $index; break }
        }
        return ($lines[$start..($end - 1)] -join "`n")
    }

    # The text with each run of whitespace replaced by one space.
    function ConvertTo-CollapsedText {
        param([string] $Text)
        return ($Text -replace '\s+', ' ')
    }

    # The collapsed text from the first occurrence of Start to the next occurrence of End, or
    # an empty string when either boundary is absent.
    function Get-TextSpan {
        param([string] $Text, [string] $Start, [string] $End)
        $collapsed = ConvertTo-CollapsedText -Text $Text
        $from = $collapsed.IndexOf($Start, [System.StringComparison]::Ordinal)
        if ($from -lt 0) { return '' }
        $to = $collapsed.IndexOf($End, $from, [System.StringComparison]::Ordinal)
        if ($to -lt 0) { return '' }
        return $collapsed.Substring($from, $to - $from)
    }

    # One '<label>: <token>' entry per token the text does not contain (ordinal comparison).
    function Get-MissingToken {
        param([string] $Label, [string] $Text, [string[]] $Token)
        $collapsed = ConvertTo-CollapsedText -Text $Text
        foreach ($entry in $Token) {
            if (-not $collapsed.Contains($entry, [System.StringComparison]::Ordinal)) { "${Label}: $entry" }
        }
    }

    $script:SkillCopies = @(
        @{ Copy = 'repository skill'; Path = (Join-Path $repoRoot '.claude/skills/parallel-orchestrate/SKILL.md') }
        @{ Copy = 'bundle skill'; Path = (Join-Path $bundle 'skills/parallel-orchestrate/SKILL.md') }
    )
    $script:AgentCopies = @(
        @{ Copy = 'repository agent'; Path = (Join-Path $repoRoot '.claude/agents/parallel-orchestrator.md') }
        @{ Copy = 'bundle agent'; Path = (Join-Path $bundle 'agents/parallel-orchestrator.md') }
    )
    foreach ($skill in $script:SkillCopies) {
        $skill.Text = Get-Content -LiteralPath $skill.Path -Raw
        $skill.Loop = Get-MarkdownSection -Text $skill.Text -Heading $script:LoopHeading
        $skill.Merge = Get-MarkdownSection -Text $skill.Text -Heading $script:MergeHeading
        $skill.TurnGap = Get-TextSpan -Text $skill.Merge -Start '**Turn gap.**' -End '**Concurrent review.**'
        $skill.Step3 = Get-TextSpan -Text $skill.Merge -Start 'Execute `gh pr merge --merge <PR>`' -End '4. Record `merge_commit_sha`'
    }
    foreach ($agent in $script:AgentCopies) {
        $agent.Text = Get-Content -LiteralPath $agent.Path -Raw
        $agent.Loop = Get-MarkdownSection -Text $agent.Text -Heading '### Event Loop'
        $agent.Startup = Get-MarkdownSection -Text $agent.Text -Heading '## Startup Protocol'
    }
}

Describe 'parallel coordinator event-loop contract (issue #1287)' {
    It 'T1 skill event-loop subsection exists in both skill copies' {
        foreach ($skill in $script:SkillCopies) {
            # Arrange
            $lines = $skill.Text -split "\r?\n"

            # Act
            $loopIndex = [array]::IndexOf($lines, $script:LoopHeading)

            # Assert
            @($lines | Where-Object { $_ -ceq $script:LoopHeading }).Count | Should -Be 1 -Because "the $($skill.Copy) carries the heading once"
            $loopIndex | Should -BeGreaterThan ([array]::IndexOf($lines, $script:LifecycleHeading)) -Because "the $($skill.Copy) places it in the lifecycle section"
            $loopIndex | Should -BeLessThan ([array]::IndexOf($lines, $script:ResumeHeading)) -Because "the $($skill.Copy) places it before the resume subsection"
        }
    }

    It 'T2 agent event-loop subsection exists under Delegation Model in both agent copies' {
        foreach ($agent in $script:AgentCopies) {
            # Arrange: one token set per loop rule; R7 and R8 are asserted by T10 and T11.
            $tokens = @(
                'Coordinator Event Loop (issue #1287)', 'run_in_background: true', 'every non-withdrawn item is terminal',
                'completion notification', 'gh pr checks <PR> --watch', 'merge-confirmation re-read', 'incoming message',
                'regardless of which item produced the event', 'before arming the next wait',
                'No foreground command waits on a single item', 'wake signals only', '90 minutes', 'enqueue time'
            )
            $lines = $agent.Text -split "\r?\n"

            # Act
            $loopIndex = [array]::IndexOf($lines, '### Event Loop')
            $missing = @(Get-MissingToken -Label $agent.Copy -Text $agent.Loop -Token $tokens)

            # Assert
            $loopIndex | Should -BeGreaterThan ([array]::IndexOf($lines, '## Delegation Model')) -Because "the $($agent.Copy) places it under Delegation Model"
            $loopIndex | Should -BeLessThan ([array]::IndexOf($lines, '## Cohort Scheduling')) -Because "the $($agent.Copy) places it before Cohort Scheduling"
            $missing | Should -BeNullOrEmpty
        }
    }

    It 'T3 every item launch and re-delegation names run_in_background true' {
        $missing = @(foreach ($skill in $script:SkillCopies) {
                $conflict = Get-MarkdownSection -Text $skill.Text -Heading $script:ConflictHeading
                Get-MissingToken -Label "$($skill.Copy) event loop" -Text $skill.Loop -Token 'run_in_background: true', 'foreground Agent'
                Get-MissingToken -Label "$($skill.Copy) turn gap" -Text $skill.TurnGap -Token 'run_in_background: true'
                Get-MissingToken -Label "$($skill.Copy) step 3" -Text $skill.Step3 -Token 'run_in_background: true'
                Get-MissingToken -Label "$($skill.Copy) merge conflict" -Text $conflict -Token 'run_in_background: true'
            })
        $missing | Should -BeNullOrEmpty
    }

    It 'T4 loop runs until every non-withdrawn item is terminal' {
        $tokens = @(
            'every non-withdrawn item is terminal', '`merged`', '`worktree_removed`', '`blocked_ci_loop_limit`',
            '`blocked_drift`', '`withdrawn`', '#1293', 'only items the coordinator launched'
        )
        $missing = @(foreach ($skill in $script:SkillCopies) { Get-MissingToken -Label $skill.Copy -Text $skill.Loop -Token $tokens })
        $missing | Should -BeNullOrEmpty
    }

    It 'T5 loop names child completion, background gh pr checks --watch, merge-confirmation re-read, and incoming messages as events' {
        $tokens = @('completion notification', 'gh pr checks <PR> --watch', 'merge-confirmation re-read', 'incoming message')
        $missing = @(foreach ($skill in $script:SkillCopies) { Get-MissingToken -Label $skill.Copy -Text $skill.Loop -Token $tokens })
        $missing | Should -BeNullOrEmpty
    }

    It 'T6 every event re-reads CI of every open item and merges each green item' {
        $tokens = @('pr_open', 'ci_green', 'through the step 2 re-read', 'regardless of which item produced the event', 'merges each item')
        $missing = @(foreach ($skill in $script:SkillCopies) {
                Get-MissingToken -Label "$($skill.Copy) event loop" -Text $skill.Loop -Token $tokens
                Get-MissingToken -Label "$($skill.Copy) merge section" -Text $skill.Merge -Token 'runs as a handler inside the coordinator event loop'
            })
        $missing | Should -BeNullOrEmpty
    }

    It 'T7 slot refill is triggered by the per-event sweep' {
        $missing = @(foreach ($skill in $script:SkillCopies) {
                $slot = Get-MarkdownSection -Text $skill.Text -Heading $script:SlotHeading
                Get-MissingToken -Label $skill.Copy -Text $slot -Token 'per-event sweep'
            })
        $missing | Should -BeNullOrEmpty
    }

    It 'T8 queued messages are processed before the next wait is armed' {
        $tokens = @('short', 'owner-directives', 'before arming the next wait')
        $missing = @(foreach ($skill in $script:SkillCopies) { Get-MissingToken -Label $skill.Copy -Text $skill.Loop -Token $tokens })
        $missing | Should -BeNullOrEmpty
    }

    It 'T9 no foreground wait on a single item' {
        # Arrange
        $tokens = @('No foreground command waits on a single item', 'gh run watch', 'bounded background', 'at most one per open pull request')
        $removed = @('until the conclusion is terminal', 'Every 30 seconds', 'confirmation polling waits')

        # Act
        $missing = @(foreach ($skill in $script:SkillCopies) {
                Get-MissingToken -Label "$($skill.Copy) event loop" -Text $skill.Loop -Token $tokens
                Get-MissingToken -Label "$($skill.Copy) turn gap" -Text $skill.TurnGap -Token 'per-event re-read'
                Get-MissingToken -Label "$($skill.Copy) step 3" -Text $skill.Step3 -Token 'per-event re-read'
            })
        $present = @(foreach ($skill in $script:SkillCopies) {
                $merge = ConvertTo-CollapsedText -Text $skill.Merge
                foreach ($phrase in $removed) {
                    if ($merge.Contains($phrase, [System.StringComparison]::OrdinalIgnoreCase)) { "$($skill.Copy): $phrase" }
                }
            })

        # Assert
        $missing | Should -BeNullOrEmpty
        $present | Should -BeNullOrEmpty -Because 'the merge section prescribes no inline wait'
    }

    It 'T10 coordinator never finishes while an item is in flight and keeps a wake source armed' {
        $missing = @(foreach ($copy in ($script:SkillCopies + $script:AgentCopies)) {
                Get-MissingToken -Label $copy.Copy -Text $copy.Loop -Token 'does not finish while any item is non-terminal', 'wake source'
            })
        $missing | Should -BeNullOrEmpty
    }

    It 'T11 waiting next_step is event_loop and no copy contains await_item_' {
        # Act
        $missing = @(
            foreach ($copy in ($script:SkillCopies + $script:AgentCopies)) {
                Get-MissingToken -Label $copy.Copy -Text $copy.Loop -Token 'next_step: event_loop'
            }
            foreach ($skill in $script:SkillCopies) {
                Get-MissingToken -Label $skill.Copy -Text $skill.Loop -Token 'last_updated', 'completed_steps', 'derivable from `items[]`'
            }
        )
        $perItem = @(($script:SkillCopies + $script:AgentCopies) | Where-Object { $_.Text.Contains('await_item_') } | ForEach-Object { $_.Copy })

        # Assert
        $missing | Should -BeNullOrEmpty
        $perItem | Should -BeNullOrEmpty -Because 'no copy names a per-item waiting value'
    }

    It 'T12 resume rebuilds from git and gh durable state and re-arms watchers' {
        $tokens = @(
            'next_step: event_loop', 'git worktree list --porcelain', 'git branch', 'gh pr view', 're-arm', 're-enter',
            'a value written before this change'
        )
        $missing = @(
            foreach ($skill in $script:SkillCopies) {
                Get-MissingToken -Label "$($skill.Copy) event loop" -Text $skill.Loop -Token ($tokens + 'wake signals only')
            }
            foreach ($agent in $script:AgentCopies) {
                Get-MissingToken -Label "$($agent.Copy) startup" -Text $agent.Startup -Token $tokens
            }
        )
        $missing | Should -BeNullOrEmpty
    }

    It 'T13 90-minute merge-confirmation bound is measured from recorded enqueue time' {
        $tokens = @('90 minutes', 'enqueue time', 'completed_steps', 'not a blocking wait')
        $missing = @(foreach ($skill in $script:SkillCopies) { Get-MissingToken -Label "$($skill.Copy) step 3" -Text $skill.Step3 -Token $tokens })
        $missing | Should -BeNullOrEmpty
    }

    It 'T14 skill copies are byte-identical and agent copies are byte-identical' {
        foreach ($pair in @($script:SkillCopies, $script:AgentCopies)) {
            $hashes = @($pair | ForEach-Object { (Get-FileHash -LiteralPath $_.Path -Algorithm SHA256).Hash })
            $hashes[1] | Should -BeExactly $hashes[0] -Because "$($pair[0].Copy) and $($pair[1].Copy) must be identical"
        }
    }
}
