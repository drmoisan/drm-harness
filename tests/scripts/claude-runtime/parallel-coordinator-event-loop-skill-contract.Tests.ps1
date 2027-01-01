#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }

<#
.SYNOPSIS
    Content checks for the coordinator event loop of the parallel-orchestrate skill and the
    parallel-orchestrator agent, and their bundle copies (issues #1287 and #1356).

.DESCRIPTION
    Each skill copy must carry ### Coordinator Event Loop (issue #1287) and each agent copy
    ### Event Loop. T1 to T14 check the loop rules of the issue #1287 spec: the per-item merge,
    merge-conflict, slot-filling, and startup sections must refer to the loop instead of
    prescribing an inline wait on one item. T15 to T26 check the issue #1356 spec: one event
    table with exactly one reaction per event, one run timer, the lookup by branch, the
    outside-merge procedure, the stopped-item rule, and the exit rule. The rows expected of the
    table are the data list EventRow, which repeats the event names of that spec verbatim.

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

    # The data rows of the event table in Text: one object per row with Event, Reaction, and
    # Recorded. An absent table gives no rows.
    function ConvertFrom-EventTable {
        param([string] $Text)
        $inTable = $false
        foreach ($line in ($Text -split "\r?\n")) {
            if ($line -ceq '| Event | Reaction | Recorded values |') { $inTable = $true; continue }
            if (-not $inTable) { continue }
            if (-not $line.StartsWith('|')) { break }
            if ($line -match '^\|[-|]+$') { continue }
            $cells = @($line.Trim().Trim('|').Split('|') | ForEach-Object { $_.Trim() })
            [pscustomobject]@{ Event = $cells[0]; Reaction = [string]$cells[1]; Recorded = [string]$cells[2] }
        }
    }

    # One entry per problem of the rows: a missing, duplicate, or unexpected event, or an empty
    # reaction. Event names are compared ordinally.
    function Get-EventTableProblem {
        param([object[]] $Row = @(), [string[]] $RequiredEvent)
        foreach ($name in $RequiredEvent) {
            $count = @($Row | Where-Object { $_.Event -ceq $name }).Count
            if ($count -eq 0) { "missing event: $name" }
            if ($count -gt 1) { "duplicate event: $name" }
        }
        foreach ($entry in $Row) {
            if ($RequiredEvent -cnotcontains $entry.Event) { "unexpected event: $($entry.Event)" }
            if ([string]::IsNullOrWhiteSpace($entry.Reaction)) { "empty reaction: $($entry.Event)" }
        }
    }

    # Every row of the event table in the issue #1356 spec: the event verbatim, the tokens or key
    # phrases of its reaction, and the tokens of its recorded values.
    $script:EventRow = @(
        @{ Event = 'Pull request opened'; Reaction = @('Record it', 'The CI rows apply while it is open'); Recorded = @('`pr_number`', '`pr_url`', '`merge_status: pr_open`') }
        @{ Event = 'CI green, child returned, all merge conditions met'; Reaction = @('Merge it', 'step 3'); Recorded = @('`merge_status: ci_green`', 'enqueue time', '`completed_steps`') }
        @{ Event = 'CI green or failed, child returned, its own CI gate or another merge condition not met'; Reaction = @('Re-delegate the child once', 'CI gate'); Recorded = @('`merge_status: pr_open`') }
        @{ Event = 'CI pending with the child returned, or an issued merge not confirmed, 90 minutes or less'; Reaction = @('Read again at the next event', 'do not merge again'); Recorded = @('First-seen time of the head', 'enqueue time', '`completed_steps`') }
        @{ Event = 'CI pending, child returned, more than 90 minutes since the head was first seen'; Reaction = @('Stopped item', '`ci_pending_timeout`'); Recorded = @('`merge_status: pr_open`') }
        @{ Event = 'Merge command issued, confirmation pending, more than 90 minutes'; Reaction = @('Stopped item', '`awaiting_merge_queue`'); Recorded = @('`merge_status: ci_green`') }
        @{ Event = 'Merge command issued, merge confirmed'; Reaction = @('Record the merge'); Recorded = @('`state: merged`', '`merge_status: merged`', '`merge_commit_sha`', '`merged_at`') }
        @{ Event = 'Merge conflict, or pull request left the merge queue'; Reaction = @('conflict or merge-group procedure', 'its limit'); Recorded = @('that procedure') }
        @{ Event = 'Merge command refused or failed without a conflict'; Reaction = @('Stopped item', '`merge_command_failed`'); Recorded = @('`merge_status: ci_green`') }
        @{ Event = 'CI result, outside merge, or closure of its pull request while the child is running'; Reaction = @('Do not merge', 'Wait for the child to return'); Recorded = @('`merge_status: pr_open`', '`completed_steps`') }
        @{ Event = 'Merged by someone else, child returned, no work left over'; Reaction = @('by ancestry', 'record the merge'); Recorded = @('`state: merged`', '`merge_status: merged`', '`merge_commit_sha`', '`merged_at`') }
        @{ Event = 'Merged by someone else, child returned, work left over'; Reaction = @('List the work', 're-delegate the child once', 'one follow-up pull request'); Recorded = @('`merge_status: pr_open`', '`completed_steps`') }
        @{ Event = 'Closed without merge, child returned'; Reaction = @('Stopped item', '`pr_closed`'); Recorded = @('`merge_status: pr_open`') }
        @{ Event = 'Child returned, no pull request exists'; Reaction = @('Stopped item', '`child_halted`'); Recorded = @('`merge_status: worktree_created`') }
        @{ Event = 'Child returned `AGENT_TOOL_UNAVAILABLE:`'; Reaction = @('Halt the run'); Recorded = @('`blocked_reason: spawn_agent_unavailable`') }
        @{ Event = 'Re-delegated child returned without progress'; Reaction = @('Stopped item', '`no_progress`', 'precedence over a second re-delegation'); Recorded = @('`merge_status` unchanged') }
        @{ Event = 'Child running, and its branch head, pull request, and checkpoint `last_updated` all unchanged for 3 hours'; Reaction = @('once', '`child_silent`', 'do not start a second child'); Recorded = @('`completed_steps`', 'time of the last change') }
        @{ Event = 'Item reached an existing terminal block'; Reaction = @('Release its slot', 'report it'); Recorded = @('`blocked_ci_loop_limit`', '`blocked_drift`') }
        @{ Event = 'Item waits for a stopped or blocked neighbour'; Reaction = @('Keep it held', "neighbour's number"); Recorded = @('`merge_status: not_started`') }
        @{ Event = 'Message from the owner or the launching agent'; Reaction = @('before the next wait is armed'); Recorded = @('As the message requires') }
        @{ Event = 'Timer ended, no item changed'; Reaction = @('Arm the timer again'); Recorded = @('None') }
        @{ Event = 'Nothing can advance, open run, nothing stopped, blocked, or held'; Reaction = @('Report and end the turn'); Recorded = @('`next_step: await_admission_or_close`') }
        @{ Event = 'Nothing can advance, stopped, blocked, or held items remain, either mode'; Reaction = @('Report each item', 'its reason', 'the command that continues it', 'end the turn'); Recorded = @('`next_step: await_owner_decision`') }
        @{ Event = 'Every non-withdrawn item merged, closed run'; Reaction = @('Run Closing'); Recorded = @('Existing values') }
    )
    $script:RequiredEvent = [string[]]@($script:EventRow | ForEach-Object { $_.Event })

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
        $skill.Step2 = Get-TextSpan -Text $skill.Merge -Start '2. On child completion' -End '**Turn gap.**'
        $skill.Row = @(ConvertFrom-EventTable -Text $skill.Loop)
        $skill.Step3 = Get-TextSpan -Text $skill.Merge -Start 'Execute `gh pr merge --merge <PR>`' -End '4. Record `merge_commit_sha`'
    }
    foreach ($agent in $script:AgentCopies) {
        $agent.Text = Get-Content -LiteralPath $agent.Path -Raw
        $agent.Loop = Get-MarkdownSection -Text $agent.Text -Heading '### Event Loop'
        $agent.Frontmatter = ($agent.Text -split "(?m)^---\r?$")[1]
        $agent.Startup = Get-MarkdownSection -Text $agent.Text -Heading '## Startup Protocol'
    }
}

