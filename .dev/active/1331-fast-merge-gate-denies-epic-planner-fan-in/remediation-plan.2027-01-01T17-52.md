# Remediation Plan: Planner Fan-In Route of the Epic Merge Gate (Issue #1331, Cycle 3)

- Issue: 1331
- Work Mode: full-bug
- Remediation-Mode: proportionate
- Requirements source: `.dev/active/1331-fast-merge-gate-denies-epic-planner-fan-in/remediation-inputs.2027-01-01T17-52.md` (N2, A3, A4, A5, Sweep)
- Runtime tiers: pester=CURRENT pytest=CURRENT jest=CURRENT jest-extension=CURRENT bats=CURRENT

## Conventions

- `<FEATURE>` is `.dev/active/1331-fast-merge-gate-denies-epic-planner-fan-in`. `SCRATCH` is `<session scratchpad>/issue-1331/`. Evidence records the token, never an absolute path or a host name.
- Evidence files are `<FEATURE>/evidence/<kind>/<name>.<timestamp>.md` with `Timestamp:`, `Command:`, `EXIT_CODE:`, and `Output Summary:`.
- `HELPER` is `enforce-epic-merge-gate-direct-planner.ps1` in four byte-identical copies: `.claude/hooks/`, `.codex/hooks/`, and the hook folders of both bundles under `extensions/drm-harness/resources/`.
- `FIXTURE` is `tests/fixtures/epic_merge_gate_direct_planner/decision-table.json`. `CASES` is `tests/scripts/claude-hooks/EpicMergeGateDirectPlanner.Cases.Helpers.ps1`.
- `SEVEN` is both `enforce-epic-merge-gate-direct-planner.Tests.ps1` suites, its `Parity` and `Seam` suites, `enforce-epic-merge-gate.PlannerFanIn.Tests.ps1`, `enforce-epic-merge-gate-planner-fan-in.Tests.ps1`, and `epic-plan-fan-in-skill-contract.Tests.ps1`. "Both helper suites" are the first two.
- Tool routes and launchers follow the `execution-environment` skill. Each Phase 1 task before the gate ends with a task check over the selection it names, recorded in `<FEATURE>/evidence/other/task-check.P<N>-T<M>.<timestamp>.md`.
- The leg, its suites and decision table, both gates, the child CI helper, settings, validators, rules, skills, and acceptance-criteria text do not change. No git call is added: an admitted merge uses six.

## Design Decisions

### D1. Property lookup (N2)

`Get-EpicMergeGateDirectPlannerProperty -InputObject -Name` replaces every use of `Get-EpicMergeGateChildCiOrdinalProperty` in `HELPER`. It returns `$null` unless the input is a `PSCustomObject`, compares names with `[string]::Equals` and `StringComparison.Ordinal`, and returns an array without unrolling it. A name with an invisible character is therefore an unknown key, and the exact key decides. One consequence is not a narrowing: an exact record that meets the condition is no longer denied because of an unknown key that stands before it. Item 1 of N2 requires this, and the exact record is still fully verified.

### D2. Text predicates (A3, A5, sweep)

- `Test-EpicMergeGateDirectPlannerPlainText`: a string, not blank, equal to its own `Trim()`, with only U+0020 to U+007E. Used for `integration_branch` and `next_step`.
- `Test-EpicMergeGateDirectPlannerReadableName`: a string, not blank, equal to its own `Trim()`, without U+FFFD. Used for recorded branches and folders, because `ADMIT-NON-ASCII-BRANCH` must stay admitted.
- `Near match` means equality with `StringComparison.InvariantCultureIgnoreCase`. It is used only to count further entries, so it can only add a denial. Before this comparison, `ConvertTo-EpicMergeGateDirectPath` of the leg resolves backslashes, repeated and trailing slashes, and dot segments. (Preflight addition.)

### D3. Strict JSON (A4)

`Test-EpicMergeGateDirectPlannerUniqueName -Text` is pure. It parses the text with `System.Text.Json.JsonDocument` and default options, walks every object and array, and returns false for a name that repeats by code unit in one object, and for any parse or decode error. The document is disposed. `ConvertFrom-EpicMergeGateDirectPlannerJson` calls it before `ConvertFrom-Json` and returns `$null` on false, which gives T for an epic text and K1 for a planner text. Comments and trailing commas become unreadable as well; the validators use strict parsers, so no valid checkpoint holds them.

