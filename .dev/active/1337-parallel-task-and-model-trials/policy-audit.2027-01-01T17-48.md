# Policy Compliance Audit: Parallel task and model trials (Issue #1337)

---

**Audit Date:** 2027-01-01
**Audit Type:** Full re-audit after remediation cycle 2
**Code Under Test:** merge base `49e2fdcf90266083dd0d7efd4d952909058ae284` of `origin/main` and reviewed head `e2ce874726b318c0ec1c4b6db4956707402551a1`; 92 changed files.

**Coverage Metrics by Language:**

The full-suite figures come from the final gates at commit `7eac7398a`. The two remediation cycles changed two PowerShell production files after that run. Their figures come from the remediation gates at `6a08396b0` and `61a6c585d`. Commits after `61a6c585d` change only files below `.dev/`. The reviewer recomputed the figure of the changed hook and the Python and TypeScript totals from the raw reports; all match the evidence. The full Pester total cannot be recomputed now, because later gates replaced that report; the first review had recomputed it with the same result.

Python and TypeScript have no changed production file. Each has one new test file. For these two languages, the last column gives the repository line total, because no production line was added or changed.

| Language | Files Changed | Tests | Test Result | Baseline Coverage | Post-Change Coverage | New Code Coverage |
|---|---|---|---|---|---|---|
| PowerShell | 6 production files, 2 bundle copies, 11 test files | 36975 tests | 36956 pass, 0 fail, 19 skipped | 97.16% lines (local) | 97.20% lines | 100.00% lines (712 of 712) |
| Python | 1 test file | 17695 tests | 17688 pass, 0 fail, 7 skipped | 98.02% lines, 95.56% branches (local) | 98.02% lines, 95.56% branches | 98.02% lines (see note) |
| TypeScript | 1 test file | 7769 tests (root suite) | 7768 pass, 0 fail, 1 skipped | 98.57% lines, 94.99% branches | 98.57% lines, 94.99% branches | 98.57% lines (see note) |

C# and Bash have no changed files. One JSON manifest changed. The remaining files are Markdown.

- PowerShell baseline coverage artifact: `.dev/active/1337-parallel-task-and-model-trials/evidence/baseline/ci-baseline.2027-01-01T12-41.md`
- PowerShell post-change coverage artifact: `.dev/active/1337-parallel-task-and-model-trials/evidence/qa-gates/coverage-delta.2027-01-01T15-29.md`, `.dev/active/1337-parallel-task-and-model-trials/evidence/qa-gates/remediation-gate.2027-01-01T16-33.md`, and `.dev/active/1337-parallel-task-and-model-trials/evidence/qa-gates/remediation-gate.2027-01-01T17-42.md`
- Python baseline coverage artifact: `.dev/active/1337-parallel-task-and-model-trials/evidence/baseline/ci-baseline.2027-01-01T12-41.md`
- Python post-change coverage artifact: `.dev/active/1337-parallel-task-and-model-trials/evidence/qa-gates/coverage-delta.2027-01-01T15-29.md`
- TypeScript baseline coverage artifact: `.dev/active/1337-parallel-task-and-model-trials/evidence/baseline/jest-baseline.2027-01-01T12-41.md`
- TypeScript post-change coverage artifact: `.dev/active/1337-parallel-task-and-model-trials/evidence/qa-gates/coverage-delta.2027-01-01T15-29.md`
- Per-language comparison summary: section 1.2.1

---

## Executive Summary

The branch adds two optional trials to S5 of a standalone large run: two independent tasks at the same time (Trial A), and a faster model for a routine task (Trial B). Both are off by default. Cycle 2 corrected F3 with fail-before proof. The gate leg now reads a command only when its raw text passes an allowlist.

Formatting, linting, type checks, tests, and coverage pass. No blocking finding remains. The code review has one Minor row, the `git commit --author -m <path>` point of the executor, and it needs no change before the pull request.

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

None. The caller requested the full skill contract for the whole branch.

## Evidence Location Compliance

PASS. The branch diff lists no path under `artifacts/`. The reviewer ran `validate_evidence_locations.py --root` on the worktree at the reviewed head; it exited 0. All evidence is under `.dev/active/1337-parallel-task-and-model-trials/evidence/`.

---

## 1. General Unit Test Policy Compliance

### 1.1 Core Principles

