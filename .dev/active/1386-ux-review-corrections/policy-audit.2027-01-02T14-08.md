# Policy Compliance Audit: UX review corrections (Issue #1386)

---

**Audit Date:** 2027-01-02 (UTC)
**Code Under Test:** merge base `6d4355ccad512488bfb8745d783ce4eb06350b5b` of `origin/epic/ux-gated-workflow-integration` and reviewed head `684f735a581b886768747c730aebb1f325c8fe35`; the full branch diff (78 files), summarized in section 9

**Coverage Metrics by Language:**

| Language | Files Changed | Tests | Test Result | Baseline Coverage | Post-Change Coverage | New Code Coverage |
|---|---|---|---|---|---|---|
| PowerShell | 23 files (6 production files with 7 bundle copies, and 10 test files) | 45933 tests | 0 failures, 0 errors, 13 skipped | 97.34% lines | 97.34% lines | 100.00% lines |

Python, TypeScript, C#, and Bash have no changed files on the branch. The other changed files are Markdown. The full Python and TypeScript suites were run as regression checks (section 6).

### Coverage Evidence Checklist

- TypeScript baseline coverage artifact: N/A - no TypeScript file changed
- TypeScript post-change coverage artifact: N/A - no TypeScript file changed; regression run in `.dev/active/1386-ux-review-corrections/evidence/qa-gates/final-qc-jest-extension.2027-01-02T14-01.md`
- PowerShell baseline coverage artifact: `.dev/active/1386-ux-review-corrections/evidence/baseline/pester.2027-01-02T13-11.md`
- PowerShell post-change coverage artifact: `.dev/active/1386-ux-review-corrections/evidence/qa-gates/final-qc-pester.2027-01-02T13-57.md`
- Per-language comparison summary: section 1.2.1

---

## Executive Summary

The branch corrects five gaps of the UX workflow: the Codex attestation recorder reads `ux-state.json`; the write boundary admits a hidden target once G1 to G4 are approved; a text with such a target that names the receipt store folder is refused in every state; and the skills, the runbook, and the user guide state the related rules.

One blocking finding remains (F1). The store rule reads the command text and does not read the working directory of the call. When that directory is the store or its parent folder, `rm -rf *` and `rm $F` are admitted with four gates approved. The merge base refused both. The form is not among the limits that the specification, the help, and the user guide state, so AC-4 is PARTIAL.

The reviewer parsed the coverage and JUnit files of the final runs and ran 67 command texts in memory against the merge base and the head of the Claude hook and the head of the Codex hook. No test suite was run, as the caller instructed. The commits after the head of the final Pester run change only records.

**Policy documents evaluated:**
- PARTIAL `.claude/rules/general-code-change.md` (F1)
- PARTIAL `.claude/rules/general-unit-test.md` (F1 has no test)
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
| **Isolation** | PASS | The name rule, the policy switch, the entry decision, and the recorder have separate tests. |
| **Fast Execution** | PASS | Phase-gate union of 70 files in 118 seconds. |
| **Determinism** | PASS | State, profile, worktree list, temporary root, head, and clock are injected. |
| **Readability & Maintainability** | PASS | Case names state the form and the state. |

### 1.2 Coverage and Scenarios

| Requirement | Status | Evidence |
|---|---|---|
| **Baseline Coverage Documented** | PASS | `pester.2027-01-02T13-11.md`. |
| **No Coverage Regression** | PASS | 1617 uncovered lines before and after; no changed file drops. |
| **Changed Files Meet Thresholds** | PASS | Read from the report: recorder 201 of 216 (93.06%), policy 173 of 173 in both trees, Claude entry 150 of 156 (96.15%), Codex entry 152 of 161 (94.41%), adapter 102 of 102. |
| **New Code Coverage** | PASS | 33 of 33 added executable lines. None of the uncovered lines in the report is an added line. |
| **Positive Flows** | PASS | AC-1 valid receipt; AC-2 four commands on both runtimes. |
| **Negative Flows** | PASS | Wrong agent, profile, and model; each gate in each status that is not approved. |
| **Edge Cases** | PARTIAL | Split names, escapes, near misses, and an empty store root are covered. A working directory in the store is not covered (F1). |
| **Error Handling** | PASS | Unreadable and malformed state and profile; exception of the gate evaluation; error path. |
| **Concurrency** | N/A | One call, no shared state. |
| **State Transitions** | PASS | Each gate is varied while the other three are approved. |