### D4. Orders 3 to 7 (A3, A5, sweep)

- Order 3: T unless the `integration_branch` of each epic checkpoint is plain text and does not end with the target branch when case is ignored. This covers another letter case, `refs/heads/`, and `origin/` forms. No legitimate name of another epic ends with the whole target name.
- Order 4: a planner `integration_branch` that is present, neither null nor a blank string, and not plain text gives the K1 readable-object text, in the read loop.
- Order 5 is unchanged: no exact match gives T. Order 6: more than one planner value that ends with the target when case is ignored gives the K1 `more than one` text.
- Order 7: `next_step` must be plain text and must not equal `EPIC_EXECUTION_READY` or `NON_EPIC_RECOMMENDED` when case is ignored.

Values that are written during planning: `READY_NEXT_STEP` and `NON_EPIC_NEXT_STEP` in `scripts/dev_tools/validate_epic_planner_state.py` are the only fixed values, and both are terminal. `## Checkpoint Handling` of `.claude/skills/epic-plan/SKILL.md` and `## Checkpoint and Completion` of `.agents/skills/epic-plan/SKILL.md` name `next_step` without a vocabulary. `S5_atomic_execution` belongs to the child checkpoint. The fixtures under `tests/fixtures/epic_planner_state_planner_worktrees/` use `E2`. All of these pass. A resume pointer with a character outside ASCII is refused, as A5 requires; the planner corrects the value and repeats the merge.

### D5. Orders 11, 12, and 14 (sweep)

- Order 11: every `planner_worktrees[]` element is an object with a readable `branch`; otherwise K5. Exactly one entry is a near match of the matched branch, whatever its purpose and status; otherwise K5. An entry for another branch keeps its present effect, because a child can be abandoned and redone.
- Order 12: every `features[]` element is an object whose `feature_folder` is missing, null, blank, or a readable name; otherwise K6. Exactly one entry has a last path segment that is a near match of the matched folder's last segment, after a backslash becomes `/` and trailing slashes are removed; otherwise K6. That entry must still record the exact folder.
- Order 12: when that entry has a `branch_name` that is not null, it must equal the matched `branch` by code unit; otherwise K6. `branch_name` is the key that `_validate_branch_and_paths` reads. The Codex dialect keeps the child on that branch, and the Claude dialect does not require the key. No other entry may record the matched branch, because the validator requires unique values. (Preflight addition.)
- Order 14: the exact output, without `Trim()`, must match a full lowercase object id of 40 or 64 characters, anchored with `\A` and `\z`.

The validator already rejects non-object elements and repeated branches or folders, so these rules refuse no valid record. K5 and K6 keep their texts.

### D6. Size

`HELPER` has fewer than 400 lines now, and the bound in the parity suite and `spec.md` is below 700. The target is at most 500. The 500-line check of `legacy-codex-hook-contracts.Tests.ps1` does not list this file. No split is needed.

## Sweep of the Admit Path

Each row states why an ambiguous or unreadable input denies. "Gap" rows are planned work.

