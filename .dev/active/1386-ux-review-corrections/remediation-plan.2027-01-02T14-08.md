# ux-review-corrections (Remediation Plan, Cycle 1)

- **Issue:** #1386
- **Parent (optional):** epic #1325
- **Owner:** drmoisan
- **Last Updated:** 2027-01-02T14-08
- **Status:** Draft
- **Version:** 1.0
- **Work Mode:** full-bug
- **Remediation-Mode:** proportionate

## Scope and Design

`<FEATURE>` is `.dev/active/1386-ux-review-corrections`. The source is `<FEATURE>/remediation-inputs.2027-01-02T14-08.md`. The only criterion in scope is AC-4 of `<FEATURE>/spec.md`; its mark is already cleared.

- ENTRY is `enforce-ux-write-boundary.ps1`: one Claude file, one Codex file, and one bundle copy of each.
- A **hidden target** is a write target that the command text does not let the reader derive. The **store** is the approval receipt store. The **parent folder** is the folder that holds the store.

F1 (blocking), design:
- One new pure function, `Test-UxWriteBoundaryEntryStoreCwd`, takes `Cwd` and `StoreRoot`. It stands directly after `Test-UxWriteBoundaryEntryStoreNamed`, with one function text in both ENTRY files.
- Both values pass through the existing helper `Resolve-UxWriteBoundaryPathText`, which converts backslashes, removes a trailing slash, and resolves `.` and `..` segments. The parent folder is the resolved store root without its last segment. The result is true when the resolved `Cwd` equals the parent folder or starts with the parent folder plus `/`. The comparison is ordinal and case-sensitive. An empty `Cwd`, an empty `StoreRoot`, and a store root with fewer than two segments give false.
- The one condition in `Get-UxWriteBoundaryEntryTarget` that adds the store target by name (at least one unresolvable record, and no other store target found) also accepts this function. The policy then refuses the added target with `UX_BOUNDARY_RECEIPT_STORE_WRITE`, as it does now for a named store. The label of a target added by the working directory is `the receipt store of the working directory`; the label of the name rule stays.
- No other code changes. `Invoke-UxWriteBoundaryDecision` already replaces a missing or blank `cwd` with the session root, on both runtimes. The Codex envelope carries the same field `cwd` and no `workdir`, so both runtimes pass one form.
- A call without a hidden target never reaches the condition, so a literal operand and a read-only text keep their results.

F2 and F4 are text only. F3 is not edited; one dated note records it.

Execution rules:
- Tool routes, launchers, and command-text limits are those of the `execution-environment` skill. Suites run only through the launcher, called directly by its absolute path and never from a wrapper script, with at most one heavy test process at a time and the default limit of 20 minutes. Scoped runs measure no coverage. The full Pester run has the `.venv/bin` folder of the worktree appended to `PATH`. The host has `python3` and no `python`.
- `SCRATCH` is `<session scratchpad>/issue-1386/`. Every timestamp is read from the clock. Evidence holds no absolute path, host name, or session path.
- Each task is followed by the task check of `## Test Cadence (Mandatory)` in the `atomic-plan-contract` skill. After [P1-T1] and before [P1-T2] it may fail only in the cases that the fail-before artifact names. Runtime tiers are `pester=CURRENT`, `pytest=CURRENT`, and `jest-extension=CURRENT`. The item is a fast-mode epic child, so the plan opens no pull request and starts no CI run.
- A refused call is not reworded, wrapped, or sent through another tool. The executor uses only a form that the refusal documents, or stops and reports the exact text.
- An edited ENTRY file and its bundle copy go into one commit. Sibling #1385 edits the same files and merges later, so each ENTRY file gets one function, one changed condition, and help text, and nothing else.
- Not edited: `ux-write-boundary-command*.ps1`, `ux-write-boundary-policy.ps1`, `enforce-ux-agent-write-scope.ps1`, `UxHandoffDocument.psm1`, the `Penpot` item of `## Limits` in the user guide, every file of #1327, reason codes, permission settings, Codex configuration, and existing test rows.

## Implementation Plan

### Phase 0 — Baseline Capture

