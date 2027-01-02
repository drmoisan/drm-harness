# Policy Compliance Audit: Worktree cleanup requires owner commands (Issue #1298)

---

**Audit Date:** 2027-01-01
**Audit Type:** Full audit of the whole branch, second review (after remediation cycle 1)
**Code Under Test:** merge base `245f8a0f1548d5aa8d77c482fc7d5117ca318ae1` of `origin/main` and reviewed head `605fa48b681981b1f9bf1de316df9de12726dddb` (pull request #1371); 140 changed files.

**Coverage Metrics by Language:**

The repository figures come from the full runs at `4ff02284f`, before the remediation cycle. The cycle changed three PowerShell hook files, their bundle copies, and tests, so the Python and Bash figures are still valid for the head. The per-file PowerShell figures of the changed hooks come from the selection run on the cycle tree (2334 tests). The reviewer recomputed them from `artifacts/pester/powershell-coverage.xml`, and they match. After the artifacts were first written, the reviewer ran the removal-gate, planner, standalone, isolation, lock-helper, and Codex planner suites at the head with coverage (2388 tests, 0 failures, 204 s). It gives the same figures for the changed hooks and for the two lock-helper files. The two gate files keep the figures of the full run in section 5. The repository-wide PowerShell figure of the head comes from CI.

The Bash figure is the kcov measurement of the first review for the edited library, which is unchanged since. The Bash baseline is the repository figure of CI run 53187705660.

| Language | Files Changed | Tests | Test Result | Baseline Coverage | Post-Change Coverage | New Code Coverage |
|---|---|---|---|---|---|---|
| PowerShell | 9 production files with bundle copies, and 1 Codex copy; 31 test files | 38613 tests | 38594 pass, 0 fail, 19 skipped | 97.30% lines | 97.23% lines | 97.67% lines (251 of 257, five new files) |
| Python | 1 test file | 17701 tests | 17694 pass, 0 fail, 7 skipped | 98.02% lines, 95.56% branches | 98.02% lines, 95.56% branches | 98.02% lines (repository total) |
| Bash | 1 library with its bundle copy; 1 bats file | 819 tests | 819 pass, 0 fail | 94.90% lines | 95.35% lines (edited file, 164 of 172) | 100.00% lines (both changed lines) |

TypeScript and C# have no changed files. The remaining files are Markdown, JSON, and YAML.

- PowerShell baseline coverage artifact: `.dev/active/1298-worktree-cleanup-requires-owner-commands/evidence/baseline/ci-baseline.pester.2027-01-01T19-57.md`
- PowerShell post-change coverage artifact: `.dev/active/1298-worktree-cleanup-requires-owner-commands/evidence/qa-gates/pester-final.2027-01-01T21-52.md` and `.dev/active/1298-worktree-cleanup-requires-owner-commands/evidence/qa-gates/coverage-comparison.2027-01-01T21-53.md`; cycle files: `.dev/active/1298-worktree-cleanup-requires-owner-commands/evidence/qa-gates/phase-gate.P1.2027-01-01T23-01.md`
- Python baseline coverage artifact: `.dev/active/1298-worktree-cleanup-requires-owner-commands/evidence/baseline/ci-baseline.pytest.2027-01-01T19-57.md`
- Python post-change coverage artifact: `.dev/active/1298-worktree-cleanup-requires-owner-commands/evidence/qa-gates/pytest-final.2027-01-01T21-52.md`
- Bash baseline and post-change test artifacts: `.dev/active/1298-worktree-cleanup-requires-owner-commands/evidence/baseline/bats-baseline.2027-01-01T19-46.md` and `.dev/active/1298-worktree-cleanup-requires-owner-commands/evidence/qa-gates/bats-final.2027-01-01T21-52.md`
- TypeScript baseline coverage artifact: N/A - no TypeScript file in the branch diff
- TypeScript post-change coverage artifact: N/A - no TypeScript file in the branch diff
- Per-language comparison summary: section 1.2.1

---

## Executive Summary

The branch adds two allow conditions to the Claude worktree-removal gates (recorded parallel planning worktrees and merged standalone worktrees), a lock helper for ended agent sessions, and the long-path option on removal commands.

Both blocking findings of the first review are closed. The reviewer confirmed this with the unmodified gate scripts of the head against a throwaway repository:

- **F1 closed:** a target that contains another registered worktree is refused with `IN_USE`, also when the inner worktree is locked (probes 7 and 8). Unit rows cover clean, prunable, and bare entries.
- **F2 closed:** a run checkpoint that is truncated, empty, unreadable, or a directory is refused. The detail names the file.

Ordinary state does not cause new refusals. Both gates allowed the legitimate removals with 34 registered worktrees, 30 of which held readable run checkpoints, with missing worktree directories, and in a session opened through a symbolic link. The state check also reports no defect in this repository with 29 registered worktrees.

No blocking finding remains. One new Minor finding (M1) concerns files that a user marked `assume-unchanged`. Suite-wide CI jobs for the head are still running.

**Policy documents evaluated:**
- PASS `.claude/rules/general-code-change.md`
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

None. The caller requested a review of the whole branch against the merge base.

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
| **No Coverage Regression** | PASS | No uncovered changed line in an edited file. Source: `coverage-comparison`. The planner adapter rose from 93.88% to 96.47%. |
| **Changed Files Meet Thresholds** | PASS | Lowest edited file: 95.24% lines. |
| **New Code Coverage** | PASS | 100.00, 100.00, 95.59, 95.71, and 100.00% lines. No line changed in the cycle is uncovered. |
| **Comprehensive Coverage** | PASS | The cycle added rows for inner worktrees and unreadable state in both branches and both gates; 42 of them failed before the correction. |
| **Positive Flows** | PASS | Named, detached, and standalone allows, and each released lock form. |
| **Negative Flows** | PASS | Dirty, unmerged, locked, forced, recorded, nested, and unreadable states are denied. |
| **Edge Cases** | PASS | Array roots, null branch, path styles, pid range, and quoted paths. |
| **Error Handling** | PASS | Git failures, a thrown query, and a failed dependency load. |
| **Concurrency** | N/A | No concurrent code. |
| **State Transitions** | PASS | Preparation status and lock decision order. |

### 1.2.1 Per-Language Coverage Comparison

- PowerShell: Baseline: 97.30% lines -> Post-change: 97.23% lines. Change: -0.07% lines. New/changed-code coverage: 97.67% (251 of 257 lines of five new files). Disposition: PASS. Evidence: `.dev/active/1298-worktree-cleanup-requires-owner-commands/evidence/baseline/ci-baseline.pester.2027-01-01T19-57.md`, `.dev/active/1298-worktree-cleanup-requires-owner-commands/evidence/qa-gates/pester-final.2027-01-01T21-52.md`, `.dev/active/1298-worktree-cleanup-requires-owner-commands/evidence/qa-gates/coverage-comparison.2027-01-01T21-53.md`, and `.dev/active/1298-worktree-cleanup-requires-owner-commands/evidence/qa-gates/phase-gate.P1.2027-01-01T23-01.md`. The repository post-change figure is from before the cycle; the cycle added covered lines only. The baseline is a CI figure and the post-change figure is local, so this difference is not a regression finding; S9 compares CI with CI.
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
| **Document the plan** | PASS | `plan.2027-01-01T03-52.md` and `remediation-plan.2027-01-01T22-20.md`. |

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
| **Docs/docstrings** | PASS | The help of the run-record function now states its limit and names the function that covers it. |
| **Comment why, not what** | PASS | Comments give reasons. |

### 2.5 After Making Changes - Toolchain Execution

| Requirement | Status | Evidence |
|---|---|---|
| **1. Formatting** | PASS | Final static artifacts. The reviewer ran `Invoke-Formatter` directly on the 14 PowerShell files that the cycle changed outside the bundle: no difference. |
| **2. Linting** | PASS | Final static artifacts, and a direct `Invoke-ScriptAnalyzer` run on the same 14 files: 0 findings. |
| **3. Type checking** | PASS | Pyright: 0 errors. |
| **4. Testing** | PASS | Three full suites before the cycle and the selection run after it: 0 failures. The JUnit report of the selection run has 2334 tests and 0 failures. |
| **Full toolchain loop** | PASS | One clean confirmation pass at `4ff02284f`, and one clean gate on the cycle tree. |
| **Explicit reporting** | PASS | Each gate has an artifact with its command and exit code. |

### 2.6 Correctness, Summary, and Documents

| Requirement | Status | Evidence |
|---|---|---|
| **A removal loses no uncommitted or unmerged work** | PASS | Probes 3, 7, 8, 20, 23, and 24. Ignored files are an owner decision in `spec.md`. Residual M1: probe 21. |
| **An unreadable or ambiguous state denies the removal** | PASS | Probes 5, 6, 11, 12, 26, and 27. |
| **No force removal is added** | PASS | No added line in a hook, library, or script passes a force flag; probe 2. |
| **Settings, CLAUDE.md, and AGENTS.md are unchanged** | PASS | Empty diff for the three paths. |
| **Denied and admitted cases are tested** | PASS | Denied and admitted rows for F1 and F2 in both branches. |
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
| **Requirement test inventory** | PASS | 255 rows of the plan and 45 rows of the remediation plan checked; the feature audit has the detail. |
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
| `.claude/hooks/hook-standalone-worktree-removal.ps1` (new) | 100.00% (63 of 63) | PASS |
| `.claude/hooks/enforce-worktree-removal-gate-standalone.ps1` (new) | 95.59% (65 of 68) | PASS |
| `.claude/lib/worktree-lock/AgentWorktreeLock.psm1` (new) | 95.71% (67 of 70) | PASS |
| `.claude/lib/worktree-lock/Invoke-AgentWorktreeUnlock.ps1` (new) | 100.00% (11 of 11) | PASS |
| `.claude/hooks/hook-planner-worktree-removal.ps1` and its Codex copy | 100.00% (133 of 133) | PASS |
| `.claude/hooks/enforce-worktree-removal-gate-planner.ps1` | 96.47% (82 of 85) | PASS |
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
| Pester, selection on the cycle tree | 2334 passed, 0 failed, 194 s | PASS |
| Pester, reviewer selection at the head | 2388 tests, 0 failures, 204 s | PASS |
| bats, full | 819 passed, 0 failed, 196 s | PASS |

The reviewer read the other results from the existing artifacts and did not run a full suite.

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

Local claims for comparison with CI. The reviewer read the check states of pull request #1371 once. Jobs listed as pending had no result at that time, and a pending job is not a finding.

| Check | Claimed outcome | Claimed figure | Head | Source |
|---|---|---|---|---|
| quality-checks7 / Python 3.13 static | pass | 0 findings; CI state at read: pass | 605fa48b681981b1f9bf1de316df9de12726dddb | final-qc-python-static.2027-01-01T21-35.md and phase-gate.P1.2027-01-01T23-01.md |
| quality-checks7 / Code Quality & Tests (3.13) | pass | 98.02% line, 95.56% branch (`Enforce Python coverage thresholds`); CI state at read: coverage shards pending | 605fa48b681981b1f9bf1de316df9de12726dddb | pytest-final.2027-01-01T21-52.md |
| poshqc / PowerShell QC static | pass | 0 findings; CI state at read: pending | 605fa48b681981b1f9bf1de316df9de12726dddb | phase-gate.P1.2027-01-01T23-01.md and reviewer direct checks |
| poshqc / PowerShell QC | pass | 97.23% line before the cycle, 0 failed; CI state at read: pending | 605fa48b681981b1f9bf1de316df9de12726dddb | pester-final.2027-01-01T21-52.md and phase-gate.P1.2027-01-01T23-01.md |
| poshqc / PowerShell hook suites (Linux) | pass | 0 failed; CI state at read: pending | 605fa48b681981b1f9bf1de316df9de12726dddb | phase-gate.P1.2027-01-01T23-01.md |
| shell-coverage / Shell Coverage (Bats + kcov) | pass | 819 passed; edited file 95.35% line; CI state at read: pending | 605fa48b681981b1f9bf1de316df9de12726dddb | bats-final.2027-01-01T21-52.md |

---

## 8. Gaps and Exceptions

### Identified Gaps
- M1, described in the code review. It is not blocking.
- No full Pester run exists for the head outside CI. The selection run covers every removal-gate, planner, standalone, and Codex planner suite. The CI result must be confirmed before the merge.
- Removal of an over-long path on Windows was not verified. The spec lists this as not verified, and no criterion claims it.
- No removal was executed. The probes show the decisions of the gates only.

### Approved Exceptions
**None.**

### Removed/Skipped Tests
**None.** The changed run-closing fragments follow the spec.

---

## 9. Summary of Changes

Two new pure hook files, one new adapter, one lock module with a launcher, one call replacement in each gate, two changed shell lines, and updated skill, agent, and rule texts, each with its bundle copy.

---

## 10. Compliance Verdict

### Overall Status: COMPLIANT

F1 and F2 are closed, and no blocking finding remains. Coverage verdicts: PowerShell coverage PASS, Python coverage PASS, Bash coverage PASS.

### Policy-by-Policy Summary

- PASS General code change policy
- PASS General unit test policy
- PASS PowerShell, Python, and Bash policies

### Recommendation

**Ready to merge after the pending CI checks of the head pass.**

---

## Appendix A: Test Inventory

- `tests/scripts/claude-hooks/`: two `hook-planner-worktree-removal-parallel` suites, `hook-standalone-worktree-removal`, four adapter suites (two new `State` suites), and the `Standalone`, `LongPaths`, and `PlannerWorktree` suites of both gates
- `tests/scripts/claude-lib/worktree-lock/`: three suites
- `tests/scripts/claude-runtime/`: `worktree-cleanup-skill-text-contract` and `parallel-orchestrate-run-closing`
- `tests/shell/test_cleanup_worktrees_longpaths.bats`
- `tests/scripts/dev_tools/test_parallel_planner_state_planner_worktrees_tolerated.py`

---

## Appendix B: Toolchain Commands Reference

Gate probes. Each command was given as a JSON payload to both unmodified gate scripts of the reviewed head, with a throwaway repository in the session scratchpad as the working directory. No worktree was removed.

| # | State of the throwaway repository | Both gates | Expected |
|---|---|---|---|
| 1 | Merged, clean standalone worktree, plain command | allow | allow |
| 2 | Same, with `--force` | deny, `COMMAND_NOT_PLAIN` | deny |
| 3 | Same as 1, with one untracked file | deny, `DIRTY` | deny |
| 4 | Same as 1, with a parallel checkpoint that records the pull request | deny, `RUN_RECORDED` | deny |
| 5 | Truncated parallel checkpoint | deny, `RUN_RECORDED`, names the file | deny (F2) |
| 6 | Truncated epic checkpoint | deny, `RUN_RECORDED`, names the file | deny (F2) |
| 7 | Inner registered worktree with an untracked file | deny, `IN_USE`, names the inner path | deny (F1) |
| 8 | Same as 7, with the inner worktree locked | deny, `IN_USE` | deny (F1) |
| 9 | Clean, pushed, recorded parallel planning worktree | allow | allow |
| 10 | Same as 9, with an unfinished parallel item | deny, `IN_USE` (U6) | deny |
| 11 | Same as 9, with a truncated parallel checkpoint | deny, `IN_USE`, names the file | deny (F2) |
| 12 | Same as 9, with a target checkpoint of mode 000 | deny, `IN_USE`, names the file | deny (F2) |
| 13 | Same as 9, with a readable target checkpoint at `S5_atomic_execution` | allow | allow |
| 14 | The inner worktree moved to a sibling path with the same name prefix | allow | allow |
| 15 | Standalone target, and 30 more worktrees with readable epic and parallel checkpoints | allow | allow |
| 16 | Planning record in the state of 15 | allow | allow |
| 17 | Two unrelated registrations whose directory is missing, one of them locked | allow | allow |
| 18, 19 | Session through a symbolic link to the repository, and without the link; the main checkout holds a readable checkpoint | allow | allow |
| 20 | Modified tracked file | deny, `DIRTY` | deny |
| 21 | Same as 20, with the file marked `assume-unchanged` | **allow** | deny is safer (M1) |
| 22 | Unregistered repository below an ignored folder | allow | owner decision "Ignored files" in `spec.md` |
| 23 | Unregistered repository below a folder that is not ignored | deny, `DIRTY` | deny |
| 24 | Commit after the recorded merge | deny, `HEAD_AFTER_MERGE` | deny |
| 25 | `worktree.useRelativePaths` set; git 2.47.3 still wrote an absolute path | allow | allow; relative registrations not verified |
| 26 | Empty epic checkpoint | deny, `RUN_RECORDED` | deny |
| 27 | A directory at the checkpoint path | deny, `RUN_RECORDED` | deny |

State check on this repository, read only: 29 registered and 29 live roots, 5 state files, no defect for either branch, 0.24 seconds. Only the main checkout encloses other registered worktrees.

Gate run time with 34 registered worktrees: 2.4 seconds on the branch and 1.6 seconds with the hooks of `main`, one measurement each.

Not probed: Windows paths.

```bash
# Run by the reviewer
git diff --stat 245f8a0f1548d5aa8d77c482fc7d5117ca318ae1..HEAD
pwsh -NoProfile -File <gate script> < <payload>
Invoke-ScriptAnalyzer and Invoke-Formatter on the 14 PowerShell files changed in the cycle
pwsh -NoProfile -File scripts/harness-generation/Invoke-HarnessGeneration.ps1 -Check
env -u VIRTUAL_ENV poetry run python scripts/dev_tools/validate_evidence_locations.py --root <worktree>
sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath <selected suites> -Coverage
# Read from the gate artifacts, not re-run
sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester
sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest --cov --cov-branch --cov-report=term
sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh bats
```

---

**Audit Completed By:** feature-review
**Audit Date:** 2027-01-01
**Policy Version:** Current (as of audit date)
