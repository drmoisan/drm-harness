# Remediation Plan: UX visual evidence and design tools (Issue #1329), cycle 2

- Canonical issue number: 1329
- Remediation-Mode: proportionate
- Branch: feature/ux-visual-evidence-and-design-tools-1329
- Requirements source: `.dev/active/1329-ux-visual-evidence-and-design-tools/remediation-inputs.2027-01-01T13-13.md` (F4, F5, Shared Work, Do Not Do)
- Runtime tiers: pester=CURRENT, pytest=CURRENT

## Terms

- `<FEATURE>`: `.dev/active/1329-ux-visual-evidence-and-design-tools`
- `UXE`: `.claude/lib/ux-evidence`
- `UXE-BUNDLE`: `extensions/drm-harness/resources/claude-customizations/.claude/lib/ux-evidence`
- `UXE-TESTS`: `tests/scripts/claude-lib/ux-evidence`
- `SCRATCH`: `<session scratchpad>/issue-1329/`; evidence records only the token.
- UNION: the Pester, pytest, and Jest files listed under "Union" in `<FEATURE>/evidence/qa-gates/remediation-gate.F1-F3.2027-01-01T13-07.md`.

Tool routes, launchers, and command-text rules are those of the `execution-environment` skill.

## Rules for Every Task

- No acceptance criterion, public parameter, or failure code changes. The lock, the re-dispatch limit, and existing assertions stay as they are.
- No Penpot tool is called. New observations are built in memory from the labeled files in `tests/fixtures/ux-penpot/`. Cases that need a live source change the fields in memory, as the existing suites do.
- Each fix task writes its tests first, runs them, and records the failing run. Then it changes the code and records the passing run. It copies its changed library files to `UXE-BUNDLE` before its task check, so that the manifest suite compares equal copies.
- Every table case has a `Name` value in its title, because an empty list has no visible text and case names must be unique.
- Each task is committed on the branch after its task check, as the delegation states. No task pushes or edits the checkpoint. The orchestrator runs the full suites on the pushed head afterwards.

## Observation Class Analysis

This section fixes the scope of P1-T3. It comes from reading `UxPenpotObservation.psm1`, `UxPenpotJournal.psm1`, and `Invoke-UxPenpotAdapter.ps1`. PowerShell applies `-ceq` and `-cne` to a list as a filter, and it converts the right operand to the type of the left one, so the JSON value `true` equals every non-empty text.

### Comparisons of observation-derived values (before the fixes)

| Comparison | null or absent | `[]` | `[null]` | list with the correct text | other non-text | Disposition |
| --- | --- | --- | --- | --- | --- | --- |
| `Test-UxPenpotScope`, three identifiers | different | equal | equal | equal | `true` is equal; an object is different | fix F4 |
| `Get-UxObservationRefusal` for `failed`, three identifiers | no difference | different | different | equal | compared as text, different | fix M5; null in a successful observation: fix M6 |
| Classifier, `tool` and `session_id` | not configured; no session | same | same | same | same | correct; the effect of a missing `tool` is F5 |
| Classifier, `error_text` | no error | no error | no error | phrase is found | an object becomes its type name, so its phrase is lost | fix M1 |
| Classifier, `ok` | unknown error | unknown error | unknown error | unknown error | text and numbers give an unknown error | correct; the effect of a non-boolean `ok` on `failed` is M7 |
| Classifier, `fixture` | absent: not marked; null: fixture | fixture | fixture | fixture | fixture | correct |
| Classifier, `source` | fixture | fixture | fixture | live | `true` is live | fix M2 |
| Classifier and resume, `tagging` | not given | not given | not given | unavailable | `true` is unavailable; another text is not given | fix M3 |
| Capability, `returned_kind` | no match | no match | no match | match | `true` matches | keep: report only, no record and no release |
| Capability, `file_id` and `page_id` | not connected | same | same | same | same | correct |
| Resume, `marker_op_ids` | unreadable | no marker, as specified | no marker | marker found | a non-list is unreadable; `[true]` is a found marker; `[5]`, a list of objects, and a prefixed text are no marker | fix M4 |
| Resume, `read_back` list, shape `name`, shape `properties` | unreadable | no item, as specified | unreadable | n/a | unreadable | correct |
| Resume, `read_back` property values | compared as canonical JSON with their type | same | same | same | same | correct |