- [x] [P0-T1] Record the reused baseline in `<FEATURE>/evidence/remediation-baseline/reused-baseline.<timestamp>.md`.
  - Sources, in `<FEATURE>/evidence/qa-gates/`: `final-qc-static-powershell.2027-01-02T13-49.md`, `final-qc-pester.2027-01-02T13-57.md`, `final-qc-pytest.2027-01-02T14-00.md`, and `final-qc-jest-extension.2027-01-02T14-01.md`. The original `Phase 0 baseline` is `<FEATURE>/evidence/baseline/pester.2027-01-02T13-11.md`.
  - Check: for each source, a name-only `git diff` from the commit in its `Head:` field to `HEAD`, together with `git status --porcelain`, lists only paths under `.dev/`. If another path is listed, the source is not valid for its suite: the paths are recorded, and that suite or static step gets one local run before [P1-T1].
  - Acceptance: the artifact carries `Timestamp:`, `Command:`, `EXIT_CODE:`, and `Output Summary:` with 0 static findings; Pester 45920 passed, 0 failed, 13 skipped, 97.34 percent of lines, and the Claude and Codex ENTRY files at 96.15 and 94.41 percent; pytest 18129 passed, 0 failed, 7 skipped; Jest 7940 passed, 0 failed, 1 skipped; and the path list of each check.

### Phase 1 — Correction of F1 and Texts

- [x] [P1-T1] [expect-fail] Add the working-directory cases to `tests/scripts/claude-hooks/enforce-ux-write-boundary.ApprovedGates.Tests.ps1` and `tests/scripts/codex-hooks/enforce-ux-write-boundary.ApprovedGates.Tests.ps1`, before any edit of ENTRY.
  - Context:
    - Edit: `tests/scripts/claude-hooks/enforce-ux-write-boundary.ApprovedGates.Tests.ps1` | `Describe 'enforce-ux-write-boundary.ps1 (Claude): approved gates and the receipt store'`
    - Edit: `tests/scripts/codex-hooks/enforce-ux-write-boundary.ApprovedGates.Tests.ps1` | `Describe 'enforce-ux-write-boundary.ps1 (Codex): approved gates and the receipt store'`
    - Match: `tests/scripts/claude-hooks/enforce-ux-write-boundary.ApprovedGates.Tests.ps1` | `Invoke-FixtureBoundary`
    - Test: `tests/scripts/codex-hooks/enforce-ux-write-boundary.ApprovedGates.Tests.ps1` | `AC-4 refuses <Form> from <Place> as a store write <StateCase>`
  - Helpers: the fixture helper functions get optional values for the envelope `cwd`, for an envelope without `cwd`, and for the session root. Their defaults keep every present row unchanged. No present row is edited or removed. Below, `<parent>` is the folder `.drm-harness` of the fixture user profile, and `<store>` is `<parent>/ux-approval`.
  - `AC-4 refuses <Form> from <Place> as a store write <StateCase>` (fail before), with no run, with no gate approved, and with four gates approved. From `<store>`: `rm -rf *`, `rm $F`, `rm -rf "$PWD"`, and `for f in a b; do rm $f; done`. From a folder below `<store>`: `rm G4.*.json` and `echo x > "G4.$ID.json"`. From `<parent>`: `rm -rf *`, `rm -rf "$X"`, and `rm -rf ux-approval/*`. One of these texts from `<store>` also runs in each state of the present list `OtherState`.
  - `AC-4 refuses a hidden target from a working directory written as <Form>` (fail before), with four gates approved: `<parent>` with a trailing slash, `<store>` with backslashes, `<store>` reached through `.` and `..` segments, and a folder beside the store under `<parent>`.
  - `AC-4 refuses a hidden target with <CwdCase> when the session root lies below the parent folder` (fail before), with no run: an envelope without `cwd`, and a blank `cwd`.
  - `names the working directory as the store in the reason` (fail before): `rm $F` from `<store>` with no run; the reason holds `the receipt store of the working directory`.
  - `AC-4 does not refuse a hidden target from <Place> with four gates approved` (pass before): `.drm-harness-other` beside `<parent>`; `<parent>/../fixture-folder`; a folder named `.drm-harness` in the fixture worktree; the fixture user profile itself; and an envelope without `cwd` with the normal session root.
  - `AC-4 keeps the result of <Form> from <Place> <StateCase>` (pass before), with no run and with four gates approved. No output: `cat $F`, `ls *`, and `cat G4.a.json` from `<store>`, and `touch notes.txt` from `<parent>`. Store code: `rm G4.a.json` from a folder below `<store>`, and `rm -rf ux-approval` from `<parent>`.
  - `decides the working directory <Form> as a store folder <Expected>` (fail before, because the function does not exist). True: the parent folder, the store, a folder below the store, a trailing slash, a trailing backslash, `.` and `..` segments, mixed separators, a path with a drive letter and backslashes, and a profile path with a blank. False: `.drm-harness-other`, a folder of the same name elsewhere, the folder above the parent folder, `..` out of the parent folder, the folder name in another letter case, the drive letter in another letter case, a relative path, an empty `Cwd`, an empty `StoreRoot`, and a store root of one segment. All drive-letter values are text only, so the rows give one result on every host.
  - `both entry files hold one function text of Test-UxWriteBoundaryEntryStoreCwd` stands in the Claude file only (fail before).
  - Acceptance: `<FEATURE>/evidence/regression-testing/fail-before.R1-P1-T1.<timestamp>.md` records a non-zero `EXIT_CODE:`, the same `ExpectedExitCode:`, and each failing case by name for each runtime; exactly the cases marked "fail before" fail, and every present row passes.