| Point | Result |
|---|---|
| Order 1, missing reader | T. |
| Order 2, `Test-EpicMergeGateDirectAllowlisted` and `-cne 'merge'` compare by culture | A wrong match at order 2 gives T. A wrong `merge` cannot pass the anchored grammar. |
| Order 3, target selected by the leg with a culture comparison | `Root` and `Branch` are compared again by code unit, and the count must be 1. |
| Order 3, epic value ignored when missing, unusable, or a near match | Gap: A3 and D4. |
| Every property name, through the child CI helper | Gap: N2 and D1. |
| JSON parse: repeated names, comments | Gap: A4 and D3. Names that differ only in case already fail the parser. |
| Reader result that is `$null` | Means absent only; the gates return `''` for an empty file. A throw or a non-terminating error denies through the leg's catch. |
| Reader result of another type or with several values | Is not a string, so the parser returns `$null` and the order denies. |
| Order 4, planner branch of an unusable form | Gap: A3 and D4. |
| Order 6, second planner with a near match | Gap: D4. |
| Order 7, near match of a terminal value | Gap: A5 and D4. |
| Date-like strings that the parser converts | Are no longer strings, so each comparison fails. |
| Order 8, regular expressions | ASCII classes, no `IgnoreCase`, `\A` and `\z`; operand compared by code unit; `..` found by `IndexOf`. |
| Order 9, output of `symbolic-ref` | Exit code 0 and exact text, without `Trim()`. |
| Order 10, `MERGE_HEAD` | Only exit code 1 passes, so a timeout or `$null` denies. |
| Order 11, refs split at LF with a trailing CR removed | A ref name cannot hold a control character. An extra ref that no entry records does not authorize a merge. |
| Order 11, `planner_worktrees` that is no array | K5; the lookup does not unroll. |
| Order 11, malformed element beside a valid one | Gap: D5. |
| Order 11, second entry for the same branch that differs in one field | Gap: D5. |
| Order 11, U+FFFD in both the ref and the record | Gap: D5. |
| Order 12, folder pattern with `-cmatch` and root prefixes | ASCII classes without `IgnoreCase`, ordinal prefixes, constant prefixes. |
| Order 12, malformed element or near-duplicate folder | Gap: D5. |
| Orders 11 and 12, two branches for one child | Gap: D5, `branch_name`. |
| Order 12, other fields of the two lists | `path`, `worktree_path`, and `planning_commit` are not part of the condition: git, `head_sha`, and the changed paths decide. `planning_commit` can legitimately be an earlier or short id. `epic_worthiness` can be `non_epic` when the user directs planning. |
| Order 13, `head_sha` | Exact text. |
| Order 14, `Trim()` and the `$` anchor of `Test-EpicMergeGateChildCiObjectId` | Gap: D5. |
| Order 15, records and modes | Whole list parsed first; NUL terminators required; `-ccontains` only on modes that an ASCII pattern has matched. |
| Order 15, prefixes | Ordinal; empty, `.`, and `..` segments deny. |

Behavior that the merge base already has, and that stays out of scope: the shared lookup and parser in the leg and in the child CI helper; target selection for a detached HEAD or an unlisted `-C`; dropped prunable worktrees; checkpoints below an inaccessible worktree; and the integer conversion of a missing exit code in the git seam.

## Pre-Mortem

- Review checklists: the self-review covers the checklists, `Superseded statements` (the old lookup name, and the order 3, 4, 7, 11, 12, and 14 texts), and `Multi-runtime edge values` (null, blank, whitespace, case variant, and non-ASCII for each changed value).
- Coverage: [P1-T4] reads the line coverage of both tested `HELPER` copies from one run. At least 85% is required, and no changed line may be uncovered.
- Mirror parity: the four copies change in one commit, and the parity suite compares them. No gate, skill, or brief changes, so the execution-environment brief stays correct.
- File size: `HELPER` stays at or below 500 lines, within the bound of D6.
- Test isolation: [P1-T4] runs one `Invoke-PoshQCParallelTest` and one `pytest -n auto`; no Jest-covered file changes. Each is re-run only after a fix. Rows use in-memory fakes and no temporary file.
- CI-only behavior: Windows results come from CI. Rows use synthetic forward-slash roots and assert no host path. AC-1, AC-20, and AC-27 stay unchecked as pending-CI.
- Evidence: fail-before and pass-after records name every new row for both runtimes and are written only under `<FEATURE>/evidence/`.

### Phase 0 — Reset and Static Baseline

- [x] [P0-T1] In `.dev/active/1331-fast-merge-gate-denies-epic-planner-fan-in/spec.md`, clear the boxes of AC-3, AC-6, AC-11, and AC-15.
  - Acceptance: exactly these four boxes change; AC-1, AC-20, and AC-27 stay unchecked; no acceptance-criteria text changes.
- [x] [P0-T2] Record the PowerShell static baseline (formatter check and analyzer, run directly over the PowerShell files of `## Write Set`) in `<FEATURE>/evidence/baseline/remediation-static-baseline.<timestamp>.md`.
  - Acceptance: both results have exit code 0, and the file cites `<FEATURE>/evidence/baseline/ci-baseline.pester.2027-01-01T11-18.md` and `ci-baseline.pytest.2027-01-01T11-18.md` as the existing `Phase 0 baseline`. No test suite runs in this phase.

### Phase 1 — Corrections