All other comparisons in the three files use journal records or command-line values, which the adapter itself writes as text.

### Cases to fix in P1-T3

- M1: `error_text` that is not text. With `ok: true`, the values `[]` and `[null]` count as a success. With `{ "message": "... appears to be suspended" }`, the phrase is lost, the code is `PENPOT_UNKNOWN_ERROR`, and `failed` closes the write after a disconnect.
- M2: `source` as `["live"]` or `true` counts as live, and the record can count for the live check. The specification requires exactly `live`.
- M3: a `tagging` value that is neither null nor the exact text `unavailable`. The value `["unavailable"]` or `true` selects the read-back comparison, and `Unavailable` is ignored, so an empty marker list then releases a dispatch.
- M4: `marker_op_ids` with an entry that is not an `op_id`. `[true]` confirms the write. `[null]`, `[5]`, `[{"op_id": "<id>"}]`, and `["ux-op-id=<id>"]` release a dispatch, in the last two cases although the marker exists.
- M5: `failed` with an identifier that is a list with the correct text closes the write.
- M6: `failed` with a successful observation in which an identifier is null or absent closes the write, although the observation names no board. F5 item 2 accepts a successful observation of the correct target only.
- M7 (added at preflight): `failed` with an `ok` that is absent, null, or not a boolean, and without an error text, closes the write. `Get-UxPenpotCapability` treats an absent `ok` as a tool that was seen but not called, so such an observation shows no outcome of any call. F5 item 2 concerns an error that a call returned: `ok` is the boolean `false`, or an error text is present. The same rule refuses a successful call with a malformed `tagging` value (M3) as the basis of `failed`.

### Classification codes and journal actions (required result after all fixes)

| Classification | `verify-scope` | `record` confirmed | `record` failed | `resume`, evaluated probe | `export` |
| --- | --- | --- | --- | --- | --- |
| Success, whole target | recorded | closes the write | closes the write (accepted, F5 item 2) | marker: confirmed; empty list: one dispatch; malformed: blocked | recorded |
| Success, other or missing identifier | refused, `PENPOT_SCOPE_MISMATCH` | refused, same code | refused, same code (M6) | refused, same code | refused, same code |
| `PENPOT_NOT_CONFIGURED` | refused | refused | refused (F5) | `PENPOT_RESUME_BLOCKED` | refused |
| `PENPOT_DISCONNECTED`, both reasons | refused | refused | refused | `PENPOT_RESUME_BLOCKED` | refused |
| `PENPOT_UNSUPPORTED_OPERATION` | refused | refused | closes the write (accepted, F5 item 2) | `PENPOT_RESUME_BLOCKED` | refused |
| `PENPOT_UNKNOWN_ERROR`, error that a call returned | refused | refused | closes the write (accepted, F5 item 2) | `PENPOT_RESUME_BLOCKED` | refused |
| `PENPOT_UNKNOWN_ERROR`, no outcome of a call | refused | refused | refused (M7) | `PENPOT_RESUME_BLOCKED` | refused |

- A refused action appends nothing, gives the code of the classification, and leaves an open write open.
- `failed` with an error that names another file, page, or board is `PENPOT_SCOPE_MISMATCH`. Null identifiers in an error stay accepted.
- `capability` writes no record. `next` and `live-status` take no observation.
- `planned` and `dispatched` records store the facts of an observation and use it as no proof. A first `resume` call records `unknown` and releases only the probe.

### Behavior kept as it is

- `failed` stays accepted for `PENPOT_UNKNOWN_ERROR` from an error that a call returned (F5 item 2); the runbook guidance of P1-T4 tells the agent to use `resume` when the error does not show a refused write.
- A `dispatched` record still copies `tagging` from `["unavailable"]` or `true` as `unavailable`. This selects the stricter read-back comparison later, and it releases nothing.

## Implementation Plan (Atomic Tasks)

### Phase 0 — Static Baselines