- [x] [P1-T2] Add `Test-UxWriteBoundaryEntryStoreCwd` and extend the store condition in `.claude/hooks/enforce-ux-write-boundary.ps1` and `.codex/hooks/enforce-ux-write-boundary.ps1`, with both bundle copies.
  - Context:
    - Edit: `.claude/hooks/enforce-ux-write-boundary.ps1` | `Get-UxWriteBoundaryEntryTarget`
    - Edit: `.codex/hooks/enforce-ux-write-boundary.ps1` | `Get-UxWriteBoundaryEntryTarget`
    - Match: `.claude/hooks/enforce-ux-write-boundary.ps1` | `Test-UxWriteBoundaryEntryStoreNamed`
    - Test: `tests/scripts/claude-hooks/enforce-ux-write-boundary.ApprovedGates.Tests.ps1` | `decides the working directory <Form> as a store folder <Expected>`
  - Behavior: as the F1 design above states. The comment above the condition names both reasons for the added target.
  - Existing tests: all stay unchanged. Every fixture envelope of both `enforce-ux-write-boundary.Tests.ps1`, both `enforce-ux-write-boundary.Targets.Tests.ps1`, and the present ApprovedGates rows uses a worktree folder as `cwd` or no `cwd`, and no test asserts the label of the added target. If a task check shows another result, the executor stops and reports the test; it does not change the row.
  - Acceptance: every case of [P1-T1] and every present row passes in both runtimes, recorded in `<FEATURE>/evidence/regression-testing/pass-after.R1-P1-T2.<timestamp>.md`; each ENTRY file equals its bundle copy by hash and has fewer than 500 lines.
