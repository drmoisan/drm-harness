Set-StrictMode -Version Latest

# Contract guard for issue #1097: the planning contract, its mirrored copies, and the
# surfaces that restate it carry the planning-side wording of the process-reduction
# work. Each `PCW-` row reads one file in place with whitespace runs collapsed; the
# suite writes nothing.

BeforeDiscovery {
    $resources = 'extensions/drm-harness/resources'
    $script:ContractCopy = @(
        @{ Copy = 'CLAUDE'; Path = '.claude/skills/atomic-plan-contract/SKILL.md' }
        @{ Copy = 'AGENTS'; Path = '.agents/skills/atomic-plan-contract/SKILL.md' }
        @{ Copy = 'CLAUDE-BUNDLE'; Path = "$resources/claude-customizations/.claude/skills/atomic-plan-contract/SKILL.md" }
        @{ Copy = 'AGENTS-BUNDLE'; Path = "$resources/codex-and-agents-customizations/.agents/skills/atomic-plan-contract/SKILL.md" }
    )

    $briefCopy = @(
        @{ Copy = 'CLAUDE'; Path = '.claude/skills/execution-environment/SKILL.md' }
        @{ Copy = 'AGENTS'; Path = '.agents/skills/execution-environment/SKILL.md' }
        @{ Copy = 'CLAUDE-BUNDLE'; Path = "$resources/claude-customizations/.claude/skills/execution-environment/SKILL.md" }
        @{ Copy = 'AGENTS-BUNDLE'; Path = "$resources/codex-and-agents-customizations/.agents/skills/execution-environment/SKILL.md" }
    )
    # Deferred brief facts of stages C and D; each is read from its own section only.
    $briefCheck = @(
        @{ Check = 'MERGE-GUARD'; Section = 'Hook Execution Context'; Required = @('enforce-epic-merge-gate-review.ps1', 'REVIEW_GATE_NOT_PASSED') }
        @{ Check = 'MERGE-TEXT'; Section = 'Command-Text Restrictions'; Required = @('REVIEW_GATE_HEAD_UNRESOLVED', 'git commit -F') }
        @{ Check = 'JOIN'; Section = 'CI Shape and Required Checks'; Required = @('review_mode', 'merge_status: ci_green') }
        @{ Check = 'CHECKPOINT-ROUTE'; Section = 'MCP Surfaces Run the Installed Extension'; Required = @('--require-complete') }
        @{ Check = 'CONCURRENT-CONTRACT-TEST'; Section = 'Contract Tests That Pin Mirrored Files'; Required = @('concurrent-review-skill-contract.Tests.ps1') }
        @{ Check = 'LIGHT-ROUTE'; Section = 'MCP Surfaces Run the Installed Extension'; Required = @('invariant 8') }
        @{ Check = 'LIGHT-CONTRACT-TEST'; Section = 'Contract Tests That Pin Mirrored Files'; Required = @('light-remediation-skill-contract.Tests.ps1') }
    )
    # The two planner agents and their bundles restate the G13 guideline.
    $script:PlannerAgent = @(
        @{ Id = 'CLAUDE-PLANNER'; Path = '.claude/agents/atomic-planner.md' }
        @{ Id = 'CLAUDE-PLANNER-BUNDLE'; Path = "$resources/claude-customizations/.claude/agents/atomic-planner.md" }
        @{ Id = 'COPILOT-PLANNER'; Path = '.github/agents/atomic_planning.agent.md' }
        @{ Id = 'COPILOT-PLANNER-BUNDLE'; Path = "$resources/customizations/.github/agents/atomic_planning.agent.md" }
    )
    $script:ModeSurface = @(
        @{ Id = 'HANDOFF-CLAUDE'; Path = '.claude/skills/remediation-handoff-atomic-planner/SKILL.md' }
        @{ Id = 'HANDOFF-AGENTS'; Path = '.agents/skills/remediation-handoff-atomic-planner/SKILL.md' }
        @{ Id = 'COPILOT-ORCH'; Path = '.github/agents/orchestrator.agent.md' }
    )
    $script:BriefRow = @(foreach ($check in $briefCheck) {
            foreach ($copy in $briefCopy) {
                @{ Check = $check.Check; Section = $check.Section; Required = $check.Required; Copy = $copy.Copy; Path = $copy.Path }
            }
        })

    # The design check of single-pass preflight: the contract copies and the executor surfaces
    # that restate it carry the same five tokens.
    $designToken = @(
        'Run the design check',
        'no new delegation',
        'no new artifact',
        'the task that implements it and the test that would fail if the rule were broken',
        'is a substantive defect'
    )
    $script:DesignCopyRow = @(foreach ($copy in $script:ContractCopy) {
            @{ Copy = $copy.Copy; Path = $copy.Path; Required = $designToken }
        })
    $script:DesignExecutorRow = @(
        @{ Id = 'CLAUDE-EXEC'; Path = '.claude/agents/atomic-executor.md'; Required = $designToken }
        @{ Id = 'CLAUDE-EXEC-BUNDLE'; Path = "$resources/claude-customizations/.claude/agents/atomic-executor.md"; Required = $designToken }
        @{ Id = 'CODEX-EXEC'; Path = '.codex/agents/atomic-executor.toml'; Required = $designToken }
        @{ Id = 'CODEX-EXEC-BUNDLE'; Path = "$resources/codex-and-agents-customizations/.codex/agents/atomic-executor.toml"; Required = $designToken }
        @{ Id = 'COPILOT-EXEC'; Path = '.github/agents/atomic_executor.agent.md'; Required = $designToken }
        @{ Id = 'COPILOT-CS-EXEC'; Path = '.github/agents/csharp-atomic-executor.agent.md'; Required = $designToken }
        @{ Id = 'COPILOT-PS-EXEC'; Path = '.github/agents/powershell-atomic-executor.agent.md'; Required = $designToken }
        @{ Id = 'COPILOT-PY-EXEC'; Path = '.github/agents/python-atomic-executor.agent.md'; Required = $designToken }
    )
    $script:DesignDelegationRow = @(
        @{ Id = 'CLAUDE-EXEC'; Path = '.claude/agents/atomic-executor.md' }
        @{ Id = 'CLAUDE-EXEC-BUNDLE'; Path = "$resources/claude-customizations/.claude/agents/atomic-executor.md" }
    )

    # Every policy-read surface outside the contract, including the Copilot review prompt,
    # whose phase0-instructions-read.md bullet the owner ruled outside the baseline hold.
    $surfaceForbidden = @(
        'repo-policy reading', 'phase0-instructions-read', 'captures policy reads',
        'Phase 0 tasks that cover', 'Mandatory Policy & Research', 'Compliance & Context'
    )
    $script:PolicyReadSurface = @(
        @{ Id = 'HANDOFF-CLAUDE'; Path = '.claude/skills/remediation-handoff-atomic-planner/SKILL.md'; Forbidden = $surfaceForbidden }
        @{ Id = 'COPILOT-EXEC'; Path = '.github/agents/atomic_executor.agent.md'; Forbidden = $surfaceForbidden }
        @{ Id = 'COPILOT-CS-EXEC'; Path = '.github/agents/csharp-atomic-executor.agent.md'; Forbidden = $surfaceForbidden }
        @{ Id = 'COPILOT-PS-EXEC'; Path = '.github/agents/powershell-atomic-executor.agent.md'; Forbidden = $surfaceForbidden }
        @{ Id = 'COPILOT-PY-EXEC'; Path = '.github/agents/python-atomic-executor.agent.md'; Forbidden = $surfaceForbidden }
        @{ Id = 'COPILOT-ORCH'; Path = '.github/agents/orchestrator.agent.md'; Forbidden = $surfaceForbidden }
        @{ Id = 'COPILOT-CS-ORCH'; Path = '.github/agents/csharp-orchestrator.agent.md'; Forbidden = $surfaceForbidden }
        @{ Id = 'COPILOT-PS-ORCH'; Path = '.github/agents/powershell-orchestrator.agent.md'; Forbidden = $surfaceForbidden }
        @{ Id = 'COPILOT-PY-ORCH'; Path = '.github/agents/python-orchestrator.agent.md'; Forbidden = $surfaceForbidden }
        @{ Id = 'COPILOT-PLANNING'; Path = '.github/agents/atomic_planning.agent.md'; Forbidden = $surfaceForbidden }
        @{ Id = 'COPILOT-CS-PLANNING'; Path = '.github/agents/csharp-atomic-planning.agent.md'; Forbidden = $surfaceForbidden }
        @{ Id = 'COPILOT-PS-PLANNING'; Path = '.github/agents/powershell-atomic-planning.agent.md'; Forbidden = $surfaceForbidden }
        @{ Id = 'COPILOT-PY-PLANNING'; Path = '.github/agents/python-atomic-planning.agent.md'; Forbidden = $surfaceForbidden }
        @{ Id = 'HARD-LOCK-PROMPT'; Path = '.github/prompts/execute-hard-lock.prompt.md'; Forbidden = $surfaceForbidden }
        @{ Id = 'HARD-LOCK-CODEX'; Path = '.github/codex/execute-hard-lock.prompt.md'; Forbidden = $surfaceForbidden }
        @{ Id = 'PLAN-TEMPLATE'; Path = '.dev/templates/feature/plan.yyyy-MM-ddTHH-mm.md'; Forbidden = $surfaceForbidden }
        @{ Id = 'ARCHITECTURE-DOC'; Path = '.dev/engineering/claude-code-architecture.md'; Forbidden = $surfaceForbidden + @('Phase 0 policy reads') }
        @{ Id = 'REVIEW-PROMPT'; Path = '.github/prompts/review-feature.prompt.md'; Forbidden = $surfaceForbidden }
    )

    # The requirement test inventory of issue #1332: each contract sentence is read from its own section.
    $inventoryPreflight = [ordered]@{
        'LIST-FIRST'        = 'Before reading the plan''s inventory, the preflight executor lists every testable requirement of the feature''s spec.md'
        'LIST-FALLBACK'     = 'or the Acceptance Criteria of issue.md when the folder has no spec.md'
        'LIST-KINDS'        = 'section by section: each rule, parameter, field, boundary, and error code'
        'COMPARE'           = 'compares that list with the inventory and the task text'
        'ROUND-ONE'         = 'settles every difference in round one, either in place or as a `PREFLIGHT-DEFECT:` line'
        'OWN-IMPLEMENTS'    = 'An existing task can own a test when the task implements the requirement and the test verifies behavior that the task delivers'
        'OWN-PREREQUISITES' = 'everything the test needs is delivered by that task or by an earlier one'
        'OWN-NO-RESHAPE'    = 'adding the test requires no added, removed, split, or reordered task and no change to the design or scope'
        'OWN-NEW-FILE'      = 'Naming a new test file in the task text is not, by itself, a scope change'
        'ADD-ROW'           = 'add a `PF-` row to `## Requirement Test Inventory` and report `PREFLIGHT-FIX:`'
        'ADD-TASK-PATH'     = 'add the test file path to that task''s text when the plan does not name it'
        'ADD-WRITE-SET'     = 'and to `## Write Set` when the plan has that section'
        'CREATE-SECTION'    = 'When the plan has no inventory section, create it only if a test is missing, with only the missing rows'
        'ABSENCE-VALID'     = 'The absence of the section is not a defect'
        'TASK-TEXT-ONLY'    = 'When a test is named only in task text and the section exists, add the row in place'
        'CORRECT-ROW'       = 'Correct in place a row that names the wrong existing task or test, or that uses `NO-TEST:` although a test is possible, when an existing task can own the test'
        'NO-TASK'           = 'A requirement with no implementing task, or whose test no existing task can own, is a substantive defect'
        'OTHER-SUBSTANTIVE' = 'Every design, scope, ordering, or unsatisfiable-condition defect remains substantive'
        'SIZE-LINE'         = 'When added rows take the plan over the size guideline, add a one-line `## Size Justification` if the plan has none'
        'RUN-VALIDATOR'     = 'Run the validator of `## Validator Gate` on the edited plan before returning'
        'FIX-SCOPE'         = 'in task text and the test inventory only'
        'FIX-REGIONS'       = 'edits task text, plan preamble, and test-inventory rows'
        'CLEAR-AFTER-FIX'   = '`PREFLIGHT: ALL CLEAR` may follow in-place fixes'
        'FIX-RECORD'        = '`<FEATURE>/evidence/other/preflight-fixes.<timestamp>.md`'
        'ONE-RETURN'        = 'At most one return.'
    }
    $inventoryGate = [ordered]@{
        'GATE-CLAUSE' = @('G14 reports a `## Requirement Test Inventory` section with no row or with an invalid row', 'The installed MCP validator applies G14 only after the extension release that carries it is installed')
    }
    $inventoryDesign = [ordered]@{
        'SECTION-PLACE' = 'A new plan carries `## Requirement Test Inventory` after its last phase'
        'ONE-ROW'       = 'with one row per testable requirement of the spec'
        'ONE-LINE'      = 'Each row is one physical line'
        'ROW-FORMS'     = @('`- R-001 | <requirement> | <task IDs> | TEST: <named test>`', '`NO-TEST: <reason and evidence>`')
        'ID-PREFIX'     = '`R-` marks a planner row and `PF-` marks a preflight row'
        'EXISTING-TEST' = '`TEST:` may name an existing test that the plan does not edit'
        'NO-TEST-LIMIT' = '`NO-TEST:` is used only when no unit test can observe the requirement'
        'GOVERNS'       = 'The inventory governs where task text is shorter: the named task adds the test'
        'G14-LIMIT'     = 'Rule G14 checks the rows; it cannot detect an omitted requirement'
        'OLD-PLANS'     = 'A plan without the section stays valid'
    }
    $inventorySection = @(
        @{ Heading = 'Single-Pass Preflight'; Level = 3; Checks = $inventoryPreflight }
        @{ Heading = 'Validator Gate (Mandatory)'; Level = 2; Checks = $inventoryGate }
        @{ Heading = 'Design-Level Plan Contract (Mandatory)'; Level = 2; Checks = $inventoryDesign }
    )
    $script:InventoryContractRow = @(foreach ($section in $inventorySection) {
            foreach ($check in $section.Checks.GetEnumerator()) {
                foreach ($copy in $script:ContractCopy) {
                    @{ Check = $check.Key; Required = @($check.Value); Heading = $section.Heading; Level = $section.Level; Copy = $copy.Copy; Path = $copy.Path }
                }
            }
        })

    # The execution duties on the eight executor surfaces, and on the Codex executor skill and its bundle.
    $completionDuty = 'Before completion, confirm that the test of every `TEST:` row in `## Requirement Test Inventory` exists and passes'
    $addMissingDuty = "add a missing one under the row's task."
    $executorCheck = [ordered]@{
        'LIST'        = @("list every spec requirement before reading the plan's inventory", 'a gap with no task to own it is a substantive defect, and any other missing test is fixed in place as an inventory row')
        'FIX-SCOPE'   = @('in task text and the test inventory only')
        'COMPLETION'  = @($completionDuty)
        'ADD-MISSING' = @($addMissingDuty)
    }
    $script:InventoryExecutorRow = @(foreach ($check in $executorCheck.GetEnumerator()) {
            foreach ($row in $script:DesignExecutorRow) {
                @{ Check = $check.Key; Required = $check.Value; Id = $row.Id; Path = $row.Path }
            }
        })
    $executorSkill = '.agents/skills/atomic-executor/SKILL.md'
    $script:InventorySkillRow = @(foreach ($copy in @(@{ Id = 'CODEX'; Path = $executorSkill }, @{ Id = 'CODEX-BUNDLE'; Path = "$resources/codex-and-agents-customizations/$executorSkill" })) {
            @{ Check = 'FIX-SCOPE'; Required = @('in task text and the test inventory only'); Id = $copy.Id; Path = $copy.Path }
            @{ Check = 'COMPLETION'; Required = @($completionDuty, $addMissingDuty); Id = $copy.Id; Path = $copy.Path }
        })
    $script:InventoryReviewRow = @(foreach ($review in @(
                @{ Id = 'CLAUDE'; Path = '.claude/agents/feature-review.md'; Bundle = 'claude-customizations' }
                @{ Id = 'CODEX'; Path = '.codex/agents/feature-review.toml'; Bundle = 'codex-and-agents-customizations' }
                @{ Id = 'CODEX-REVIEWER'; Path = '.codex/agents/feature-reviewer.toml'; Bundle = 'codex-and-agents-customizations' }
                @{ Id = 'COPILOT'; Path = '.github/agents/feature-review.agent.md'; Bundle = 'customizations' }
            )) {
            @{ Id = $review.Id; Path = $review.Path }
            @{ Id = "$($review.Id)-BUNDLE"; Path = "$resources/$($review.Bundle)/$($review.Path)" }
        })
}