### 1.2.1 Per-Language Coverage Comparison

- PowerShell: Baseline: 97.34% lines -> Post-change: 97.34% lines. Change: +0.00% lines. New/changed-code coverage: 100.00%. Disposition: PASS. Evidence: `.dev/active/1386-ux-review-corrections/evidence/qa-gates/coverage-and-ac.2027-01-02T14-01.md`.

Pester measures no branch coverage, so no branch figure applies. The reviewer read the same total from the report: 59242 of 60859 lines. The bundle copies are outside the coverage scope of the repository configuration; they are byte-identical to the measured files.

### 1.3 Test Structure and Diagnostics

| Requirement | Status | Evidence |
|---|---|---|
| **Clear Failure Messages** | PASS | Gate rows pass the decision reason with `-Because`. |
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
| **Pre-submission Review** | PASS | `evidence/qa-gates/self-review.2027-01-02T14-01.md` and this document. |

---

## 2. General Code Change Policy Compliance

### 2.1 Before Making Changes

| Requirement | Status | Evidence |
|---|---|---|
| **Clarify the objective** | PASS | `spec.md` and `issue.md`. |
| **Read existing change plans** | PASS | Research file with the orchestrator addendum D1 to D9. |
| **Document the plan** | PASS | `plan.2027-01-02T07-21.md`; no task is open. |

### 2.2 Design Principles

| Requirement | Status | Evidence |
|---|---|---|
| **Simplicity first** | PASS | One list entry, one switch, one pure function, one added target. |
| **Reusability** | PASS | The store rule uses the existing class test and deny path. |
| **Extensibility** | PASS | The switch is false by default, which keeps the refusal. |
| **Separation of concerns** | PASS | Entry files read state; the policy file decides. |

### 2.3 Module & File Structure

| Requirement | Status | Evidence |
|---|---|---|
| **Cohesive modules** | PASS | The rule stands beside the existing operand rule. |
| **At or below the 800-line hard limit** | PASS | Logical lines: largest production file 482, largest test file 519. No file reaches 700. |
| **Public vs internal** | PASS | No exported name or reason code changed. |
| **No circular dependencies** | PASS | No import was added. |

### 2.4 Naming, Docs, and Comments

| Requirement | Status | Evidence |
|---|---|---|
| **Descriptive names** | PASS | `EveryGateApproved`, `Test-UxWriteBoundaryEntryStoreNamed`. |
| **Docs/docstrings** | PARTIAL | The help states the rule, cost, and limits, but not the working directory form (F1) and not a folder name that is partly in an expansion (F2). |
| **Comment why, not what** | PASS | Two comments state a reason and the issue. |

### 2.5 After Making Changes - Toolchain Execution

| Requirement | Status | Evidence |
|---|---|---|
| **1. Formatting** | PASS | `final-qc-static-powershell.2027-01-02T13-49.md`: 0 of 23 files differ, checked directly and not only through the PoshQC enumeration. |
| **2. Linting** | PASS | Same artifact: direct `Invoke-ScriptAnalyzer`, 0 findings. |
| **3. Type checking** | N/A | PowerShell only. |
| **4. Testing** | PASS | Three full suites, 0 failures. |
| **Full toolchain loop** | PASS | Second pass clean at `93b027b172e5d89795cc652f8a1e886bb70af956`; later commits change only files under `.dev/`. |
| **Explicit reporting** | PASS | Each gate has an artifact with command and exit code. |

### 2.6 Summarize and Document

| Requirement | Status | Evidence |
|---|---|---|
| **Summarize changes** | PASS | One commit per task with the issue scope. |
| **Design choices explained** | PASS | `## Decisions` of the specification. |
| **Update supporting documents** | PARTIAL | User guide, skills, runbook, help, and the specification of #1327 are updated. Line 82 of `user-story.md` of #1327 still states the superseded rule (F3). |
| **Provide next steps** | PASS | Note to #1385 in the plan. |

