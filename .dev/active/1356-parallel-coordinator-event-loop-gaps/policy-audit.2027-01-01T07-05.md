# Policy Compliance Audit: Parallel coordinator event loop gaps (Issue #1356)

---

**Audit Date:** 2027-01-01
**Audit Type:** Second full review, after the head changed from `4a461a6fe`
**Code Under Test:** merge base `dfceb57c3e0ec67f3787d83435e2a7040e607f7a` of `origin/main` and reviewed head `752eb301667fee431408b467706295b43c64c47e`; 45 changed files (37 added, 8 modified).

**Coverage Metrics by Language:**

The branch changes no production code in any language. The changed code files are four test files.

The full-suite figures come from the final gates, which ran on commit `5b0a114af` text, before the last commit `752eb3016`. That commit changes two Markdown sentences in the skill and its bundle copy, one cell of `spec.md`, and two test assertions. It changes no production code, so it cannot change a coverage total.

Note on the last column: because no production line was added or changed, no changed-code percentage exists. The column gives the line coverage of the unchanged validator source that the changed tests exercise (163 of 164, 88 of 90, and 324 of 326 lines).

| Language | Files Changed | Tests | Test Result | Baseline Coverage | Post-Change Coverage | New Code Coverage |
|---|---|---|---|---|---|---|
| PowerShell | 2 test files | 36103 tests | 36084 pass, 0 fail, 19 skipped | 97.23% lines (CI) | 97.15% lines (local) | 99.39% lines (see note) |
| Python | 1 test file | 17555 tests | 17548 pass, 0 fail, 7 skipped | 98.01% lines, 95.54% branches (CI) | 98.01% lines, 95.54% branches | 97.78% lines (see note) |
| TypeScript | 1 test file | 7612 tests | 7611 pass, 0 fail, 1 skipped | 97.76% lines, 95.31% branches | 97.76% lines, 95.31% branches | 99.39% lines (see note) |

C# and Bash have no changed files. The remaining files are Markdown.

- PowerShell baseline coverage artifact: `.dev/active/1356-parallel-coordinator-event-loop-gaps/evidence/baseline/ci-baseline.pester.2027-01-01T04-15.md`
- PowerShell post-change coverage artifact: `.dev/active/1356-parallel-coordinator-event-loop-gaps/evidence/qa-gates/final-pester.2027-01-01T05-51.md`
- Python baseline coverage artifact: `.dev/active/1356-parallel-coordinator-event-loop-gaps/evidence/baseline/ci-baseline.pytest.2027-01-01T04-15.md`
- Python post-change coverage artifact: `.dev/active/1356-parallel-coordinator-event-loop-gaps/evidence/qa-gates/final-pytest.2027-01-01T06-04.md`
- TypeScript baseline coverage artifact: `.dev/active/1356-parallel-coordinator-event-loop-gaps/evidence/baseline/phase0-jest-extension.2027-01-01T04-15.md`
- TypeScript post-change coverage artifact: `.dev/active/1356-parallel-coordinator-event-loop-gaps/evidence/qa-gates/final-jest-extension.2027-01-01T06-04.md`
- Per-language comparison summary: section 1.2.1

---

## Executive Summary

The branch replaces the wake-source list of the parallel coordinator loop with one event table, one run timer, a stopped-item rule, and an exit rule. It updates the agent, both bundle copies, the contract suite, and one acceptance case set per validator language. The last commit limits the CI rows and the turn-gap re-delegation to an open pull request. No blocking policy finding was identified; two Minor findings on records and run timing are in the code review. No pull request and no CI run exist for the reviewed head.

**Policy documents evaluated:**
- PASS `.claude/rules/general-code-change.md`
- PASS `.claude/rules/general-unit-test.md`
- PASS `.claude/rules/quality-tiers.md`
- PASS `.claude/rules/tonality.md`

**Language-specific policies evaluated:**
- PASS `.claude/rules/powershell.md`
- PASS `.claude/rules/python.md` and `.claude/rules/python-suppressions.md`
- PASS `.claude/rules/typescript.md` and `.claude/rules/typescript-suppressions.md`
- N/A C# and Bash: no changed files

**Temporary artifacts cleanup:**
- PASS No temporary script is committed on the branch.

---

## Rejected Scope Narrowing

None. The caller requested the full branch diff.

## Evidence Location Compliance

