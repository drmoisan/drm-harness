# Self-review after the third remediation cycle [P2-T5]

Timestamp: 2027-01-01T18-31
Command: resolve_policy_audit_template_asset with the selectors `template`, `code-review-template`, and `feature-audit-template`; git diff origin/main...HEAD; python3 SCRATCH/issue-1331-c-self.py; python3 SCRATCH/issue-1331-c-live.py
EXIT_CODE: 0
Output Summary: every row is PASS or N/A with a reason. AC-1, AC-20, and AC-27 wait for the CI run on the final head. This is the executor's self-review; the independent review follows.

Short names: GATE = `phase-gate.P1.2027-01-01T18-30.md`; PROBES = `ambiguous-state-verification.2027-01-01T18-30.md`; SCOPE = `remediation-scope-diff.2027-01-01T18-30.md`; ACSTATUS = `../other/remediation-ac-status.2027-01-01T18-30.md`; ADDITION = `../other/executor-noted-addition.2027-01-01T18-13.md`.

## Policy audit template (`template`)

| Item | Status | Evidence |
|---|---|---|
| Test independence, isolation, determinism, speed | PASS | Each row builds its own fake world in memory. No clock, network, git process, or temporary file. |
| Host neutrality of test values | PASS | Synthetic forward-slash roots only; no `Join-Path`, host separator, or drive in an asserted value of a new row. |
| Positive, negative, edge, and error scenarios | PASS | Eight new admit rows and 68 new denial rows in each runtime. |
| Removed, skipped, or weakened tests | PASS | None. Three existing rows changed to a stricter expectation: `O5-NUMBER` and `O5-INVISIBLE` from T to K1, and `ADMIT-NEXT-STEP-CASE` from admit to the denial `K2-READY-CASE`. |
| Coverage threshold and changed lines | PASS | GATE: 165 of 165 lines of the helper in each runtime. |
| Format, lint, type check, contract stages | PASS | GATE. |
| File size | PASS | Helper 498 lines; no other production file changed in this cycle. |
| Simplicity and separation of concerns | PASS | Five small pure predicates. No new git call and no new dependency. |
| PowerShell standards, no suppression | PASS | 0 analyzer findings and no suppression attribute. |
| Mirror parity and process reduction ledger | PASS | `keeps the four copies of the helper and the leg byte-identical` and the `ProcessReduction` suites pass. |
| Temporary scripts | PASS | All are below SCRATCH; none is in the repository. |
| Python, TypeScript, C#, and Bash sections | N/A | No such file changed on the branch. |
| Mutation, property, and golden tests | N/A | The repository has no `quality-tiers.yml`. |

## Code review template (`code-review-template`)

| Item | Status | Evidence |
|---|---|---|
| The correction narrows what is admitted | PASS | Every new condition adds a denial. The one exception is stated in D1 and in `spec.md`: an unknown key in front of an exact record no longer causes a denial. The exact record is still fully verified. |
| No secret, no unsafe command construction | PASS | Git calls are argument arrays. The only value from the command is a checked object id. |
| Input validation at boundaries | PASS | Strict JSON, unique names, ordinal lookup, plain text, and branch characters. |
| Error handling is explicit | PASS | One narrow parse handler gives a denial, and the document is disposed. Other errors reach the leg's catch and deny. |
| Search for another admitted merge | PASS | The review first found four gaps. Each was closed with rows that failed first in both runtimes, and GATE and PROBES ran on the corrected tree (ADDITION, items 4 to 7). |
| Legitimate fan-in stays admitted | PASS | PROBES: three valid forms are admitted, one with earlier, removed, and pending children. A finished planner checkpoint of a real epic conflicts with none of the record rules. |

## Feature audit template (`feature-audit-template`)

| Item | Status | Evidence |
|---|---|---|
| Scope | PASS | SCOPE. On the whole branch, the settings, `CLAUDE.md`, `AGENTS.md`, rules, validators, agent files, and the direct-leg decision table have no change. |
| AC-2 to AC-19 and AC-21 to AC-26 | PASS | ACSTATUS. |
| AC-1, AC-20, AC-27 | N/A | Pending the CI run on the final head. Their boxes are unchecked. |

## Rows that the plan requires

| Item | Status | Evidence |
|---|---|---|
| Superseded statements | PASS | No hook, skill, document, or `spec.md` text still says that the route reads names through the child CI helper. The only mention is the parity test that forbids it. Header and `spec.md` state the new rules of orders 3, 4, 6, 7, 11, 12, and 14. |
| Multi-runtime edge values | PASS | The helper is byte-identical in both runtimes and runs the same rows. Covered for each changed value: null, blank, whitespace, case variant, number or array, non-ASCII, and invisible character, for branches, folders, `next_step`, and property names. Near matches use invariant culture, not the culture of the host. |
| Sweep table compared with the corrected code | PASS | 28 of 28 lines; the table follows. |