### 2.7 Repository-Specific Review Rules

| Requirement | Status | Evidence |
|---|---|---|
| **Mirror parity** | PASS | Blob identifiers of all copies compared: policy 4 of 4, adapter and runbook 3 of 3, each entry file and the recorder 2 of 2, each skill equal to its copies. |
| **Harness generation** | PASS | `Invoke-HarnessGeneration.ps1 -Check` run by the reviewer: no drift, exit 0. |
| **modified-workflow-needs-green-run** | N/A | No path under `.github/` changed. |
| **Process-reduction ledger** | N/A | No evidence, task, gate, or review step is reduced. |
| **Documentation surface check** | N/A | `docs/documentation-estate/docs-profile.json` does not exist at the head. |
| **Coverage exclusions** | PASS | No exclusion entry and no push-down manifest changed. |
| **File-size baseline** | PASS | `config/file-size-baseline.json` is unchanged. |
| **Tier classification** | PASS | No project is added. |
| **Dependencies** | PASS | No package or lock file changed. |
| **Requirement Test Inventory** | PASS | 23 TEST rows checked by script: each named test exists, and its assertions match the requirement. The two NO-TEST rows (R-003, R-016) name records that exist and hold the statements. |
| **AC-36 of #1327** | PARTIAL | The text has the exception, the date, #1386, and the confirmation. It agrees with the code, the help, and the guide on the gate condition. Its store sentence is not true for the form of F1, and it does not name the unreadable profile (F3). |
| **Windows behavior** | PASS by reading, pending CI | Backslash, CRLF continuation, and letter case were read; the letter-case limit is documented. No Windows host was available. |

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
| **Assertions not weakened** | PASS | The changed rows of four existing files change only the fixture scope to `preview`; the expected codes are unchanged. |

---

## 5. Test Coverage Detail

### Changed behavior

| Test Name | Scenario Type | Status |
|---|---|---|
| `enforce-ux-write-boundary.ApprovedGates.Tests.ps1`, Claude (121) and Codex (119) | Hook decisions | PASS |
| `ux-write-boundary-policy.Tests.ps1` (132) | Policy | PASS |
| `record-subagent-routing-attestation.UxState.Tests.ps1` (9) | Attestation | PASS |
| `Invoke-UxPenpotAdapter.InputFileForm.Tests.ps1` (17) | Joint gate and adapter | PASS |
| `ux-review-corrections-text-contract.Tests.ps1` (144) | Text contract | PASS |

**Coverage:** 100.00% of added lines.

**Not covered:** no added line. The input class of F1 has no test, which line coverage does not show.

---

## 6. Test Execution Metrics

| Metric | Value | Status |
|---|---|---|
| Final full Pester run | 45933 tests, 0 failures, 0 errors, 13 skipped | PASS |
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

This epic child runs with `child_ci: integration_only` in fast mode. It has no pull request and no child CI run, so each row names the committed local final-QC evidence. CI runs on the integration pull request and is pending there.

| Check | Claimed outcome | Claimed figure | Head | Source |
|---|---|---|---|---|
| poshqc / PowerShell QC static | pass | 0 findings | 684f735a581b886768747c730aebb1f325c8fe35 | final-qc-static-powershell.2027-01-02T13-49.md |
| poshqc / PowerShell QC | pass | 97.34% line; 0 failures | 684f735a581b886768747c730aebb1f325c8fe35 | final-qc-pester.2027-01-02T13-57.md |
| quality-checks7 / Code Quality & Tests (3.13), step Enforce Python coverage thresholds | pass | 98.04% line, 95.60% branch; 0 failures | 684f735a581b886768747c730aebb1f325c8fe35 | final-qc-pytest.2027-01-02T14-00.md |
| drm-harness extension tests | pass | 97.79% line, 95.41% branch; 0 failures | 684f735a581b886768747c730aebb1f325c8fe35 | final-qc-jest-extension.2027-01-02T14-01.md |

---

## 8. Gaps and Exceptions

### Identified Gaps
- F1 (Blocking), F2 and F3 (Minor), F4 to F6 (Info) of the code review.
- CI, the Windows jobs, and the integration lane are pending on the integration pull request.
- No live Codex agent start, no live Penpot check, and no `.gitattributes` effect was tested. The texts say so for the last two and the routing record for the first.