- [x] [P1-T3] State the working-directory rule (F1), the partial-name limit (F2), and the scope of the accepted cost (F4) in the help of both ENTRY files with their bundle copies, in `docs/ux-gated-workflow.md`, and in `<FEATURE>/spec.md`, with new text contract rows.
  - Context:
    - Edit: `tests/scripts/claude-runtime/ux-review-corrections-text-contract.Tests.ps1` | `AC-5 states <Item> in the help block of <Path>`
    - Edit: `docs/ux-gated-workflow.md` | `## Uncovered Write Paths`
    - Edit: `.dev/active/1386-ux-review-corrections/spec.md` | `### Write boundary: the store (AC-4)`
    - Test: `tests/scripts/claude-runtime/ux-review-corrections-text-contract.Tests.ps1` | `AC-5 states <Item> in the user guide`
  - Statements, each a new sentence in the help and in the user guide. (1) A hidden target of a call whose working directory is the parent folder of the store or a folder below it is refused as a store write in every state, whatever the text names. (2) The accepted cost applies to every text that names the folder, not only to one that reads the store, and to every call from such a working directory. (3) A folder name that a variable, a brace expansion, or an escape sequence forms only in part is not recognized. (4) The working directory is compared as text and with letter case, the drive letter included.
  - Form: the sentences that present rows assert stay word for word and in their order, and the new sentences stand before or after them, so no present row changes. The rows are added to the list `entryItem` and to the row list of the user guide test, one row per statement. The user guide text is prose, not list items, because its list must equal the one in `ux-orchestrate`.
  - Specification: the store section states (1) and (2), `## Decisions` states (3) and (4) in the limits paragraph and the full scope in the row `Accepted cost`, and `## Interfaces` names the new function. No criterion text and no criterion mark changes.
  - Acceptance: the new rows fail before the text edit and pass after it, both recorded in the task check; the text contract file and `UxAcceptance.Traceability.Tests.ps1` pass; the help edit changes comment text only; each ENTRY file equals its bundle copy and has fewer than 500 lines; and `git diff HEAD -- .dev/active/1386-ux-review-corrections/spec.md`, run before the commit, lists no changed line under `## Acceptance Criteria`.
- [x] [P1-T4] Record F3 in `<FEATURE>/evidence/other/open-items-1327.<timestamp>.md` as a short dated note for the epic parent.
  - Content: two open items. The criterion in `user-story.md` of #1327 about a target that cannot be derived still states the old rule, without the four-gate exception. AC-36 of #1327 does not say that an unreadable profile keeps the denial. Neither text was edited, because no confirmation of the repository owner covers them. The code is stricter than AC-36 and follows the specification of #1386.
  - Acceptance: the note holds both items and its clock-read timestamp, and no path under `.dev/active/1327-ux-approval-capture-and-write-boundaries/` changes in this cycle.
- [x] [P1-T5] [phase-gate] Run stages 1 to 6 with the unit stage over this union, without coverage, and record `<FEATURE>/evidence/qa-gates/phase-gate.R1-P1.<timestamp>.md`.
  - Pester: `tests/scripts/claude-hooks/` with every `*ux-write-boundary*.Tests.ps1`, `ux-hooks.Registration.Tests.ps1`, `hook-dependency-failure.Claude.Tests.ps1`, `PreToolUseDispatch.Parity.Tests.ps1`, `cleanup-merged-worktrees-workflow.EndToEnd.Tests.ps1`, and `enforce-gate-suites.EpicStateIsolation.Discovery.Tests.ps1`; `tests/scripts/codex-hooks/` with every `*ux-write-boundary*.Tests.ps1`, `hook-dependency-failure.Codex.Tests.ps1`, and `cross-tree-helper-identity.Tests.ps1`; `tests/scripts/ux-workflow/acceptance/*.Tests.ps1`; and `tests/scripts/claude-runtime/` with `ux-*.Tests.ps1`, `hook-dependency-guard-completeness.Tests.ps1`, `enforcement-hooks-no-python-invocation.Tests.ps1`, and `test-name-uniqueness.Tests.ps1`.
  - pytest: `test_push_down_claude_resource_contracts.py`, `test_push_down_codex_and_agents_resource_contracts.py`, and `test_ux_epic_pack_manifest_placement.py` of `tests/scripts/dev_tools/`. Jest: `codex-only-ux-install.test.ts` of `extensions/drm-harness/test/lib/push-down/`.
  - Acceptance: the artifact records the union, the selection rule, the separate results of `enforcement-hooks-no-python-invocation.Tests.ps1` and `test-name-uniqueness.Tests.ps1`, and one clean pass with zero failures.

### Phase 2 — Final QC Loop

A failure or a file rewrite in [P2-T1] to [P2-T3] restarts the loop at [P2-T1]. Each test artifact carries `Timestamp:`, `Command:`, `EXIT_CODE:`, `Output Summary:`, `Head:`, `Pass type:`, `Tier: CURRENT`, `Restart reason:`, `Trigger files:`, `Duration seconds:`, and the pass, fail, and skip counts.

