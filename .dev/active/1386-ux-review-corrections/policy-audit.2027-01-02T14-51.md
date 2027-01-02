# Policy Compliance Audit: UX review corrections (Issue #1386)

---

**Audit Date:** 2027-01-02 (UTC)
**Code Under Test:** merge base `6d4355ccad512488bfb8745d783ce4eb06350b5b` of `origin/epic/ux-gated-workflow-integration` and reviewed head `5c8864b7c5630b76feba76a1de7b6fa3bb082a24`; the full branch diff (98 files), summarized in section 9

**Coverage Metrics by Language:**

| Language | Files Changed | Tests | Test Result | Baseline Coverage | Post-Change Coverage | New Code Coverage |
|---|---|---|---|---|---|---|
| PowerShell | 23 files (6 production files with 7 bundle copies, and 10 test files) | 46138 tests | 0 failures, 0 errors, 13 skipped | 97.34% lines | 97.34% lines | 100.00% lines |

Python, TypeScript, C#, and Bash have no changed files on the branch. The other changed files are Markdown. The full Python and TypeScript suites were run as regression checks (section 6).

### Coverage Evidence Checklist

- TypeScript baseline coverage artifact: N/A - no TypeScript file changed
- TypeScript post-change coverage artifact: N/A - no TypeScript file changed; regression run in `.dev/active/1386-ux-review-corrections/evidence/qa-gates/final-qc-jest-extension.2027-01-02T14-45.md`
- PowerShell baseline coverage artifact: `.dev/active/1386-ux-review-corrections/evidence/baseline/pester.2027-01-02T13-11.md`
- PowerShell post-change coverage artifact: `.dev/active/1386-ux-review-corrections/evidence/qa-gates/final-qc-pester.2027-01-02T14-45.md`
- Per-language comparison summary: section 1.2.1

---

## Executive Summary

This is the review after remediation cycle 1. It covers the whole branch diff. The branch corrects five gaps of the UX workflow: the Codex attestation recorder reads `ux-state.json`; the write boundary admits a hidden target once G1 to G4 are approved; a hidden target that is tied to the receipt store is refused in every state; and the skills, the runbook, and the user guide state the related rules.

The finding F1 of the first review is closed on both runtimes. A hidden target of a call whose working directory is the store, a folder below it, or its parent folder is now refused as a store write in every tested state. The comparison of the head with the first reviewed head found no changed result outside those folders.

No blocking finding remains. One Minor finding stays open in the texts of #1327 (F3); this run has no confirmation for that edit. F2 and F4 of the first review are closed.

The reviewer parsed the coverage and JUnit files of the final run. The reviewer also ran 74 command texts from 18 working directories in 6 run states, in memory, against the merge base, the first reviewed head, and the head, on both runtimes. No test suite was run, as the caller instructed. The commits after the head of the final runs change only files under `.dev/`.

**Policy documents evaluated:**
- PASS `.claude/rules/general-code-change.md`
- PASS `.claude/rules/general-unit-test.md`
- PASS `.claude/rules/quality-tiers.md`
- PASS `.claude/rules/tonality.md`

**Language-specific policies evaluated:**
- PASS `.claude/rules/powershell.md`
- N/A Python, TypeScript, C#, Bash, and GitHub Actions: no changed files

**Temporary artifacts cleanup:**
- PASS No temporary script is committed on the branch.

---

## Rejected Scope Narrowing

None. The caller requested the whole branch diff. The instruction to run no test suite limits the method and not the scope; current coverage artifacts exist.

## Evidence Location Compliance

PASS. The branch diff lists no path under `artifacts/`. `validate_evidence_locations.py --root <worktree>` exited 0.

---

## 1. General Unit Test Policy Compliance

### 1.1 Core Principles

| Requirement | Status | Evidence |
|---|---|---|
| **Independence** | PASS | Each test builds its own in-memory state. |
| **Isolation** | PASS | The name rule, the working-directory rule, the policy switch, the entry decision, and the recorder have separate tests. |
| **Fast Execution** | PASS | The gate union of cycle 1 has 37 files; the self-review records less than three minutes. |
| **Determinism** | PASS | State, profile, worktree list, temporary root, head, and clock are injected. |
| **Readability & Maintainability** | PASS | Case names state the form, the place, and the state. |