### Approved Exceptions
- The exception to AC-36 of #1327 and the accepted cost, as `## Decisions` states them. `ac36-change.2027-01-02T14-04.md` records a relayed confirmation of the repository owner; the reviewer did not see the original message.

### Removed/Skipped Tests
**None.**

---

## 9. Summary of Changes

- Codex recorder: fourth state file, read first, so the three existing files keep precedence.
- Write boundary: `EveryGateApproved` in the policy, the store-name rule in both entry files, and help texts.
- Texts: Penpot input-file form, Codex profile rule, user guide with a destination setup section.
- Specification of #1327: AC-36 and four dependent statements.
- Five new test files and five changed ones.

---

## 10. Compliance Verdict

### Overall Status: PARTIAL

Coverage verdict: PowerShell PASS. One blocking finding (F1).

### Policy-by-Policy Summary

- PARTIAL General code change policy
- PARTIAL General unit test policy
- PASS Language-specific policies

### Recommendation

**Remediation required.** Correct F1, then merge into the integration branch. F2 and F3 are small text corrections that fit the same cycle.

---

## Appendix A: Test Inventory

The inventory of the plan has 23 TEST rows and two NO-TEST rows. Each named test exists in the sources, and the suites passed in the JUnit file of the final run.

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
pwsh -NoProfile -File <scratch>/probe.ps1 -Root <worktree or merge-base export> -CaseFile <scratch>/cases.txt
# Read from executor evidence, not re-run: format, analyzer, leak scan, the three full suites
```

### Probes

67 texts, each with no run, with G2 `stale`, and with four gates approved. The Claude and Codex hooks gave the same result for each. STORE is `UX_BOUNDARY_RECEIPT_STORE_WRITE`, HIDDEN is `UX_BOUNDARY_TARGET_NOT_DERIVABLE`, and none is no refusal. `<parent>` is the folder `.drm-harness` of the fixture profile, and `<store>` is `<parent>/ux-approval`.

| Text | Working directory | Four gates, merge base | Four gates, head |
|---|---|---|---|
| `rm -rf *` | `<store>` | HIDDEN | none (F1) |
| `rm $F` | `<store>` | HIDDEN | none (F1) |
| `for f in a b; do rm $f; done` | `<store>` | HIDDEN | none (F1) |
| `rm G4.*.json` | below `<store>` | HIDDEN | none (F1) |
| `echo x > "G4.$ID.json"` | below `<store>` | HIDDEN | none (F1) |
| `rm -rf *`, `rm -rf ux-approval/*` | `<parent>` | HIDDEN | none (F1) |
| `rm -rf ux-approval` | `<parent>` | STORE | STORE |
| `rm G4.a.json` | below `<store>` | STORE | STORE |
| `D=.drm; rm -rf ~/$D-harness/*` | worktree | HIDDEN | none (F2) |
| `rm -rf ~/.drm-{harness,x}/ux-approval` | worktree | HIDDEN | none (F2) |
| `rm -rf ~/$'\x2edrm-harness'/ux-approval/*` | worktree | HIDDEN | none (F2) |
| `rm -rf ~/.drm-harn*` | worktree | HIDDEN | none (stated limit) |
| `rm -rf ~/.drm-harness*`, `mv ~/.drm-harness "$X"` | worktree | HIDDEN | STORE |
| `cd` into the store, then `rm *` in the same text | worktree | HIDDEN | STORE |
| `grep .drm-harness docs/a.md > "$OUT"` | worktree | HIDDEN | STORE, also with no run (F4) |
| `git commit -m` with the folder name in a heredoc message | worktree | none | none |
| `cat ~/.drm-harness/x > out.txt` | worktree | none | none |
| `mkdir -p "$OUT/x"` | worktree | HIDDEN | none (AC-2) |

With no run, the merge base gave none for every text of F1 and F2, and the head does too. With G2 `stale`, the head gives HIDDEN for each of them.

---

**Audit Completed By:** feature-review
**Audit Date:** 2027-01-02
**Policy Version:** Current (as of audit date)