- [ ] [P2-T1] Run the formatter and the analyzer on each changed PowerShell file named by path, `Invoke-PoshQCLeakScan`, and `Invoke-HarnessGeneration.ps1 -Check`, and record `<FEATURE>/evidence/qa-gates/final-qc-static-powershell.<timestamp>.md` with the command, exit code, and finding count of each step. Acceptance: the SHA-256 of each changed file and `git status --porcelain` are identical before and after the format step, the analyzer reports 0 findings, the leak scan and the generator check exit 0, and type checking and the Python and TypeScript static steps are recorded as not applicable, because no file of these languages changes.
- [ ] [P2-T2] Run one full `pester` launcher run with coverage and record `<FEATURE>/evidence/qa-gates/final-qc-pester.<timestamp>.md`. Acceptance: zero failures; the 13 skipped tests are those of the baseline; repo-wide line coverage is not below the baseline; each ENTRY file in `.claude/` and `.codex/` has at least 85 percent line coverage and no drop, and each executable line that [P1-T2] adds is covered; and each count difference to [P0-T1] is explained. PowerShell has no branch gate.
- [ ] [P2-T3] Run one full `pytest` launcher run and then one full `jest-extension` launcher run, and record `<FEATURE>/evidence/qa-gates/final-qc-pytest.<timestamp>.md` and `<FEATURE>/evidence/qa-gates/final-qc-jest-extension.<timestamp>.md`.
  - Reason: both suites are in reach of the changed files. `test_bundled_claude_payload_contains_all_repo_runtime_contracts` and `test_bundled_codex_and_agents_payload_contains_all_repo_runtime_contracts` compare the ENTRY files with their bundle copies, and `codex-only-ux-install.test.ts` publishes the Codex bundle copy and reads the published hook text. No suite of either language reads the user guide. Both artifacts state this reason.
  - Coverage mode is not needed, because no Python or TypeScript file changes; the coverage figures of [P0-T1] stay the evidence. Acceptance: zero failures in each run, and each count difference to [P0-T1] is explained.
- [ ] [P2-T4] Verify the scope of the cycle and record `<FEATURE>/evidence/qa-gates/coverage-and-scope.<timestamp>.md`. Changed paths come from a name-only `git diff` from the `Head:` commit of the reused Pester artifact to `HEAD`, together with `git status --porcelain`. Acceptance: each path is covered by `## Write Set` or is a record of the first review under `<FEATURE>`; no path of the "Not edited" rule is listed; no present test row is removed or changed; and the file holds the baseline, post-change, and added-line coverage of both ENTRY files.
- [ ] [P2-T5] Write the self-review `<FEATURE>/evidence/qa-gates/self-review.<timestamp>.md`, and then set the mark of AC-4 in `<FEATURE>/spec.md` again.
  - The audit templates are resolved only through `resolve_policy_audit_template_asset` with the selectors `template`, `code-review-template`, and `feature-audit-template`, and are walked against the branch diff from the merge base of `origin/epic/ux-gated-workflow-integration` and `HEAD`. The file has one PASS, FAIL, or N/A row per checklist item, includes the rows `Superseded statements` and `Multi-runtime edge values`, and records selector names without returned paths.
  - One section names the Windows-sensitive points that were checked, each with its result: path separators, line endings, file modes, letter case, drive letters, and quoting. It states that they were checked by text rows and by reading, and not on a Windows host.
  - Acceptance: that section holds all six points, and no row is FAIL; a FAIL row is fixed, the loop runs again from [P2-T1], and the self-review is rewritten. Only then is the mark of AC-4 set, and `git diff HEAD -- .dev/active/1386-ux-review-corrections/spec.md`, run before the commit, shows a change of that mark only and no change of criterion text.

## Requirement Test Inventory