Describe 'Planning contract wording' {
    BeforeAll {
        # Walk up from this file so the suite does not depend on the working directory.
        $script:RepoRoot = Split-Path -Parent (Split-Path -Parent (Split-Path -Parent $PSScriptRoot))

        <#
        .SYNOPSIS
            Returns the text of a repository file with whitespace runs collapsed.
        .PARAMETER RelativePath
            The repository-relative path of the file.
        .OUTPUTS
            [string] The collapsed file text.
        #>
        function Get-PcwSurfaceText {
            [CmdletBinding()]
            [OutputType([string])]
            param(
                [Parameter(Mandatory = $true)]
                [string] $RelativePath
            )

            $path = Join-Path -Path $script:RepoRoot -ChildPath $RelativePath
            return ([System.IO.File]::ReadAllText($path) -replace '\s+', ' ')
        }

        <#
        .SYNOPSIS
            Returns one section of a repository file with whitespace runs collapsed.
        .PARAMETER RelativePath
            The repository-relative path of the file.
        .PARAMETER Heading
            The section heading text, without the leading hashes.
        .PARAMETER Level
            The heading level; the section ends at the next heading of this level or higher.
        .OUTPUTS
            [string] The collapsed section text, or an empty string when the heading is absent.
        #>
        function Get-PcwSectionText {
            [CmdletBinding()]
            [OutputType([string])]
            param(
                [Parameter(Mandatory = $true)]
                [string] $RelativePath,

                [Parameter(Mandatory = $true)]
                [string] $Heading,

                [ValidateRange(1, 6)]
                [int] $Level = 2
            )

            $path = Join-Path -Path $script:RepoRoot -ChildPath $RelativePath
            $text = [System.IO.File]::ReadAllText($path).Replace("`r`n", "`n")
            $start = $text.IndexOf("`n$('#' * $Level) $Heading`n", [System.StringComparison]::Ordinal)
            if ($start -lt 0) {
                return ''
            }
            $next = [regex]::Match($text.Substring($start + 1), "\n#{1,$Level} ")
            $end = if ($next.Success) { $start + 1 + $next.Index } else { $text.Length }
            return ($text.Substring($start, $end - $start) -replace '\s+', ' ')
        }
    }

    It 'PCW-STANDING-RULE-<Copy> states the process-reduction ledger rule' -ForEach $script:ContractCopy {
        # Arrange
        $required = @(
            '`.dev/engineering/process-reductions/` exists',
            'adds its ledger entry in the same commit',
            'One-off waivers for a single item are not entries.'
        )

        # Act
        $text = Get-PcwSurfaceText -RelativePath $Path
        $missing = @($required | Where-Object { -not $text.Contains($_) })

        # Assert
        $text.Contains('## Process-Reduction Ledger') | Should -BeTrue -Because "$Path must carry the standing-rule section"
        $missing | Should -BeNullOrEmpty -Because "$Path must state the planning-side ledger rule"
    }

    It 'PCW-TASK-TARGET-<Copy> states the task target after the size guideline' -ForEach $script:ContractCopy {
        # Arrange
        $text = Get-PcwSurfaceText -RelativePath $Path

        # Act
        $guideline = $text.IndexOf('**Size guideline.**', [System.StringComparison]::Ordinal)
        $target = $text.IndexOf('**Task target.**', [System.StringComparison]::Ordinal)
        $range = $text.IndexOf('15 to 20', [System.StringComparison]::Ordinal)

        # Assert
        $guideline | Should -BeGreaterOrEqual 0 -Because "$Path must keep the size guideline bullet"
        $target | Should -BeGreaterThan $guideline -Because "$Path must place the task target after the size guideline"
        $range | Should -BeGreaterThan $target -Because "$Path must state the 15 to 20 task target in that bullet"
    }

    It 'PCW-SIZE-GUIDELINE-<Copy> states the lowered guideline and its cutoff in the size bullet' -ForEach $script:ContractCopy {
        # Arrange
        $text = Get-PcwSurfaceText -RelativePath $Path
        $guideline = $text.IndexOf('**Size guideline.**', [System.StringComparison]::Ordinal)
        $target = $text.IndexOf('**Task target.**', [System.StringComparison]::Ordinal)

        # Act
        $bullet = if ($guideline -ge 0 -and $target -gt $guideline) { $text.Substring($guideline, $target - $guideline) } else { '' }

        # Assert
        $bullet | Should -Not -BeNullOrEmpty -Because "$Path must keep the size guideline bullet before the task target"
        $bullet.Contains('20 canonical tasks and 250 physical lines') | Should -BeTrue -Because "$Path must state the lowered guideline"
        $bullet.Contains('PLAN_GUIDELINE_CUTOFF') | Should -BeTrue -Because "$Path must name the cutoff that keeps older plans on the legacy pair"
        $text.Contains('40 tasks or 400 lines') | Should -BeFalse -Because "$Path must not state the superseded guideline"
    }

    It 'PCW-SIZE-AGENT-<Id> states the lowered guideline with its cutoff' -ForEach $script:PlannerAgent {
        # Arrange / Act
        $text = Get-PcwSurfaceText -RelativePath $Path

        # Assert
        $text.Contains('PLAN_GUIDELINE_CUTOFF') | Should -BeTrue -Because "$Path must name the cutoff"
        $text.Contains('40 tasks or 400 lines') | Should -BeFalse -Because "$Path must not state the superseded guideline"
    }

    It 'PCW-POLICY-READ-REMOVED-<Copy> carries no routine policy-read requirement' -ForEach $script:ContractCopy {
        # Arrange
        $forbidden = @(
            'policy reading',
            'policy reads in required order',
            'policy-read evidence artifact',
            'tasks to read policy files',
            'phase0-instructions-read.md'
        )

        # Act
        $text = Get-PcwSurfaceText -RelativePath $Path
        $held = @($forbidden | Where-Object { $text.IndexOf($_, [System.StringComparison]::OrdinalIgnoreCase) -ge 0 })

        # Assert
        $held | Should -BeNullOrEmpty -Because "$Path must not require the routine policy-read task"
        $text.Contains('stays valid') | Should -BeTrue -Because "$Path must state that a plan that keeps the task stays valid"
    }

    It 'PCW-SURFACE-<Id> carries no routine policy-read requirement' -ForEach $script:PolicyReadSurface {
        # Arrange
        $text = Get-PcwSurfaceText -RelativePath $Path

        # Act
        $held = @($Forbidden | Where-Object { $text.IndexOf($_, [System.StringComparison]::OrdinalIgnoreCase) -ge 0 })

        # Assert
        $held | Should -BeNullOrEmpty -Because "$Path must not require the routine policy-read task or its artifact"
    }

    It 'PCW-BRIEF-<Check>-<Copy> states the deferred fact in its section' -ForEach $script:BriefRow {
        # Arrange
        $sectionText = Get-PcwSectionText -RelativePath $Path -Heading $Section

        # Act
        $missing = @($Required | Where-Object { -not $sectionText.Contains($_) })

        # Assert
        $sectionText | Should -Not -BeNullOrEmpty -Because "$Path must keep the section '$Section'"
        $missing | Should -BeNullOrEmpty -Because "$Path must state the fact in '$Section'"
    }

    It 'PCW-LIGHT-WORDING-<Copy> names the light cycle in the single-pass preflight section' -ForEach $script:ContractCopy {
        # Arrange
        $sectionText = Get-PcwSectionText -RelativePath $Path -Heading 'Single-Pass Preflight' -Level 3

        # Act
        $named = $sectionText.Contains('`Remediation-Mode: light`')

        # Assert
        $sectionText | Should -Not -BeNullOrEmpty -Because "$Path must keep the single-pass preflight section"
        $named | Should -BeTrue -Because "$Path must state how a light cycle relates to preflight"
    }

    It 'PCW-MODE-LIGHT-<Id> names the third remediation mode' -ForEach $script:ModeSurface {
        # Arrange
        $text = Get-PcwSurfaceText -RelativePath $Path

        # Act
        $named = $text.Contains('`Remediation-Mode: light`')

        # Assert
        $named | Should -BeTrue -Because "$Path must name the light mode that the orchestrate skill defines"
    }

    It 'PCW-DESIGN-CHECK-<Copy> states the design check in the single-pass preflight section' -ForEach $script:DesignCopyRow {
        # Arrange / Act
        $sectionText = Get-PcwSectionText -RelativePath $Path -Heading 'Single-Pass Preflight' -Level 3
        $missing = @($Required | Where-Object { -not $sectionText.Contains($_) })

        # Assert
        $sectionText | Should -Not -BeNullOrEmpty -Because "$Path must keep the single-pass preflight section"
        $missing | Should -BeNullOrEmpty -Because "$Path must state the design check in that section"
    }

    It 'PCW-DESIGN-CHECK-EXEC-<Id> states the design check on the executor surface' -ForEach $script:DesignExecutorRow {
        # Arrange / Act
        $text = Get-PcwSurfaceText -RelativePath $Path
        $missing = @($Required | Where-Object { -not $text.Contains($_) })

        # Assert
        $missing | Should -BeNullOrEmpty -Because "$Path must state the design check"
    }

    It 'PCW-DESIGN-CHECK-NO-DELEGATION-<Id> grants the Claude executor no delegation tool' -ForEach $script:DesignDelegationRow {
        # Arrange
        $path = Join-Path -Path $script:RepoRoot -ChildPath $Path
        $text = [System.IO.File]::ReadAllText($path).Replace("`r`n", "`n")
        $match = [regex]::Match($text, '(?s)\ntools:\n(?<tools>.*?)\nskills:\n')

        # Act
        $entries = if ($match.Success) { @($match.Groups['tools'].Value -split "`n" | ForEach-Object { $_.Trim().TrimStart('-').Trim().Trim('"') }) } else { @() }
        $delegating = @($entries | Where-Object { $_ -match '^Agent' })

        # Assert
        $entries | Should -Not -BeNullOrEmpty -Because "$Path must declare a tools list before skills"
        $delegating | Should -BeNullOrEmpty -Because "$Path must not gain a delegation tool"
    }

    It 'PCW-INV-<Check>-<Copy> states the inventory sentence in its contract section' -ForEach $script:InventoryContractRow {
        # Arrange / Act
        $sectionText = Get-PcwSectionText -RelativePath $Path -Heading $Heading -Level $Level
        $missing = @($Required | Where-Object { -not $sectionText.Contains($_) })

        # Assert
        $sectionText | Should -Not -BeNullOrEmpty -Because "$Path must keep the section '$Heading'"
        $missing | Should -BeNullOrEmpty -Because "$Path must state the sentence in '$Heading'"
    }

    It 'PCW-INV-PHASE0-ONCE-<Copy> keeps the short-path paragraphs in Phase 0 Requirements and states the Output Summary paragraph once' -ForEach $script:ContractCopy {
        # Arrange
        # Issue #1335 keeps a copy of the artifact list in Non-Overridable Evidence Path Clause.
        $artifactList = 'For short-path/minimal-audit plans, Phase 0 evidence is incomplete unless these artifacts exist:'
        $outputSummary = '`Output Summary:` is mandatory for each command-step artifact'

        # Act
        $text = Get-PcwSurfaceText -RelativePath $Path
        $sectionText = Get-PcwSectionText -RelativePath $Path -Heading 'Phase 0 Requirements'

        # Assert
        [regex]::Matches($text, [regex]::Escape($outputSummary)).Count | Should -Be 1 -Because "$Path must state '$outputSummary' once"
        foreach ($paragraph in @($artifactList, $outputSummary)) {
            $sectionText.Contains($paragraph) | Should -BeTrue -Because "$Path must keep '$paragraph' in Phase 0 Requirements"
        }
    }

    It 'PCW-INV-EXEC-<Check>-<Id> states the inventory duty on the executor surface' -ForEach $script:InventoryExecutorRow {
        # Arrange / Act
        $text = Get-PcwSurfaceText -RelativePath $Path
        $missing = @($Required | Where-Object { -not $text.Contains($_) })

        # Assert
        $missing | Should -BeNullOrEmpty -Because "$Path must state the inventory duty"
    }

    It 'PCW-INV-SKILL-<Check>-<Id> states the inventory duty in the Codex executor skill' -ForEach $script:InventorySkillRow {
        # Arrange / Act
        $text = Get-PcwSurfaceText -RelativePath $Path
        $missing = @($Required | Where-Object { -not $text.Contains($_) })

        # Assert
        $missing | Should -BeNullOrEmpty -Because "$Path must state the inventory duty"
    }

    It 'PCW-INV-REVIEW-<Id> states the row check, the reason check, and the Blocking severity' -ForEach $script:InventoryReviewRow {
        # Arrange
        $required = @(
            'verify each row: the named test exists and asserts the requirement',
            'or the `NO-TEST:` reason holds.',
            'A failing row is a Blocking finding.'
        )

        # Act
        $text = Get-PcwSurfaceText -RelativePath $Path
        $missing = @($required | Where-Object { -not $text.Contains($_) })

        # Assert
        $missing | Should -BeNullOrEmpty -Because "$Path must state the review duty"
    }

    It 'PCW-INV-REVIEW-PARITY-COPILOT keeps the Copilot feature-review agent byte-identical to its bundle' {
        # Arrange
        $agent = '.github/agents/feature-review.agent.md'
        $source = [System.IO.File]::ReadAllBytes((Join-Path -Path $script:RepoRoot -ChildPath $agent))
        $bundle = [System.IO.File]::ReadAllBytes((Join-Path -Path $script:RepoRoot -ChildPath "extensions/drm-harness/resources/customizations/$agent"))

        # Act
        $identical = [System.Linq.Enumerable]::SequenceEqual($source, $bundle)

        # Assert
        $identical | Should -BeTrue -Because "the bundle copy of $agent must match its source"
    }
}