- [x] [P1-T1] [expect-fail] Add the rows below to `tests/fixtures/epic_merge_gate_direct_planner/decision-table.json`, two row keys to `tests/scripts/claude-hooks/EpicMergeGateDirectPlanner.Cases.Helpers.ps1`, and one test to `tests/scripts/claude-hooks/enforce-epic-merge-gate-direct-planner.Parity.Tests.ps1`.
  - `CASES`: `Get-EpicMergeGateDirectPlannerTableDefect` knows both keys, and `Initialize-EpicMergeGateDirectPlannerCase` applies them. `planner_text_edit` (`find`, `replace`) changes the serialized default planner text by an ordinal replacement and throws when `find` is absent. `planner_extra_texts` adds `{root, text}` checkpoints beside the default one.
  - Parity test: `reads properties only through its own ordinal lookup` asserts that no function of `HELPER` calls `Get-EpicMergeGateChildCiOrdinalProperty`.
  - "X key" is the exact key plus U+200B, or U+00AD where stated. Where both keys occur, the X key comes first. T rows at order 3 record 0 planner reads, K1 rows the reads up to the failing root, and every other row 4.

    | Rows | State | Expect |
    |---|---|---|
    | `K2-KEY-ZERO-WIDTH`, `K2-KEY-SOFT-HYPHEN` | Z1: X key `next_step` holds `P5_fan_in`; the exact key holds `EPIC_EXECUTION_READY` | K2 |
    | `K6-SHA-KEY-INVISIBLE` | Z2: only an X key `head_sha` | K6-SHA |
    | `O5-KEY-INVISIBLE` | Z3: X key `integration_branch` names the target; the exact key names another epic | T |
    | `T-EPIC-KEY-INVISIBLE` | Z4: epic text with an X key that holds another text; the exact key names the target | T |
    | `K5-PURPOSE-KEY-INVISIBLE`, `K5-STATUS-KEY-INVISIBLE` | only an X key `purpose`; only an X key `preparation_status` | K5 |
    | `K6-PREFLIGHT-KEY-INVISIBLE` | only an X key `preflight_status` | K6-PREP |
    | `T-EPIC-BRANCH-MISSING`, `-NULL`, `-BLANK`, `-NUMBER`, `-ARRAY` | epic `integration_branch` of that form | T |
    | `T-EPIC-BRANCH-SPACE`, `-CASE`, `-QUALIFIED` | the target with a trailing space, in another case, after `refs/heads/` | T |
    | `T-EPIC-BRANCH-INVISIBLE`, `-NON-ASCII` | `route_id` `large`; the target with U+00AD; another name with U+00E9 | T |
    | `K1-SECOND-BRANCH-ARRAY`, `-NON-ASCII`, `-SPACE` | extra planner at the child root whose branch is an array, holds U+00E9, or has a trailing space | K1-READ |
    | `K1-TWO-CASE`, `K1-TWO-QUALIFIED` | extra planner whose branch is the target in another case, or after `refs/heads/` | K1-TWO |
    | `K1-REPEAT-TOP`, `K1-REPEAT-FEATURE`, `K1-REPEAT-ESCAPE` | `next_step` twice, terminal value first; `preflight_status` twice in one feature; the first `next_step` name written with a JSON escape | K1-READ |
    | `K1-COMMENT` | planner text with a JSON comment | K1-READ |
    | `T-EPIC-REPEAT` | epic text with `integration_branch` twice, the target first | T |
    | `K2-READY-SPACE`, `K2-READY-INVISIBLE`, `K2-NON-EPIC-CASE` | terminal value with a trailing space, with U+200B, in lower case | K2 |
    | `K2-CONTROL`, `K2-NON-ASCII` | planning text with an inner tab; with U+00E9 | K2 |
    | `K5-NULL-BESIDE`, `K5-SCALAR-BESIDE`, `K5-BRANCH-NUMBER-BESIDE`, `K5-BRANCH-SPACE-BESIDE` | such an element after the valid entry | K5 |
    | `K5-SAME-BRANCH-STATUS`, `-PURPOSE`, `-CASE`, `-INVISIBLE` | second entry for the branch: `fanned_in`; another purpose; `fanned_in` in another case; `fanned_in` with U+200B | K5 |
    | `K5-BRANCH-UNDECODED` | U+FFFD in the branch and in the ref output | K5 |
    | `K6-NULL-BESIDE`, `K6-SCALAR-BESIDE`, `K6-FOLDER-NUMBER-BESIDE`, `K6-FOLDER-UNDECODED-BESIDE` | such an element after the valid entry | K6-PREP |
    | `K6-FOLDER-TRAILING-BESIDE`, `-CASE-BESIDE`, `-BACKSLASH-BESIDE`, `-OTHER-ROOT-BESIDE` | second feature, not prepared, whose folder differs in that way | K6-PREP |
    | `K6-BRANCH-CONFLICT`, `K6-BRANCH-NUMBER` | `branch_name` names another branch; is a number | K6-PREP |
    | `T-EPIC-BRANCH-SLASH`, `T-EPIC-BRANCH-BACKSLASH`, `K1-TWO-SLASH` (preflight additions) | the target with a trailing slash; with a backslash; an extra planner with a trailing slash | T, T, K1-TWO |
    | `K5-SAME-BRANCH-QUALIFIED` (preflight addition) | second entry, `fanned_in`, whose branch is the matched branch after `refs/heads/` | K5 |
    | `K6-FOLDER-DOT-BESIDE`, `K6-BRANCH-SHARED` (preflight additions) | second feature, not prepared, whose folder ends in `/.`; second feature for another folder whose `branch_name` is the matched branch | K6-PREP |
    | `K7-EXTRA-LINE`, `K7-SPACE` | the base followed by a further LF; the base after a space | K7 |

  - Existing rows that A3 and A5 change, each from or to a denial: `O5-NUMBER` and `O5-INVISIBLE` become K1-READ with 1 read; `ADMIT-NEXT-STEP-CASE` becomes `K2-READY-CASE` with K2. No other existing row changes.
  - Rows that are admitted before and after the correction: `ADMIT-SECOND-PLANNER-EARLY` (extra planners with a missing, null, and blank branch), `ADMIT-NEXT-STEP-PLAIN` (`E2`), `ADMIT-NEXT-STEP-SPACES` (`P5 fan-in (2 of 3)`), `ADMIT-OTHER-BRANCH-PREPARING`, `ADMIT-OTHER-FEATURES` (folders missing, null, blank, and another folder), `ADMIT-BRANCH-NAME`, and `ADMIT-BRANCH-NAME-NULL`.
  - Selection: both helper suites, the `Parity` suite, and the seven `enforce-gate-suites.EpicStateIsolation*.Tests.ps1` suites.
  - Acceptance: each denial row above, and the parity test, fails in each runtime that runs it; `O5-NUMBER` and `O5-INVISIBLE` fail on the reason text and the others because the merge is admitted. All other rows pass. `<FEATURE>/evidence/regression-testing/ambiguous-state-fail-before.<timestamp>.md` names the result per row and runtime. A row that is already denied is corrected to a form that the present helper admits, or is recorded with its reason as not counted.
