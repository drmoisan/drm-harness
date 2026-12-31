# Policy Compliance Audit: orchestrator stop hook pause and recorded halt (#1333)

---

**Audit Date:** 2026-12-31 (UTC)
**Code Under Test:** merge base `9aec8aca0c049a696bccdf256633b5d6cb268453` (equal to `origin/main`) and reviewed head `799733f5c9fc3021d298b5c97d30661dfb0664f5` (branch `bug/orchestrator-stop-hook-blocks-waiting-on-children-1333`, pull request #1343); the diff between them lists the changed files. The PR context artifacts carry the same head (generated 2026-12-31 21:05:58 UTC).

**Coverage Metrics by Language:**

| Language | Files Changed | Tests | Test Result | Baseline Coverage | Post-Change Coverage | New Code Coverage |
|----------|--------------|-------|-------------|-------------------|---------------------|-------------------|
| PowerShell | 3 production files, 3 byte-identical bundle copies, 2 test suites | 34599 run, 128 in the two new suites | ✅ 34599 pass, 0 fail, 18 skipped | 97.07% lines | 97.07% lines | 94.44% (new file); 100% of changed lines in the two modified files |
| JSON | 1 manifest entry, 2 test fixtures | N/A | ✅ parse and contract tests pass | N/A | N/A | N/A |

Markdown also changed (the execution-environment brief, its generated and bundle copies, and feature records). No Python, TypeScript, C#, or Bash file changed.

### Coverage Evidence Checklist

- TypeScript baseline coverage artifact: N/A - out of scope
- TypeScript post-change coverage artifact: N/A - out of scope
- PowerShell baseline coverage artifact: evidence/baseline/pester-full.2026-12-31T18-17.md
- PowerShell post-change coverage artifact: evidence/qa-gates/pester-full.2026-12-31T20-40.md
- Per-language comparison summary: section 1.2.1 of this audit and evidence/qa-gates/coverage-comparison.2026-12-31T21-02.md

Evidence paths are relative to the feature folder.

---

## Executive Summary

The change lets the orchestrator SubagentStop hook allow a stop while a child agent of the stopping agent is running, and release a valid recorded halt after one block. It also closes an existing gap in which a `human_interaction` halt combined with a completion claim was released on the second stop.

The audit covers the full branch diff. No blocking finding was found. Format, lint, tests, and coverage pass on the merged tree, and every commit after those runs changes only the feature folder. Four non-blocking findings are listed in the code review. AC22 (CI green) is pending and is owned by S9.

Verdict: PASS.

**Policy documents evaluated:**
- ✅ general-code-change, general-unit-test, quality-tiers, tonality
- ✅ powershell
- N/A: python, typescript, csharp, ci-workflows (no file of these languages changed)

**Temporary artifacts cleanup:**
- ✅ The branch diff adds no temporary script.
- The reviewer's probe scripts are in the session scratch directory, outside the repository.

---

## Rejected Scope Narrowing

None. The delegation prompt asks for the full comparison from the merge base and contains no narrowing.

## Evidence Location Compliance

PASS. `validate_evidence_locations.py --root <worktree>` exited 0, and the branch diff has no path under `artifacts/`. No `EVIDENCE_LOCATION_OVERRIDE_REJECTED` record applies.

## Additional Policy Checks

| Requirement | Status | Evidence |
|---|---|---|
| Tier classification | ✅ PASS | `quality-tiers.yml` exists on the base branch and classifies `.claude/hooks` as T3. T3 needs no property, mutation, or golden test. |
| Coverage exclusions | ✅ PASS | The diff changes no coverage configuration. `vendored-coverage-exemptions.json` and `.push-down-manifest.json` are not involved. |
| Documentation surface check | N/A | `docs/documentation-estate/docs-profile.json` is absent on the branch head. |
| modified-workflow-needs-green-run | N/A | No path under `.github/workflows/`, `.github/actions/`, or `scripts/benchmarks/` changed. |
| Process-reduction ledger | ✅ PASS | No entry is needed. The plan states the decision. The change corrects a stop gate that evaluated completion when none was claimed, and defers the check instead of removing it. Comparable corrections (#1012, #1296) have no entry. `ProcessReductionChain.Ledger.Tests.ps1` passes. |
| Bundle and mirror parity | ✅ PASS | `cmp` run in this review: the three hooks and all four copies of the brief are byte-identical. |
| Secrets and private data | ✅ PASS | A pattern scan of the added lines found no credential and no host path. |

---

## 1. General Unit Test Policy Compliance

### 1.1 Core Principles

| Requirement | Status | Evidence |
|---|---|---|
| **Independence** | ✅ PASS | Each case builds its own envelope and checkpoint text. The suites pass alone and in the sharded full run. |
| **Isolation** | ✅ PASS | One suite covers child attribution; the other covers the stop decision. Each case names one row. |
| **Fast Execution** | ✅ PASS | The cases use in-memory seams. PH-16 runs the entry script once, in process. |
| **Determinism** | ✅ PASS | No clock, network, random input, or temporary file. Two committed fixtures are read. |
| **Readability & Maintainability** | ✅ PASS | Names state the row, the condition, and the result. Shared assertions are in two named helpers. |

### 1.2 Coverage and Scenarios

| Requirement | Status | Evidence |
|---|---|---|
| **Baseline Coverage Documented** | ✅ PASS | 97.07% lines (52015 of 53586), run 2026-12-31T18-04. evidence/baseline/pester-full.2026-12-31T18-17.md |
| **No Coverage Regression** | ✅ PASS | Repository 97.07% (52125 of 53697). Main hook 99.32% to 99.39%; routing sibling 96.43% to 97.73%. evidence/qa-gates/coverage-comparison.2026-12-31T21-02.md |
| **Changed Files Meet Thresholds** | ✅ PASS | 99.39%, 97.73%, and 94.44% against the 85% line threshold. The reviewer recomputed all three from `artifacts/pester/powershell-coverage.xml`. No branch threshold applies to PowerShell. |
| **New Code Coverage** | ✅ PASS | New file 34 of 36 lines, 94.44%. Changed executable lines of the two modified files: 37 of 37. |
| **Comprehensive Coverage** | ✅ PASS | All five new functions are tested. Not covered: lines 128 and 129 of the new file, the body of its outer `catch` (finding CR-1). |
| **Positive Flows** | ✅ PASS | RC-1, PH-1, PH-2, PH-7, PH-8, PH-16 |
| **Negative Flows** | ✅ PASS | RC-4 to RC-9, PH-3 to PH-6, PH-10, PH-12 |
| **Edge Cases** | ✅ PASS | One-element arrays, 128 and 129 characters, trailing newline, case differences, tilde path, duplicates |
| **Error Handling** | ✅ PASS | RC-2, RC-10, the throwing cases of PH-3 and PH-10, and the load-failure row in `hook-dependency-failure.Claude.Tests.ps1` |
| **Concurrency** | N/A | The hook runs once per stop in one process. |
| **State Transitions** | ✅ PASS | First and re-entered stops are asserted for each row of the decision table. |

### 1.2.1 Per-Language Coverage Comparison

- PowerShell: Baseline: 97.07% lines -> Post-change: 97.07% lines. Change: +0.005% lines (97.068% to 97.073%). New/changed-code coverage: 94.44% of the new file and 100% of changed lines in the two modified files. Disposition: PASS. Evidence: evidence/baseline/pester-full.2026-12-31T18-17.md, evidence/qa-gates/pester-full.2026-12-31T20-40.md, evidence/qa-gates/coverage-comparison.2026-12-31T21-02.md.

### 1.3 Test Structure and Diagnostics

| Requirement | Status | Evidence |
|---|---|---|
| **Clear Failure Messages** | ✅ PASS | `-Because` text on the multi-step assertions |
| **Arrange-Act-Assert Pattern** | ✅ PASS | Checkpoint or envelope, then the stop, then the assertions |
| **Document Intent** | ✅ PASS | Both file headers state scope, seams, and fixtures. |

### 1.4 External Dependencies and Environment

| Requirement | Status | Evidence |
|---|---|---|
| **Avoid External Dependencies** | ✅ PASS | No process, network, or database |
| **Use Mocks/Stubs** | ✅ PASS | File, worktree, transcript, and routing boundaries only. The default metadata reader (RC-12) and the default routing invoker (PH-6, PH-7, PH-10) also run. |
| **Environment Stability** | ✅ PASS | Paths come from `$PSScriptRoot`. PH-16 restores the console streams and `LASTEXITCODE` in `finally`. |

### 1.5 Policy Audit Requirement

| Requirement | Status | Evidence |
|---|---|---|
| **Pre-submission Review** | ✅ PASS | evidence/qa-gates/self-review.2026-12-31T21-03.md and this audit |

---

## 2. General Code Change Policy Compliance

### 2.1 Before Making Changes

| Requirement | Status | Evidence |
|---|---|---|
| **Clarify the objective** | ✅ PASS | issue.md and spec.md |
| **Read existing change plans** | ✅ PASS | research/research.2026-12-31T16-35.md |
| **Document the plan** | ✅ PASS | plan.2026-12-31T11-29.md |

### 2.2 Design Principles

| Requirement | Status | Evidence |
|---|---|---|
| **Simplicity first** | ✅ PASS | One lookup and two predicates. The existing re-entry policy performs the release. |
| **Reusability** | ✅ PASS | Reuses `Get-TranscriptPathFromEnvelope`, `Get-OrchestratorStateUnconditionalError`, and the existing note writer. The completion terms are restated from the entry hook, with a stated reason and a parity test (PH-15). |
| **Extensibility** | ✅ PASS | The metadata reader is an injectable parameter with a default. No existing signature changed. |
| **Separation of concerns** | ✅ PASS | The only new file read is in `Get-SubagentStopChildMetadataText`. |

### 2.3 Module & File Structure

| Requirement | Status | Evidence |
|---|---|---|
| **Cohesive modules** | ✅ PASS | Pause evidence is in the new sibling; checkpoint predicates are in the routing sibling. |
| **At or below the 800-line hard limit** | ✅ PASS | Logical lines: 131, 240, and 492 for the hooks; 257 and 479 for the suites. No file is at or above 700. `config/file-size-baseline.json` is unchanged. |
| **Public vs internal** | ✅ PASS | The functions are dot-sourced by the hook only. |
| **No circular dependencies** | ✅ PASS | The new file loads nothing. |

### 2.4 Naming, Docs, and Comments

| Requirement | Status | Evidence |
|---|---|---|
| **Descriptive names** | ✅ PASS | `Get-SubagentStopRunningChildId`, `Test-OrchestratorOutputRecordedHalt`, `Test-OrchestratorOutputCompletionClaim` |
| **Docs/docstrings** | ✅ PASS | Every new function has comment-based help. The hook header matches the code. |
| **Comment why, not what** | ✅ PASS | Comments explain the direct array read, the held halt decision, and the skipped feature-folder probe. |

### 2.5 After Making Changes - Toolchain Execution

| Requirement | Status | Evidence |
|---|---|---|
| **1. Formatting** | ✅ PASS | `Invoke-PoshQCFormat`: 1141 files, 0 rewritten. evidence/qa-gates/powershell-static.2026-12-31T20-09.md |
| **2. Linting** | ✅ PASS | `Invoke-PoshQCAnalyze`: 0 findings. evidence/qa-gates/powershell-static.2026-12-31T20-09.md |
| **3. Type checking** | N/A | PowerShell has no type checker, and no typed language changed. |
| **Contract checks** | ✅ PASS | `Invoke-HarnessGeneration.ps1 -Check`: no drift. pytest contract selection 2341 passed; Jest selections 1255 passed. evidence/qa-gates/pytest-contracts.2026-12-31T21-02.md, evidence/qa-gates/jest-contracts.2026-12-31T21-02.md |
| **4. Testing** | ✅ PASS | Full Pester suite: 34599 passed, 0 failed. evidence/qa-gates/pester-full.2026-12-31T20-40.md |
| **Full toolchain loop** | ✅ PASS | One pass on the merged tree with no restart. Every later commit changes only the feature folder (`git diff --name-only 9216062b9..HEAD`). |
| **Explicit reporting** | ✅ PASS | One artifact per gate, with command and exit code |

### 2.6 Summarize and Document

| Requirement | Status | Evidence |
|---|---|---|
| **Summarize changes** | ✅ PASS | Each commit message references #1333. |
| **Design choices explained** | ✅ PASS | spec.md `## Proposed Fix` |
| **Update supporting documents** | ✅ PASS | The execution-environment brief (four copies) and the hook header |
| **Provide next steps** | ✅ PASS | spec.md `## Rollout & Follow-up` |

---

## 3. Language-Specific Code Change Policy Compliance

### Section 3B: PowerShell Code Change Policy Compliance

| Requirement | Status | Evidence |
|---|---|---|
| **Formatting and linting** | ✅ PASS | evidence/qa-gates/powershell-static.2026-12-31T20-09.md |
| **Fix all findings** | ✅ PASS | None were reported. |
| **PowerShell version** | ✅ PASS | The repository rule requires PowerShell 7 or later; the new file states it. |
| **Advanced functions** | ✅ PASS | `CmdletBinding` and `OutputType` on every new function |
| **Parameter validation** | ✅ PASS | Mandatory where required; `AllowNull` where a null value is valid input |
| **Avoid global state** | ✅ PASS | No new script-scope state |
| **Error handling** | ✅ PASS | Two broad catches return the restrictive result and write a debug record, as the spec requires. A failed load blocks and names the file. |
| **Approved verbs** | ✅ PASS | `Get` and `Test` |
| **Toolchain steps** | ✅ PASS | Format, analyze, and test passed in one pass. |

### Section 3D: JSON Configuration Policy Compliance

| Requirement | Status | Evidence |
|---|---|---|
| **Strict JSON and order** | ✅ PASS | `core.json` parses, and the new entry keeps the alphabetical order. The manifest completeness tests pass. |
| **Schema** | N/A | No schema governs the manifest or the fixtures. |

---

## 4. Language-Specific Unit Test Policy Compliance

### Section 4B: PowerShell Unit Test Policy Compliance

| Requirement | Status | Evidence |
|---|---|---|
| **Use Pester through PoshQC** | ✅ PASS | Every recorded run used the launcher and `Invoke-PoshQCParallelTest`. |
| **Test Behavior Over Implementation** | ✅ PASS | Assertions are on returned ids, decisions, messages, and notes. PH-9 and PH-17 inspect source text, for AC10 and AC19. |
| **Mocking Used Sparingly** | ✅ PASS | See section 1.4. |
| **Organization and file naming** | ✅ PASS | Both suites are in `tests/scripts/claude-hooks/`, beside the existing suites of this hook, and end in `.Tests.ps1`. |
| **Describe/Context/It Structure** | ✅ PASS | Grouped by pause, false completion, recorded halt, coordinator types, and hook text |
| **Removed or changed tests** | ✅ PASS | None. The diff under `tests/` adds two suites and two fixtures and edits no existing file. |

---

## 5. Test Coverage Detail

| File | Tests | Lines covered | Uncovered lines | Verdict |
|---|---|---|---|---|
| `.claude/hooks/subagentstop-running-child.ps1` (new) | 63 cases | 34 of 36, 94.44% | 128, 129 | PASS |
| `.claude/hooks/validate-orchestrator-output-routing.ps1` | PH-6 to PH-15, existing suites | 43 of 44, 97.73% | 195 (uncovered at baseline) | PASS |
| `.claude/hooks/validate-orchestrator-output.ps1` | 65 cases, existing suites | 163 of 164, 99.39% | 189 (uncovered at baseline) | PASS |

---

## 6. Test Execution Metrics

| Metric | Value | Status |
|---|---|---|
| Total Tests | 34599 run, 18 skipped, 4 not run | ✅ |
| Tests Failed | 0 | ✅ |
| Execution Time | 1124.25 s wall clock, with other suites running on the machine | ✅ |
| New suites | 63 and 65 cases, 0 failures (read from `pester-junit.xml`) | ✅ |
| Existing `validate-orchestrator-output*` suites | 355 passed, files unedited | ✅ |
| Line Coverage | 97.07% | ✅ |

Reviewer probes, run on the reviewed head:

- Entry script in a real process, with stdin input. An attributed running child gives exit 0 and the paused note. A child of another parent and a shell-only entry each give exit 2 and the full-check message.
- `Test-OrchestratorOutputRecordedHalt` on the live checkpoint of this run. The result is true for `awaiting_ci`, for `step9_status: blocked_ci_loop_limit`, and for `step8_status: not-applicable`. It is false for `blocked_reason: none` and for `step8_status: completed`.

---

## 7. Code Quality Checks

| Check | Command | Result | Status |
|---|---|---|---|
| Invoke-Formatter | `Invoke-PoshQCFormat -Root .` | 0 of 1141 files rewritten | ✅ |
| PSScriptAnalyzer | `Invoke-PoshQCAnalyze -Root .` | 0 findings | ✅ |
| Pester Tests | launcher `pester` suite | 34599 passed, 0 failed | ✅ |
| Leak scan | `Invoke-PoshQCLeakScan -Root .` | 0 failures | ✅ |
| Generator check | `Invoke-HarnessGeneration.ps1 -Check` | no drift | ✅ |

---

## CI Cross-check

CI is running on the reviewed head. The outcomes below are claims from local evidence, for comparison at the join.

| Check | Claimed outcome | Claimed figure | Head | Source |
|---|---|---|---|---|
| poshqc / PowerShell QC static | pass | 0 findings, 0 files rewritten | 799733f5c9fc3021d298b5c97d30661dfb0664f5 | evidence/qa-gates/powershell-static.2026-12-31T20-09.md |
| poshqc / PowerShell QC | pass | 34599 passed, 97.07% lines | 799733f5c9fc3021d298b5c97d30661dfb0664f5 | evidence/qa-gates/pester-full.2026-12-31T20-40.md |
| poshqc / PowerShell hook suites (Linux) | pass | 0 failures | 799733f5c9fc3021d298b5c97d30661dfb0664f5 | evidence/qa-gates/pester-full.2026-12-31T20-40.md |
| quality-checks7 / Code Quality & Tests (3.13) | pass | No local total: no Python file changed. 2341 selected tests passed; CI `Enforce Python coverage thresholds` governs the total | 799733f5c9fc3021d298b5c97d30661dfb0664f5 | evidence/qa-gates/pytest-contracts.2026-12-31T21-02.md |
| drm-harness-extension-tests / drm-harness Extension Tests (ubuntu-latest) | pass | 1253 selected tests passed | 799733f5c9fc3021d298b5c97d30661dfb0664f5 | evidence/qa-gates/jest-contracts.2026-12-31T21-02.md |

Observed at 2026-12-31T21-12 with `gh pr checks 1343`: the extension test jobs, root TypeScript jobs, `quality-checks7 / Python 3.13 static`, and `CI full run` pass. The PowerShell jobs, the Python test and coverage jobs, and shell coverage are pending. No check has failed.

---

## 8. Gaps and Exceptions

### Identified Gaps

No policy requirement is unmet. Open item: AC22 (CI green on the pull request head) is pending. The merge requires both this review and CI, so S9 and the join own it.

### Approved Exceptions

None needed.

### Process note

From 2026-12-31T18-36 the suites ran with `XDG_STATE_HOME` set inside the worktree, which made the test-suite lock per worktree. The phase-gate evidence attributes this to owner directive OD-2 and discloses it. It affects run duration, not results. This review ran no suite.

### Removed/Skipped Tests

None.

---

## 9. Summary of Changes

The stop hook allows a stop as a pause when payload and metadata evidence show a running child, releases a valid recorded halt after one block, and blocks a `human_interaction` halt that also claims completion. The execution-environment brief states the rules.

---

## 10. Compliance Verdict

### Overall Status: ✅ FULLY COMPLIANT

| Policy | Status |
|---|---|
| General Code Change Policy (Section 2) | ✅ |
| PowerShell and JSON code policy (Section 3) | ✅ |
| General Unit Test Policy (Section 1) | ✅ |
| PowerShell unit test policy (Section 4) | ✅ |
| Coverage: PowerShell repository, new file, modified files | ✅ PASS, PASS, PASS |

### Recommendation

**Ready for merge once CI passes on the pull request head.** No remediation is required.

---

## Appendix A: Test Inventory

- `subagentstop-running-child.Tests.ps1`: RC-1 to RC-13 (62 cases) and one isolation probe
- `validate-orchestrator-output.PauseAndHalt.Tests.ps1`: PH-1 to PH-18 (64 cases) and one isolation probe
- `hook-dependency-failure.Claude.Tests.ps1`: load-failure row for the new sibling
- Fail-before evidence: evidence/regression-testing/fail-before-running-child.2026-12-31T18-41.md and evidence/regression-testing/fail-before-pause-and-halt.2026-12-31T18-49.md

---

## Appendix B: Toolchain Commands Reference

```powershell
# Read from evidence, not re-run
Invoke-PoshQCFormat -Root .
Invoke-PoshQCAnalyze -Root .
Invoke-PoshQCLeakScan -Root .
scripts/harness-generation/Invoke-HarnessGeneration.ps1 -Check
sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester
```

```bash
# Run by the reviewer
git diff 9aec8aca0..HEAD
cmp <hook or brief> <bundle copy>
python3 scripts/dev_tools/validate_evidence_locations.py --root <worktree>
pwsh -NoProfile -File .claude/hooks/validate-orchestrator-output.ps1 < <synthetic envelope>
gh pr checks 1343
```

---

**Audit Completed By:** feature-review
**Audit Date:** 2026-12-31
**Policy Version:** Current (as of audit date)