### 1.2 Coverage and Scenarios

| Requirement | Status | Evidence |
|---|---|---|
| **Baseline Coverage Documented** | PASS | `pester.2027-01-02T13-11.md` and, for the cycle, `reused-baseline.2027-01-02T14-16.md`. |
| **No Coverage Regression** | PASS | 1617 uncovered lines before and after; no changed file drops. |
| **Changed Files Meet Thresholds** | PASS | Read from the report: recorder 201 of 216 (93.06%), policy 173 of 173 in both trees, Claude entry 160 of 166 (96.39%), Codex entry 162 of 171 (94.74%), adapter 102 of 102. |
| **New Code Coverage** | PASS | None of the uncovered lines in the report is an added line; cycle 1 added 12 executable lines per entry file. |
| **Positive Flows** | PASS | AC-1 valid receipt; AC-2 four commands on both runtimes. |
| **Negative Flows** | PASS | Wrong agent, profile, and model; each gate in each status that is not approved. |
| **Edge Cases** | PASS | Split names, escapes, near misses, separators, `.` and `..` segments, a missing and a blank working directory, and an empty store root. |
| **Error Handling** | PASS | Unreadable and malformed state and profile; exception of the gate evaluation; error path. |
| **Concurrency** | N/A | One call, no shared state. |
| **State Transitions** | PASS | Each gate is varied while the other three are approved. |

### 1.2.1 Per-Language Coverage Comparison

- PowerShell: Baseline: 97.34% lines -> Post-change: 97.34% lines. Change: +0.00% lines. New/changed-code coverage: 100.00%. Disposition: PASS. Evidence: `.dev/active/1386-ux-review-corrections/evidence/qa-gates/coverage-and-scope.2027-01-02T14-45.md`.

Pester measures no branch coverage, so no branch figure applies. The reviewer read the same total from the report: 59262 of 60879 lines. The bundle copies are outside the coverage scope of the repository configuration; they are byte-identical to the measured files.

### 1.3 Test Structure and Diagnostics

| Requirement | Status | Evidence |
|---|---|---|
| **Clear Failure Messages** | PASS | Decision rows assert the reason text or use `-Because`. |
| **Arrange-Act-Assert Pattern** | PASS | Separated by blank lines. |
| **Document Intent** | PASS | Each new file has a help block. |

### 1.4 External Dependencies and Environment

| Requirement | Status | Evidence |
|---|---|---|
| **Avoid External Dependencies** | PASS | No process, network call, or temporary file. |
| **Use Mocks/Stubs** | PASS | Only at the seams; the decision code is real. |
| **Environment Stability** | PASS | User profile and temporary root are fixture values. |

### 1.5 Policy Audit Requirement

| Requirement | Status | Evidence |
|---|---|---|
| **Pre-submission Review** | PASS | `evidence/qa-gates/self-review.2027-01-02T14-45.md` and this document. |

---

## 2. General Code Change Policy Compliance

### 2.1 Before Making Changes

| Requirement | Status | Evidence |
|---|---|---|
| **Clarify the objective** | PASS | `spec.md` and `issue.md`. |
| **Read existing change plans** | PASS | Research file with the addendum D1 to D9, and the first review. |
| **Document the plan** | PASS | `plan.2027-01-02T07-21.md` and `remediation-plan.2027-01-02T14-08.md`; no task is open. |

### 2.2 Design Principles

| Requirement | Status | Evidence |
|---|---|---|
| **Simplicity first** | PASS | One list entry, one switch, two pure functions, one added target. |
| **Reusability** | PASS | The working-directory rule uses the existing path function and deny path. |
| **Extensibility** | PASS | The switch is false by default, which keeps the refusal. |
| **Separation of concerns** | PASS | Entry files read state; the policy file decides. |

### 2.3 Module & File Structure