| Requirement | Status | Evidence |
|---|---|---|
| **Independence** | PASS | Each test builds its own plan text, checkpoint, record, or mock. |
| **Isolation** | PASS | Plan reader, rules, record, report, command, and gate leg have separate suites. |
| **Fast Execution** | PASS | The gate suite took 9.8 s (JUnit report). |
| **Determinism** | PASS | No clock, random value, network, or real Git call. |
| **Readability & Maintainability** | PASS | Case tables with a `-Because` text. |

### 1.2 Coverage and Scenarios

| Requirement | Status | Evidence |
|---|---|---|
| **Baseline Coverage Documented** | PASS | `ci-baseline.2027-01-01T12-41.md` and `jest-baseline.2027-01-01T12-41.md`. Pester and pytest use one local run each, because the CI run of the merge base did not pass (`BASELINE_NO_GREEN_RUN`). |
| **No Coverage Regression** | PASS | Pester 97.16% to 97.20%; the other totals are equal. The files changed by the remediation cycles stay at 100%. |
| **Changed Files Meet Thresholds** | PASS | Gate file: 96.77% lines (180 of 186) in the full run. It did not change afterwards. |
| **New Code Coverage** | PASS | Each of the five new PowerShell files: 100% lines (83, 147, 175, 148, and 159 lines). |
| **Comprehensive Coverage** | PASS | Every refusal, exit, and gate code has a test. |
| **Positive Flows** | PASS | Accepted group, documentation task, bundle copy, slice, settlement, each gate call type, and all four command forms with quoted text. |
| **Negative Flows** | PASS | The four F3 inputs, each ASCII character outside the allowlist, and quoted, attached, and later paths outside the trial worktree are declined. |
| **Edge Cases** | PASS | File limit at three and four, folders and globs, missing branch, zero and missing figures, a final line feed, an invisible character, white space at an end of a quoted path, and a drive path. |
| **Error Handling** | PASS | Reader errors, Git failures, and unreadable input. |
| **Concurrency** | PASS | Settlement with one failed and one successful executor, and with a resumed run. |
| **State Transitions** | PASS | Open, merged, fallback, and resumed groups. |

### 1.2.1 Per-Language Coverage Comparison

- PowerShell: Baseline: 97.16% lines -> Post-change: 97.20% lines. Change: +0.04% lines. New/changed-code coverage: 100.00% (five new files, 712 of 712 lines). Disposition: PASS. Evidence: `.dev/active/1337-parallel-task-and-model-trials/evidence/baseline/ci-baseline.2027-01-01T12-41.md`, `.dev/active/1337-parallel-task-and-model-trials/evidence/qa-gates/coverage-delta.2027-01-01T15-29.md`, `.dev/active/1337-parallel-task-and-model-trials/evidence/qa-gates/remediation-gate.2027-01-01T16-33.md`, and `.dev/active/1337-parallel-task-and-model-trials/evidence/qa-gates/remediation-gate.2027-01-01T17-42.md`.
- Python: Baseline: 98.02% lines -> Post-change: 98.02% lines. Change: +0.00% lines. New/changed-code coverage: 98.02% (repository total; no production line was added or changed). Disposition: PASS. Evidence: `.dev/active/1337-parallel-task-and-model-trials/evidence/baseline/ci-baseline.2027-01-01T12-41.md` and `.dev/active/1337-parallel-task-and-model-trials/evidence/qa-gates/coverage-delta.2027-01-01T15-29.md`.
- TypeScript: Baseline: 98.57% lines -> Post-change: 98.57% lines. Change: +0.00% lines. New/changed-code coverage: 98.57% (repository total; no production line was added or changed). Disposition: PASS. Evidence: `.dev/active/1337-parallel-task-and-model-trials/evidence/baseline/jest-baseline.2027-01-01T12-41.md` and `.dev/active/1337-parallel-task-and-model-trials/evidence/qa-gates/coverage-delta.2027-01-01T15-29.md`.

Raw reports read: `artifacts/pester/powershell-coverage.xml` (selection run of cycle 2; only the 83 of 83 lines of the changed hook are used), `artifacts/python/lcov.info` (35901 of 36625 lines, 13314 of 13932 branches), and `coverage/lcov.info` (87952 of 89227 lines, 13849 of 14579 branches). That Pester run did not select the suites of the files below `scripts/dev-tools/`, so it reports no covered line for them. Their figures come from the earlier runs, and the files did not change after those runs.

### 1.3 Test Structure and Diagnostics