PASS. The branch diff lists no path under `artifacts/`. The reviewer ran `validate_evidence_locations.py --root` on the worktree at the reviewed head; it exited 0. All evidence is under `.dev/active/1356-parallel-coordinator-event-loop-gaps/evidence/`.

---

## 1. General Unit Test Policy Compliance

### 1.1 Core Principles

| Requirement | Status | Evidence |
|---|---|---|
| **Independence** | PASS | Each validator case builds its own checkpoint. The contract suite reads committed files in `BeforeAll` and changes none. |
| **Isolation** | PASS | Each contract test checks one rule of the loop; each validator case checks one value. |
| **Fast Execution** | PASS | The reviewer's Pester selection ran 4667 tests in 59 s of test time. |
| **Determinism** | PASS | No clock, random value, network, or process in the added tests. |
| **Readability & Maintainability** | PASS | Names state the rule; the expected rows are one data list. |

### 1.2 Coverage and Scenarios

| Requirement | Status | Evidence |
|---|---|---|
| **Baseline Coverage Documented** | PASS | Three baseline artifacts, listed above. |
| **No Coverage Regression** | PASS | No production line changed. The validator sources read the same as in the baseline: `validate-orchestrator-output.ps1` 99.39% lines (163 of 164), `parallel-orchestrator-state-core.ts` 324 of 326 lines and 35 of 38 branches. The PowerShell total differs by 0.08 points between CI and local measurement; a local figure below a `ci-merge-base` figure is not a finding, and S9 compares CI with CI. |
| **Changed Files Meet Thresholds** | PASS | No production file changed. The validator sources that the new cases exercise are all above 85% lines and 75% branches; `validate_parallel_orchestrator_state.py` has 88 of 90 lines and 32 of 34 branches. |
| **New Code Coverage** | N/A | No production code was added. |
| **Comprehensive Coverage** | PASS | Each of the 24 table rows is checked for its event, reaction tokens, and recorded values. |
| **Positive Flows** | PASS | Both end values and three stopped-item states in Python and TypeScript; three cases in PowerShell. |
| **Negative Flows** | PASS | T17 covers a duplicate event, a missing event, and an empty reaction. T24 rejects superseded text. |
| **Edge Cases** | PASS | T20 to T23 check each rule inside its own text span, so text elsewhere does not satisfy them. |
| **Error Handling** | N/A | No executable behavior changed. |
| **Concurrency** | N/A | No executable behavior changed. |
| **State Transitions** | PASS | `worktree_created`, `pr_open`, and `ci_green` are each accepted for a stopped item. |

### 1.2.1 Per-Language Coverage Comparison

- PowerShell: Baseline: 97.23% lines -> Post-change: 97.15% lines. Change: -0.08% lines (CI compared with local; no production line changed). New/changed-code coverage: 99.39% (`validate-orchestrator-output.ps1`, the unchanged production file that the changed tests exercise; no production line was added or changed). Disposition: PASS. Evidence: `.dev/active/1356-parallel-coordinator-event-loop-gaps/evidence/baseline/ci-baseline.pester.2027-01-01T04-15.md` and `.dev/active/1356-parallel-coordinator-event-loop-gaps/evidence/qa-gates/final-pester.2027-01-01T05-51.md`.
- Python: Baseline: 98.01% lines -> Post-change: 98.01% lines. Change: +0.00% lines. New/changed-code coverage: 97.78% (`validate_parallel_orchestrator_state.py`, the unchanged production file that the changed tests exercise; no production line was added or changed). Disposition: PASS. Evidence: `.dev/active/1356-parallel-coordinator-event-loop-gaps/evidence/baseline/ci-baseline.pytest.2027-01-01T04-15.md` and `.dev/active/1356-parallel-coordinator-event-loop-gaps/evidence/qa-gates/final-pytest.2027-01-01T06-04.md`.
- TypeScript: Baseline: 97.76% lines -> Post-change: 97.76% lines. Change: +0.00% lines. New/changed-code coverage: 99.39% (`parallel-orchestrator-state-core.ts`, the unchanged production file that the changed tests exercise; no production line was added or changed). Disposition: PASS. Evidence: `.dev/active/1356-parallel-coordinator-event-loop-gaps/evidence/baseline/phase0-jest-extension.2027-01-01T04-15.md` and `.dev/active/1356-parallel-coordinator-event-loop-gaps/evidence/qa-gates/final-jest-extension.2027-01-01T06-04.md`.