### Sweep table

| Point | Corrected code | Status |
|---|---|---|
| Order 1, missing reader | as stated in the plan; code read again | PASS |
| Order 2, `Test-EpicMergeGateDirectAllowlisted` and `-cne 'merge'` compare by culture | as stated in the plan; code read again | PASS |
| Order 3, target selected by the leg with a culture comparison | as stated in the plan; code read again | PASS |
| Order 3, epic value ignored when missing, unusable, or a near match | closed: plain text and valid branch characters required | PASS |
| Every property name, through the child CI helper | closed: `Get-EpicMergeGateDirectPlannerProperty`, ordinal | PASS |
| JSON parse: repeated names, comments | closed: `Test-EpicMergeGateDirectPlannerUniqueName` before `ConvertFrom-Json` | PASS |
| Reader result that is `$null` | as stated in the plan; code read again | PASS |
| Reader result of another type or with several values | as stated in the plan; code read again | PASS |
| Order 4, planner branch of an unusable form | closed: plain text and valid branch characters required | PASS |
| Order 6, second planner with a near match | closed: near matches are counted | PASS |
| Order 7, near match of a terminal value | closed: plain text required; a terminal value at the start is refused in any case and with any separator | PASS |
| Date-like strings that the parser converts | as stated in the plan; code read again | PASS |
| Order 8, regular expressions | as stated in the plan; code read again | PASS |
| Order 9, output of `symbolic-ref` | as stated in the plan; code read again | PASS |
| Order 10, `MERGE_HEAD` | as stated in the plan; code read again | PASS |
| Order 11, refs split at LF with a trailing CR removed | as stated in the plan; code read again | PASS |
| Order 11, `planner_worktrees` that is no array | as stated in the plan; code read again | PASS |
| Order 11, malformed element beside a valid one | closed: see the D5 rules in the helper | PASS |
| Order 11, second entry for the same branch that differs in one field | closed: see the D5 rules in the helper | PASS |
| Order 11, U+FFFD in both the ref and the record | closed: see the D5 rules in the helper | PASS |
| Order 12, folder pattern with `-cmatch` and root prefixes | as stated in the plan; code read again | PASS |
| Order 12, malformed element or near-duplicate folder | closed: see the D5 rules in the helper | PASS |
| Orders 11 and 12, two branches for one child | closed: see the D5 rules in the helper | PASS |
| Order 12, other fields of the two lists | as stated in the plan; code read again | PASS |
| Order 13, `head_sha` | as stated in the plan; code read again | PASS |
| Order 14, `Trim()` and the `$` anchor of `Test-EpicMergeGateChildCiObjectId` | closed: see the D5 rules in the helper | PASS |
| Order 15, records and modes | as stated in the plan; code read again | PASS |
| Order 15, prefixes | as stated in the plan; code read again | PASS |

## Requirement Test Inventory

The number after each test is the count of passed tests in the JUnit report of GATE.