Describe 'parallel coordinator event-loop contract (issues #1287 and #1356)' {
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
            # Arrange: the agent points to the skill, so only the rules it restates are checked.
            # T10 and T11 check the no-early-finish rule and the waiting state.
            $tokens = @(
                'Coordinator Event Loop (issue #1287)', 'run_in_background: true', 'before arming the next wait',
                'No foreground command waits on a single item', 'wake signals only', 'sleep 1200'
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

    It 'T4 loop runs until every non-withdrawn item is terminal or stopped' {
        $tokens = @(
            'every non-withdrawn item is terminal or stopped', '`merged`', '`worktree_removed`', '`blocked_ci_loop_limit`',
            '`blocked_drift`', '`withdrawn`', '#1293', 'only items the coordinator launched'
        )
        $missing = @(foreach ($skill in $script:SkillCopies) { Get-MissingToken -Label $skill.Copy -Text $skill.Loop -Token $tokens })
        $missing | Should -BeNullOrEmpty
    }

    It 'T5 loop names child completion, the end of the run timer, the merge-confirmation re-read, and incoming messages' {
        $tokens = @('completion notification', 'sleep 1200', 'the end of the run timer', 'merge-confirmation re-read', 'incoming message')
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
        $tokens = @('No foreground command waits on a single item', 'bounded background', 'one background `sleep 1200`')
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
                Get-MissingToken -Label $copy.Copy -Text $copy.Loop -Token 'does not finish while any item is non-terminal and can still advance', 'wake source'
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

    It 'T12 resume rebuilds from git and gh durable state and re-arms the run timer' {
        $tokens = @(
            'next_step: event_loop', 'git worktree list --porcelain', 'git branch', 'gh pr view', 're-arm the run timer', 're-enter',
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

    It 'T15 event table holds each required event once with one non-empty reaction' {
        foreach ($skill in $script:SkillCopies) {
            @(Get-EventTableProblem -Row $skill.Row -RequiredEvent $script:RequiredEvent) | Should -BeNullOrEmpty -Because "the $($skill.Copy) states one reaction per event"
        }
    }

    It 'T16 each event row carries the reaction and recorded values of the spec' {
        $definitions = @(
            '"Returned" means the child is not running',
            '"Without progress" means the same pull request head and gate result as before the re-delegation, or work still left over with no follow-up pull request'
        )
        $missing = @(foreach ($skill in $script:SkillCopies) {
                Get-MissingToken -Label "$($skill.Copy) definitions" -Text $skill.Loop -Token $definitions
                foreach ($expected in $script:EventRow) {
                    $row = $skill.Row | Where-Object { $_.Event -ceq $expected.Event } | Select-Object -First 1
                    $label = "$($skill.Copy) row '$($expected.Event)'"
                    Get-MissingToken -Label "$label reaction" -Text ([string]$row.Reaction) -Token $expected.Reaction
                    Get-MissingToken -Label "$label recorded values" -Text ([string]$row.Recorded) -Token $expected.Recorded
                }
            })
        $missing | Should -BeNullOrEmpty
    }

    It 'T17 table check reports <Case>' -ForEach @(
        @{ Case = 'a duplicate event'; Body = @('| A | Act. | None |', '| B | Act. | None |', '| A | Wait. | None |'); Expected = 'duplicate event: A' }
        @{ Case = 'a missing required event'; Body = @('| A | Act. | None |'); Expected = 'missing event: B' }
        @{ Case = 'an empty reaction'; Body = @('| A | Act. | None |', '| B |  | None |'); Expected = 'empty reaction: B' }
    ) {
        # Arrange
        $text = (@('| Event | Reaction | Recorded values |', '|---|---|---|') + $Body + @('', 'Text after the table.')) -join "`n"

        # Act
        $problems = @(Get-EventTableProblem -Row @(ConvertFrom-EventTable -Text $text) -RequiredEvent 'A', 'B')

        # Assert
        $problems | Should -Be @($Expected)
    }

    It 'T18 one run timer is stated and granted' {
        $tokens = @(
            'one background `sleep 1200` for the whole run',
            'at the end of a sweep only when none is running and an item is in flight and not stopped',
            'the end of the run timer, or an incoming message) starts one sweep'
        )
        $missing = @(
            foreach ($skill in $script:SkillCopies) { Get-MissingToken -Label $skill.Copy -Text $skill.Loop -Token $tokens }
            foreach ($agent in $script:AgentCopies) {
                Get-MissingToken -Label "$($agent.Copy) tools" -Text $agent.Frontmatter -Token '- "Bash(sleep *)"'
            }
        )
        $missing | Should -BeNullOrEmpty
    }

    It 'T19 sweep finds the newest pull request by branch' {
        $tokens = @(
            'each in-flight item (`worktree_created`, `pr_open`, or `ci_green`)', 'takes the highest number from',
            '`gh pr list --head <branch> --state all --json number,state,url`'
        )
        $missing = @(foreach ($skill in $script:SkillCopies) {
                $sweep = Get-TextSpan -Text $skill.Loop -Start '**Per-event sweep (R4).**' -End '**Messages (R5).**'
                Get-MissingToken -Label $skill.Copy -Text $sweep -Token $tokens
            })
        $missing | Should -BeNullOrEmpty
    }

    It 'T20 outside merge names the child instruction, the left-over check, and the follow-up route' {
        $instruction = @(
            'if its pull request was merged before its work was finished', 'finish and push the work',
            'open one further pull request from the same branch to `main`', 'work that is not on `main`', 'run S9 on it'
        )
        $procedure = @(
            'After the child returns', '`git fetch origin main`',
            '`git log --no-merges --format=%h --name-status <merged headRefOid>..<branch> ^origin/main`',
            '`git -C <worktree> status --porcelain`', 'A failed command is not an empty result',
            'The re-delegation carries the outside-merge instruction of kickoff element 1',
            'one follow-up pull request from the same branch passes the normal gates',
            'The records-only route is not used: it refuses `spec.md`, plan files, changed evidence, and code, and it is closed while the child works'
        )
        $missing = @(foreach ($skill in $script:SkillCopies) {
                $kickoff = Get-MarkdownSection -Text $skill.Text -Heading '## Parallel-Mode Kickoff Parameter'
                $element = Get-TextSpan -Text $kickoff -Start '1. The literal marker line' -End "2. The item's active feature folder path"
                $outside = Get-TextSpan -Text $skill.Loop -Start '**Outside merge.**' -End '**Stopped item.**'
                Get-MissingToken -Label "$($skill.Copy) kickoff element 1" -Text $element -Token $instruction
                Get-MissingToken -Label "$($skill.Copy) outside merge" -Text $outside -Token $procedure
            })
        $missing | Should -BeNullOrEmpty
    }

    It 'T21 stopped-item rule is complete' {
        $tokens = @(
            '`state: in_flight` and `merge_status`', 'the reason in `completed_steps`', 'Release its slot',
            'keep conflicting neighbours held', 'continue the other lanes', 'report it',
            'A later change of its pull request state, head, or CI result is a new event',
            '`/parallel-run` or `/parallel-add`', 're-delegate its child once when a slot is free',
            '`/parallel-remove` with `abandon` or `detach`', 'Items at a terminal block keep their present rules'
        )
        $missing = @(foreach ($skill in $script:SkillCopies) {
                $stopped = Get-TextSpan -Text $skill.Loop -Start '**Stopped item.**' -End '**Loop end.**'
                Get-MissingToken -Label $skill.Copy -Text $stopped -Token $tokens
            })
        $missing | Should -BeNullOrEmpty
    }

    It 'T22 both 90-minute limits name a recorded start and a reason' {
        $missing = @(foreach ($skill in $script:SkillCopies) {
                $waiting = $skill.Row | Where-Object { $_.Event.EndsWith('90 minutes or less') }
                $ciLimit = $skill.Row | Where-Object { $_.Event.EndsWith('more than 90 minutes since the head was first seen') }
                $mergeLimit = $skill.Row | Where-Object { $_.Event -ceq 'Merge command issued, confirmation pending, more than 90 minutes' }
                Get-MissingToken -Label "$($skill.Copy) recorded start" -Text ([string]$waiting.Recorded) -Token 'First-seen time of the head, or enqueue time, in `completed_steps`'
                Get-MissingToken -Label "$($skill.Copy) CI limit" -Text ([string]$ciLimit.Reaction) -Token '`ci_pending_timeout`'
                Get-MissingToken -Label "$($skill.Copy) merge limit" -Text ([string]$mergeLimit.Reaction) -Token '`awaiting_merge_queue`'
            })
        $missing | Should -BeNullOrEmpty
    }

    It 'T23 exit rule states every condition and both end values' {
        $tokens = @(
            'no child is running', 'no merge confirmation is inside its 90 minutes',
            'no CI result is pending for an open pull request the loop still handles', 'no item can start',
            'without claiming completion', 'An item at `blocked_ci_loop_limit` or `blocked_drift` counts as blocked',
            '`/parallel-remove` rejects it, so the report does not offer that command'
        )
        $missing = @(foreach ($skill in $script:SkillCopies) {
                $loopEnd = Get-TextSpan -Text $skill.Loop -Start '**Loop end.**' -End '**Item boundary.**'
                $clear = $skill.Row | Where-Object { $_.Recorded -ceq '`next_step: await_admission_or_close`' }
                $waiting = $skill.Row | Where-Object { $_.Recorded -ceq '`next_step: await_owner_decision`' }
                Get-MissingToken -Label "$($skill.Copy) loop end" -Text $loopEnd -Token $tokens
                Get-MissingToken -Label "$($skill.Copy) admission value" -Text ([string]$clear.Event) -Token 'open run, nothing stopped, blocked, or held'
                Get-MissingToken -Label "$($skill.Copy) owner value" -Text ([string]$waiting.Event) -Token 'stopped, blocked, or held items remain, either mode'
            })
        $missing | Should -BeNullOrEmpty
    }

    It 'T24 superseded wording is absent from skill and agent' {
        $superseded = @(
            'at most one per open pull request', 're-arm one watcher per open pull request', 're-arm the watchers',
            'gh pr checks <PR> --watch', 'gh run watch', 'stop and report a failure for the item',
            'the item waits until its child pushes', 'when the child reports its pull request open'
        )
        $present = @(foreach ($copy in ($script:SkillCopies + $script:AgentCopies)) {
                $text = ConvertTo-CollapsedText -Text $copy.Text
                foreach ($phrase in $superseded) {
                    if ($text.Contains($phrase, [System.StringComparison]::OrdinalIgnoreCase)) { "$($copy.Copy): $phrase" }
                }
            })
        $present | Should -BeNullOrEmpty -Because 'the event table is the only statement of a reaction'
    }

    It 'T25 agent loop and startup step 4 defer to the skill' {
        $loopTokens = @(
            'Its event table is the only statement of the reaction to each event',
            'one background `sleep 1200` for the whole run, armed at the end of a sweep only when none is running and an item is in flight and not stopped',
            'stopped item', '`state: in_flight`', '`completed_steps`', 'its slot is released', 'neighbours stay held', 'you report it',
            'without claiming completion', '`next_step: await_admission_or_close`', '`next_step: await_owner_decision`'
        )
        $startupTokens = @('### Coordinator Event Loop (issue #1287)', 'an end value of the loop', 'including each stopped item', 'when none is running and an item is in flight and not stopped')
        foreach ($agent in $script:AgentCopies) {
            @(Get-MissingToken -Label "$($agent.Copy) event loop" -Text $agent.Loop -Token $loopTokens) | Should -BeNullOrEmpty
            @(Get-MissingToken -Label "$($agent.Copy) startup" -Text $agent.Startup -Token $startupTokens) | Should -BeNullOrEmpty
            @($agent.Loop -split "\r?\n" | Where-Object { $_.StartsWith('|') }) | Should -BeNullOrEmpty -Because "the $($agent.Copy) holds no second table"
        }
    }

    It 'T26 slot, merge, and checkpoint sections agree with the table' {
        $missing = @(foreach ($skill in $script:SkillCopies) {
                $slot = Get-MarkdownSection -Text $skill.Text -Heading $script:SlotHeading
                $checkpoint = Get-MarkdownSection -Text $skill.Text -Heading '## Parallel-Level Checkpoint'
                Get-MissingToken -Label "$($skill.Copy) slot filling" -Text $slot -Token 'A stopped item does not count toward the cap'
                Get-MissingToken -Label "$($skill.Copy) step 2" -Text $skill.Step2 -Token "the loop's event table states the reaction"
                Get-MissingToken -Label "$($skill.Copy) turn gap" -Text $skill.TurnGap -Token 'If open, at the first per-event re-read'
                Get-MissingToken -Label "$($skill.Copy) step 3" -Text $skill.Step3 -Token "On ``closed``, apply the loop's event table"
                Get-MissingToken -Label "$($skill.Copy) checkpoint" -Text $checkpoint -Token '`worktree_created` to `pr_open` when the sweep finds the pull request'
            })
        $missing | Should -BeNullOrEmpty
    }
}
