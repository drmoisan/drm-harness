# Self-review after remediation cycle 1 [P2-T3]

Timestamp: 2027-01-01T16-44
Command: resolve_policy_audit_template_asset with the selectors `template`, `code-review-template`, and `feature-audit-template`; git diff origin/main...HEAD (merge base 49e2fdcf9); python3 SCRATCH/issue-1331-r-inv.py; python3 SCRATCH/issue-1331-r-live.py
EXIT_CODE: 0
Output Summary: every row is PASS or N/A with a reason. AC-1, AC-20, and AC-27 wait for the Windows CI run. This is the executor's self-review; the independent review follows.

Short names: GATE = `phase-gate.P1.2027-01-01T16-43.md`; SCOPE = `remediation-scope-diff`; ACSTATUS = `../other/remediation-ac-status`; ADDITION = `../other/executor-noted-addition.2027-01-01T16-02.md`.

## Policy audit template (`template`)

| Item | Status | Evidence |
|---|---|---|
| Test independence, isolation, determinism, speed | PASS | Each row builds its own fake world. No clock, network, git process, or temporary file. |
| Host neutrality of test values | PASS | Literal forward-slash paths only. `GATE-DRIVE-ROOT` uses drive-rooted text with replaced readers and passes on a host without that drive. |
| Positive, negative, edge, and error scenarios | PASS | Fixture rows `ADMIT-`, `T-`, `K1-` to `K8-`, `O2-` to `O5-`, `ORDER-`, and `ERR-`, and the gate rows. |
| Removed, skipped, or weakened tests | PASS | None. `ADMIT-NO-C` and `ADMIT-C-RELATIVE` became the denial rows `K3-NO-C` and `K3-C-RELATIVE`, as decision A1 of the remediation inputs requires. |
| Coverage threshold, changed lines | PASS | GATE: 98.44% to 100%; no changed line uncovered. |
| Coverage against the previous full run | PASS | The helper, leg, and Claude gate are at or above `final-pester.2027-01-01T13-52.md`. The Codex gate shows 98.44% here and 99.48% there, because this gate ran 57 selected files and that run was the full suite. This cycle did not change the three uncovered lines (67, 166, 469) and added no line to the gate. CI makes the comparison on the full suite. |
| Format, lint, type check, contract stages | PASS | GATE. |
| File size | PASS | Helper below 400 lines, leg 654, Claude gate 500, Codex gate 475. |
| Simplicity and separation of concerns | PASS | One more check in order 3, one grammar, and one changed expression per reader. All parsers stay pure. |
| PowerShell standards, no suppression | PASS | 0 analyzer findings and no suppression attribute in a changed file. |
| Process reduction ledger | PASS | The 0017 `Current` fences match the gates. The gate commit carries `reduction: 0017`. |
| Python, TypeScript, C#, and Bash sections | N/A | No such file changed on the branch. |
| Mutation, property, and golden tests | N/A | The repository has no `quality-tiers.yml`. |

## Code review template (`code-review-template`)

| Item | Status | Evidence |
|---|---|---|
| Every change narrows what is admitted | PASS | Order 3 adds conditions, the grammar accepts a subset of its previous form, and a reader turns an absent result into an empty one only where something exists. The joined path of `GATE-DRIVE-ROOT` names the same file as before; it avoids an error when a drive is absent. |
| No secret, no unsafe command construction | PASS | The git calls are argument arrays. The only value from the command is a checked object id. |
| Input validation at boundaries | PASS | Anchored grammar, ordinal comparison, and object-only JSON. |
| Error handling is explicit | PASS | Errors reach the leg's catch and deny: live probes with a dangling link and with a folder that cannot be read were denied in both runtimes. |
| Search for another admitted merge | PASS | Three gaps were found and closed with rows in both runtimes (ADDITION). The remaining limits are in the last section. |

## Feature audit template (`feature-audit-template`)

| Item | Status | Evidence |
|---|---|---|
| Scope | PASS | SCOPE. |
| AC-2 to AC-19 and AC-21 to AC-26 | PASS | ACSTATUS and the inventory of the original plan. Its two renamed rows are described above. |
| AC-1, AC-20, AC-27 | N/A | Pending the Windows CI run on the corrected head. Their boxes are unchecked. |

## Reviewer probes, repeated

The real gate scripts of both runtimes ran against a scratch repository with a bare origin, a main checkout, a pushed child, and integration worktrees. No merge was executed.

| Probe | Claude | Codex | Status |
|---|---|---|---|
| Valid fan-in merge, plain and with a quoted path and message | admit | admit | PASS |
| P1 zero-width character in `-C` | deny T | deny T | PASS |
| P2 backslash in `-C`, listed and not listed | deny T, deny K3 | deny T, deny K3 | PASS |
| P3 typographic single quotes | deny K3 | deny K3 | PASS |
| P4 typographic double quotes | deny K3 | deny K3 | PASS |
| P5 `--%`, bare and quoted | deny K3 | deny K3 | PASS |
| P6 zero-length epic checkpoint; a directory at the path | deny T | deny T | PASS |
| P7 zero-length planner checkpoint; a directory at the path | deny K1 | deny K1 | PASS |