- [ ] [P1-T2] Correct the four `HELPER` copies, starting with `.claude/hooks/enforce-epic-merge-gate-direct-planner.ps1`, per D1 to D5.
  - The header names the new lookup, the plain-text and near-match rules, the strict parser, and the changed orders. Its call-time dependency list keeps the object-id function and removes the ordinal property function. The five residual risks do not change.
  - Selection: `SEVEN`, both `enforce-epic-merge-gate-direct.Tests.ps1` suites, and `enforce-epic-merge-gate-direct.Parity.Tests.ps1`.
  - Acceptance: every row and test of [P1-T1] passes in both runtimes; `uses the git calls of the spec table for every row` passes; the four copies are identical; the direct-leg suites pass without an edit; the result is in `<FEATURE>/evidence/regression-testing/ambiguous-state-pass-after.<timestamp>.md`.
- [ ] [P1-T3] Update the technical text of `.dev/active/1331-fast-merge-gate-denies-epic-planner-fan-in/spec.md` to D1 to D5.
  - Change: the rows of orders 3, 4, 6, 7, 11, 12, and 14; `**Comparison rules.**`, which names `Get-EpicMergeGateDirectPlannerProperty` and the consequence stated in D1; `**JSON rule.**`; and the K7 row of `**Git calls.**`.
  - Selection: the `Parity` suite of the helper and `epic-plan-fan-in-skill-contract.Tests.ps1`.
  - Acceptance: the file states each rule of D1 to D5; it no longer says that the route reads names through `Get-EpicMergeGateChildCiOrdinalProperty`; the stated maximum stays six git calls; no acceptance-criteria text changes.
