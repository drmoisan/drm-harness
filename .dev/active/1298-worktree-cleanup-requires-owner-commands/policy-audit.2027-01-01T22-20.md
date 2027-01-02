# Policy Compliance Audit: Worktree cleanup requires owner commands (Issue #1298)

---

**Audit Date:** 2027-01-01
**Audit Type:** Full audit, initial review
**Code Under Test:** merge base `245f8a0f1548d5aa8d77c482fc7d5117ca318ae1` of `origin/main` and reviewed head `a442464a8ae10c038ae27be4148691e0449f95fc` (pull request #1371); 121 changed files.

**Coverage Metrics by Language:**

The PowerShell and Python figures come from the final full runs of the executor at `4ff02284f`; the head commit after it changes only files below `.dev/`. The reviewer recomputed the per-file PowerShell figures and the Python totals from the raw reports, and they match. Python has no changed production file, so its last column gives the repository total.

The executor recorded no Bash coverage. The reviewer measured the edited library with kcov over the 315 `test_cleanup_worktrees_*.bats` tests in a scratch clone of the head. That figure is for the file only. The Bash baseline is the repository figure of CI run 53187705660.

| Language | Files Changed | Tests | Test Result | Baseline Coverage | Post-Change Coverage | New Code Coverage |
|---|---|---|---|---|---|---|
| PowerShell | 9 production files with bundle copies, and 1 Codex copy; 28 test files | 38613 tests | 38594 pass, 0 fail, 19 skipped | 97.30% lines | 97.23% lines | 97.31% lines (217 of 223, five new files) |
| Python | 1 test file | 17701 tests | 17694 pass, 0 fail, 7 skipped | 98.02% lines, 95.56% branches | 98.02% lines, 95.56% branches | 98.02% lines (repository total) |
| Bash | 1 library with its bundle copy; 1 bats file | 819 tests | 819 pass, 0 fail | 94.90% lines | 95.35% lines (edited file, 164 of 172) | 100.00% lines (both changed lines) |

TypeScript and C# have no changed files. The remaining files are Markdown, JSON, and YAML.

- PowerShell baseline coverage artifact: `.dev/active/1298-worktree-cleanup-requires-owner-commands/evidence/baseline/ci-baseline.pester.2027-01-01T19-57.md`
- PowerShell post-change coverage artifact: `.dev/active/1298-worktree-cleanup-requires-owner-commands/evidence/qa-gates/pester-final.2027-01-01T21-52.md` and `.dev/active/1298-worktree-cleanup-requires-owner-commands/evidence/qa-gates/coverage-comparison.2027-01-01T21-53.md`
- Python baseline coverage artifact: `.dev/active/1298-worktree-cleanup-requires-owner-commands/evidence/baseline/ci-baseline.pytest.2027-01-01T19-57.md`
- Python post-change coverage artifact: `.dev/active/1298-worktree-cleanup-requires-owner-commands/evidence/qa-gates/pytest-final.2027-01-01T21-52.md`
- Bash baseline and post-change test artifacts: `.dev/active/1298-worktree-cleanup-requires-owner-commands/evidence/baseline/bats-baseline.2027-01-01T19-46.md` and `.dev/active/1298-worktree-cleanup-requires-owner-commands/evidence/qa-gates/bats-final.2027-01-01T21-52.md`
- TypeScript baseline coverage artifact: N/A - no TypeScript file in the branch diff
- TypeScript post-change coverage artifact: N/A - no TypeScript file in the branch diff
- Per-language comparison summary: section 1.2.1

---

## Executive Summary

The branch adds two allow conditions to the Claude worktree-removal gates (recorded parallel planning worktrees and merged standalone worktrees), a lock helper for ended agent sessions, and the long-path option on removal commands.

Formatting, linting, type checks, tests, coverage, mirrors, and generation pass. The branch adds no force removal and does not change `.claude/settings.json`, `CLAUDE.md`, or `AGENTS.md`. All 43 acceptance criteria are met as written.

Two owner safety requirements are not met. Both defects were reproduced with the unmodified gate scripts against a throwaway repository:

- **F1:** a removal is allowed while another registered worktree with uncommitted work is inside the target.
- **F2:** a removal is allowed when a run checkpoint exists but cannot be read.

**Policy documents evaluated:**
- FAIL `.claude/rules/general-code-change.md` (fail fast on a violated invariant, F2)
- PASS `.claude/rules/general-unit-test.md`
- PASS `.claude/rules/quality-tiers.md`
- PASS `.claude/rules/tonality.md`

**Language-specific policies evaluated:**
- PASS `.claude/rules/powershell.md`
- PASS `.claude/rules/python.md` and `.claude/rules/python-suppressions.md`
- N/A TypeScript and C#: no changed files

**Temporary artifacts cleanup:**
- PASS No temporary script is committed on the branch.

---

## Rejected Scope Narrowing

None. The caller requested the full skill contract for the whole branch.

## Evidence Location Compliance

PASS. The branch diff lists no path under `artifacts/`. `validate_evidence_locations.py --root` on the worktree exited 0.

---

## 1. General Unit Test Policy Compliance

### 1.1 Core Principles

| Requirement | Status | Evidence |
|---|---|---|
| **Independence** | PASS | Each case builds its own facts and mocks; the suites ran in parallel. |
| **Isolation** | PASS | Separate suites for each pure file, adapter, gate, module, and launcher. |
| **Fast Execution** | PASS | 55 suites took 21 seconds in the phase 3 gate. |
| **Determinism** | PASS | Git, process, and directory reads are mocked; no clock or random value. |
| **Readability & Maintainability** | PASS | Case tables with descriptive names. |

### 1.2 Coverage and Scenarios

| Requirement | Status | Evidence |
|---|---|---|
| **Baseline Coverage Documented** | PASS | CI run 53187705660 at the merge base. |
| **No Coverage Regression** | PASS | No uncovered changed line in an edited file. Source: `coverage-comparison`. The planner adapter rose from 93.88% to 96.20%. |
| **Changed Files Meet Thresholds** | PASS | Lowest edited file: 95.24% lines. |
| **New Code Coverage** | PASS | 100.00, 100.00, 92.86, 95.71, and 100.00% lines. |
| **Comprehensive Coverage** | PARTIAL | No test has a registered worktree inside the target. R-115 expects an allow for an unparseable parallel checkpoint (F1, F2). |
| **Positive Flows** | PASS | Named, detached, and standalone allows, and each released lock form. |
| **Negative Flows** | PARTIAL | Dirty, unmerged, locked, forced, and recorded states are denied. An unreadable run checkpoint is not. |
| **Edge Cases** | PASS | Array roots, null branch, path styles, pid range, and quoted paths. |
| **Error Handling** | PASS | Git failures, a thrown query, and a failed dependency load. |
| **Concurrency** | N/A | No concurrent code. |
| **State Transitions** | PASS | Preparation status and lock decision order. |

### 1.2.1 Per-Language Coverage Comparison

- PowerShell: Baseline: 97.30% lines -> Post-change: 97.23% lines. Change: -0.07% lines. New/changed-code coverage: 97.31% (217 of 223 lines of five new files). Disposition: PASS. Evidence: `.dev/active/1298-worktree-cleanup-requires-owner-commands/evidence/baseline/ci-baseline.pester.2027-01-01T19-57.md`, `.dev/active/1298-worktree-cleanup-requires-owner-commands/evidence/qa-gates/pester-final.2027-01-01T21-52.md`, and `.dev/active/1298-worktree-cleanup-requires-owner-commands/evidence/qa-gates/coverage-comparison.2027-01-01T21-53.md`. The baseline is a CI figure and the post-change figure is local, so this difference is not a regression finding; S9 compares CI with CI.
- Python: Baseline: 98.02% lines -> Post-change: 98.02% lines. Change: +0.00% lines. New/changed-code coverage: 98.02% (repository total; no production line changed). Disposition: PASS. Evidence: `.dev/active/1298-worktree-cleanup-requires-owner-commands/evidence/baseline/ci-baseline.pytest.2027-01-01T19-57.md` and `.dev/active/1298-worktree-cleanup-requires-owner-commands/evidence/qa-gates/pytest-final.2027-01-01T21-52.md`.
- Bash: Baseline: 94.90% lines -> Post-change: 95.35% lines. Change: N/A, because the first figure is the repository and the second is the edited file. New/changed-code coverage: 100.00% (lines 191 and 292). Disposition: PASS. Evidence: `.dev/active/1298-worktree-cleanup-requires-owner-commands/evidence/baseline/bats-baseline.2027-01-01T19-46.md` and `.dev/active/1298-worktree-cleanup-requires-owner-commands/evidence/qa-gates/bats-final.2027-01-01T21-52.md`; reviewer kcov run described above.

Raw reports read: `artifacts/pester/powershell-coverage.xml` and `artifacts/python/lcov.info` (35901 of 36625 lines, 13314 of 13932 branches).

### 1.3 Test Structure and Diagnostics

| Requirement | Status | Evidence |
|---|---|---|
| **Clear Failure Messages** | PASS | `-Because` text on order and query assertions. |
| **Arrange-Act-Assert Pattern** | PASS | The cases keep this order. |
| **Document Intent** | PASS | Each suite has a header. |

### 1.4 External Dependencies and Environment

| Requirement | Status | Evidence |
|---|---|---|
| **Avoid External Dependencies** | PASS | No test starts git, a process query, or a network call. |
| **Use Mocks/Stubs** | PASS | Wrapper functions are mocked, not executables. |
| **Environment Stability** | PASS | No temporary file in the added tests. |

### 1.5 Policy Audit Requirement

| Requirement | Status | Evidence |
|---|---|---|
| **Pre-submission Review** | PASS | This document. |

---

## 2. General Code Change Policy Compliance

### 2.1 Before Making Changes

| Requirement | Status | Evidence |
|---|---|---|
| **Clarify the objective** | PASS | `issue.md` and `spec.md`. |
| **Read existing change plans** | PASS | Research file in the feature folder. |
| **Document the plan** | PASS | `plan.2027-01-01T03-52.md`. |

### 2.2 Design Principles

| Requirement | Status | Evidence |
|---|---|---|
| **Simplicity first** | PASS | One call replaced in each gate. |
| **Reusability** | PASS | Existing path, listing, and JSON helpers are reused. |
| **Extensibility** | PASS | `CommandText` is optional, and a missing value refuses. |
| **Separation of concerns** | PASS | Pure decisions, adapters, and seams are separate. |

### 2.3 Module & File Structure

| Requirement | Status | Evidence |
|---|---|---|
| **Cohesive modules** | PASS | One responsibility for each new file. |
| **At or below the 800-line hard limit** | PASS | Largest covered file: 500 logical lines. `config/file-size-baseline.json` is unchanged. |
| **Public vs internal** | PASS | Explicit export list in the lock module. |
| **No circular dependencies** | PASS | The pure files import nothing. |

### 2.4 Naming, Docs, and Comments

| Requirement | Status | Evidence |
|---|---|---|
| **Descriptive names** | PASS | Approved verbs. |
| **Docs/docstrings** | PARTIAL | The help of `Test-StandaloneWorktreeRunRecorded` states that an unreadable run state refuses the removal. It does not (F2). |
| **Comment why, not what** | PASS | Comments give reasons. |

### 2.5 After Making Changes - Toolchain Execution

| Requirement | Status | Evidence |
|---|---|---|
| **1. Formatting** | PASS | Final static artifacts. The reviewer also ran `Invoke-Formatter` directly on the 38 changed PowerShell files outside the bundle: no difference. |
| **2. Linting** | PASS | Final static artifacts, and a direct `Invoke-ScriptAnalyzer` run on the same 38 files: 0 findings. |
| **3. Type checking** | PASS | Pyright: 0 errors. |
| **4. Testing** | PASS | Three full suites, 0 failures. The JUnit report has 0 failures. |
| **Full toolchain loop** | PASS | One clean confirmation pass at `4ff02284f`. |
| **Explicit reporting** | PASS | Each gate has an artifact with its command and exit code. |

### 2.6 Correctness, Summary, and Documents

| Requirement | Status | Evidence |
|---|---|---|
| **A removal loses no uncommitted or unmerged work** | FAIL | F1. Probes 7 and 8 in Appendix B. |
| **An unreadable or ambiguous state denies the removal** | FAIL | F2. Probes 5, 6, 11, and 12 in Appendix B. |
| **No force removal is added** | PASS | No added line in a hook, library, or script passes a force flag; probe 2. |
| **Settings, CLAUDE.md, and AGENTS.md are unchanged** | PASS | Empty diff for the three paths. |
| **Denied and admitted cases are tested** | PARTIAL | Present for the modelled states; missing for F1 and F2. |
| **Design choices explained** | PASS | `spec.md`. |
| **Update supporting documents** | PASS | Skills, agents, and the generated rule. |

### 2.7 Repository-Specific Review Rules

| Requirement | Status | Evidence |
|---|---|---|
| **Harness generation** | PASS | The reviewer ran `Invoke-HarnessGeneration.ps1 -Check`: no drift. |
| **Mirror parity** | PASS | `cmp` of each changed `.claude` file with its bundle copy, and equal hashes of the four shared planner copies. |
| **modified-workflow-needs-green-run** | N/A | No workflow, action, or benchmark path changed. |
| **Process-reduction ledger** | N/A | No evidence, gate, or review step is removed. |
| **Documentation surface check** | N/A | `docs/documentation-estate/docs-profile.json` does not exist at the head. |
| **Coverage exclusions** | PASS | No exclusion entry and no push-down manifest hash changed. |
| **Tier classification** | PASS | The new library is classified as T3; the recorded check passes. |
| **Requirement test inventory** | PASS | 255 rows checked; the feature audit has the detail. |
| **Suppressions** | PASS | None added. |

---

## 3. Language-Specific Code Change Policy Compliance

### Section 3A: Python Code Change Policy Compliance

| Requirement | Status | Evidence |
|---|---|---|
| **Black, Ruff, Pyright** | PASS | 0 findings. |

### Section 3B: PowerShell Code Change Policy Compliance

| Requirement | Status | Evidence |
|---|---|---|
| **Formatter and analyzer** | PASS | 0 drift, 0 findings, with direct checks below dot folders. |
| **ShouldProcess** | PASS | `Invoke-AgentWorktreeUnlock` supports it. |
| **Process calls** | PASS | Git receives an argument array. |

### Section 3C: Bash Code Change Policy Compliance

| Requirement | Status | Evidence |
|---|---|---|
| **shfmt and shellcheck** | PASS | `final-qc-shell-static.2027-01-01T21-35.md`: 0 findings. |

---

## 4. Language-Specific Unit Test Policy Compliance

| Requirement | Status | Evidence |
|---|---|---|
| **PowerShell: Pester, `.Tests.ps1`** | PASS | `tests/scripts/claude-hooks/`, `claude-lib/`, and `claude-runtime/`. |
| **Python: pytest, mirrored layout** | PASS | `tests/scripts/dev_tools/`. |
| **Bash: bats** | PASS | `tests/shell/`. |

---

## 5. Test Coverage Detail

| Unit | Line coverage | Status |
|---|---|---|
| `.claude/hooks/hook-planner-worktree-removal-parallel.ps1` (new) | 100.00% (45 of 45) | PASS |
| `.claude/hooks/hook-standalone-worktree-removal.ps1` (new) | 100.00% (55 of 55) | PASS |
| `.claude/hooks/enforce-worktree-removal-gate-standalone.ps1` (new) | 92.86% (39 of 42) | PASS |
| `.claude/lib/worktree-lock/AgentWorktreeLock.psm1` (new) | 95.71% (67 of 70) | PASS |
| `.claude/lib/worktree-lock/Invoke-AgentWorktreeUnlock.ps1` (new) | 100.00% (11 of 11) | PASS |
| `.claude/hooks/hook-planner-worktree-removal.ps1` and its Codex copy | 100.00% (133 of 133) | PASS |
| `.claude/hooks/enforce-worktree-removal-gate-planner.ps1` | 96.20% (76 of 79) | PASS |
| `.claude/hooks/enforce-epic-worktree-removal-gate.ps1` | 95.24% (120 of 126) | PASS |
| `.claude/hooks/enforce-parallel-worktree-removal-gate.ps1` | 95.93% (118 of 123) | PASS |
| `cleanup_worktrees_actions_lib.sh` | 95.35% (164 of 172) | PASS |

**Not covered:** the bodies of the two new git wrapper functions, which the suites mock.

---

## 6. Test Execution Metrics

| Metric | Value | Status |
|---|---|---|
| Pester, full | 38594 passed, 0 failed, 19 skipped, 568 s | PASS |
| pytest, full | 17694 passed, 0 failed, 7 skipped, 131 s | PASS |
| bats, full | 819 passed, 0 failed, 196 s | PASS |

The reviewer read these results from the existing artifacts and did not run a full suite.

---

## 7. Code Quality Checks

| Check | Command | Result | Status |
|---|---|---|---|
| Python format, lint, types | `black --check .`, `ruff check .`, `pyright` | 0 findings | PASS |
| PowerShell format, analyzer, leak scan | PoshQC runs and direct checks | 0 findings, 0 failures | PASS |
| Shell format and lint | `shfmt -d`, `shellcheck` | 0 findings | PASS |
| Generation | `Invoke-HarnessGeneration.ps1 -Check` | no drift | PASS |

---

## CI Cross-check

Local claims for comparison with CI. The CI run of the head was not complete, and the reviewer did not read its state.

| Check | Claimed outcome | Claimed figure | Head | Source |
|---|---|---|---|---|
| quality-checks7 / Python 3.13 static | pass | 0 findings | a442464a8ae10c038ae27be4148691e0449f95fc | final-qc-python-static.2027-01-01T21-35.md |
| quality-checks7 / Code Quality & Tests (3.13) | pass | 98.02% line, 95.56% branch (`Enforce Python coverage thresholds`) | a442464a8ae10c038ae27be4148691e0449f95fc | pytest-final.2027-01-01T21-52.md |
| poshqc / PowerShell QC static | pass | 0 findings | a442464a8ae10c038ae27be4148691e0449f95fc | final-qc-powershell-static.2027-01-01T21-35.md and reviewer direct checks |
| poshqc / PowerShell QC | pass | 97.23% line, 0 failed | a442464a8ae10c038ae27be4148691e0449f95fc | pester-final.2027-01-01T21-52.md |
| poshqc / PowerShell hook suites (Linux) | pass | 0 failed | a442464a8ae10c038ae27be4148691e0449f95fc | pester-final.2027-01-01T21-52.md |
| shell-coverage / Shell Coverage (Bats + kcov) | pass | 819 passed; edited file 95.35% line | a442464a8ae10c038ae27be4148691e0449f95fc | bats-final.2027-01-01T21-52.md and reviewer kcov run |

---

## 8. Gaps and Exceptions

### Identified Gaps
- F1 and F2, described in the code review and the remediation inputs.
- Removal of an over-long path on Windows was not verified (R-310). The spec lists this as not verified, and no criterion claims it.
- Git's deletion of the inner worktree in F1 was not executed, because this review must not remove a worktree. It follows from the spec's own statement that `git worktree remove` deletes ignored files without a refusal.
- The reviewer's command for the check states of pull request #1371 was refused by the Bash hook because of its `cd` prefix. It was not repeated.

### Approved Exceptions
**None.**

### Removed/Skipped Tests
**None.** The changed run-closing fragments follow the spec.

---

## 9. Summary of Changes

Two new pure hook files, one new adapter, one lock module with a launcher, one call replacement in each gate, two changed shell lines, and updated skill, agent, and rule texts, each with its bundle copy.

---

## 10. Compliance Verdict

### Overall Status: NOT COMPLIANT

Two owner safety requirements fail (F1 and F2). Coverage verdicts: PowerShell coverage PASS, Python coverage PASS, Bash coverage PASS.

### Policy-by-Policy Summary

- FAIL General code change policy (F2)
- PASS General unit test policy, with the missing cases listed in 1.2
- PASS PowerShell, Python, and Bash policies

### Recommendation

**Do not merge. Correct F1 and F2 in one remediation cycle, then review again.**

---

## Appendix A: Test Inventory

- `tests/scripts/claude-hooks/`: two `hook-planner-worktree-removal-parallel` suites, `hook-standalone-worktree-removal`, two adapter suites, and the `Standalone`, `LongPaths`, and `PlannerWorktree` suites of both gates
- `tests/scripts/claude-lib/worktree-lock/`: three suites
- `tests/scripts/claude-runtime/`: `worktree-cleanup-skill-text-contract` and `parallel-orchestrate-run-closing`
- `tests/shell/test_cleanup_worktrees_longpaths.bats`
- `tests/scripts/dev_tools/test_parallel_planner_state_planner_worktrees_tolerated.py`

---

## Appendix B: Toolchain Commands Reference

Gate probes. Each command was given as a JSON payload to both unmodified gate scripts of the reviewed head, with a throwaway repository in the session scratchpad as the working directory. No worktree was removed.

| # | State of the throwaway repository | Both gates | Expected by the owner requirements |
|---|---|---|---|
| 1 | Merged, clean standalone worktree, plain command | allow | allow |
| 2 | Same, with `--force` | deny, `STANDALONE_WORKTREE_COMMAND_NOT_PLAIN` | deny |
| 3 | Same as 1, with one untracked file | deny, `STANDALONE_WORKTREE_DIRTY` | deny |
| 4 | Same as 1, with a parallel checkpoint that records the pull request | deny, `STANDALONE_WORKTREE_RUN_RECORDED` | deny |
| 5 | Same as 4, with the parallel checkpoint text truncated | **allow** | deny (F2) |
| 6 | Same as 1, with a truncated epic checkpoint | **allow** | deny (F2) |
| 7 | Same as 1, with a second registered worktree below the target that holds an untracked file | **allow** | deny (F1) |
| 8 | Same as 7, with the inner worktree locked by a live agent process | **allow** | deny (F1) |
| 9 | Clean, pushed, recorded parallel planning worktree | allow | allow |
| 10 | Same as 9, with an unfinished parallel item that records the branch | deny, `PLANNER_WORKTREE_IN_USE` (U6) | deny |
| 11 | Same as 10, with the parallel checkpoint text truncated | **allow** | deny (F2) |
| 12 | Same as 9, with a target checkpoint that exists but cannot be read (mode 000) | **allow** | deny (F2) |

Not probed: Windows paths, and the plain-command forms, which the existing suites cover.

```bash
# Run by the reviewer
git diff --stat 245f8a0f1548d5aa8d77c482fc7d5117ca318ae1..HEAD
pwsh -NoProfile -File <gate script> < <payload>
Invoke-ScriptAnalyzer and Invoke-Formatter on the 38 changed PowerShell files
pwsh -NoProfile -File scripts/harness-generation/Invoke-HarnessGeneration.ps1 -Check
env -u VIRTUAL_ENV poetry run python scripts/dev_tools/validate_evidence_locations.py --root <worktree>
kcov --include-path=<scripts folder> <out> bats tests/shell/test_cleanup_worktrees_*.bats
# Read from the gate artifacts, not re-run
sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester
sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest --cov --cov-branch --cov-report=term
sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh bats
```

---

**Audit Completed By:** feature-review
**Audit Date:** 2027-01-01
**Policy Version:** Current (as of audit date)