- R-001 | F1: a hidden target from the store, a folder below it, or the parent folder is a store write in every state, on both runtimes | P1-T1, P1-T2 | TEST: AC-4 refuses <Form> from <Place> as a store write <StateCase>
- R-002 | F1: a trailing slash, backslashes, and . and .. segments in the working directory are resolved before the comparison | P1-T1, P1-T2 | TEST: AC-4 refuses a hidden target from a working directory written as <Form>
- R-003 | F1: a missing or blank working directory falls back to the session root | P1-T1, P1-T2 | TEST: AC-4 refuses a hidden target with <CwdCase> when the session root lies below the parent folder
- R-004 | F1: a folder with a similar or equal name elsewhere is not affected | P1-T1, P1-T2 | TEST: AC-4 does not refuse a hidden target from <Place> with four gates approved
- R-005 | F1: a literal operand and a read-only text keep their results | P1-T1, P1-T2 | TEST: AC-4 keeps the result of <Form> from <Place> <StateCase>
- R-006 | F1: whole segments, letter case, drive letters, and empty values are compared as designed | P1-T1, P1-T2 | TEST: decides the working directory <Form> as a store folder <Expected>
- R-007 | F1: both entry files hold one function text | P1-T1, P1-T2 | TEST: both entry files hold one function text of Test-UxWriteBoundaryEntryStoreCwd
- R-008 | F1: the reason names the working directory | P1-T1, P1-T2 | TEST: names the working directory as the store in the reason
- R-009 | F1, F2, F4: the help of both entry files and their copies states the four statements | P1-T3 | TEST: AC-5 states <Item> in the help block of <Path>
- R-010 | F1, F2, F4: the user guide states the four statements | P1-T3 | TEST: AC-5 states <Item> in the user guide
- R-011 | F1, F2, F4: the specification states the four statements | P1-T3 | NO-TEST: text of a feature document; evidence is the diff read in the self-review
- R-012 | F3: both open items are recorded for the epic parent | P1-T4 | NO-TEST: a record file; evidence is the note open-items-1327
- R-013 | Each entry file equals its bundle copy | P1-T2, P1-T3 | TEST: test_bundled_codex_and_agents_payload_contains_all_repo_runtime_contracts
- PF-001 | The Claude entry file equals its bundle copy | P1-T2, P1-T3 | TEST: test_bundled_claude_payload_contains_all_repo_runtime_contracts

## Write Set

- `.claude/hooks/enforce-ux-write-boundary.ps1` (modify)
- `.codex/hooks/enforce-ux-write-boundary.ps1` (modify)
- `extensions/drm-harness/resources/claude-customizations/.claude/hooks/enforce-ux-write-boundary.ps1` (modify)
- `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks/enforce-ux-write-boundary.ps1` (modify)
- `tests/scripts/claude-hooks/enforce-ux-write-boundary.ApprovedGates.Tests.ps1` (modify)
- `tests/scripts/codex-hooks/enforce-ux-write-boundary.ApprovedGates.Tests.ps1` (modify)
- `tests/scripts/claude-runtime/ux-review-corrections-text-contract.Tests.ps1` (modify)
- `docs/ux-gated-workflow.md` (modify)
- `.dev/active/1386-ux-review-corrections/**` (modify)

## Pre-Mortem

- Review checklists: a reviewer may read the new texts as limits that replace the correction; the F1 form is corrected in code, and only F2 and the textual comparison of the working directory are stated as limits. [P2-T5] walks the three templates.
- Coverage: the early returns of the new function exist once per runtime and could stay unexecuted; the pure-function rows run in both test files, and [P2-T2] checks each added line.
- Mirror parity: a missed bundle copy fails the two resource contract tests, so each task copies before its check. No file is added, so no manifest or parity-matrix entry changes. The brief item on the UX write boundary states that a store write is denied at all times, which stays true, so no brief copy changes.
- File size: the ENTRY files have 411 and 431 lines, and the ApprovedGates files have 243 and 222; each stays below 500 lines.
- Test isolation: a test could read the real user profile or session folder; each path comes from an in-memory seam or an argument, and no receipt or file is read or created. The gates are one `Invoke-PoshQCParallelTest` run, one `pytest -n auto` run, and Jest with its normal workers, each run again only after a fix.
- CI-only behavior: on Windows, a path helper of the operating system would change fixture paths; the new function uses text comparison only, and the fixtures use forward-slash paths apart from the rows that test backslashes. The Windows jobs run on the integration pull request.
- Evidence: a reused baseline is valid only while no code changed after it; [P0-T1] proves this with a path list. The failing run is recorded before the first ENTRY edit, and every artifact is under `<FEATURE>/evidence/<kind>/`.