| Requirement | Status | Evidence |
|---|---|---|
| **Cohesive modules** | PASS | The rules stand beside the existing operand rule. |
| **At or below the 800-line hard limit** | PASS | Logical lines: largest production file 482, largest test file 519. No file reaches 700. |
| **Public vs internal** | PASS | No exported name or reason code changed. |
| **No circular dependencies** | PASS | No import was added. |

### 2.4 Naming, Docs, and Comments

| Requirement | Status | Evidence |
|---|---|---|
| **Descriptive names** | PASS | `EveryGateApproved`, `Test-UxWriteBoundaryEntryStoreNamed`, `Test-UxWriteBoundaryEntryStoreCwd`. |
| **Docs/docstrings** | PASS | The help states both store rules, the full accepted cost, and the limits. |
| **Comment why, not what** | PASS | The comment at the store condition states both reasons and the issue. |

### 2.5 After Making Changes - Toolchain Execution

| Requirement | Status | Evidence |
|---|---|---|
| **1. Formatting** | PASS | `final-qc-static-powershell.2027-01-02T14-45.md`: 0 of 7 files of the cycle differ. The other files are unchanged since `final-qc-static-powershell.2027-01-02T13-49.md`: 0 of 23. |
| **2. Linting** | PASS | Same artifacts: direct `Invoke-ScriptAnalyzer`, 0 findings. |
| **3. Type checking** | N/A | PowerShell only. |
| **4. Testing** | PASS | Three full suites, 0 failures. |
| **Full toolchain loop** | PASS | One clean pass at `32fc29bd21a14e857334c73527b510d04be50983`; the later commit changes only files under `.dev/`. |
| **Explicit reporting** | PASS | Each gate has an artifact with command and exit code. |

### 2.6 Summarize and Document

| Requirement | Status | Evidence |
|---|---|---|
| **Summarize changes** | PASS | Commits carry the issue scope. |
| **Design choices explained** | PASS | `## Decisions` of the specification. |
| **Update supporting documents** | PASS | User guide, skills, runbook, help, and the specification of #1327 are updated. Two sentences in #1327 stay open and are recorded (F3). |
| **Provide next steps** | PASS | `open-items-1327.2027-01-02T14-32.md` and the note to #1385 in the plan. |

### 2.7 Repository-Specific Review Rules

| Requirement | Status | Evidence |
|---|---|---|
| **Mirror parity** | PASS | Blob identifiers of all copies compared: policy 4 of 4, adapter and runbook 3 of 3, each entry file and the recorder 2 of 2, each skill equal to its copies. |
| **Harness generation** | PASS | `Invoke-HarnessGeneration.ps1 -Check` run by the reviewer: no drift. |
| **modified-workflow-needs-green-run** | N/A | No path under `.github/` changed. |
| **Process-reduction ledger** | N/A | No evidence, task, gate, or review step is reduced. |
| **Documentation surface check** | N/A | `docs/documentation-estate/docs-profile.json` does not exist at the head. |
| **Coverage exclusions** | PASS | No exclusion entry and no push-down manifest changed. |
| **File-size baseline** | PASS | `config/file-size-baseline.json` is unchanged. |
| **Tier classification** | PASS | No project is added. |
| **Dependencies** | PASS | No package or lock file changed. |
| **Requirement Test Inventory** | PASS | Each named test of both plans exists in the sources, and the four NO-TEST rows (R-003 and R-016 of the plan, R-011 and R-012 of the remediation plan) name records that hold the statements. |
| **AC-36 of #1327** | PASS with one open wording item | The text has the exception, the date, #1386, and the confirmation. Its store sentence now holds within the stated limits. It does not name the unreadable profile (F3). |
| **Windows behavior** | PASS by reading, pending CI | Backslashes and drive letters are covered by text rows. No Windows host was available. |

---

## 3. Language-Specific Code Change Policy Compliance

### Section 3B: PowerShell Code Change Policy Compliance

