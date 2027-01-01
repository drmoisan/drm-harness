# Self-review [P4-T7]

Timestamp: 2027-01-01T14-05
Command: resolve_policy_audit_template_asset with the selectors `template`, `code-review-template`, and `feature-audit-template`; git diff origin/main...HEAD (merge base ebae15e6a); python3 SCRATCH/issue-1331-inv.py
EXIT_CODE: 0
Output Summary: no FAIL row. AC-1 to AC-27 pass. This is the executor's self-review; the independent review follows.

Short names: STATIC = `final-static.2027-01-01T13-40.md`; PESTER = `final-pester.2027-01-01T13-52.md`; PYTEST = `final-pytest.2027-01-01T14-00.md`; JEST = `final-jest.2027-01-01T14-02.md`; SCOPE = `scope-diff.2027-01-01T14-03.md`; ADDITION = `../other/executor-noted-addition.2027-01-01T12-14.md`; FOLLOW-UP = `../other/follow-up.2027-01-01T14-04.md`. Changed languages: PowerShell, JSON (two manifests, one substitution file, one fixture), and Markdown.

## Policy audit template (`template`)

| Item | Status | Evidence |
|---|---|---|
| Independence, isolation, fast execution, determinism | PASS | Each row builds its own fake world. No clock, network, or wait. PESTER passed in 4 parallel shards. |
| Readability, Arrange-Act-Assert, clear failure messages | PASS | Row ids equal the plan's ids. Each row asserts the exact reason text. |
| Baseline coverage documented | PASS | `../baseline/ci-baseline.pester.2027-01-01T11-18.md` and `../baseline/ci-baseline.pytest.2027-01-01T11-18.md`, both with a local fallback run. |
| No coverage regression | PASS | PESTER and PYTEST tables: no value drops. |
| Thresholds; new code at least 90% | PASS | Helper 113 of 113 lines in both copies; changed files 98.68% to 99.54%. |
| Positive, negative, edge, and error-handling scenarios | PASS | 192 fixture rows in both helper suites: `ADMIT-`, `K1-` to `K8-`, `O2-` to `O5-`, `T-`, `ORDER-`, and `ERR-`. |
| Concurrency | N/A | One synchronous decision. The change between hook and merge is a disclosed residual risk. |
| State transitions | PASS | `K2-` and `K4-` rows. |
| External dependencies | PASS | Every reader is injected and `Invoke-DocsOnlyGitExe` is mocked. The seam suite uses a fake process. No test starts git or writes a file. |
| No temporary file in tests | PASS | Diff inspected. |
| Objective, plan, and design documented | PASS | `issue.md`, `spec.md`, the plan, and ADDITION. |
| Simplicity, reusability, separation of concerns | PASS | One helper with one call site. It reuses the leg's shape and allowlist functions, the child-CI property and object-id functions, and the existing git seam. All parsers are pure. |
| Module size | PASS | Helper 375 lines, leg 654, Claude gate 500, Codex gate 475, largest new test file 252. The limit is 800, and the repository's own bounds of 700 and 500 hold. |
| Names, docs, comments | PASS | Approved verbs, help on each function, and comments that give reasons. |
| Formatting and linting | PASS | STATIC: 0 changes, 0 findings. No suppression in a new file. |
| Type checking | N/A | PowerShell has no type checker. Pyright passes on the unchanged Python code. |
| Full toolchain loop in one pass | PASS | STATIC, PESTER, PYTEST, and JEST ran in order on one tree without a restart. Only evidence files were committed between them. |
| PowerShell design: advanced functions, validation, no new global state, error handling | PASS | `CmdletBinding` and typed parameters. `$ErrorActionPreference` is set in the function scope only. Every error reaches the leg's catch and denies. |
| PowerShell 5.1 compatibility | N/A | The hooks run under PowerShell 7. |
| JSON | PASS | One entry in each manifest; PYTEST and JEST parse and check both. |
| Python, TypeScript, C#, and Bash sections | N/A | No such file changed (SCOPE). |
| Temporary scripts | PASS | Kept in SCRATCH only. |
| Removed or skipped tests | PASS | None. The 19 Pester, 7 pytest, and 1 Jest skips exist in the unchanged tests. |
| Process reduction ledger | PASS | 0017 `Current` fences match, no `Prior` fence changed, and the four commits that change a recorded region carry `reduction: 0017`. |