- [x] [P0-T1] Capture the PowerShell format check and the PSScriptAnalyzer finding count before any edit in `<FEATURE>/evidence/remediation-baseline/static-powershell.cycle2.<timestamp>.md`.
  - The artifact cites the orchestration's `Phase 0 baseline`: `<FEATURE>/evidence/baseline/pester.2027-01-01T09-43.md`, `pytest.2027-01-01T09-43.md`, and `jest-extension.2027-01-01T09-43.md` in the same folder. No test suite runs in this task.
  - It also copies the per-file line coverage of the three Penpot files: the journal and the adapter from the F1-F3 remediation gate, and the observation module from `<FEATURE>/evidence/qa-gates/coverage-comparison.2027-01-01T12-12.md`.
  - Acceptance: the artifact holds `Timestamp:`, `Command:`, `EXIT_CODE:`, `Output Summary:`, both static counts, and the three coverage figures.

### Phase 1 — Observation Fixes

- [x] [P1-T1] Fix F4 in `Test-UxPenpotScope` of `UXE/UxPenpotObservation.psm1`: an observed identifier that is not a non-empty text is a difference and is named in the message.
  - Design: test the observed value with `Test-UxNonEmptyString` before the comparison with the target. The callers `verify-scope`, `record -State confirmed`, `export`, and `Resolve-UxPenpotResume` need no change of their own.
  - Tests in `UXE-TESTS/UxPenpotObservation.Tests.ps1`, `Describe 'Test-UxPenpotScope'`: `file_id`, `page_id`, and `board_id`, each with `[]`, `[null]`, a list with the correct text, and `true`. Each gives `PENPOT_SCOPE_MISMATCH` and a message with the field name.
  - Test in `UXE-TESTS/UxPenpotJournal.Tests.ps1`, `Context 'resume'`: add the case `board_id` `[]` with an empty `marker_op_ids` list to the table of the test that refuses a probe and accepts the correct one afterwards. Add a case name to the title of that test. In `Context 'resume without plugin data'`, add `board_id` `[]` to the test that refuses a read-back of another board, because F4 item 2 names both forms of `resume`.
  - Tests in `UXE-TESTS/Invoke-UxPenpotAdapter.Tests.ps1`: `verify-scope`, `record -State confirmed`, and `export` with `board_id` `[]` give the code, append nothing, and return no entry; the open write still gives `probe`.
  - Existing tests: every case of the three suites keeps its assertions, because valid text and null identifiers give the same result as before.
  - Evidence: `<FEATURE>/evidence/regression-testing/fail-before.F4.<timestamp>.md` and `pass-after.F4.<timestamp>.md`; task check `<FEATURE>/evidence/other/task-check.remediation-F4.P1-T1.<timestamp>.md`.
  - Acceptance: every listed case fails before the code change, and the three suites pass after it with no failure.

- [x] [P1-T2] Fix F5 in `Get-UxObservationRefusal` of `UXE/Invoke-UxPenpotAdapter.ps1`: with `-AllowFailure`, `PENPOT_NOT_CONFIGURED` is refused in the same way as `PENPOT_DISCONNECTED`.
  - Update the description of the function. In the section for `Invoke-UxPenpotAdapter.ps1` of `<FEATURE>/spec.md`, name the code beside `PENPOT_DISCONNECTED`, with the reason that an observation without a tool call says nothing about the dispatched write.
  - Tests in `UXE-TESTS/Invoke-UxPenpotAdapter.Tests.ps1`, `Context 'write'`: `failed` from the fixture `not-configured` and from an empty JSON object gives the code, `recorded: false`, a non-zero exit, no new line, and `next_action: probe` afterwards.
  - Existing tests: "records a failed write from <Name>", "records a failed write whose observation names no identifier", and "keeps the error text of a failed write and the text of an owner decision" stay unchanged and prove that F5 item 2 stays accepted. P1-T3 adds the missing case of a successful observation.
  - Evidence: `<FEATURE>/evidence/regression-testing/fail-before.F5.<timestamp>.md` and `pass-after.F5.<timestamp>.md`; task check `<FEATURE>/evidence/other/task-check.remediation-F5.P1-T2.<timestamp>.md`.
  - Acceptance: both new cases fail before the code change, the suite passes after it, and `## Acceptance Criteria` of `spec.md` is unchanged.