| Requirement | Status | Evidence |
|---|---|---|
| **Formatting with Invoke-Formatter** | PASS | 0 files differ. |
| **Linting with PSScriptAnalyzer** | PASS | 0 findings; one suppression in a test fixture carries a justification. |
| **Advanced functions** | PASS | `[CmdletBinding()]` and `[OutputType()]` present. |
| **Error handling** | PASS | An exception leads to a refusal with the switch given as false. |
| **Approved verbs** | PASS | `Test-`. |

---

## 4. Language-Specific Unit Test Policy Compliance

### Section 4B: PowerShell Unit Test Policy Compliance

| Requirement | Status | Evidence |
|---|---|---|
| **Use Pester v6.x** | PASS | `Describe`, `It -ForEach`, `BeforeDiscovery`. |
| **Use PoshQC Configuration** | PASS | All recorded runs used the launcher. |
| **Test Behavior Over Implementation** | PASS | Decisions and codes are asserted. One test asserts the passed switch, as R-022 requires. |
| **File Naming** | PASS | `*.Tests.ps1` under the mirrored `tests/` tree. |
| **Assertions not weakened** | PASS | Cycle 1 changed only parameter lists and call lines of two fixture helpers, with defaults that keep the present rows. The earlier scope change to `preview` keeps the expected codes. |

---

## 5. Test Coverage Detail

### Changed behavior

| Test Name | Scenario Type | Status |
|---|---|---|
| `enforce-ux-write-boundary.ApprovedGates.Tests.ps1`, Claude (214) and Codex (211) | Hook decisions | PASS |
| `ux-write-boundary-policy.Tests.ps1` (132) | Policy | PASS |
| `record-subagent-routing-attestation.UxState.Tests.ps1` (9) | Attestation | PASS |
| `Invoke-UxPenpotAdapter.InputFileForm.Tests.ps1` (17) | Joint gate and adapter | PASS |
| `ux-review-corrections-text-contract.Tests.ps1` (164) | Text contract | PASS |

**Coverage:** 100.00% of added lines.

**Not covered:** no added line.

---

## 6. Test Execution Metrics

| Metric | Value | Status |
|---|---|---|
| Final full Pester run | 46138 tests, 0 failures, 0 errors, 13 skipped | PASS |
| Final full pytest run | 18129 passed, 0 failed, 7 skipped | PASS |
| Final full Jest run | 7940 passed, 0 failed, 1 skipped | PASS |

---

## 7. Code Quality Checks

| Check | Command | Result | Status |
|---|---|---|---|
| PowerShell format and analyzer | `Invoke-Formatter`, `Invoke-ScriptAnalyzer` | 0 findings | PASS |
| Leak scan | `Invoke-PoshQCLeakScan` | 0 failures | PASS |
| Generator | `Invoke-HarnessGeneration.ps1 -Check` | no drift | PASS |
| Whitespace | `git diff --check` | no finding | PASS |

---

## CI Cross-check

This epic child runs with `child_ci: integration_only` in fast mode. It has no pull request and no child CI run, so each row names the committed local evidence. CI runs on the integration pull request and is pending there. The Python and TypeScript coverage figures come from the earlier final run, because no file of these languages changed after it.

| Check | Claimed outcome | Claimed figure | Head | Source |
|---|---|---|---|---|
| poshqc / PowerShell QC static | pass | 0 findings | 5c8864b7c5630b76feba76a1de7b6fa3bb082a24 | final-qc-static-powershell.2027-01-02T14-45.md |
| poshqc / PowerShell QC | pass | 97.34% line; 0 failures | 5c8864b7c5630b76feba76a1de7b6fa3bb082a24 | final-qc-pester.2027-01-02T14-45.md |
| quality-checks7 / Code Quality & Tests (3.13), step Enforce Python coverage thresholds | pass | 98.04% line, 95.60% branch; 0 failures | 5c8864b7c5630b76feba76a1de7b6fa3bb082a24 | final-qc-pytest.2027-01-02T14-00.md; result repeated in final-qc-pytest.2027-01-02T14-45.md |
| drm-harness extension tests | pass | 97.79% line, 95.41% branch; 0 failures | 5c8864b7c5630b76feba76a1de7b6fa3bb082a24 | final-qc-jest-extension.2027-01-02T14-01.md; result repeated in final-qc-jest-extension.2027-01-02T14-45.md |