The reviewer recomputed the Python and TypeScript totals from the raw reports (35744 of 36468 and 79911 of 81742 lines); both match the evidence. A later selection run had overwritten the raw PowerShell report of the full run, so its total is taken from the final-QC artifact. The reviewer's own selection run gives 162 of 164 lines (98.78%) for `validate-orchestrator-output.ps1`; a selection supplies per-file figures only, and the file is unchanged.

### 1.3 Test Structure and Diagnostics

| Requirement | Status | Evidence |
|---|---|---|
| **Clear Failure Messages** | PASS | Each contract test lists every missing token with the name of the copy. |
| **Arrange-Act-Assert Pattern** | PASS | Longer cases separate the steps. |
| **Document Intent** | PASS | The suite header describes T1 to T26; each Python case has a docstring. |

### 1.4 External Dependencies and Environment

| Requirement | Status | Evidence |
|---|---|---|
| **Avoid External Dependencies** | PASS | No process, network, or temporary file. |
| **Use Mocks/Stubs** | PASS | The stop-hook cases mock the two checkpoint read seams. |
| **Environment Stability** | PASS | Only committed repository files are read. |

### 1.5 Policy Audit Requirement

| Requirement | Status | Evidence |
|---|---|---|
| **Pre-submission Review** | PASS | This document. |

---

## 2. General Code Change Policy Compliance

### 2.1 Before Making Changes

| Requirement | Status | Evidence |
|---|---|---|
| **Clarify the objective** | PASS | `spec.md`, `## Context` and `## Root Cause Analysis`. |
| **Read existing change plans** | PASS | `research/research.2027-01-01T04-15.md`. |
| **Document the plan** | PASS | `plan.2026-12-31T22-38.md`. |

### 2.2 Design Principles

| Requirement | Status | Evidence |
|---|---|---|
| **Simplicity first** | PASS | One table and one timer replace ten bullets and one watcher per pull request. |
| **Reusability** | PASS | Other sections point to the table. |
| **Extensibility** | PASS | No schema, enum, or interface changed. |
| **Separation of concerns** | PASS | The skill holds the procedure; the agent points to it. |

### 2.3 Module & File Structure

| Requirement | Status | Evidence |
|---|---|---|
| **Cohesive modules** | PASS | No new module. |
| **At or below the 800-line hard limit** | PASS | Logical lines at the head: 550, 499, 483, and 358. No file reaches the 700-line tier. `config/file-size-baseline.json` is unchanged. |
| **Public vs internal** | N/A | No API change. |
| **No circular dependencies** | N/A | No import change. |

### 2.4 Naming, Docs, and Comments

| Requirement | Status | Evidence |
|---|---|---|
| **Descriptive names** | PASS | `ConvertFrom-EventTable`, `Get-EventTableProblem`. |
| **Docs/docstrings** | PASS | Both helpers and the data list have a purpose comment. |
| **Comment why, not what** | PASS | T2 states why the agent is checked for fewer rules. |

### 2.5 After Making Changes - Toolchain Execution

| Requirement | Status | Evidence |
|---|---|---|
| **1. Formatting** | PASS | `final-static-powershell`, `final-static-python`, `final-static-typescript` (2027-01-01T05-33): no drift. The reviewer formatted both changed PowerShell test files at the head: no difference. |
| **2. Linting** | PASS | Same artifacts: 0 findings. The reviewer analyzed both changed PowerShell test files at the head: 0 findings. |
| **3. Type checking** | PASS | Same artifacts: Pyright 0 errors, both TypeScript projects 0 errors. |
| **4. Testing** | PASS | `final-pester`, `final-pytest`, `final-jest-extension`: exit 0, 0 failures. |
| **Full toolchain loop** | PASS | One clean full pass on the text of `5b0a114af`. The last commit was followed by a task check (1232 Pester, 343 pytest, and 10 Jest tests passed) and by the reviewer's static checks and Pester selection at the head. No full run exists on the final tree; CI provides it. Recorded as a Minor finding in the code review. |
| **Explicit reporting** | PASS | Each gate has an artifact with its command and exit code. |

### 2.6 Summarize and Document

| Requirement | Status | Evidence |
|---|---|---|
| **Summarize changes** | PASS | Commit messages. |
| **Design choices explained** | PASS | `spec.md`, decisions D1 to D6. |
| **Update supporting documents** | PASS | The agent and both bundle copies changed with the skill. A search found no superseded watcher text outside tests and historical records. |
| **Provide next steps** | PASS | `spec.md`, `## Rollout & Follow-up`. |