| Requirement | Status | Evidence |
|---|---|---|
| **Clear Failure Messages** | PASS | Loops give the case text through `-Because`. |
| **Arrange-Act-Assert Pattern** | PASS | The Python test marks the three steps; the Pester cases keep the order. |
| **Document Intent** | PASS | Each suite has a header; the Python tests have docstrings. |

### 1.4 External Dependencies and Environment

| Requirement | Status | Evidence |
|---|---|---|
| **Avoid External Dependencies** | PASS | No network, Git repository, or temporary file. |
| **Use Mocks/Stubs** | PASS | Injected reader, writer, and process runner; the gate suite mocks each worktree and checkpoint read. |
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
| **Clarify the objective** | PASS | `issue.md`, `spec.md`, and `user-story.md`. |
| **Read existing change plans** | PASS | `research/2027-01-01-parallel-task-and-model-trials-research.md`. |
| **Document the plan** | PASS | `plan.2027-01-01T06-26.md` and both remediation plans; every task is checked. |

### 2.2 Design Principles

| Requirement | Status | Evidence |
|---|---|---|
| **Simplicity first** | PASS | One expression for the raw text and one for the start of a path replace two readers and several checks. |
| **Reusability** | PASS | Path overlap, shared surfaces, bundle paths, model routing, stage timing, review findings, and the word reader come from existing modules. |
| **Extensibility** | PASS | Named parameters and decision objects. |
| **Separation of concerns** | PASS | File and process access is in `Invoke-TaskTrial.ps1` only. |

### 2.3 Module & File Structure

| Requirement | Status | Evidence |
|---|---|---|
| **Cohesive modules** | PASS | One module each for the plan, the rules, and the record. |
| **At or below the 800-line hard limit** | PASS | Largest changed file: the gate, 507 logical lines. No file reaches the 700-line tier. `config/file-size-baseline.json` is unchanged. |
| **Public vs internal** | PASS | Explicit `Export-ModuleMember` lists. |
| **No circular dependencies** | PASS | `TaskTrial.psm1` imports `TaskTrialPlan.psm1`, and not the reverse. |

### 2.4 Naming, Docs, and Comments

| Requirement | Status | Evidence |
|---|---|---|
| **Descriptive names** | PASS | The names state the decision or the text that each function returns. |
| **Docs/docstrings** | PASS | Every function has help. The hook header states both rules. |
| **Comment why, not what** | PASS | For example, why words are compared with `-cmatch`. |

### 2.5 After Making Changes - Toolchain Execution

| Requirement | Status | Evidence |
|---|---|---|
| **1. Formatting** | PASS | `remediation-gate.2027-01-01T17-42.md`: 0 files rewritten, with direct checks of the 19 PowerShell files. |
| **2. Linting** | PASS | Same artifact: 0 findings, with direct checks that include the files below dot folders. |
| **3. Type checking** | PASS | Same artifact: Pyright and both TypeScript projects 0 findings. |
| **4. Testing** | PASS | `final-tests.2027-01-01T15-29.md`: four full suites, 0 failures. Latest gate: 1665 Pester and 32 pytest tests, 0 failures. The JUnit report agrees with the Pester figure. |
| **Full toolchain loop** | PASS | One clean pass at `61a6c585d`. No file outside `.dev/` changed after it. |
| **Explicit reporting** | PASS | Each gate has an artifact with its command and exit code. |

### 2.6 Correctness, Summary, and Documents

| Requirement | Status | Evidence |
|---|---|---|
| **Implementation matches the specification** | PASS | F1, F2, and F3 are corrected. One text form that the operand rule does not read has no effect outside the trial worktree; see the Minor row of the code review. |
| **Summarize changes** | PASS | Commit messages. |
| **Design choices explained** | PASS | `spec.md` and the remediation plans. |
| **Update supporting documents** | PASS | Skill section and brief bullet, in every copy; spec section for the two rules. |
| **Provide next steps** | PASS | `spec.md`, `### Owner decisions`. |

### 2.7 Repository-Specific Review Rules

| Requirement | Status | Evidence |
|---|---|---|
| **Harness generation** | PASS | The latest gate records `Invoke-HarnessGeneration.ps1 -Check` with no drift. |
| **Mirror parity** | PASS | The reviewer compared both hook copies, the orchestrate copy, and the four brief copies with `cmp`: identical. |
| **modified-workflow-needs-green-run** | N/A | No workflow, action, or benchmark path changed. |
| **Process-reduction ledger** | N/A | No evidence, gate, or review step is removed. |
| **Documentation surface check** | N/A | `docs/documentation-estate/docs-profile.json` does not exist at the head. |
| **Coverage exclusions** | PASS | No exclusion entry and no push-down manifest hash changed. |
| **Tier classification** | PASS | `quality-tiers.yml` exists; the recorded check passes. No project was added. |
| **Requirement test inventory** | PASS | The rows of cycle 2 were checked against the suite and the JUnit report; the feature audit has the detail. |
| **Suppressions** | PASS | None added. |
| **Permissions and settings** | PASS | No settings or permission file changed. |