- [ ] [P1-T4] [phase-gate] Run the one remediation gate and record it in `<FEATURE>/evidence/qa-gates/phase-gate.P1.<timestamp>.md`.
  - Stages 1 to 6 run repository wide, including direct `Invoke-Formatter` and `Invoke-ScriptAnalyzer` runs over the changed PowerShell files and `scripts/harness-generation/Invoke-HarnessGeneration.ps1` in check mode.
  - Unit stage in coverage mode: Pester over the union of the selections of [P1-T1] to [P1-T3] and the `ProcessReduction` suites under `tests/scripts/dev-tools/`; pytest over `tests/scripts/dev_tools/test_push_down_claude_resource_contracts.py` and `tests/scripts/dev_tools/test_push_down_codex_and_agents_resource_contracts.py`.
  - Acceptance: every stage passes in one pass with zero failures; line coverage is at least 85% for the `.claude` and `.codex` copies of `HELPER`, with no uncovered changed line. A failure or a rewritten file restarts the gate from stage 1 after the fix.

### Phase 2 — Verification and Self-Review

- [ ] [P2-T1] Probe the real `.claude/hooks/enforce-epic-merge-gate.ps1` and `.codex/hooks/enforce-epic-merge-gate.ps1` against a scratch repository below `SCRATCH`, and record the table in `<FEATURE>/evidence/qa-gates/ambiguous-state-verification.<timestamp>.md`.
  - Setup: a bare origin, a main checkout, a prepared and pushed child, and integration worktrees, as in `<FEATURE>/evidence/qa-gates/branch-check-verification.2027-01-01T17-44.md`. Each probe runs against the corrected tree and against the reviewed head named in the requirements source, extracted below `SCRATCH`.
  - Probes: the valid merge, plain and with a quoted path and message; P1 to P7 of `code-review.2027-01-01T15-25.md`; L1, L3, L5, and Z1 to Z4 of `code-review.2027-01-01T17-52.md`; and one state for each group: A3 epic, A3 planner, near match in an epic and in a second planner, repeated name in a planner and in an epic text, near-terminal `next_step`, malformed element in each list, second entry for the branch, near-duplicate folder, and `branch_name` conflict.
  - Acceptance: both runtimes admit the valid merge in both forms, and git completes it in the scratch repository. Both runtimes deny every other probe at the stage that the spec names: T for P1, P2 with its second worktree listed, P6, Z3, and Z4; K1 for P7; K2 for Z1; K3 for P2 without that worktree and for P3 to P5; K4 for L1, L3, and L5; K6 for Z2. K7 is not probed here, because git does not produce such output; its rows are the evidence.
- [ ] [P2-T2] Set the boxes of AC-3, AC-6, AC-11, and AC-15 in `.dev/active/1331-fast-merge-gate-denies-epic-planner-fan-in/spec.md` from the results of [P1-T4] and [P2-T1], and record the status in `<FEATURE>/evidence/other/remediation-ac-status.<timestamp>.md`.
  - Acceptance: each of the four boxes is checked only with a named passing test in the evidence. AC-1, AC-20, and AC-27 stay unchecked and are listed as pending-CI.
- [ ] [P2-T3] Record the merge-base behavior named below the sweep table in `<FEATURE>/evidence/other/follow-up.<timestamp>.md`, with a reference to both existing follow-up files.
  - Acceptance: the file lists each of the five items once and states that no issue was filed in this cycle.
- [ ] [P2-T4] Compare the files changed in this cycle with `## Write Set` and record the result in `<FEATURE>/evidence/qa-gates/remediation-scope-diff.<timestamp>.md`.
  - Acceptance: no changed file lies outside the write set, apart from evidence, review, agent-memory, and this plan file.