## Code review template (`code-review-template`)

| Item | Status | Evidence |
|---|---|---|
| Findings | PASS | No Blocking, Major, or Minor finding. |
| No secrets in code | PASS | Diff inspected. |
| No unsafe subprocess or command construction | PASS | At most four git calls after the worktree listing, each an argument array. The only value from the command is a checked object id. Recorded names never become arguments (`K5-BRANCH-OPTION-LIKE`). |
| Input validation at boundaries | PASS | Command text by anchored grammar; checkpoints by type, root kind, and ordinal comparison; git output by exact record shape. |
| Error handling remains explicit | PASS | `ERR-`, `K4-SEAM`, `K4-TIMEOUT`, `K5-GIT-FAIL`, `K7-GIT-FAIL`, and `K8-GIT-FAIL`. |
| Configuration and path handling is safe | PASS | `..` in `-C` is refused; changed paths need a permitted prefix and no empty, `.`, or `..` segment; links and submodules are refused. |
| Search for another admitted merge | PASS | Option parsing, several checkpoints, symbolic links, quoting, relative `-C`, and pull were examined. Five gaps were found and closed (ADDITION). Cases in which the leg never applies are existing behavior under DEC-3 and are item 5 of FOLLOW-UP. |
| Research log | PASS | `../../research/research.2027-01-01T08-12.md`. |

## Feature audit template (`feature-audit-template`)

| Item | Status | Evidence |
|---|---|---|
| Scope and baseline | PASS | SCOPE: 34 paths, equal to the Write Set. |
| AC-1 to AC-27 | PASS | The acceptance table of FOLLOW-UP names the artifact or test of each criterion. |
| AC check-off | PASS | `spec.md`: 27 of 27 checked, 0 unchecked. |

## Rows that the plan requires

| Item | Status | Evidence |
|---|---|---|
| Superseded statements | PASS | The leg header, both `epic-plan` dialects, and the brief are updated in every copy. A search of the rules, skills, agents, and docs found no statement that the change makes false. The orchestrator-state rule describes the leg for a fast-mode epic only and stays accurate; one added sentence is proposed in FOLLOW-UP item 6. |
| Multi-runtime edge values | PASS | Both runtimes load byte-identical helpers and run the same 192 rows. Text that POSIX shells and PowerShell read differently is refused: backslash, backtick, `$`, `!`, glob and brace characters, and non-ASCII white space. A bare `@name` message word is a splat in PowerShell. It can add a word only from a variable that the shell profile defines, and such a profile can also redefine `git`, so it gives no additional access. |

## Requirement Test Inventory

The number after each test is the count of matching passed tests in the JUnit report of PESTER.