---

## 3. Language-Specific Code Change Policy Compliance

### Section 3A: Python Code Change Policy Compliance

| Requirement | Status | Evidence |
|---|---|---|
| **Black, Ruff, Pyright** | PASS | 0 findings. |
| **Typing** | PASS | The test module is fully annotated. |

### Section 3B: PowerShell Code Change Policy Compliance

| Requirement | Status | Evidence |
|---|---|---|
| **Formatter and analyzer** | PASS | 0 drift, 0 findings, with the direct checks. |
| **Strict mode and errors** | PASS | The modules use strict mode and `Stop`. The gate leg catches errors and keeps the earlier deny. |
| **Process calls** | PASS | Git receives an argument array. Branch names are checked against a pattern that rejects a leading hyphen. |

### Section 3E: TypeScript Code Change Policy Compliance

| Requirement | Status | Evidence |
|---|---|---|
| **Prettier, ESLint, tsc** | PASS | 0 findings. |

---

## 4. Language-Specific Unit Test Policy Compliance

| Requirement | Status | Evidence |
|---|---|---|
| **Python: pytest, mirrored layout** | PASS | `tests/scripts/dev_tools/`. |
| **TypeScript: Jest, mirrored layout** | PASS | `extensions/drm-harness/test/lib/validate/`. |
| **PowerShell: Pester, `.Tests.ps1`** | PASS | `tests/scripts/dev-tools/`, `claude-hooks/`, `claude-runtime/`, and `claude-lib/`. |

---

## 5. Test Coverage Detail

| Unit | Line coverage | Source | Status |
|---|---|---|---|
| `.claude/hooks/enforce-orchestration-preimplementation-gate-task-trial.ps1` | 100% (83 of 83) | remediation gate, cycle 2 | PASS |
| `.claude/hooks/enforce-orchestration-preimplementation-gate.ps1` | 96.77% (180 of 186) | final full run | PASS |
| `scripts/dev-tools/Invoke-TaskTrial.ps1` | 100% (147 of 147) | final full run and gate of cycle 1 | PASS |
| `scripts/dev-tools/TaskTrial.psm1` | 100% (175 of 175) | final full run and gate of cycle 1 | PASS |
| `scripts/dev-tools/TaskTrialPlan.psm1` | 100% (148 of 148) | remediation gate, cycle 1 | PASS |
| `scripts/dev-tools/TaskTrialRecord.psm1` | 100% (159 of 159) | final full run | PASS |

**Not covered:** orchestrator behavior in a live trial. The spec excludes live trials from this item.

---

## 6. Test Execution Metrics

| Metric | Value | Status |
|---|---|---|
| Pester, full | 36956 passed, 0 failed, 19 skipped | PASS |
| pytest, full | 17688 passed, 0 failed, 7 skipped | PASS |
| Jest (root), full | 7768 passed, 0 failed, 1 skipped | PASS |
| Jest (extension), full | 7751 passed, 0 failed, 1 skipped | PASS |
| Remediation gate, cycle 2, selection | 1665 Pester and 32 pytest tests passed, 0 failed | PASS |

The reviewer read these results from the existing reports and did not run a suite again. No reviewer command was refused by a hook.

---

## 7. Code Quality Checks

| Check | Command | Result | Status |
|---|---|---|---|
| Python format, lint, types | `black --check .`, `ruff check .`, `pyright` | 0 findings | PASS |
| TypeScript format, lint, types | `format:check`, `lint`, `typecheck` in both projects | 0 findings | PASS |
| PowerShell format, analyzer, leak scan | PoshQC runs and direct checks | 0 findings, 0 failures | PASS |
| Generation and variants | both generators in check mode | no drift | PASS |
| Merge with `origin/main` | `git merge-tree --write-tree` after a fetch | no conflict | PASS |

---

## CI Cross-check

Local claims for comparison with CI. No CI run exists for the reviewed head.