### 2.7 Repository-Specific Review Rules

| Requirement | Status | Evidence |
|---|---|---|
| **Harness generation** | PASS | The reviewer ran `Invoke-HarnessGeneration.ps1 -Check` at the head: exit 0, no drift. |
| **Mirror parity** | PASS | The reviewer compared both bundle copies with `cmp`: identical. |
| **modified-workflow-needs-green-run** | N/A | No workflow, action, or benchmark path changed. |
| **Process-reduction ledger** | N/A | No evidence, plan task, gate, or review step is reduced. Superseded assertions are replaced. |
| **Documentation surface check** | N/A | `docs/documentation-estate/docs-profile.json` does not exist at the head. |
| **Coverage exclusions** | PASS | No exclusion entry and no push-down manifest changed. |
| **Tier classification** | PASS | No project was added. |
| **Requirement test inventory** | PASS | All 38 rows were checked; see the feature audit. |
| **Suppressions** | PASS | None added. |
| **Permissions** | PASS | One entry, `"Bash(sleep *)"`, in the agent's tools list, as AC2 requires. `.claude/settings.json` is unchanged. |

---

## 3. Language-Specific Code Change Policy Compliance

### Section 3A: Python Code Change Policy Compliance

| Requirement | Status | Evidence |
|---|---|---|
| **Black, Ruff, Pyright** | PASS | 0 findings. |
| **Typing** | PASS | The new test functions are annotated. |

### Section 3B: PowerShell Code Change Policy Compliance

| Requirement | Status | Evidence |
|---|---|---|
| **Formatter and analyzer** | PASS | 0 drift, 0 findings. |

### Section 3E: TypeScript Code Change Policy Compliance

| Requirement | Status | Evidence |
|---|---|---|
| **Prettier, ESLint, tsc** | PASS | 0 findings. |

---

## 4. Language-Specific Unit Test Policy Compliance

| Requirement | Status | Evidence |
|---|---|---|
| **Python: pytest, mirrored layout** | PASS | Parametrized cases in the existing file. |
| **TypeScript: Jest, mirrored layout** | PASS | `it.each` cases in the existing file. |
| **PowerShell: Pester, `.Tests.ps1`** | PASS | Data-driven cases in existing files. |

---

## 5. Test Coverage Detail

| Unit | Cases | Status |
|---|---|---|
| Event loop text, four copies | T1 to T26, 28 results | PASS |
| PowerShell stop hook | 3 new cases | PASS |
| Python validator | 5 new cases | PASS |
| TypeScript validator | 5 new cases | PASS |

**Not covered:** coordinator behavior. The contract suite checks text only; `spec.md` states this limit under `## Risks & Mitigations`.

---

## 6. Test Execution Metrics

| Metric | Value | Status |
|---|---|---|
| Pester, full | 36084 passed, 0 failed, 19 skipped, 572 s | PASS |
| pytest, full | 17548 passed, 0 failed, 7 skipped, 163 s | PASS |
| Jest (extension), full | 7611 passed, 0 failed, 1 skipped, 38 s | PASS |
| Follow-up task check after the last commit's edits | Pester 1232, pytest 343, Jest 10 passed; 0 failed | PASS |
| Review run at the head, Pester selection | 4667 passed, 0 failed, 0 skipped, 71 files | PASS |

The review selection was `tests/scripts/claude-runtime`, all `validate-orchestrator-output*` suites, and the drift-gate suite. It contains all 28 contract results and the three stop-hook cases. Six earlier attempts ended with exit 75, because other runs held the machine test-suite lock; these are queue timeouts, not failures. The reviewer did not run pytest or Jest again: the files they test are unchanged since the full runs, and the follow-up check ran the pytest and Jest suites that read the skill.

---

## 7. Code Quality Checks

| Check | Command | Result | Status |
|---|---|---|---|
| Python format, lint, types | `black --check .`, `ruff check`, `pyright` | 0 findings | PASS |
| TypeScript format, lint, types | `prettier --check`, `npm run lint`, `npm run typecheck` | 0 findings | PASS |
| PowerShell format, analyzer, leak scan | `Invoke-Formatter`, `Invoke-PoshQCAnalyze`, `Invoke-PoshQCLeakScan` | 0 findings, 0 failures | PASS |
| Generation and variants | both generators in check mode | no drift | PASS |
| Merge with current `origin/main` (`49c91879d`) | `git merge-tree --write-tree` | no conflict | PASS |