| Row | Status | Test or evidence |
|---|---|---|
| R-001 | PASS | `O1-NO-READER` (2) |
| R-002 | PASS | `O2-ABORT` (2) |
| R-003 | PASS | `O2-CONTINUE` (2) |
| R-004 | PASS | `O2-MAIN-MERGE` (2); `O2-MAIN-PULL` (2) |
| R-005 | PASS | `O3-EPIC-MALFORMED` (2); `O3-EPIC-BLANK` (2); `O3-EPIC-ARRAY` (2) |
| R-006 | PASS | `O3-EPIC-OTHER-ROUTE` (2) |
| R-007 | PASS | `O3-EPIC-TWO` (2) |
| R-008 | PASS | `O3-EPIC-RESOLVES` (2) |
| R-009 | PASS | `ADMIT-OTHER-EPIC` (2) |
| R-010 | PASS | `K1-BLANK` (2); `K1-SPACE` (2); `K1-MALFORMED` (2); `K1-NULL` (2); `K1-SCALAR` (2) |
| R-011 | PASS | `K1-ARRAY` (2); `K1-ARRAY-ONE` (2) |
| R-012 | PASS | `K1-UNRELATED` (2) |
| R-013 | PASS | `O5-NONE` (2); `O5-OTHER-BRANCH` (2) |
| R-014 | PASS | `O5-MISSING` (2); `O5-NUMBER` (2); `O5-CASE` (2) |
| R-015 | PASS | `O5-C-OTHER-WORKTREE` (2) |
| R-016 | PASS | `K1-TWO` (4); `K1-TWO-IDENTICAL` (2) |
| R-017 | PASS | `K2-READY` (2); `K2-NON-EPIC` (2) |
| R-018 | PASS | `K2-MISSING` (2); `K2-NULL` (2); `K2-NUMBER` (2) |
| R-019 | PASS | `K2-BLANK` (2); `K2-SPACE` (2) |
| R-020 | PASS | `ADMIT-NEXT-STEP-CASE` (2) |
| R-021 | PASS | `K3-MULTI-HEAD` (2) |
| R-022 | PASS | `K3-PULL` (2) |
| R-023 | PASS | `K3-BRANCH` (2); `K3-SHORT` (2); `K3-UPPER` (2); `K3-39` (2) |
| R-024 | PASS | `ADMIT-SHA256` (2) |
| R-025 | PASS | `K3-CHAIN` (2); `K3-TWO-MERGES` (2); `K3-ENV` (2) |
| R-026 | PASS | `K3-NO-NOFF` (2); `K3-SQUASH` (2); `K3-STRATEGY` (2) |
| R-027 | PASS | `ADMIT-MESSAGE` (2); `ADMIT-FILE` (2); `ADMIT-NO-C` (2) |
| R-028 | PASS | `ADMIT-C-RELATIVE` (2) |
| R-029 | PASS | `T-C-VARIABLE` (2); `T-C-UNLISTED` (2) |
| R-030 | PASS | `K4-IN-PROGRESS` (2) |
| R-031 | PASS | `K4-SEAM` (2); `K4-TIMEOUT` (2); `K4-FATAL` (2) |
| R-032 | PASS | `K5-UNLISTED` (2); `K5-NOT-PUSHED` (2) |
| R-033 | PASS | `K5-PURPOSE` (2); `K5-PURPOSE-CASE` (2); `K5-STATUS` (2); `K5-FANNED-IN` (2) |
| R-034 | PASS | `K5-TWO` (2) |
| R-035 | PASS | `K5-GIT-FAIL` (2) |
| R-036 | PASS | `ADMIT-EXTRA-REF` (2) |
| R-037 | PASS | `K5-OBJECT` (2); `K5-NULL` (2); `K5-MISSING` (2); `K5-NULL-ELEMENT` (2); `K5-BRANCH-NUMBER` (2) |
| R-038 | PASS | `K5-KEY-CASE` (2); `K5-BRANCH-CASE` (2) |
| R-039 | PASS | `K5-BRANCH-OPTION-LIKE` (2) |
| R-040 | PASS | `K6-NO-FEATURE` (2); `K6-TWO-FEATURES` (2) |
| R-041 | PASS | `K6-FEATURES-OBJECT` (2) |
| R-042 | PASS | `K6-NOT-PREPARED` (2) |
| R-043 | PASS | `K6-PREFLIGHT-OTHER` (2); `K6-PREFLIGHT-CASE` (2); `K6-PREFLIGHT-MISSING` (2) |
| R-044 | PASS | `K6-BARE` (2); `K6-NESTED` (2); `K6-TRAILING` (2); `K6-BACKSLASH` (2); `K6-DOT` (2) |
| R-045 | PASS | `K6-BLANK` (2); `K6-NULL` (2); `K6-ABSOLUTE` (2); `K6-PREFIX-CASE` (2); `K6-NON-ASCII` (2); `K6-LEADING-DOT` (2); `K6-LF` (2) |
| R-046 | PASS | `ADMIT-DEV-ROOT` (2); `ADMIT-DOCS-ROOT` (2) |
| R-047 | PASS | `K6-SHA-MISSING` (2); `K6-SHA-NULL` (2); `K6-SHA-NUMBER` (2) |
| R-048 | PASS | `K6-SHA-OTHER` (2); `K6-SHA-UPPER` (2) |
| R-049 | PASS | `K7-NONE` (2); `K7-TWO` (2); `K7-NOT-ID` (2); `K7-GIT-FAIL` (2) |
| R-050 | PASS | `ADMIT-FEATURE-FOLDER` (2) |
| R-051 | PASS | `ADMIT-POTENTIAL-DEV` (2); `ADMIT-POTENTIAL-DOCS` (2) |
| R-052 | PASS | `ADMIT-AGENT-MEMORY` (2) |
| R-053 | PASS | `ADMIT-NON-ASCII-PATH` (2) |
| R-054 | PASS | `K8-OUTSIDE` (2); `K8-OTHER-CHILD` (2); `K8-NAME-PREFIX` (2) |
| R-055 | PASS | `K8-CASE` (2); `K8-PREFIX-ITSELF` (2); `K8-NON-ASCII` (2) |
| R-056 | PASS | `K8-EMPTY-SEGMENT` (2); `K8-DOT` (2); `K8-DOTDOT` (2) |
| R-057 | PASS | `K8-LINK-OLD` (2); `K8-LINK-NEW` (2); `K8-SUBMODULE-OLD` (2); `K8-SUBMODULE-NEW` (2) |
| R-058 | PASS | `ADMIT-STATUSES` (2) |
| R-059 | PASS | `K8-STATUS-U` (2); `K8-STATUS-R` (2); `K8-TRUNCATED` (2); `K8-NO-PATH` (2) |
| R-060 | PASS | `K8-RENAME-HALF` (2) |
| R-061 | PASS | `K8-EMPTY` (2); `K8-GIT-FAIL` (2) |
| R-062 | PASS | `K8-PARSE-BEFORE-PATH` (2); `K8-FIRST-IN-ORDER` (2) |
| R-063 | PASS | `ORDER-K1-K2` (2); `ORDER-K3-K4` (2); `ORDER-K5-K6` (2) |
| R-064 | PASS | `uses the git calls of the spec table for every row` (2) |
| R-065 | PASS | `makes no git call beyond the listing for orders 1 to 8` (2) |
| R-066 | PASS | `uses the git calls of the spec table for every row` (2) |
| R-067 | PASS | `ADMIT-NO-FAST-MODE` (2); `ADMIT-FAST-MODE-FALSE` (2) |
| R-068 | PASS | `T-MAIN` (2); `T-OTHER-BRANCH` (2) |
| R-069 | PASS | `ERR-PLANNER-THROW` (2); `ERR-EPIC-THROW` (2) |
| R-070 | PASS | `ERR-PLANNER-NONTERMINATING` (2); `ERR-EPIC-NONTERMINATING` (2) |
| R-071 | PASS | `keeps NUL separators and a non-ASCII path` (2) |
| R-072 | PASS | `keeps a path that contains a line feed as one record` (2) |
| R-073 | PASS | `INCIDENT-ADMIT` (2); `ADMIT-FEATURE-FOLDER` (2) |
| R-074 | PASS | `GATE-K2-READY` (2) |
| R-075 | PASS | `GATE-READER-PATH` (1) |
| R-076 | PASS | `GATE-NO-PLANNER-READER` (1) |
| R-077 | PASS | `passes the planner reader from the Codex entry point` (1) |
| R-078 | PASS | `keeps the four copies of the helper and the leg byte-identical` (1) |
| R-079 | PASS | `lists the helper in both core pack manifests` (1) |
| R-080 | PASS | `dot-sources the helper once, guarded, after the leg` (1) |
| R-081 | PASS | `hook-dependency-guard-completeness.Tests.ps1` (816) |
| R-082 | PASS | `meets the seam and size rules` (1) |
| R-083 | PASS | `states each residual risk in the helper header` (1) |
| R-084 | PASS | `enforce-epic-merge-gate-direct.Tests.ps1` (504) |
| R-085 | PASS | `STEP-PUSH-FETCH` (4) |
| R-086 | PASS | `STEP-RECORD-BEFORE-MERGE` (8) |
| R-087 | PASS | `STEP-RECORD-FIELDS` (4) |
| R-088 | PASS | `STEP-CANONICAL-COMMAND` (4) |
| R-089 | PASS | `STEP-BACKFILL` (4) |
| R-090 | PASS | `RULE-RECLEARANCE` (4) |
| R-091 | PASS | `RULE-DENIAL-HALTS` (4) |
| R-092 | PASS | `RECORDS-BEFORE-MERGE` (4) |
| R-093 | PASS | `agent-memory-skill-contract.Tests.ps1` (115); `planner-worktree-removal-contract.Tests.ps1` (11) |
| R-094 | PASS | `BRIEF-PLANNER-EXCEPTION` (8) |
| R-095 | PASS | `tests/scripts/harness-generation/HarnessGeneration.RepoGate.Tests.ps1` (3) |
| R-096 | PASS | `tests/scripts/dev-tools/ProcessReductionChain.Ledger.Tests.ps1` (5) |
| R-097 | PASS | the phase-gate artifacts and code review |
| R-098 | PASS | `scope-diff.<timestamp>.md` |
| R-099 | PASS | the four final artifacts |
| R-100 | PASS | `follow-up.<timestamp>.md` |
| PF-001 | PASS | `K3-REPEATED-C` (2) |
| PF-002 | PASS | `K3-GLOBAL-OPTION` (2); `K3-REDIRECT` (2); `K3-SUBSTITUTION` (2) |
| PF-003 | PASS | `T-C-ATTACHED` (2) |
| PF-004 | PASS | `ORDER-ABORT-K1` (2) |
| PF-005 | PASS | `ORDER-EPIC-K1` (2) |
| PF-006 | PASS | `ORDER-K1-O5` (2); `ORDER-K2-K3` (2); `ORDER-K4-K5` (2) |
| PF-007 | PASS | `O5-NULL` (2); `O5-BLANK` (2); `O5-KEY-CASE` (2) |
| PF-008 | PASS | `K1-DUPLICATE-KEY-CASE` (2) |
| PF-009 | PASS | `K2-KEY-CASE` (2) |
| PF-010 | PASS | `K5-BRANCH-BLANK` (2) |
| PF-011 | PASS | `K5-TWO-REFS` (2) |
| PF-012 | PASS | `K5-PURPOSE-NULL` (2); `K5-STATUS-NULL` (2) |
| PF-013 | PASS | `ADMIT-NON-ASCII-BRANCH` (2) |
| PF-014 | PASS | `ADMIT-ONE-ENTRY` (2) |
| PF-015 | PASS | `K6-PREPARED-CASE` (2); `K6-PREFLIGHT-NULL` (2) |
| PF-016 | PASS | `K6-SHA-BLANK` (2); `K6-SHA-KEY-CASE` (2) |
| PF-017 | PASS | `GATE-ABSENT-FILE` (1) |
| PF-018 | PASS | `session-root-reads-850.Constraints.Tests.ps1` (3); `keeps every changed file within the line cap` (1) |
| PF-019 | PASS | `RULE-CONFLICT-HALTS` (4) |