| Check | Claimed outcome | Claimed figure | Head | Source |
|---|---|---|---|---|
| quality-checks7 / Python 3.13 static | pass | 0 findings | e2ce874726b318c0ec1c4b6db4956707402551a1 | remediation-gate.2027-01-01T17-42.md |
| quality-checks7 / Code Quality & Tests (3.13) | pass | 98.02% line, 95.56% branch (`Enforce Python coverage thresholds`) | e2ce874726b318c0ec1c4b6db4956707402551a1 | final-tests.2027-01-01T15-29.md and coverage-delta.2027-01-01T15-29.md |
| drm-harness-extension-tests / drm-harness Extension Tests (ubuntu-latest) | pass | 97.77% line, 95.35% branch; format, lint, and types 0 findings | e2ce874726b318c0ec1c4b6db4956707402551a1 | coverage-delta.2027-01-01T15-29.md and remediation-gate.2027-01-01T17-42.md |
| poshqc / PowerShell QC static | pass | 0 findings | e2ce874726b318c0ec1c4b6db4956707402551a1 | remediation-gate.2027-01-01T17-42.md |
| poshqc / PowerShell QC | pass | 97.20% line, 0 failed | e2ce874726b318c0ec1c4b6db4956707402551a1 | final-tests.2027-01-01T15-29.md, coverage-delta.2027-01-01T15-29.md, and both remediation gates |

---

## 8. Gaps and Exceptions

### Identified Gaps
- On `main` at the merge base, CI run 53131826180 ended with failure. The failed jobs are `harness-self-test / powershell-reference / PowerShell QC`, `harness-self-test / verify`, and `CI Required Gate`. The caller reports the cause as a runner without a PSGallery registration; the reviewer confirmed the failed jobs and not the cause. The branch changes no CI file. If the same failure occurs on the pull request, the affected job must be run again.
- The full Pester suite ran before the two remediation cycles. Their gates cover the changed files by selection, as the cadence rule allows. CI runs the full suite on the pull request.

### Approved Exceptions
**None.**

### Removed/Skipped Tests
**None.** Two existing gate suites mock the new leg as not applicable. No assertion changed.

---

## 9. Summary of Changes

The branch adds 1,712 lines of PowerShell in five new files, three lines to the gate, one manifest entry, 23 lines in the orchestrate skill, one bullet in the brief, and 11 new test files. Since the second review, the gate leg, its bundle copy, its test suite, and one section of the spec changed.

---

## 10. Compliance Verdict

### Overall Status: COMPLIANT

No FAIL or PARTIAL result. Coverage verdicts: PowerShell coverage PASS, Python coverage PASS, TypeScript coverage PASS.

### Policy-by-Policy Summary

- PASS General code change policy
- PASS General unit test policy
- PASS PowerShell, Python, and TypeScript policies

### Recommendation

**Ready for the pull request. Merge also requires the gate change in the pull request description and the required CI checks at the pull request head.**

---

## Appendix A: Test Inventory

- `tests/scripts/dev-tools/`: `TaskTrialPlan`, `TaskTrial.Parallel`, `TaskTrial.Routine`, `TaskTrialRecord`, `TaskTrialReport`, and `Invoke-TaskTrial` suites
- `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.TaskTrial.Tests.ps1`
- `tests/scripts/claude-runtime/task-trial-skill-contract.Tests.ps1`
- `tests/scripts/claude-lib/orchestrator-state/OrchestratorStateTaskTrials.Tests.ps1`
- `tests/scripts/dev_tools/test_task_trials_checkpoint_key.py`
- `extensions/drm-harness/test/lib/validate/orchestrator-state-task-trials.test.ts`

---

## Appendix B: Toolchain Commands Reference

```bash
# Run by the reviewer at the head
git diff --stat 49e2fdcf90266083dd0d7efd4d952909058ae284..HEAD
git fetch origin main ; git merge-tree --write-tree HEAD origin/main
env -u VIRTUAL_ENV poetry run python scripts/dev_tools/validate_evidence_locations.py --root .
cmp of each mirrored file with its source
gh run view 53131826180
git ls-files -- <path outside the worktree>
# Read from the gate artifacts, not re-run
poetry run black --check . ; poetry run ruff check . ; poetry run pyright
npm run format:check ; npm run lint ; npm run typecheck
pwsh -NoProfile -File scripts/harness-generation/Invoke-HarnessGeneration.ps1 -Check
sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester
sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest --cov --cov-branch -q
sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh jest --coverage
```

---

**Audit Completed By:** feature-review
**Audit Date:** 2027-01-01
**Policy Version:** Current (as of audit date)