| Row | Status | Test or reason |
|---|---|---|
| R-001 | PASS | `K2-KEY-ZERO-WIDTH` (2); `K2-KEY-SOFT-HYPHEN` (2); `K6-SHA-KEY-INVISIBLE` (2); `O5-KEY-INVISIBLE` (2) |
| R-002 | PASS | `T-EPIC-KEY-INVISIBLE` (2) |
| R-003 | PASS | `K5-PURPOSE-KEY-INVISIBLE` (2); `K5-STATUS-KEY-INVISIBLE` (2); `K6-PREFLIGHT-KEY-INVISIBLE` (2) |
| R-004 | PASS | `reads properties only through its own ordinal lookup` (1) |
| R-005 | PASS | `K1-SECOND-BRANCH-ARRAY` (2); `K5-NULL-ELEMENT` (2); `ADMIT-ONE-ENTRY` (2) |
| R-006 | N/A | no test by plan: documentation; the superseded-statement row of P2-T5 is the evidence |
| R-007 | PASS | `keeps the four copies of the helper and the leg byte-identical` (1) |
| R-008 | PASS | `T-EPIC-BRANCH-MISSING` (2); `T-EPIC-BRANCH-NULL` (2); `T-EPIC-BRANCH-BLANK` (2); `T-EPIC-BRANCH-NUMBER` (2); `T-EPIC-BRANCH-ARRAY` (2); `T-EPIC-BRANCH-SPACE` (2); `T-EPIC-BRANCH-INVISIBLE` (2); `T-EPIC-BRANCH-NON-ASCII` (2) |
| R-009 | PASS | `ADMIT-OTHER-EPIC` (2) |
| R-010 | PASS | `O5-NUMBER` (2); `O5-INVISIBLE` (2); `K1-SECOND-BRANCH-ARRAY` (2); `K1-SECOND-BRANCH-NON-ASCII` (2); `K1-SECOND-BRANCH-SPACE` (2) |
| R-011 | PASS | `O5-MISSING` (2); `O5-NULL` (2); `O5-BLANK` (2); `ADMIT-SECOND-PLANNER-EARLY` (2) |
| R-012 | PASS | `K1-REPEAT-TOP` (2); `K1-REPEAT-FEATURE` (2); `K1-REPEAT-ESCAPE` (2) |
| R-013 | PASS | `T-EPIC-REPEAT` (2) |
| R-014 | PASS | `K1-COMMENT` (2) |
| R-015 | PASS | `K2-READY-CASE` (2); `K2-READY-SPACE` (2); `K2-READY-INVISIBLE` (2); `K2-NON-EPIC-CASE` (2) |
| R-016 | PASS | `K2-CONTROL` (2); `K2-NON-ASCII` (2); `K2-READY-SPACE` (2) |
| R-017 | PASS | `ADMIT-NEXT-STEP-PLAIN` (2); `ADMIT-NEXT-STEP-SPACES` (2); `ADMIT-FEATURE-FOLDER` (2) |
| R-018 | PASS | `T-EPIC-BRANCH-CASE` (2); `T-EPIC-BRANCH-QUALIFIED` (2) |
| R-019 | PASS | `K1-TWO-CASE` (2); `K1-TWO-QUALIFIED` (2) |
| R-020 | PASS | `K5-NULL-BESIDE` (2); `K5-SCALAR-BESIDE` (2); `K5-BRANCH-NUMBER-BESIDE` (2); `K5-BRANCH-SPACE-BESIDE` (2) |
| R-021 | PASS | `K5-SAME-BRANCH-STATUS` (2); `K5-SAME-BRANCH-PURPOSE` (2); `K5-SAME-BRANCH-CASE` (2); `K5-SAME-BRANCH-INVISIBLE` (2) |
| R-022 | PASS | `K5-BRANCH-UNDECODED` (2) |
| R-023 | PASS | `K6-NULL-BESIDE` (2); `K6-SCALAR-BESIDE` (2); `K6-FOLDER-NUMBER-BESIDE` (2); `K6-FOLDER-UNDECODED-BESIDE` (2) |
| R-024 | PASS | `K6-FOLDER-TRAILING-BESIDE` (2); `K6-FOLDER-CASE-BESIDE` (2); `K6-FOLDER-BACKSLASH-BESIDE` (2); `K6-FOLDER-OTHER-ROOT-BESIDE` (2) |
| R-025 | PASS | `K6-BRANCH-CONFLICT` (2); `K6-BRANCH-NUMBER` (2) |
| R-026 | PASS | `ADMIT-OTHER-BRANCH-PREPARING` (2); `ADMIT-OTHER-FEATURES` (2); `ADMIT-BRANCH-NAME` (2); `ADMIT-BRANCH-NAME-NULL` (2) |
| R-027 | PASS | `K7-EXTRA-LINE` (2); `K7-SPACE` (2) |
| R-028 | PASS | `uses the git calls of the spec table for every row` (2) |
| R-029 | PASS | `meets the seam and size rules` (1); `states each residual risk in the helper header` (1) |
| R-030 | N/A | no test by plan: needs real git repositories, which unit tests may not create; the probe table of P2-T1 is the evidence |
| PF-001 | PASS | `T-EPIC-BRANCH-SLASH` (2); `T-EPIC-BRANCH-BACKSLASH` (2); `K1-TWO-SLASH` (2); `K6-FOLDER-DOT-BESIDE` (2) |
| PF-002 | PASS | `K5-SAME-BRANCH-QUALIFIED` (2) |
| PF-003 | PASS | `K6-BRANCH-SHARED` (2) |
| Self-review additions | PASS | `K2-READY-SUFFIX` (2); `K2-READY-SEPARATOR` (2); `K2-NON-EPIC-SUFFIX` (2); `T-EPIC-BRANCH-ANNOTATED` (2); `T-EPIC-BRANCH-REVISION` (2); `K1-SECOND-BRANCH-ANNOTATED` (2); `K5-BRANCH-ANNOTATED-BESIDE` (2); `K6-BRANCH-ARRAY-BESIDE` (2); `ADMIT-NEXT-STEP-NAMES-READY` (2) |

## Limits that stay open

1. Free text in `next_step` that names a terminal value later, for example `P5 fan-in, then set EPIC_EXECUTION_READY`, is a planning step and stays admitted (`ADMIT-NEXT-STEP-NAMES-READY`).
2. The five merge-base items in `../other/follow-up.2027-01-01T18-30.md` are outside this cycle.
3. Windows results come only from CI.
