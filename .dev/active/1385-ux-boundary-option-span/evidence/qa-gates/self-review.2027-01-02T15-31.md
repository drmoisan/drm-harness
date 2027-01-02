# Self-review (issue #1385, P2-T8)

Timestamp: 2027-01-02T15-31
Command: resolve_policy_audit_template_asset for the selectors template, code-review-template, and feature-audit-template; then a reading of `git diff 3b19e131c HEAD` against the rows of the three templates
EXIT_CODE: 0
Output Summary: no row is FAIL and no correction follows, so the final QC loop ends with its first pass. This is a self-review by the executor; it does not replace the separate review.

Evidence names without a folder are files in `evidence/qa-gates/` of this item.

## Mandatory rows

| Row | Result | Evidence |
| --- | --- | --- |
| Superseded statements | PASS | STRUCTURE: the limit "an option name that is hidden in a span is not read" and "unresolvable as a whole" are replaced by the name rule, the old-form rule, and the sentence on exact targets. COMMAND: the text entry names the word file and states that exact targets stand beside the records for a counted span. Each sentence on a hidden operand during a run names the exception of #1386 in COMMAND, SCAN, STRUCTURE, and WORDS. STRUCTURE names WORDS as the source of its word copies. Agent write scope: the case-sensitive sentence on U3 is replaced. Brief: the sentence with the pure twins names WORDS in all four copies. Docs: the Penpot bullet. Spec of #1330: seven lines. A search for the old phrases finds no remaining statement |
| Multi-runtime edge values | PASS | Claude and Codex decisions of the new reader are equal in all 15000 generated texts. Both decision suites have the same new rows. Windows and POSIX forms: 16 spellings in each form for U3. Empty values: an empty list, an empty object, a null segment list, and a null record have rows; an empty span body has no row of its own, and the reader does not read the body in the exact read |

## Policy audit template

| Row | Result | Evidence |
| --- | --- | --- |
| 1.1 Independence, isolation, fast execution, determinism, readability | PASS | rows are data-driven, in memory, and named by form; the suite runs in 24 shards in any order; no clock, no random value, no sleep |
| 1.2 Positive, negative, edge, and error scenarios | PASS | counted and not counted positions, admitted ordinary commands, names that only resemble a protected path, and the refusal path of the handoff command with zero write calls |
| 1.2 Concurrency; state transitions | N/A; PASS | no concurrent code; the decision rows cover no run, a run before G4, and a run in a sibling worktree, and the suites of #1386 cover four approved gates |
| 1.2.1 Coverage comparison | PASS | `coverage-comparison.2027-01-02T15-29.md` |
| 1.3 Messages, Arrange-Act-Assert, intent | PASS | each new assertion compares a named value or has a reason text |
| 1.4 External dependencies, mocks, environment | PASS | no temporary file, no network, no live program; the seams of the entry file supply fixtures; no approval receipt is created or read |
| 1.5 Pre-submission review | PASS | this record |
| 2.1 Objective, plans, documented plan | PASS | `spec.md` and the plan of this item |
| 2.2 Simplicity, reuse, extensibility, separation | PASS | two rules inside the one function that owns rule M; one predicate in the handoff module; no new command or option is modelled |
| 2.3 Cohesion, size, internals, cycles | PASS | WORDS 258, COMMAND 338, SCAN 369, STRUCTURE 454, ENTRY 452 and 472 lines; the largest changed test file has 500 lines; WORDS calls no function of its siblings |
| 2.4 Names, help, comments | PASS | approved verbs; each new comment gives a reason |
| 2.5 Format, lint, type check, tests, loop, report | PASS | three static records and three suite records of 2027-01-02T15-17 to 15-29; one pass, no restart |
| 2.6 Summary, design choices, documents, next steps | PASS | commit messages, `stage-b-results`, the documents of AC-8 |
| 3A and 4A Python | PASS | one test list changed; black, ruff, pyright, and pytest pass |
| 3B and 4B PowerShell | PASS | formatter and analyzer without findings; advanced functions with typed parameters; Pester 6 through the launcher; PowerShell 7 only, as the repository rule states, so the 5.1 row does not apply |
| TypeScript | PASS | one test list changed; prettier, eslint, tsc, and Jest pass |
| 3C Bash | N/A | no shell script changed |
| 3D JSON | PASS | two pack manifests, one path added in each; strict JSON; the completeness tests pass |
| 5 and 6 Coverage detail and metrics | PASS | Pester 46360 passed and 97.347%; pytest 18129 and 98.04% / 95.60%; Jest 7940 and 97.79% / 95.41%; 0 failed |
| 7 Code quality checks | PASS | the static records |
| CI cross-check | N/A | this branch has no pull request; the checks of pull request #1384 at 3b19e131c are all passed or skipped and do not hold this change |
| 8 Gaps, exceptions, removed tests | PASS | no exception and no removed test; 46 cases have another name |
| Coverage exclusions, suppressions | PASS | none added |

## Code review template

| Severity | File | Finding | Disposition |
| --- | --- | --- | --- |
| Info | STRUCTURE | A read-only `sed` with a span in an option name is refused during a run whose gates are not all approved. | The price that the spec names; 0 of 24354 recorded commands are affected. |
| Info | STRUCTURE | A literal text of 15 or more `$` characters in an option name counts as a span. | A refusal too many, not one too few; the placeholder existed before this item. |
| Info | COMMAND | 11 generated texts `cp -SPANt DIR a b` are refused by the reader of #1381 and admitted now, in one state each. | The earlier reader judged the wrong operand; no refusal of AC-3 is lost; see `reader-comparison`. |
| Info | both ENTRY texts | In the merged help the first line of one sentence is short, because the texts of two items meet there. | Layout only; no change. |

| Check | Result | Evidence |
| --- | --- | --- |
| No secrets in code | PASS | reading of the diff |
| No unsafe subprocess or command construction | PASS | no new process call; the readers stay pure, which the purity rows assert for WORDS as well |
| Input validation at boundaries | PASS | the handoff input with an empty item is refused before a write |
| Error handling remains explicit | PASS | WORDS is loaded through the dependency guard; `hook-dependency-failure` and `hook-dependency-guard-completeness` pass on both runtimes |
| Configuration and path handling is safe | PASS | fixed path patterns with `CultureInvariant`; the patterns have no nested quantifier over the same characters |

## Feature audit template

| Row | Result | Evidence |
| --- | --- | --- |
| Scope and baseline | PASS | scope base 3b19e131c, no path outside the Write Set; `scope-and-criteria.2027-01-02T15-29.md` |
| AC-1 to AC-9 | PASS | the table of the same record |
| Criteria check-off | PASS | 9 of 9 in `spec.md`; no criterion text changed |

## Scratch files

The comparison files of P1-T4 are deleted from SCRATCH: the old set and every other hook file copy, the generator, the texts, the outputs, the hashes, the measurement scripts, and the list of recorded commands. Copies of unchanged library files of the repository stay in the session scratch folder. They are not part of the comparison set, because no library that ENTRY loads differs between the commits.
