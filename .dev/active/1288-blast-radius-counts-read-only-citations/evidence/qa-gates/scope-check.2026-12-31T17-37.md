# scope-check

Timestamp: 2026-12-31T17-37
Command: pwsh -NoProfile -File scripts/harness-generation/Invoke-HarnessGeneration.ps1 -Check; git diff --name-only origin/main...HEAD; git status --porcelain (compared with the plan's Write Set through SCRATCH/issue-1288-scope.py)
EXIT_CODE: 0
Output Summary:
- Generator -Check: exit 0, "harness-generation: no drift". .claude/rules/parallel-orchestration.md and its bundle copy are byte-identical.
- Diff from the merge base of origin/main and HEAD: 55 paths. git status --porcelain before this artifact was written: empty. This artifact and the plan and spec check-offs lie in the feature folder, which the Write Set covers.
- Every listed path is covered by one of the 26 Write Set entries, and every entry covers at least one listed path.
- None of the excluded files is listed: BlastRadius.psm1, BlastRadiusWriteIntent.psm1, BlastRadiusScheduling.psm1, BlastRadiusConflict.psm1, compute-cohorts.sh, _blast_radius_scheduling.py, Invoke-ParallelAdmission.ps1, .claude/agents/atomic-planner.md, or any path under .agents/skills/parallel-plan/. The bundle copies of these files are not listed either.
- The sentence "Hard classes are always edges" is unchanged in .claude/rules/parallel-orchestration.md.
- Verdict: PASS.

## git diff --name-only origin/main...HEAD

```text
.agents/skills/atomic-plan-contract/SKILL.md
.claude/agents/parallel-planner.md
.claude/lib/blast-radius/BlastRadiusAccess.psm1
.claude/rules/parallel-orchestration.md
.claude/skills/atomic-plan-contract/SKILL.md
.claude/skills/parallel-add/SKILL.md
.claude/skills/parallel-plan/SKILL.md
.dev/active/1288-blast-radius-counts-read-only-citations/evidence/baseline/pester-baseline.2026-12-31T16-13.md
.dev/active/1288-blast-radius-counts-read-only-citations/evidence/baseline/powershell-static-baseline.2026-12-31T16-02.md
.dev/active/1288-blast-radius-counts-read-only-citations/evidence/baseline/pytest-baseline.2026-12-31T16-17.md
.dev/active/1288-blast-radius-counts-read-only-citations/evidence/baseline/test-cadence-tier.2026-12-31T00-35.md
.dev/active/1288-blast-radius-counts-read-only-citations/evidence/other/preflight-fixes.2026-12-31T00-58.md
.dev/active/1288-blast-radius-counts-read-only-citations/evidence/other/preflight-fixes.2026-12-31T01-07.md
.dev/active/1288-blast-radius-counts-read-only-citations/evidence/other/preflight-fixes.2026-12-31T17-06.md
.dev/active/1288-blast-radius-counts-read-only-citations/evidence/other/preparation-receipt.2026-12-31T01-08.json
.dev/active/1288-blast-radius-counts-read-only-citations/evidence/other/task-check.P1-T1.2026-12-31T16-21.md
.dev/active/1288-blast-radius-counts-read-only-citations/evidence/other/task-check.P1-T2.2026-12-31T16-23.md
.dev/active/1288-blast-radius-counts-read-only-citations/evidence/other/task-check.P1-T3.2026-12-31T16-27.md
.dev/active/1288-blast-radius-counts-read-only-citations/evidence/other/task-check.P2-T1.2026-12-31T16-36.md
.dev/active/1288-blast-radius-counts-read-only-citations/evidence/other/task-check.P3-T1.2026-12-31T16-46.md
.dev/active/1288-blast-radius-counts-read-only-citations/evidence/other/task-check.P3-T2.2026-12-31T16-52.md
.dev/active/1288-blast-radius-counts-read-only-citations/evidence/other/task-check.P3-T3.2026-12-31T16-52.md
.dev/active/1288-blast-radius-counts-read-only-citations/evidence/other/task-check.P3-T4.2026-12-31T16-55.md
.dev/active/1288-blast-radius-counts-read-only-citations/evidence/other/task-check.P3-T5.2026-12-31T16-58.md
.dev/active/1288-blast-radius-counts-read-only-citations/evidence/other/task-check.P3-T5.2026-12-31T17-15.md
.dev/active/1288-blast-radius-counts-read-only-citations/evidence/qa-gates/coverage-comparison.2026-12-31T17-37.md
.dev/active/1288-blast-radius-counts-read-only-citations/evidence/qa-gates/pester-final.2026-12-31T17-37.md
.dev/active/1288-blast-radius-counts-read-only-citations/evidence/qa-gates/phase-gate.P1.2026-12-31T16-31.md
.dev/active/1288-blast-radius-counts-read-only-citations/evidence/qa-gates/phase-gate.P2.2026-12-31T16-44.md
.dev/active/1288-blast-radius-counts-read-only-citations/evidence/qa-gates/phase-gate.P3.2026-12-31T17-22.md
.dev/active/1288-blast-radius-counts-read-only-citations/evidence/qa-gates/powershell-static-final.2026-12-31T17-23.md
.dev/active/1288-blast-radius-counts-read-only-citations/evidence/qa-gates/pytest-final.2026-12-31T17-26.md
.dev/active/1288-blast-radius-counts-read-only-citations/evidence/regression-testing/fail-before.2026-12-31T16-31.md
.dev/active/1288-blast-radius-counts-read-only-citations/issue.md
.dev/active/1288-blast-radius-counts-read-only-citations/plan.2026-12-30T19-33.md
.dev/active/1288-blast-radius-counts-read-only-citations/research/research.2026-12-31T00-34.md
.dev/active/1288-blast-radius-counts-read-only-citations/spec.md
.dev/templates/bug/plan.yyyy-MM-ddTHH-mm.md
.dev/templates/feature/plan.yyyy-MM-ddTHH-mm.md
.dev/templates/refactor/plan.yyyy-MM-ddTHH-mm.md
extensions/drm-harness/resources/claude-customizations/.claude/agents/parallel-planner.md
extensions/drm-harness/resources/claude-customizations/.claude/lib/blast-radius/BlastRadiusAccess.psm1
extensions/drm-harness/resources/claude-customizations/.claude/rules/parallel-orchestration.md
extensions/drm-harness/resources/claude-customizations/.claude/skills/atomic-plan-contract/SKILL.md
extensions/drm-harness/resources/claude-customizations/.claude/skills/parallel-add/SKILL.md
extensions/drm-harness/resources/claude-customizations/.claude/skills/parallel-plan/SKILL.md
extensions/drm-harness/resources/codex-and-agents-customizations/.agents/skills/atomic-plan-contract/SKILL.md
extensions/drm-harness/resources/feature-templates/bug/plan.yyyy-MM-ddTHH-mm.md
extensions/drm-harness/resources/feature-templates/feature/plan.yyyy-MM-ddTHH-mm.md
extensions/drm-harness/resources/feature-templates/refactor/plan.yyyy-MM-ddTHH-mm.md
scripts/harness-generation/sources/rules/parallel-orchestration.md
tests/scripts/claude-lib/blast-radius/BlastRadiusAccess.Tests.ps1
tests/scripts/claude-lib/blast-radius/BlastRadiusAccess.WriteSetReproduction.Tests.ps1
tests/scripts/claude-lib/parallel-admission/Invoke-ParallelAdmission.PrecedenceGate.Tests.ps1
tests/scripts/claude-runtime/parallel-scheduling-rule-wording.Tests.ps1
```

## git status --porcelain

```text
(empty)
```