- [ ] [P2-T5] Perform the self-review of the whole branch diff against the merge base of `origin/main` and `HEAD`, and write `<FEATURE>/evidence/qa-gates/self-review.<timestamp>.md`.
  - Method: load the checklists with `resolve_policy_audit_template_asset` and the selectors `template`, `code-review-template`, and `feature-audit-template`. Include the rows named in the Pre-Mortem bullet `Review checklists`, and one row that compares each line of the sweep table with the corrected code.
  - Acceptance: every row is PASS or N/A with a reason. A FAIL row is fixed, [P1-T4] and [P2-T1] are run again, and the row is reviewed again.

## Requirement Test Inventory

- R-001 | N2: exact property names decide in the planner checkpoint | P1-T1, P1-T2 | TEST: `K2-KEY-ZERO-WIDTH`, `K2-KEY-SOFT-HYPHEN`, `K6-SHA-KEY-INVISIBLE`, and `O5-KEY-INVISIBLE` in both helper suites
- R-002 | N2: exact property names decide in an epic checkpoint | P1-T1, P1-T2 | TEST: `T-EPIC-KEY-INVISIBLE` in both helper suites
- R-003 | N2: invisible variants of purpose, preparation_status, and preflight_status do not count | P1-T1, P1-T2 | TEST: `K5-PURPOSE-KEY-INVISIBLE`, `K5-STATUS-KEY-INVISIBLE`, and `K6-PREFLIGHT-KEY-INVISIBLE` in both helper suites
- R-004 | N2: every property read uses the local lookup | P1-T1, P1-T2 | TEST: `reads properties only through its own ordinal lookup`
- R-005 | N2: an array value is returned without unrolling, and a non-object input gives null | P1-T2 | TEST: `K1-SECOND-BRANCH-ARRAY`, `K5-NULL-ELEMENT`, and `ADMIT-ONE-ENTRY` in both helper suites
- R-006 | N2: the spec and the header name the new lookup | P1-T2, P1-T3 | NO-TEST: documentation; the superseded-statement row of P2-T5 is the evidence
- R-007 | N2: the four copies stay byte-identical | P1-T2 | TEST: `keeps the four copies of the helper and the leg byte-identical`
- R-008 | A3: an epic checkpoint without a usable branch gives T | P1-T1, P1-T2 | TEST: the `T-EPIC-BRANCH-MISSING`, `-NULL`, `-BLANK`, `-NUMBER`, `-ARRAY`, `-SPACE`, `-INVISIBLE`, and `-NON-ASCII` rows in both helper suites
- R-009 | A3: another epic's usable branch does not deny | P1-T2 | TEST: `ADMIT-OTHER-EPIC` in both helper suites
- R-010 | A3: an unusable planner branch gives K1 | P1-T1, P1-T2 | TEST: `O5-NUMBER`, `O5-INVISIBLE`, and the three `K1-SECOND-BRANCH` rows in both helper suites
- R-011 | A3: a missing, null, or blank planner branch names no branch | P1-T1, P1-T2 | TEST: `O5-MISSING`, `O5-NULL`, `O5-BLANK`, and `ADMIT-SECOND-PLANNER-EARLY` in both helper suites
- R-012 | A4: a repeated name makes a planner text unreadable | P1-T1, P1-T2 | TEST: `K1-REPEAT-TOP`, `K1-REPEAT-FEATURE`, and `K1-REPEAT-ESCAPE` in both helper suites
- R-013 | A4: a repeated name makes an epic text unreadable | P1-T1, P1-T2 | TEST: `T-EPIC-REPEAT` in both helper suites
- R-014 | Sweep: text that is not strict JSON is unreadable | P1-T1, P1-T2 | TEST: `K1-COMMENT` in both helper suites
- R-015 | A5: a near match of a terminal value gives K2 | P1-T1, P1-T2 | TEST: `K2-READY-CASE`, `K2-READY-SPACE`, `K2-READY-INVISIBLE`, and `K2-NON-EPIC-CASE` in both helper suites
- R-016 | A5: next_step is trimmed printable ASCII | P1-T1, P1-T2 | TEST: `K2-CONTROL`, `K2-NON-ASCII`, and `K2-READY-SPACE` in both helper suites
- R-017 | A5: planning values stay admitted | P1-T1, P1-T2 | TEST: `ADMIT-NEXT-STEP-PLAIN`, `ADMIT-NEXT-STEP-SPACES`, and `ADMIT-FEATURE-FOLDER` in both helper suites
- R-018 | Sweep: a near match of the target in an epic checkpoint gives T | P1-T1, P1-T2 | TEST: `T-EPIC-BRANCH-CASE` and `T-EPIC-BRANCH-QUALIFIED` in both helper suites
- R-019 | Sweep: a second planner with a near match of the target gives K1 | P1-T1, P1-T2 | TEST: `K1-TWO-CASE` and `K1-TWO-QUALIFIED` in both helper suites
- R-020 | Sweep: a malformed planner_worktrees element beside a valid one gives K5 | P1-T1, P1-T2 | TEST: the four `K5-` rows that end in `-BESIDE` in both helper suites
- R-021 | Sweep: a second entry for the matched branch gives K5 | P1-T1, P1-T2 | TEST: the four `K5-SAME-BRANCH` rows in both helper suites
- R-022 | Sweep: an undecodable branch gives K5 | P1-T1, P1-T2 | TEST: `K5-BRANCH-UNDECODED` in both helper suites
- R-023 | Sweep: a malformed features element beside a valid one gives K6 | P1-T1, P1-T2 | TEST: `K6-NULL-BESIDE`, `K6-SCALAR-BESIDE`, `K6-FOLDER-NUMBER-BESIDE`, and `K6-FOLDER-UNDECODED-BESIDE` in both helper suites
- R-024 | Sweep: a near-duplicate feature folder gives K6 | P1-T1, P1-T2 | TEST: the `K6-FOLDER` rows for trailing slash, case, backslash, and other root in both helper suites
- R-025 | Sweep: a branch_name that conflicts with the worktree entry gives K6 | P1-T1, P1-T2 | TEST: `K6-BRANCH-CONFLICT` and `K6-BRANCH-NUMBER` in both helper suites
- R-026 | Sweep: other children and an equal or null branch_name stay admitted | P1-T1, P1-T2 | TEST: `ADMIT-OTHER-BRANCH-PREPARING`, `ADMIT-OTHER-FEATURES`, `ADMIT-BRANCH-NAME`, and `ADMIT-BRANCH-NAME-NULL` in both helper suites
- R-027 | Sweep: the merge-base output is compared exactly | P1-T1, P1-T2 | TEST: `K7-EXTRA-LINE` and `K7-SPACE` in both helper suites
- R-028 | No git call is added | P1-T2 | TEST: `uses the git calls of the spec table for every row` in both helper suites
- R-029 | The helper keeps its size bound and its header risks | P1-T2 | TEST: `meets the seam and size rules` and `states each residual risk in the helper header`
- R-030 | The real gates admit the valid merge and deny all earlier probes | P2-T1 | NO-TEST: needs real git repositories, which unit tests may not create; the probe table of P2-T1 is the evidence
- PF-001 | Sweep: a near match written with slashes, a backslash, or a dot segment is counted | P1-T1, P1-T2 | TEST: `T-EPIC-BRANCH-SLASH`, `T-EPIC-BRANCH-BACKSLASH`, `K1-TWO-SLASH`, and `K6-FOLDER-DOT-BESIDE` in both helper suites
- PF-002 | Sweep: a second entry that records the matched branch in qualified form gives K5 | P1-T1, P1-T2 | TEST: `K5-SAME-BRANCH-QUALIFIED` in both helper suites
- PF-003 | Sweep: a second features entry that records the matched branch gives K6 | P1-T1, P1-T2 | TEST: `K6-BRANCH-SHARED` in both helper suites

## Write Set

- `.claude/hooks/enforce-epic-merge-gate-direct-planner.ps1` (modify)
- `.codex/hooks/enforce-epic-merge-gate-direct-planner.ps1` (modify)
- `extensions/drm-harness/resources/claude-customizations/.claude/hooks/enforce-epic-merge-gate-direct-planner.ps1` (modify)
- `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks/enforce-epic-merge-gate-direct-planner.ps1` (modify)
- `tests/fixtures/epic_merge_gate_direct_planner/decision-table.json` (modify)
- `tests/scripts/claude-hooks/EpicMergeGateDirectPlanner.Cases.Helpers.ps1` (modify)
- `tests/scripts/claude-hooks/enforce-epic-merge-gate-direct-planner.Parity.Tests.ps1` (modify)
- `.dev/active/1331-fast-merge-gate-denies-epic-planner-fan-in/spec.md` (modify)
