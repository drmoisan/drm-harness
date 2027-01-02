# 1375 Correction Plan: remove the superseded core-pack limitation

- **Issue:** #1375
- **Corrects:** `plan.2027-01-02T11-50.md`, open task P3-T7
- **Trigger:** the latest self-review has FAIL rows for "Update supporting documents" and "Superseded statements"
- **Work Mode:** full-bug
- **Runtime tiers:** pytest=CURRENT (the planner prompt gave no line for other suites, so they are CURRENT)

## Scope and Conventions

- `<FEATURE>` is `.dev/active/1375-codex-publisher-core-pack-omits-library-folders`; `SCRATCH` is `<session scratchpad>/issue-1375/`.
- The "guide" is `docs/ux-gated-workflow.md`. The "traceability test file" is `tests/scripts/ux-workflow/acceptance/UxAcceptance.Traceability.Tests.ps1`.
- Tool routes, launchers, and command restrictions are in the `execution-environment` skill; cadence is in the `atomic-plan-contract` skill.
- Scope comparisons use the merge base of `origin/main` and `HEAD`, include uncommitted and untracked files, and name no commit.
- Item 1382 edits another bullet of the guide on a parallel branch. The guide edit is limited to the one bullet.
- Search result: outside `.dev/` and `docs/features/`, the only statements of the old limitation are the bullet in the guide and the case that pins it. The guide has no bundle copy, and no test or data file counts the items of `## Limits`. The dated record in the #1326 feature folder stays unchanged.
- The edit to the traceability test file is an exception to the main plan's statements that the scope is Python only and that no existing test file changes. It removes only the assertion of a sentence that is now false.

## QA Disposition

| Earlier result | Disposition |
|---|---|
| Python static, full `pytest`, coverage comparison | Kept: the correction changes no Python file. Merge effects are covered by the [P1-T2] gate and by CI on the PR head |
| PowerShell static and tests | New: the correction makes PowerShell a changed language. Static stages run in the [P1-T2] gate; tests run over the selection only. This is a remediation cycle, so no local full Pester run is made; CI runs the full suite |
| Pre-fix, pass-after, CLI publication, acceptance status | Kept: no published input or publisher file changes |
| Diff scope and self-review | Invalidated: rewritten in Phase 2 |

The orchestration `Phase 0 baseline` is the latest `<FEATURE>/evidence/baseline/ci-baseline.pytest.*.md` and is not run again. No production file changes in this cycle, so there is no per-file coverage figure to compare.

## Write Set

- `docs/ux-gated-workflow.md` (modify)
- `tests/scripts/ux-workflow/acceptance/UxAcceptance.Traceability.Tests.ps1` (modify)
- `.dev/active/1375-codex-publisher-core-pack-omits-library-folders/**` (modify)

## Pre-Mortem

- Review checklists: a reviewer could report a weakened test. [P1-T1] removes one case only, and [P2-T3] records the reason under the superseded-statements row.
- Coverage: no production file changes, so no line or branch figure changes. The earlier Python figures stand.
- Mirror parity: a file search found one copy of the guide and no bundle copy of the traceability test file. No fact in the execution-environment brief changes, so no brief-update task is needed.
- File size: both edited files only shrink.
- Test isolation: the gate uses one `Invoke-PoshQCParallelTest` run through the launcher, one `pytest -n auto` run, and Jest with its normal workers, each re-run only after a fix. No temporary file is added.
- CI-only behavior: the removed case and bullet leave nothing platform-specific. The full Pester suite and the integration lanes are CI evidence.
- Evidence: the gate, static, diff-scope, and self-review artifacts are new timestamped files; earlier artifacts are not overwritten.

### Phase 0 — Static Baseline

- [x] [P0-T1] Record the PoshQC format and analyze baseline before any edit in `<FEATURE>/evidence/remediation-baseline/powershell-static.<timestamp>.md`, with analyzer findings read from a direct analyzer run with the repository settings and a `git status --porcelain` observation before and after the format step. Acceptance: the artifact holds `Timestamp:`, `Command:`, `EXIT_CODE:`, `Output Summary:`, the finding count, and the list of files the format step rewrote (expected: none).

### Phase 1 — Correction