## Rows that the plan requires

| Item | Status | Evidence |
|---|---|---|
| Superseded statements | PASS | A search of hooks, skills, agents, rules, documents, both bundles, the fixture, and `spec.md` finds no current statement of the old K3 form, of the `cd` risk, or of the zero-length risk. The `epic-plan` skill already writes the canonical command with `-C <absolute path>`. |
| Edge values for both runtimes | PASS | The helpers are byte-identical and run the same rows. POSIX shells and PowerShell read each accepted word alike: number-like bare words keep their text. Words that they read differently are refused: typographic quotes, `--%`, a leading `@`, a comma, a backslash, a backtick, `$`, `!`, and an empty word. |
| Requirement inventory | PASS | Every `TEST:` row has a passing test; the table follows. |

## Requirement Test Inventory

The number after each test is the count of matching passed tests in the JUnit report of GATE.

| Row | Status | Test or reason |
|---|---|---|
| R-001 | PASS | `T-C-ZERO-WIDTH` (2); `T-C-DECOMPOSED` (2); `ADMIT-C-ACCENTED` (2) |
| R-002 | PASS | `T-C-BACKSLASH-LISTED` (2) |
| R-003 | PASS | `K3-C-BACKSLASH` (2) |
| R-004 | PASS | `K3-TYPOGRAPHIC-SINGLE` (2); `K3-TYPOGRAPHIC-DOUBLE` (2); `K3-C-TYPOGRAPHIC` (2) |
| R-005 | PASS | `K3-STOP-PARSING` (2); `K3-SPLAT` (2); `K3-LEADING-EQUALS` (2) |
| R-006 | PASS | `K3-COMMA` (2); `K3-QUOTE-IN-QUOTE` (2); `K3-MESSAGE-BACKSLASH` (2); `K3-MESSAGE-EMPTY` (2); `K3-MESSAGE-TAB` (2) |
| R-007 | PASS | `ADMIT-MESSAGE` (2); `ADMIT-MESSAGE-QUOTED` (2); `ADMIT-FILE` (2) |
| R-008 | N/A | no test by plan: documentation; the table in D2 and the self-review row of P2-T3 are the evidence |
| R-009 | PASS | `GATE-EMPTY-PLANNER` (2) |
| R-010 | PASS | `GATE-EMPTY-EPIC` (2) |
| R-011 | PASS | `GATE-ABSENT-FILE keeps the stage T denial when no worktree holds a planner checkpoint` (1); `GATE-DRIVE-ROOT` (2) |
| R-012 | PASS | `states each residual risk in the helper header` (1) |
| R-013 | PASS | `ProcessReductionLedger.Replay.Tests.ps1` (4) |
| R-014 | PASS | `GATE-READER-PATH reads the planner checkpoint beneath each live worktree root` (1); `GATE-DRIVE-ROOT` (2) |
| R-015 | N/A | no test by plan: needs the Windows CI run on the corrected head; recorded as pending-CI |
| R-016 | PASS | `K3-NO-C` (2); `K3-C-RELATIVE` (2); `K3-C-DOUBLE-SLASH` (2) |
| R-017 | PASS | `enforce-epic-merge-gate-direct.Tests.ps1` (508) |
| R-018 | PASS | `GATE-DRIVE-ROOT` (2) |
| R-019 | PASS | `uses the git calls of the spec table for every row` (2) |
| PF-001 | PASS | `K3-STOP-PARSING-QUOTED` (2); `K3-STOP-PARSING-DOUBLE` (2) |
| PF-002 | PASS | `K3-C-REPLACEMENT` (2) |
| PF-003 | PASS | `GATE-DIRECTORY-PLANNER` (2); `GATE-DIRECTORY-EPIC` (2) |
| PF-004 | PASS | `session-root-reads-850.Constraints.Tests.ps1` (5); `legacy-codex-hook-contracts.Tests.ps1` (45) |

`GATE-ABSENT-FILE` is a Claude row. In the Codex suite, `GATE-DRIVE-ROOT` covers the absent file.

## Limits that stay open

1. On POSIX, git can register a worktree whose folder name holds a backslash, a line break, or a final carriage return, and the listing then shows another normalized path. If no other worktree is registered at that path, the helper cannot see the difference. The effect equals residual risk 6. The correction belongs to the worktree listing of the leg, which this cycle must not change.
2. The Codex gate uses its own repository root as the session root. A merge command without `-C` that runs in an integration worktree is therefore judged by the branch of that root, and the leg takes no decision when that is not an integration branch. A live probe confirmed this. It is behavior of the unchanged leg and of the unchanged session-root argument, outside the planner condition, and belongs to the class in item 5 of `../other/follow-up.2027-01-01T14-04.md`.