- [x] [P1-T3] Close the cases M1 to M7 of `## Observation Class Analysis` in the three Penpot files, and record the completed class check in `<FEATURE>/evidence/other/observation-class-check.<timestamp>.md`.
  - M1, `ConvertTo-UxPenpotClassification`: a non-null `error_text` that is not text is turned into compact JSON text before the phrase checks, so a phrase in it is found and every such value is an error.
  - M2, same function: the source is `live` only when the value is a text and equals `live`.
  - M3, same function: an observation that is otherwise a success but has a `tagging` value other than null and the exact text `unavailable` is `PENPOT_UNKNOWN_ERROR`. `Resolve-UxPenpotResume` then gives `PENPOT_RESUME_BLOCKED` through its existing path.
  - M4, `Resolve-UxPenpotResume`: the marker list decides only when it is a list and every entry passes `Test-UxPattern -Form Sha256`, which is the form of an `op_id`. An empty list still means no marker. Every other value gives `PENPOT_RESUME_BLOCKED`.
  - M5 and M6, `Get-UxObservationRefusal`: every successful observation goes through `Test-UxPenpotScope`, also for `failed`. For an error, a non-null identifier that is not a text is a difference.
  - M7, same function: with `-AllowFailure`, an observation that is no success, has no error text, and has an `ok` other than the boolean `false` is refused with the code of its classification. No failure code is added.
  - Specification text in `<FEATURE>/spec.md`, outside `## Acceptance Criteria`: the "Classification" item states the rules M1 to M4, the "Resume procedure" item adds a marker list with a value that is not an `op_id`, and the adapter entry section limits the null-identifier rule to an error observation and states M7 with its reason.
  - Tests in `UXE-TESTS/UxPenpotObservation.Tests.ps1`, `Describe 'ConvertTo-UxPenpotClassification'`: M1 with `[]`, `[null]`, an object, and an object and a list that hold the suspended phrase; M2 with `["live"]` and `true`; M3 with `["unavailable"]`, `true`, `[]`, and `Unavailable`.
  - Tests in `UXE-TESTS/UxPenpotJournal.Tests.ps1`, `Context 'resume'`: M4 with `[null]`, `[5]`, `[true]`, a list with an object that holds the `op_id`, and the prefixed marker text. M3 with `Unavailable` and an empty marker list. Each gives `PENPOT_RESUME_BLOCKED`, no record, and `probe` from `next`; the correct probe is accepted afterwards. Another valid `op_id` in the list still gives `dispatch`.
  - Tests in `UXE-TESTS/Invoke-UxPenpotAdapter.Tests.ps1`: M1 with the suspended phrase in an object, M5 for each identifier, and M6 with a null and with an absent `board_id`; each `failed` record is refused and the write stays open. M7 with an `ok` that is absent, null, the text `false`, and a list with `false`, and with a malformed `tagging` value. A `failed` record from the fixture `connected` and one with `ok` absent and an error text stay accepted. A table runs each code of the codes table against `verify-scope`, `confirmed`, `failed`, an evaluated `resume` probe, and `export`, and asserts the code and the number of journal lines.
  - Cases that pass before the fix (the correct rows of both tables, and the kept behavior) are marked as pinned behavior in the evidence and are not reported as failing first.
  - Evidence: `<FEATURE>/evidence/regression-testing/fail-before.observation-class.<timestamp>.md` and `pass-after.observation-class.<timestamp>.md`; task check `<FEATURE>/evidence/other/task-check.remediation-class.P1-T3.<timestamp>.md`.
  - Acceptance: at least one case of each of M1 to M7 fails before the fix, and the three suites pass after it. The class-check record repeats both tables with the test that proves each cell or the code that makes it impossible. A case that this plan does not name and that records success, closes a write, or releases a dispatch is reported as BLOCKED for the orchestrator.