---

## CI Cross-check

Local claims for comparison with CI. No CI run exists for the reviewed head, and none is used as evidence for it in this audit. The full-suite figures were measured before the last commit, as section 2.5 states.

| Check | Claimed outcome | Claimed figure | Head | Source |
|---|---|---|---|---|
| quality-checks7 / Python 3.13 static | pass | 0 findings | 752eb301667fee431408b467706295b43c64c47e | final-static-python.2027-01-01T05-33.md |
| quality-checks7 / Code Quality & Tests (3.13) | pass | 98.01% line, 95.54% branch (`Enforce Python coverage thresholds`) | 752eb301667fee431408b467706295b43c64c47e | final-pytest.2027-01-01T06-04.md |
| drm-harness-extension-tests / drm-harness Extension Tests (ubuntu-latest) | pass | 97.76% line, 95.31% branch; format, lint, and types 0 findings | 752eb301667fee431408b467706295b43c64c47e | final-jest-extension.2027-01-01T06-04.md and final-static-typescript.2027-01-01T05-33.md |
| poshqc / PowerShell QC static | pass | 0 findings | 752eb301667fee431408b467706295b43c64c47e | final-static-powershell.2027-01-01T05-33.md |
| poshqc / PowerShell QC | pass | 97.15% line, 0 failed | 752eb301667fee431408b467706295b43c64c47e | final-pester.2027-01-01T05-51.md |

---

## 8. Gaps and Exceptions

### Identified Gaps
- CI has not run on the reviewed head, and the full suites ran before the last commit. The S9 gate covers both points.
- The size record in `evidence/qa-gates/` describes an earlier head (+3492 bytes). The value at the head is +3499 bytes, within the limit of 3500.

### Approved Exceptions
**None.**

### Removed/Skipped Tests
**None.** Assertions of superseded text in T2, T4, T5, T9, T10, and T12 were replaced, as the plan's disposition table states.

---

## 9. Summary of Changes

The skill grows by 3499 bytes and the agent shrinks by 414 bytes. The loop now states one reaction for each of 24 events, bounds both waits at 90 minutes, and defines two values for ending the turn.

---

## 10. Compliance Verdict

### Overall Status: COMPLIANT

No FAIL or PARTIAL result was recorded. Coverage verdicts: PowerShell coverage PASS, Python coverage PASS, TypeScript coverage PASS.

### Policy-by-Policy Summary

- PASS General code change policy
- PASS General unit test policy
- PASS PowerShell, Python, and TypeScript policies

### Recommendation

**Ready for a pull request. Merge requires the required CI checks to pass at the pull request head.**

---

## Appendix A: Test Inventory

- `tests/scripts/claude-runtime/parallel-coordinator-event-loop-skill-contract.Tests.ps1`
- `tests/scripts/claude-hooks/validate-orchestrator-output.artifact-type-dispatch.Tests.ps1`
- `tests/scripts/dev_tools/test_validate_parallel_orchestrator_state.py`
- `extensions/drm-harness/test/lib/validate/parallel-orchestrator-state-core.test.ts`

---

## Appendix B: Toolchain Commands Reference

```bash
# Run by the reviewer at the head
poetry run python scripts/dev_tools/validate_evidence_locations.py --root .
pwsh -NoProfile -File scripts/harness-generation/Invoke-HarnessGeneration.ps1 -Check
poetry run python -m scripts.dev_tools.generate_codex_agent_variants --check
pwsh: Invoke-PoshQCLeakScan -Root . ; Invoke-Formatter and Invoke-ScriptAnalyzer on the two changed PowerShell test files
sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/claude-runtime tests/scripts/claude-hooks/enforce-parallel-drift-gate.Tests.ps1 tests/scripts/claude-hooks/validate-orchestrator-output*.Tests.ps1
git merge-tree --write-tree HEAD origin/main
git cat-file -s <merge base or HEAD>:<skill or agent path>
# Read from the final gate artifacts, not re-run: format, lint, type check, and the full Pester, pytest, and Jest suites
```

---

**Audit Completed By:** feature-review
**Audit Date:** 2027-01-01
**Policy Version:** Current (as of audit date)
