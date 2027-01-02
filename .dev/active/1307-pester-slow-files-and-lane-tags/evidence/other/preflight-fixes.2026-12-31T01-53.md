# Preflight Fixes (Issue #1307)

Timestamp: 2026-12-31T01-53
Plan: .dev/active/1307-pester-slow-files-and-lane-tags/plan.2026-12-30T20-23.md
Command: env -u VIRTUAL_ENV poetry -C <worktree root> run python -m scripts.dev_tools.validate_orchestration_artifacts plan <plan path>
EXIT_CODE: 0
Output Summary: Seven trivial defects fixed in task text and preamble; the Python CLI plan validator passes after the fixes.

## Fixes

1. [P1-T1] | literal formatting | The backtick-continuation PARSED-TAG case now states that `-Tag` ends one line and its value starts the next, and the four NOT-A-TAG cases state that each holds `-Tag` and a quoted `Integration` on one line (the test-name case uses the `TCD-LANES-PESTER-TAG` shape with `-TAG` in the name). Without this the stated fail-before outcome is not guaranteed by the case text, because the previous expression matches `-Tag` and the quoted value only on one line.
2. [P1-T2] | stale anchor | The source of `TestCadenceDiagnostic.psm1` is `.agents/skills/test-execution-policy/scripts/` (ledger entry LK-53 and the skill mirror generator `HarnessSkillMirror.psm1` render the `.claude` copy and its claude-customizations bundle copy). The task now edits the `.agents` source, runs `Invoke-HarnessGeneration.ps1` for the two generated copies, and copies the source to the codex-and-agents bundle. The four resulting files are byte-identical, as before.
3. [P2-T3] | stale anchor | `.github/workflows/README.md` already holds rows 1 to 28 in `## Change-Scope Decision (Issue #962)`; the new row is row 29.
4. [P4-T2] | citation correction | `hook-dependency-failure.Claude.Tests.ps1`, `hook-dependency-failure.SpecialCases.Tests.ps1`, and `validate-task-researcher-output.Coverage.Tests.ps1` are under `tests/scripts/claude-hooks/`; full repository-relative paths are given for all four named suites.
5. [P4-T3] | citation correction | The mutation search list of `Get-DocsComposedSchemaSet` callers omitted `DocsPageFrontMatter.psm1` and `DocsProfile.psm1`, and the test files that call the function directly; they are added.
6. [P4-T5] | literal formatting | The runtime table requirement now states, per spec R13, that a new lane file the launcher refuses records its local columns as not runnable locally and its CI before column as a new file; the requirement as written asked for local times that cannot exist.
7. ## Pre-Mortem (File size) | citation correction | Names `test_execution_environment_brief_contracts.py` (676 lines), which [P2-T4] grows, against the 700-line check of [P5-T1].