- [x] [P1-T4] Add the guidance of N7 and N8 to `UXE/penpot-live-check-runbook.md`, and make the four changed files of `UXE` byte-identical in `UXE-BUNDLE`.
  - Section "6. Interrupted write": after a disconnect, or an error that does not show a refused write, use `resume`. Use `failed` only for a refused write or for a later read that shows the missing shape; the response of the write itself is no basis for `failed`.
  - The same section states that `marker_op_ids` holds only the `op_id` values, without the `ux-op-id=` prefix and without null entries. The fallback section states that `tagging` is omitted unless its value is `unavailable`.
  - Test in `UXE-TESTS/UxPenpotRunbook.Tests.ps1`: add the token `-State failed` to the test that checks the runbook tokens. Its other cases stay unchanged.
  - Changed files: `UxPenpotObservation.psm1`, `UxPenpotJournal.psm1`, `Invoke-UxPenpotAdapter.ps1`, `penpot-live-check-runbook.md`. No file is added, so `core.json` is unchanged.
  - Evidence: task check `<FEATURE>/evidence/other/task-check.remediation-bundle.P1-T4.<timestamp>.md` with the SHA-256 of each file pair.
  - Acceptance: each hash pair is equal, and `UxEvidence.Manifest.Tests.ps1`, `UxPenpotRunbook.Tests.ps1`, and `test_push_down_claude_resource_contracts.py` pass.

- [x] [P1-T5] [phase-gate] Run the remediation gate in phase-gate form and write `<FEATURE>/evidence/qa-gates/remediation-gate.F4-F5.<timestamp>.md`.
  - Stages 1 to 6 run across the repository. The unit stage runs UNION in parallel, with Pester in coverage mode. UNION holds `enforcement-hooks-no-python-invocation.Tests.ps1` and `test-name-uniqueness.Tests.ps1`. It is a selection, not the full suite.
  - The artifact lists the union, the rule that produced it, the result counts of each stage, and the line coverage of the three Penpot files beside the figures of P0-T1.
  - A failure or a rewritten file restarts the gate from stage 1 after the fix.
  - Acceptance: one clean pass with no failure; each of the three files has line coverage of at least 85 percent, no drop, and every added executable line is covered.

### Phase 2 — Self-Review

- [x] [P2-T1] Write the self-review `<FEATURE>/evidence/qa-gates/self-review.<timestamp>.md` against the diff from the merge base of `origin/epic/ux-gated-workflow-integration` and `HEAD`, including the uncommitted changes of this cycle.
  - Resolve the templates only through `resolve_policy_audit_template_asset` with the selectors `template`, `code-review-template`, and `feature-audit-template`, and record the selector names.
  - Record one PASS, FAIL, or N/A row per checklist item, a row for each required result of F4 and F5, and the rows "Superseded statements" and "Multi-runtime edge values".
  - The full suites and the integration-CI criteria are recorded as pending at the orchestrator, not as passed. The two open UX-12 criteria stay unchecked for the re-review.
  - Acceptance: no FAIL row. A FAIL row is fixed, and P1-T5 runs again before the self-review is rewritten.

## Requirement Test Inventory