- [x] [P1-T1] Add the guide and the traceability test file, each marked `(modify)`, to `## Write Set` of `<FEATURE>/plan.2027-01-02T11-50.md`; remove from `## Limits` of `docs/ux-gated-workflow.md` the one bullet that begins `- Python publisher:`; and remove from `tests/scripts/ux-workflow/acceptance/UxAcceptance.Traceability.Tests.ps1` the one case `the Python core packs`. Acceptance: relative to `HEAD`, the guide and the test file each show one deleted line and no added line, and the main plan's `## Write Set` lists both paths; the task check runs the three files of [P1-T2]'s Pester list with zero failures.
  - Context:
    - Edit: `tests/scripts/ux-workflow/acceptance/UxAcceptance.Traceability.Tests.ps1` | `limits state the present behavior of <Case>`
    - Test: `tests/scripts/ux-workflow/acceptance/UxAcceptance.Traceability.Tests.ps1` | `limits state the present behavior of <Case>`
- [ ] [P1-T2] [phase-gate] Run one gate that is both the remediation gate and the sync check for the merge of `origin/main` into the branch: stages 1 to 6 across the repository, with the unit stage over the union defined below, and record `<FEATURE>/evidence/qa-gates/phase-gate.P1.<timestamp>.md` (a new file). Acceptance: one clean pass of every stage with zero failing tests; the JUnit report holds four cases of `limits state the present behavior of` and none named `the Python core packs`; the artifact lists the merge paths, the searched strings, the selected files, and each excluded search hit with its reason.
  - Pester list from [P1-T1] (tests that read or name the guide): the traceability test file, `tests/scripts/claude-runtime/ux-review-corrections-text-contract.Tests.ps1`, and `tests/scripts/claude-runtime/ux-implementation-handoff-skill-contract.Tests.ps1`.
  - Merge paths: take the newest merge commit on the branch; list the paths changed from the merge base of its two parents to each parent (expected: the Python publisher, the new module and test file, and the feature folder on the branch side; `.codex/config.toml`, its bundle copy, and the extension and MCP server `package.json` and `package-lock.json` files on the `main` side).
  - Sync selection, for `pytest`, Pester, and Jest: the mirrored tests of each changed production file, plus every test file that imports or names a changed module or file, found by searching the test trees for the module names and for `config.toml`, `package.json`, and `package-lock.json`. A search hit is excluded only when it reads no changed repository file (an in-memory fixture or a different file of the same name). Integration and golden lanes are excluded.
  - The Pester stage runs in coverage mode through the launcher, as the remediation-gate rule states.

### Phase 2 — Final QA and Close

- [ ] [P2-T1] From the clean pass of [P1-T2], without a further run, record the final-QC static artifacts `<FEATURE>/evidence/qa-gates/powershell-static.<timestamp>.md` and, for the Python and TypeScript static stages on the merged tree, `python-static.<timestamp>.md` and `typescript-static.<timestamp>.md` in the same folder. Acceptance: each holds each command, exit code, and finding count, with zero findings and no file rewritten. A failure or rewrite after [P1-T2] restarts at [P1-T2].
- [ ] [P2-T2] Fetch `origin/main`, compare the branch and worktree with the merge base of `origin/main` and `HEAD` using a name-status diff together with `git status --porcelain`, and record `<FEATURE>/evidence/other/diff-scope.<timestamp>.md`. Acceptance: apart from agent notes under `.claude/agent-memory/`, every changed path equals or is matched by a `## Write Set` entry of the main plan; the only existing test file changed is the traceability test file; no other publisher's production file changed.
- [ ] [P2-T3] Resolve the three review templates through `resolve_policy_audit_template_asset` with the selectors `template`, `code-review-template`, and `feature-audit-template`, walk them against the merge-base diff including this correction, and write `<FEATURE>/evidence/qa-gates/self-review.<timestamp>.md`. Acceptance: one PASS, FAIL, or N/A row per checklist item plus the superseded-statements and multi-runtime rows, and no FAIL row; PowerShell sections are assessed; a FAIL is fixed and the plan is re-run from [P1-T2].
- [ ] [P2-T4] Check off [P3-T7] in `.dev/active/1375-codex-publisher-core-pack-omits-library-folders/plan.2027-01-02T11-50.md`. Acceptance: the task reads `- [x] [P3-T7]`, and the latest `self-review.*.md` has no FAIL row.

## Requirement Test Inventory

- R-001 | The guide no longer states the superseded limitation | P1-T1 | NO-TEST: absence of one sentence, shown by the one-line deletion and the self-review superseded-statements row
- R-002 | The other present-behavior limits remain stated | P1-T1, P1-T2 | TEST: limits state the present behavior of <Case>
- R-003 | The merged tree passes the local gate over the changed paths | P1-T2 | NO-TEST: gate result, shown by the phase-gate artifact