---

## 8. Gaps and Exceptions

### Identified Gaps
- F3 (Minor) and F5 to F7 (Info) of the code review. None is blocking.
- CI, the Windows jobs, and the integration lane are pending on the integration pull request.
- No live Codex agent start, no live Penpot check, and no `.gitattributes` effect was tested.

### Approved Exceptions
- The exception to AC-36 of #1327 and the accepted cost, as `## Decisions` states them. `ac36-change.2027-01-02T14-04.md` records a relayed confirmation of the repository owner; the reviewer did not see the original message.

### Removed/Skipped Tests
**None.**

---

## 9. Summary of Changes

- Codex recorder: fourth state file, read first, so the three existing files keep precedence.
- Write boundary: `EveryGateApproved` in the policy, the store-name rule and the working-directory rule in both entry files, and help texts.
- Texts: Penpot input-file form, Codex profile rule, user guide with a destination setup section.
- Specification of #1327: AC-36 and four dependent statements.
- Five new test files and five changed ones.

---

## 10. Compliance Verdict

### Overall Status: PASS

Coverage verdict: PowerShell PASS. No blocking finding.

### Policy-by-Policy Summary

- PASS General code change policy
- PASS General unit test policy
- PASS Language-specific policies

### Recommendation

**Ready to merge into the integration branch.** The epic parent decides F3. The integration pull request evaluates CI.

---

## Appendix A: Test Inventory

The inventories of both plans were checked by script: each named test exists, and the suites passed in the JUnit file of the final run.

---

## Appendix B: Toolchain Commands Reference

```bash
# Scope
git -C <worktree> diff --stat 6d4355ccad512488bfb8745d783ce4eb06350b5b..HEAD
# Evidence locations
PYTHONPATH=<worktree> python3 -B <worktree>/scripts/dev_tools/validate_evidence_locations.py --root <worktree>
# Generator
pwsh -NoProfile -File <worktree>/scripts/harness-generation/Invoke-HarnessGeneration.ps1 -Check
# Probes, in memory; no command text is run and no receipt is read
pwsh -NoProfile -File <scratch>/issue-1386-r2-probe.ps1 -Root <worktree or export> -Runtime <claude or codex> -OutFile <scratch file>
# Read from executor evidence, not re-run: format, analyzer, leak scan, the three full suites
```

### Probes

74 command texts, 18 working directories, and 6 run states (no run, no gate approved, four gates approved, and G2 `stale`, `reopened`, or `revoked`) give 7992 decisions per runtime and version. STORE is `UX_BOUNDARY_RECEIPT_STORE_WRITE`, HIDDEN is `UX_BOUNDARY_TARGET_NOT_DERIVABLE`, and none is no refusal.

| Comparison | Result |
|---|---|
| Claude and Codex, for the merge base, the first reviewed head, and the head | 0 differences |
| First reviewed head and head, working directory outside the parent folder of the store | 0 changed results |
| First reviewed head and head, working directory in the parent folder or below it | Every changed result is a change to STORE, from none or the context text (no run or four gates approved) or from HIDDEN (other states) |
| Merge base refused and head admits, working directory in the parent folder or below it | None, in every state |
| The nine rows of F1 | STORE in every state, on both runtimes |
| Other write forms in the store: `mv *`, `sed -i` on a glob, `tee "$F"`, `sudo rm *`, a subshell, `cd .. && rm -rf *`, a heredoc to `"$F"`, `npm test > "$LOG"` | STORE |
| Reading and ordinary texts in the store: `cat $F`, `ls *`, `cat "$F" 2>/dev/null`, `git status`, `npm test` | Unchanged against the merge base |
| A folder of another letter case | Admitted with four gates approved; this is a stated limit |
| Four commands of AC-2 from a worktree | Not refused with four gates approved; HIDDEN in the other run states |

---

**Audit Completed By:** feature-review
**Audit Date:** 2027-01-02
**Policy Version:** Current (as of audit date)