- R-001 | F4.1: an identifier that is an empty list, a list with null, a list with the correct text, or not text is a named difference | P1-T1 | TEST: UxPenpotObservation.Tests.ps1, Test-UxPenpotScope malformed identifier cases
- R-002 | F4.2: verify-scope, confirmed, and export record nothing and return no entry for it | P1-T1 | TEST: Invoke-UxPenpotAdapter.Tests.ps1, board_id empty list for three actions
- R-003 | F4.2: resume refuses it and the write stays open | P1-T1 | TEST: UxPenpotJournal.Tests.ps1, resume probe with board_id empty list
- R-004 | F5.1: failed with PENPOT_NOT_CONFIGURED is refused and next gives probe | P1-T2 | TEST: Invoke-UxPenpotAdapter.Tests.ps1, not-configured and empty object cases
- R-005 | F5.2: failed with an unknown error, an unsupported operation, or an owner decision stays accepted | P1-T2 | TEST: Invoke-UxPenpotAdapter.Tests.ps1, records a failed write cases (existing)
- R-006 | F5.2: failed with a successful observation of the correct target stays accepted | P1-T3 | TEST: Invoke-UxPenpotAdapter.Tests.ps1, failed from the fixture connected
- R-007 | F5.4: the specification names the code and its reason, and the criteria are unchanged | P1-T2 | NO-TEST: document text; the task check records the changed section
- R-008 | M1: a non-text error_text is an error and keeps its phrases | P1-T3 | TEST: UxPenpotObservation.Tests.ps1, error_text type cases
- R-009 | M1: a suspended phrase inside an object keeps the write open for failed | P1-T3 | TEST: Invoke-UxPenpotAdapter.Tests.ps1, failed with an error object
- R-010 | M2: only the exact text live is a live source | P1-T3 | TEST: UxPenpotObservation.Tests.ps1, source type cases
- R-011 | M3: a malformed tagging value is no success and releases no dispatch | P1-T3 | TEST: UxPenpotObservation.Tests.ps1 and UxPenpotJournal.Tests.ps1, tagging cases
- R-012 | M4: a marker list with an entry that is not an op_id neither confirms nor releases | P1-T3 | TEST: UxPenpotJournal.Tests.ps1, malformed marker list cases
- R-013 | M4: an empty list and a list of other op_id values still release one re-dispatch | P1-T3 | TEST: UxPenpotJournal.Tests.ps1, fixture without a marker (existing) and another valid op_id
- R-014 | M5: failed refuses an identifier that is a list with the correct text | P1-T3 | TEST: Invoke-UxPenpotAdapter.Tests.ps1, failed with identifier lists
- R-015 | M6: failed refuses a successful observation without an identifier | P1-T3 | TEST: Invoke-UxPenpotAdapter.Tests.ps1, failed from connected with a null and an absent board_id
- R-016 | Each classification code has the listed effect for each journal action | P1-T3 | TEST: Invoke-UxPenpotAdapter.Tests.ps1, code and action table
- R-017 | The runbook limits failed and directs undecided errors to resume (N7, N8) | P1-T4 | TEST: UxPenpotRunbook.Tests.ps1, token -State failed
- R-018 | The bundle copies equal their sources | P1-T4 | TEST: UxEvidence.Manifest.Tests.ps1 and test_push_down_claude_resource_contracts.py (existing)
- PF-001 | M7: failed refuses an observation that shows no outcome of a call, and the write stays open | P1-T3 | TEST: Invoke-UxPenpotAdapter.Tests.ps1, failed without an outcome of a call
- PF-002 | F5.2 and M7: failed with an error text stays accepted when ok is absent | P1-T3 | TEST: Invoke-UxPenpotAdapter.Tests.ps1, failed with an error text and an absent ok
- PF-003 | F4.2: the read-back form of resume refuses an identifier that is an empty list | P1-T1 | TEST: UxPenpotJournal.Tests.ps1, read-back with board_id empty list

## Pre-Mortem

- Review checklists: P1-T3 checks every observation comparison and every code and action pair, so the re-review does not meet a third case of the class. P2-T1 walks the three review templates.
- Coverage: P1-T5 measures the three changed production files in the gate run and compares them with the figures of P0-T1. Each added branch has a named test.
- Mirror parity: each fix task copies its files to `UXE-BUNDLE`, and P1-T4 compares the hashes. No Codex or `.agents` copy of this library exists. The plan changes no fact of the execution-environment brief, so no brief update is needed.
- File size: the production files stay below 500 lines. `UxPenpotJournal.Tests.ps1` is close to the 500-line guidance and may pass it slightly; table cases keep it below the 700-line advisory, and no split is planned.
- Test isolation: gates use one `Invoke-PoshQCParallelTest` run, one `pytest -n auto` run, and Jest with its normal workers, each re-run only after a fix. Cases are built in memory with mocked journal and file seams, and no test writes a file.
- CI-only behavior: the cases use no absolute path, drive letter, or local state. The full suites and integration CI run after this plan on the pushed head.
- Evidence: each fix has a fail-before and a pass-after artifact with a clock-read UTC stamp under `<FEATURE>/evidence/`. No artifact holds an absolute path, and every observation is labeled as a fixture.
