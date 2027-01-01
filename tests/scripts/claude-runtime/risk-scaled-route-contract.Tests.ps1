#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }

<#
.SYNOPSIS
    The instruction text of the risk-scaled route, the small path, and the escalation (issue #1336).

.DESCRIPTION
    Each row reads one file in place, optionally one section of it, collapses whitespace runs, and
    checks required and forbidden sentences. A .claude or .agents path is read in its bundle copy
    too, and a generation source is read beside its output. The suite writes nothing.
#>

Set-StrictMode -Version Latest

BeforeDiscovery {
    $claudeBundle = 'extensions/drm-harness/resources/claude-customizations'
    $codexBundle = 'extensions/drm-harness/resources/codex-and-agents-customizations'
    $sources = 'scripts/harness-generation/sources'

    # Build one row per file copy for one statement.
    function New-RsrRow {
        [Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSUseShouldProcessForStateChangingFunctions', '', Justification = 'Builds test rows in memory; it changes no state.')]
        param([string] $Id, [string[]] $Path, [string] $Section = '', [string[]] $Required = @(), [string[]] $Forbidden = @())

        $copies = foreach ($file in $Path) {
            $file
            if ($file -like '.claude/*') { "$claudeBundle/$file" }
            if ($file -like '.agents/*') { "$codexBundle/$file" }
        }
        foreach ($copy in $copies) { @{ Id = $Id; Copy = $copy; Section = $Section; Required = $Required; Forbidden = $Forbidden } }
    }

    $script:TextRow = @(
        New-RsrRow -Id 'RSR-SMALL-ONE-SECTION' -Path '.claude/skills/atomic-plan-contract/SKILL.md' -Required '## Short-Path Minimal Plan Contract' -Forbidden '## Minimal-Audit Directive Contract', '## Phase-0-Only Execution Contract'
        New-RsrRow -Id 'RSR-SMALL-DIRECTIVE' -Path '.claude/skills/atomic-plan-contract/SKILL.md' -Section '## Short-Path Minimal Plan Contract' -Required '`DIRECTIVE: MINIMAL-AUDIT PLAN REQUIRED`'
        New-RsrRow -Id 'RSR-SMALL-INPUTS' -Path '.claude/skills/atomic-plan-contract/SKILL.md' -Section '## Short-Path Minimal Plan Contract' -Required '`${feature-folder}/issue.md` is the sole requirements source', 'its `## Acceptance Criteria` section, which must exist, is the only acceptance-criteria source', 'The plan does not require `spec.md`, `user-story.md`, or `research.md`'
        New-RsrRow -Id 'RSR-SMALL-THREE-PHASES' -Path '.claude/skills/atomic-plan-contract/SKILL.md' -Section '## Short-Path Minimal Plan Contract' -Required 'Phase 0 captures the baselines', 'Phase 1 holds the real atomic tasks, each code task with its `Context:` block', 'Phase 2 is the loop of `## Final QA Loop'
        New-RsrRow -Id 'RSR-SMALL-COMBINED' -Path '.claude/skills/atomic-plan-contract/SKILL.md' -Section '## Short-Path Minimal Plan Contract' -Required 'One `atomic-executor` delegation does single-pass preflight and then executes the plan. Its prompt does not carry `DIRECTIVE: PREFLIGHT VALIDATION ONLY`'
        New-RsrRow -Id 'RSR-SMALL-CONTROLS' -Path '.claude/skills/atomic-plan-contract/SKILL.md' -Section '## Short-Path Minimal Plan Contract' -Required 'Task checks, the phase gate, the final QA loop, an independent `feature-review` after implementation, the pull request, and CI stay required'
        New-RsrRow -Id 'RSR-SMALL-ONE-REVISION' -Path '.claude/skills/atomic-plan-contract/SKILL.md' -Section '## Short-Path Minimal Plan Contract' -Required '`BLOCKED at preflight (before [P0-T1])`, a plan delta, and no checked task', 'One planner revision follows, then a second combined delegation', 'halts the run with `blocked_reason: "validator_failed"`'
        New-RsrRow -Id 'RSR-BOOTSTRAP' -Path '.claude/skills/atomic-plan-contract/SKILL.md' -Section '## Short-Path Minimal Plan Contract' -Required 'the plan holds Phase 0 only, the run stops when that phase is complete, and a resume adds the remaining phases to the same file'
        New-RsrRow -Id 'RSR-NO-PHASE0-ONLY' -Path '.claude/skills/atomic-plan-contract/SKILL.md' -Forbidden 'Execute plan Phase 0 only', 'execute Phase 0 only', 'run Phase 0 only,'
        New-RsrRow -Id 'RSR-STANDARD-SMALL-PATH' -Path '.agents/skills/atomic-plan-contract/references/standard.md' -Required 'either an explicit handoff task to the small-path implementation engineer or the atomic tasks that the plan executor runs, with acceptance criteria in both forms', 'either a placeholder for constrained small-path implementation or the atomic tasks that the plan executor runs', 'a manual-bootstrap plan may hold only Phase 0 until the run resumes'
        New-RsrRow -Id 'RSR-EXEC-ESCALATION' -Path "$sources/agents/atomic-executor.md", '.claude/agents/atomic-executor.md' -Section '## Blocking Protocol' -Required 'Finish the task in hand, or revert its uncommitted edits', 'Commit finished tasks and leave every other task unchecked, including a phase gate that is still running', '`plan-path: <path>` and the line `ROUTE-ESCALATION: <signal> at [P#-T#]`'
        New-RsrRow -Id 'RSR-EXEC-ONE-STOP' -Path "$sources/agents/atomic-executor.md", '.claude/agents/atomic-executor.md' -Section '## Blocking Protocol' -Required 'After execution begins, do not block, with one permitted stop', 'takes precedence over `## Persistence Across Turns` and `## Completion Requirements`'
        New-RsrRow -Id 'RSR-SMALL-COMBINED' -Path "$sources/agents/atomic-executor.md", '.claude/agents/atomic-executor.md' -Section '## Blocking Protocol' -Required 'or of a small-path plan'
        New-RsrRow -Id 'TCC-START-FROM-BLOCK' -Path "$sources/agents/atomic-executor.md", '.claude/agents/atomic-executor.md' -Section '## Blocking Protocol' -Required 'start each code task from its `Context:` block'
        New-RsrRow -Id 'RSR-ORCH-RISK-RULE' -Path "$sources/agents/orchestrator.md", '.claude/agents/orchestrator.md' -Section '## Change Budget Routing' -Required 'record the risk signals in `route_decision` before selecting the route', '**Small path** (every risk signal is false)', '**Large path** (a risk signal is true' -Forbidden 'production files', 'The first action is always to estimate'
        New-RsrRow -Id 'RSR-ORCH-RISK-RULE' -Path '.claude/skills/orchestrate/SKILL.md' -Section '## Route Decision and Small Path' -Required '`gate_or_validator_change`', '`cross_module_contract_change`', '`security_sensitive_change`', '`concurrency_or_ordering`', '`persistent_data_change`', '`classifier_or_model_logic`', '`cause_unknown`', '`no_floor_signal`', '`floor_signal_present`', '`signals_invalid`'
        New-RsrRow -Id 'RSR-RECORD-REQUIRED' -Path '.claude/skills/orchestrate/SKILL.md' -Section '## Route Decision and Small Path' -Required 'Before selecting the route of a new standalone run, record `route_decision`'
        New-RsrRow -Id 'RSR-FILE-COUNT-NOT-INPUT' -Path '.claude/skills/orchestrate/SKILL.md' -Section '## Route Decision and Small Path' -Required 'File count is not an input'
        New-RsrRow -Id 'RSR-SIZE-TAKES-LARGE' -Path '.claude/skills/orchestrate/SKILL.md' -Section '## Route Decision and Small Path' -Required 'an item whose plan would need `## Size Justification` takes `large`'
        New-RsrRow -Id 'RSR-SMALL-COMBINED' -Path '.claude/skills/orchestrate/SKILL.md' -Section '## Route Decision and Small Path' -Required 'one combined `atomic-executor` delegation for preflight and execution'
        New-RsrRow -Id 'RSR-SMALL-CONTROLS' -Path '.claude/skills/orchestrate/SKILL.md' -Section '## Route Decision and Small Path' -Required 'independent `feature-review`, the pull request, and the S9 CI gate'
        New-RsrRow -Id 'RSR-SMALL-ONE-REVISION' -Path '.claude/skills/orchestrate/SKILL.md' -Section '## Route Decision and Small Path' -Required 'one planner revision and a second combined delegation follow', 'a second such stop halts the run with `blocked_reason: "validator_failed"`'
        New-RsrRow -Id 'RSR-ORCH-ESCALATION-STEPS' -Path '.claude/skills/orchestrate/SKILL.md' -Section '## Route Decision and Small Path' -Required 'or when the orchestrator finds the risk itself, for example from a review finding', 'In one checkpoint write, set the signal to `true`, `route` to `large`, `reason` to `floor_signal_present`, and `escalated_from` to `small`', '`route_id` and `path_selected` to `large` with the `large` lists of `config/orchestration-routing.json`', '`next_step` to `S2_research`', 'Change the `- Work Mode:` marker of `issue.md` to the same value', 'revises the same plan file, keeps checked tasks, and replaces unchecked ones', 'insert `S2_research` in `completed_steps` before `S3_promotion`'
        New-RsrRow -Id 'RSR-GAPS' -Path '.claude/skills/orchestrate/SKILL.md' -Section '## Route Decision and Small Path' -Required 'cannot detect a new `small` run that omits the record', 'Codex and Copilot keep their file-count rules', 'Parallel and epic items', 'The installed MCP validator applies'
        New-RsrRow -Id 'RSR-NO-PHASE0-ONLY' -Path '.claude/skills/orchestrate/SKILL.md', '.claude/agents/orchestrator.md' -Forbidden 'Execute plan Phase 0 only', 'execute Phase 0 only', 'run Phase 0 only,'
        New-RsrRow -Id 'RSR-NO-FILE-COUNT-DRIVEN' -Path '.claude/skills/orchestrate/SKILL.md' -Forbidden 'file-count driven'
        New-RsrRow -Id 'RSR-STATE-RULE' -Path "$sources/rules/orchestrator-state.md", '.claude/rules/orchestrator-state.md' -Section '## Invariants (route_decision object)' -Required 'An absent key is valid', '`route_decision must be an object.`', '`route_decision.signals must record every known risk signal, and no other, as true or false.`', '`route_decision.route must be {route}.`', '`route_decision.reason must be {reason}.`', '`route_decision requires route large, but the selected route is small.`', '`route_decision.escalated_from must be absent, null, or small.`', '`route_decision.escalated_from small requires route large.`'
        New-RsrRow -Id 'RSR-ROUTER-RISK-RULE' -Path "$sources/skills/python-change-budget-router.substitutions.json", '.claude/skills/python-change-budget-router/SKILL.md', "$sources/skills/powershell-change-budget-router.substitutions.json", '.claude/skills/powershell-change-budget-router/SKILL.md', "$sources/skills/csharp-change-budget-router.substitutions.json", '.claude/skills/csharp-change-budget-router/SKILL.md' -Required 'the risk rule of `## Route Decision and Small Path` in the `orchestrate` skill selects'
        New-RsrRow -Id 'RSR-SMALL-COMBINED' -Path "$sources/skills/python-change-budget-router.substitutions.json", '.claude/skills/python-change-budget-router/SKILL.md', "$sources/skills/powershell-change-budget-router.substitutions.json", '.claude/skills/powershell-change-budget-router/SKILL.md', "$sources/skills/csharp-change-budget-router.substitutions.json", '.claude/skills/csharp-change-budget-router/SKILL.md', "$sources/skills/feature-promotion-lifecycle.substitutions.json", '.claude/skills/feature-promotion-lifecycle/SKILL.md' -Required 'one combined `atomic_executor` delegation, per `## Short-Path Minimal Plan Contract`'
        New-RsrRow -Id 'RSR-NO-PHASE0-ONLY' -Path "$sources/skills/python-change-budget-router.substitutions.json", '.claude/skills/python-change-budget-router/SKILL.md', "$sources/skills/powershell-change-budget-router.substitutions.json", '.claude/skills/powershell-change-budget-router/SKILL.md', "$sources/skills/csharp-change-budget-router.substitutions.json", '.claude/skills/csharp-change-budget-router/SKILL.md', "$sources/skills/feature-promotion-lifecycle.substitutions.json", '.claude/skills/feature-promotion-lifecycle/SKILL.md' -Forbidden 'Execute plan Phase 0 only', 'execute Phase 0 only', 'run Phase 0 only,'
        New-RsrRow -Id 'RSR-DIRECT-MODE-LIMIT' -Path '.claude/skills/python-change-budget-router/SKILL.md', '.claude/skills/powershell-change-budget-router/SKILL.md', '.claude/skills/csharp-change-budget-router/SKILL.md' -Required '- `1-3` production files', 'production files' -Forbidden '**large path**', 'orchestrated large path'
        New-RsrRow -Id 'RSR-BOOTSTRAP' -Path "$sources/skills/feature-promotion-lifecycle.substitutions.json", '.claude/skills/feature-promotion-lifecycle/SKILL.md' -Required 'When the initial request asks for a manual bootstrap, the plan holds Phase 0 only'
        New-RsrRow -Id 'RSR-STANDARD-ROUTING' -Path '.agents/skills/python-change-budget-router/references/standard.md', '.agents/skills/powershell-change-budget-router/references/standard.md', '.agents/skills/csharp-change-budget-router/references/standard.md' -Required 'to the orchestrated path' -Forbidden 'to the orchestrated large path', 'to the large path'
        New-RsrRow -Id 'RSR-DIRECT-MODE-LIMIT' -Path "$sources/rules/powershell.md", '.claude/rules/powershell.md' -Section '## Change Budget' -Required '1-3 production PowerShell files', 'belongs on the orchestrated path', 'unless the checkpoint selects an exempt route' -Forbidden 'large path'
        New-RsrRow -Id 'RSR-DIRECT-MODE-LIMIT' -Path "$sources/agents/python-typed-engineer.md", '.claude/agents/python-typed-engineer.md', "$sources/agents/powershell-typed-engineer.md", '.claude/agents/powershell-typed-engineer.md' -Section '## Workflow' -Required 'direct mode (1-3 production files)', 'orchestrated escalation through `/orchestrate`' -Forbidden 'large-path', 'large path'
        New-RsrRow -Id 'RSR-DIRECT-MODE-LIMIT' -Path '.claude/agents/python-typed-engineer.md', '.claude/agents/powershell-typed-engineer.md', '.claude/skills/invoke-python-engineer/SKILL.md', '.claude/skills/invoke-powershell-engineer/SKILL.md' -Required 'the 1-3 production-file direct-mode budget with routing to the orchestrated path above it' -Forbidden 'large path', 'large-path', 'fits the small path'
        New-RsrRow -Id 'RSR-DIRECT-MODE-LIMIT' -Path '.claude/agents/csharp-typed-engineer.md', '.claude/skills/invoke-csharp-engineer/SKILL.md', "$claudeBundle/.claude-variants/csharp-legacy/agents/csharp-typed-engineer.md", "$claudeBundle/.claude-variants/csharp-legacy/skills/invoke-csharp-engineer/SKILL.md" -Required 'the 1-3 production-file direct-mode budget' -Forbidden 'small-path budget', 'fits the small path'
        New-RsrRow -Id 'RSR-STANDARD-ROUTING' -Path '.agents/skills/invoke-python-engineer/references/standard.md' -Required 'routing to the orchestrated path above it' -Forbidden 'large path'
        New-RsrRow -Id 'RSR-STANDARD-ROUTING' -Path '.agents/skills/invoke-csharp-engineer/references/standard.md' -Required 'production-file direct-mode budget' -Forbidden 'small-path budget'
        New-RsrRow -Id 'RSR-NO-FILE-COUNT-DRIVEN' -Path '.claude/skills/epic-orchestrate/SKILL.md', '.claude/skills/parallel-orchestrate/SKILL.md' -Required '`route` governs only agents, skills, and MCP tools' -Forbidden 'file-count driven'
        New-RsrRow -Id 'RSR-MEMORY-RISK-RULE' -Path "$claudeBundle/.claude/agent-memory/orchestrator/feedback_small_bug_uses_minor_audit.md", "$claudeBundle/.claude/agent-memory/orchestrator/MEMORY.md" -Required '## Route Decision and Small Path' -Forbidden '1-3 production'
        New-RsrRow -Id 'RSR-ROUTE-DESCRIPTION' -Path 'config/orchestration-routing.json', 'extensions/drm-harness/resources/config/orchestration-routing.json', "$claudeBundle/config/orchestration-routing.json" -Required 'Minor-audit path for small work, as selected by the risk rule on Claude Code or by the language budget on Codex.', 'Full feature or bug path for work outside the small path, as selected by the risk rule on Claude Code or by the language budget on Codex.' -Forbidden 'inside the applicable language budget', 'outside small-path budget'
        New-RsrRow -Id 'RSR-LEDGER-ENTRY' -Path '.dev/engineering/process-reductions/0020-risk-scaled-small-path.md' -Required 'the Phase-0-only run', 'the separate small-path preflight', 'research and specification', 'config/orchestration-routing.json', 'extensions/drm-harness/resources/claude-customizations/.claude/agent-memory/orchestrator/MEMORY.md', 'extensions/drm-harness/resources/claude-customizations/.claude/agent-memory/orchestrator/feedback_small_bug_uses_minor_audit.md', 'extensions/drm-harness/resources/claude-customizations/config/orchestration-routing.json', 'extensions/drm-harness/resources/config/orchestration-routing.json'
        New-RsrRow -Id 'RSR-GAPS' -Path '.dev/engineering/process-reductions/0020-risk-scaled-small-path.md' -Required 'omits `route_decision`', 'Codex', 'Copilot', 'Parallel and epic items', 'installed MCP validator', '`evaluate_minor_audit_eligibility`'
    )
}

Describe 'risk-scaled route instruction text (issue #1336)' {
    BeforeAll {
        $script:RepoRoot = (Resolve-Path "$PSScriptRoot/../../..").Path

        # Return one file, or its first section with the given heading, with whitespace collapsed.
        # A substitution file gives its replacement texts, which are the generated Claude text.
        function Get-RsrText {
            param([Parameter(Mandatory)][string] $Path, [string] $Section = '')

            $text = Get-Content -LiteralPath (Join-Path $script:RepoRoot $Path) -Raw
            if ($Path.EndsWith('.substitutions.json')) { $text = @(($text | ConvertFrom-Json).substitutions.replace) -join "`n" }
            if ($Section) {
                $level = ($Section -split ' ')[0].Length
                $match = [regex]::Match($text, "(?ms)^$([regex]::Escape($Section))[ \t]*\r?$.*?(?=^#{1,$level} |\z)")
                $text = $match.Value
            }
            return ($text -replace '\s+', ' ')
        }
    }

    It '<Id> <Copy>' -ForEach $script:TextRow {
        # Act
        $text = Get-RsrText -Path $Copy -Section $Section
        $missing = @($Required | Where-Object { -not $text.Contains($_) })
        $stale = @($Forbidden | Where-Object { $text.Contains($_) })

        # Assert
        $text | Should -Not -BeNullOrEmpty -Because "$Copy must keep '$Section'"
        $missing | Should -BeNullOrEmpty -Because "$Copy must state each sentence"
        $stale | Should -BeNullOrEmpty -Because "$Copy must not keep a superseded statement"
    }

    It 'RSR-ROUTE-CONFIG keeps feature-review on the small route' {
        $routes = (Get-Content -LiteralPath (Join-Path $script:RepoRoot 'config/orchestration-routing.json') -Raw | ConvertFrom-Json).routes
        $routes.small.required_agents | Should -Contain 'feature-review'
        $routes.large.requires_pr_gate | Should -BeTrue
    }

    It 'RSR-NO-REMOVED-HEADING leaves no Claude instruction file that names a removed heading' {
        # Arrange
        $roots = @('.claude/skills', '.claude/agents', '.claude/rules') | ForEach-Object { Join-Path $script:RepoRoot $_ }

        # Act
        $files = @(Get-ChildItem -LiteralPath $roots -Filter '*.md' -File -Recurse | Where-Object {
                (Get-Content -LiteralPath $_.FullName -Raw) -match 'Minimal-Audit Directive Contract|Phase-0-Only Execution Contract'
            })

        # Assert
        $files.Name | Should -BeNullOrEmpty
    }

    It 'RSR-CODEX-UNCHANGED keeps the separate Phase 0 run in <_>' -ForEach @('python-change-budget-router', 'powershell-change-budget-router', 'csharp-change-budget-router', 'feature-promotion-lifecycle') {
        Get-RsrText -Path ".agents/skills/$_/SKILL.md" | Should -Match '(?i)execute (plan )?Phase 0 only'
    }
}
