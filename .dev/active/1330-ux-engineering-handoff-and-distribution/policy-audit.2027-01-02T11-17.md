# Policy Compliance Audit: UX engineering handoff and distribution (Issue #1330)

---

**Audit Date:** 2027-01-02 (UTC)
**Code Under Test:** merge base `338728e336d28c7570d86e341aa3d08595bc322a` of `origin/epic/ux-gated-workflow-integration` and reviewed head `cffa7b9b7cca2f13d7844668a1c75d5bbee15bb2`; the full branch diff (153 files), summarized in section 9

**Coverage Metrics by Language:**

| Language | Files Changed | Tests | Test Result | Baseline Coverage | Post-Change Coverage | New Code Coverage |
|---|---|---|---|---|---|---|
| PowerShell | 40 files (5 production files with their copies, and tests) | 45445 tests | 0 failures, 0 errors, 13 skipped | 97.31% lines | 97.34% lines | 100.00% lines |
| Python | 5 files (1 production file) | 18126 passed | 0 failures, 7 skipped | 98.04% lines, 95.60% branches | 98.04% lines, 95.60% branches | 98.25% lines, 88.89% branches |
| TypeScript | 4 files (1 production file) | 7940 passed | 0 failures, 1 skipped | 97.78% lines, 95.41% branches | 97.79% lines, 95.41% branches | 98.58% lines, 95.95% branches |

C# and Bash have no changed files on the branch. The other changed files are Markdown, JSON, templates, and text fixtures.

### Coverage Evidence Checklist

- TypeScript baseline coverage artifact: `.dev/active/1330-ux-engineering-handoff-and-distribution/evidence/baseline/phase0-jest-extension.2027-01-02T09-23.md`
- TypeScript post-change coverage artifact: `.dev/active/1330-ux-engineering-handoff-and-distribution/evidence/qa-gates/final-qc-jest-extension.2027-01-02T11-06.md`
- PowerShell baseline coverage artifact: `.dev/active/1330-ux-engineering-handoff-and-distribution/evidence/baseline/phase0-pester.2027-01-02T09-23.md`
- PowerShell post-change coverage artifact: `.dev/active/1330-ux-engineering-handoff-and-distribution/evidence/qa-gates/final-qc-pester.2027-01-02T11-06.md`
- Per-language comparison summary: section 1.2.1

---

## Executive Summary

The branch adds the handoff writer, the `ux-implementation-handoff` skill, the Codex route of the evidence library, an acceptance suite over a synthetic application, and the user documentation. All local gates pass and no coverage figure dropped.

Three blocking findings were identified. Each is contained and can be corrected on the branch.

- F1: an input object with a member named `Keys` is rendered from the value of that member, so the content of the object is lost while the writer exits 0.
- F2: the heading guard covers `## ` only. A line `##` followed by a tab, or a line that holds only `##`, ends the section for the promotion reader, and four required subsections are missing from the issue body.
- F3: row A02 of the test inventory names a test that does not exist under that name. The requirement is asserted by a renamed test.

The reviewer read the coverage and JUnit files of the final runs, ran the changed pytest and Jest selections through the launcher, and ran in-memory and scratch-folder probes. No Pester selection was run, because a scoped launcher run deletes the final coverage reports. The commits after the gate head `39b9cd202` change only the feature folder.

**Policy documents evaluated:**
- PARTIAL `.claude/rules/general-code-change.md` (silent loss of content, F1 and F2)
- PARTIAL `.claude/rules/general-unit-test.md` (edge cases, F1 and F2)
- PASS `.claude/rules/quality-tiers.md`
- PASS `.claude/rules/tonality.md`

**Language-specific policies evaluated:**
- PASS `.claude/rules/powershell.md`
- PASS `.claude/rules/python.md` and `.claude/rules/python-suppressions.md`
- PASS `.claude/rules/typescript.md` and `.claude/rules/typescript-suppressions.md`
- N/A C#, Bash, and GitHub Actions: no changed files

**Temporary artifacts cleanup:**
- PASS No temporary script is committed on the branch.

---

## Rejected Scope Narrowing

None. The caller requested the full workflow against the resolved base branch. The recorded decisions MS-7, MS-8, Q-A to Q-D, CD-1, and CD-2 narrow no audit scope.

## Evidence Location Compliance

PASS. The branch diff lists no path under `artifacts/`. `scripts/dev_tools/validate_evidence_locations.py --root <worktree>` exited 0.

---

## 1. General Unit Test Policy Compliance

### 1.1 Core Principles

| Requirement | Status | Evidence |
|---|---|---|
| **Independence** | PASS | Each test builds its own in-memory fixture. |
| **Isolation** | PASS | One condition or one rendered rule per case. |
| **Fast Execution** | PASS | 11 pytest and 15 Jest tests of the review run ended in less than one second each. |
| **Determinism** | PASS | Injected clock, byte reader, and receipt lookup. |
| **Readability & Maintainability** | PASS | Case names state the code or the form. |

### 1.2 Coverage and Scenarios

| Requirement | Status | Evidence |
|---|---|---|
| **Baseline Coverage Documented** | PASS | Three baseline artifacts in `evidence/baseline/`. |
| **No Coverage Regression** | PASS | `evidence/qa-gates/coverage-comparison.2027-01-02T11-08.md`. |
| **Changed Files Meet Thresholds** | PASS | Read from the reports: write-scope hook 86 of 86, `UxEvidenceCapture.psm1` 150 of 152, Python publisher 112 of 114 lines and 16 of 18 branches, TypeScript publisher 416 of 422 lines and 71 of 74 branches. |
| **New Code Coverage** | PASS | Writer module 174 of 174, document module 166 of 166, entry script 41 of 41 lines. |
| **Positive Flows** | PASS | Golden entry, render suite, CLI success. |
| **Negative Flows** | PASS | Eight refusal codes and seven precedence pairs. |
| **Edge Cases** | PARTIAL | No case for an object member named `Keys` (F1) or for a `##` line without a blank (F2). |
| **Error Handling** | PASS | Exit codes 1 and 2, resolver failure before any write. |
| **Concurrency** | N/A | The writer is a single sequential run. |
| **State Transitions** | PASS | `Created`, `Unchanged`, and refusal on a different target. |

### 1.2.1 Per-Language Coverage Comparison

- PowerShell: Baseline: 97.31% lines -> Post-change: 97.34% lines. Change: +0.03% lines. New/changed-code coverage: 100.00%. Disposition: PASS. Evidence: `.dev/active/1330-ux-engineering-handoff-and-distribution/evidence/qa-gates/coverage-comparison.2027-01-02T11-08.md`.
- Python: Baseline: 98.04% lines, 95.60% branches -> Post-change: 98.04% lines, 95.60% branches. Change: +0.00% lines. New/changed-code coverage: 98.25%. Disposition: PASS. Evidence: `.dev/active/1330-ux-engineering-handoff-and-distribution/evidence/qa-gates/coverage-comparison.2027-01-02T11-08.md`.
- TypeScript: Baseline: 97.78% lines, 95.41% branches -> Post-change: 97.79% lines, 95.41% branches. Change: +0.01% lines. New/changed-code coverage: 98.58%. Disposition: PASS. Evidence: `.dev/active/1330-ux-engineering-handoff-and-distribution/evidence/qa-gates/coverage-comparison.2027-01-02T11-08.md`.

Pester measures no branch coverage, so no branch figure applies to PowerShell. The reviewer computed the same totals from the reports: 59216 of 60833 (PowerShell lines), 36157 of 36881 and 13440 of 14058 (Python), 80959 of 82790 and 13164 of 13797 (TypeScript).

### 1.3 Test Structure and Diagnostics

| Requirement | Status | Evidence |
|---|---|---|
| **Clear Failure Messages** | PASS | Assertions compare whole texts or carry a reason. |
| **Arrange-Act-Assert Pattern** | PASS | Fixture, one call, assertions. |
| **Document Intent** | PASS | Each file has a header that names its scope. |

### 1.4 External Dependencies and Environment

| Requirement | Status | Evidence |
|---|---|---|
| **Avoid External Dependencies** | PASS | No process, network call, or temporary file. |
| **Use Mocks/Stubs** | PASS | Injected seams; fake file system and fake GitHub client in pytest. |
| **Environment Stability** | PASS | The writer reads no environment variable. |

### 1.5 Policy Audit Requirement

| Requirement | Status | Evidence |
|---|---|---|
| **Pre-submission Review** | PASS | `evidence/qa-gates/self-review.2027-01-02T11-08.md` and this document. |

---

## 2. General Code Change Policy Compliance

### 2.1 Before Making Changes

| Requirement | Status | Evidence |
|---|---|---|
| **Clarify the objective** | PASS | `spec.md` and `user-story.md`. |
| **Read existing change plans** | PASS | `evidence/other/upstream-contracts.2027-01-02T09-11.md`. |
| **Document the plan** | PASS | `plan.2026-12-30T20-19.md`. |

### 2.2 Design Principles

| Requirement | Status | Evidence |
|---|---|---|
| **Simplicity first** | PASS | One ordered list of checks, then one render. |
| **Reusability** | PASS | Upstream validators are called and not copied. |
| **Extensibility** | PASS | One adapter per upstream contract. |
| **Separation of concerns** | PASS | Rendering, checks, and the entry script are three files. |

### 2.3 Module & File Structure

| Requirement | Status | Evidence |
|---|---|---|
| **Cohesive modules** | PASS | See above. |
| **At or below the 800-line hard limit** | PASS | Logical lines: largest changed test file 541, largest production file 499. No file reaches 700 lines. |
| **Public vs internal** | PASS | No exported name was removed. |
| **No circular dependencies** | PASS | The document module does not import the writer module. |

### 2.4 Naming, Docs, and Comments

| Requirement | Status | Evidence |
|---|---|---|
| **Descriptive names** | PASS | Names state the contract they wrap. |
| **Docs/docstrings** | PASS | Help blocks on public functions. |
| **Comment why, not what** | PASS | Comments give a rule or a reason. |

### 2.5 After Making Changes - Toolchain Execution

| Requirement | Status | Evidence |
|---|---|---|
| **1. Formatting** | PASS | Three final static artifacts: no file to change. |
| **2. Linting** | PASS | Same artifacts: 0 findings. |
| **3. Type checking** | PASS | Pyright and `tsc`: 0 errors. |
| **4. Testing** | PASS | Three full suites, 0 failures. |
| **Full toolchain loop** | PASS | One clean pass at `39b9cd202`; later commits change records only. |
| **Explicit reporting** | PASS | Each gate has an artifact with its command and exit code. |

### 2.6 Summarize and Document

| Requirement | Status | Evidence |
|---|---|---|
| **Summarize changes** | PASS | One commit per task with the issue scope. |
| **Design choices explained** | PASS | Decisions recorded in the plan. |
| **Update supporting documents** | PASS | `docs/ux-gated-workflow.md` and the root README. |
| **Provide next steps** | PASS | `evidence/other/pending-integration-ci.2027-01-02T11-08.md`. |

### 2.7 Repository-Specific Review Rules

| Requirement | Status | Evidence |
|---|---|---|
| **Mirror parity** | PASS | Reviewer byte comparison of every changed mirrored file and of the three `resources/lib` folders: no difference. |
| **Harness generation** | PASS | `Invoke-HarnessGeneration.ps1 -Check` run by the reviewer: no drift, exit 0. |
| **modified-workflow-needs-green-run** | N/A | No path under `.github/` changed. |
| **Process-reduction ledger** | N/A | The branch reduces no evidence, task, gate, or review step. |
| **Documentation surface check** | N/A | `docs/documentation-estate/docs-profile.json` does not exist at the head. |
| **Coverage exclusions** | PASS | No exclusion entry and no push-down manifest changed. |
| **Tier classification** | PASS | `quality-tiers.yml` exists; the branch adds no project. |
| **Dependencies** | PASS | No package, project, or lock file changed. |
| **Requirement Test Inventory** | PARTIAL | 166 rows checked by script. Every named test exists except that of row A02 (F3). |
| **Windows behavior** | PASS by reading, pending CI | All changed files hold LF bytes and mode 100644; no two tracked paths differ by case only; hashed and cited paths use `/`; no new code starts a process. No Windows host was available. See F5 for a trailing dot. |

---

## 3. Language-Specific Code Change Policy Compliance

### Section 3A: Python Code Change Policy Compliance

| Requirement | Status | Evidence |
|---|---|---|
| **Black, Ruff, Pyright** | PASS | `final-qc-static-python.2027-01-02T11-06.md`. |
| **Suppressions** | PASS | None added. |

### Section 3B: PowerShell Code Change Policy Compliance

| Requirement | Status | Evidence |
|---|---|---|
| **Formatting with Invoke-Formatter** | PASS | `final-qc-static-powershell.2027-01-02T11-06.md`. |
| **Linting with PSScriptAnalyzer** | PASS | 0 findings. Attribute suppressions carry a justification and concern pure factories and specified names. |
| **Advanced functions** | PASS | `[CmdletBinding()]` and `[OutputType()]` present. |
| **Error handling** | PARTIAL | F1 loses content without an error. |
| **Approved verbs** | PASS | No analyzer finding. |

### Section 3C: TypeScript Code Change Policy Compliance

| Requirement | Status | Evidence |
|---|---|---|
| **Prettier, ESLint, TSC** | PASS | `final-qc-static-typescript.2027-01-02T11-06.md`. |
| **Suppressions** | PASS | None added. |

---

## 4. Language-Specific Unit Test Policy Compliance

### Section 4B: PowerShell Unit Test Policy Compliance

| Requirement | Status | Evidence |
|---|---|---|
| **Use Pester v6.x** | PASS | `Describe`, `Context`, `It -ForEach`. |
| **Use PoshQC Configuration** | PASS | All recorded runs used the launcher. |
| **Test Behavior Over Implementation** | PASS | Rendered texts, refusals, and hook decisions are asserted. |
| **File Naming** | PASS | `*.Tests.ps1` under the mirrored `tests/` tree. |

Python tests use pytest under `tests/scripts/dev_tools/`, and TypeScript tests use Jest under `extensions/drm-harness/test/`; both are PASS.

---

## 5. Test Coverage Detail

### Handoff writer and publishers

| Test Name | Scenario Type | Status |
|---|---|---|
| `UxImplementationHandoff.Refusal.Tests.ps1` (78) | Negative and precedence | PASS |
| `UxImplementationHandoff.Render.Tests.ps1` (34) and `UxHandoffDocument.Tests.ps1` (16) | Positive and boundary | PASS |
| `Invoke-UxImplementationHandoff.Tests.ps1` (37) | Entry script | PASS |
| `UxImplementationHandoff.Parity.Tests.ps1` (12) | Parity | PASS |
| `UxAcceptance.*.Tests.ps1` (9 files, 74) | End to end | PASS |
| `enforce-ux-agent-write-scope.Tests.ps1` (117) | Hook decisions | PASS |
| `test_ux_handoff_potential_consumability.py` and two push-down suites | Promotion and publishing | PASS |
| `codex-only-ux-install.test.ts` and one push-down suite | Publishing | PASS |

**Coverage:** 100.00% lines for the three writer files.

**Not covered:** No line of the writer. The missing cases of F1 and F2 are inputs and not lines.

---

## 6. Test Execution Metrics

| Metric | Value | Status |
|---|---|---|
| Final full Pester run | 45445 tests, 0 failures, 0 errors, 13 skipped | PASS |
| Final full pytest run | 18126 passed, 0 failed, 7 skipped | PASS |
| Final full Jest run | 7940 passed, 0 failed, 1 skipped | PASS |
| Reviewer pytest selection | 11 passed | PASS |
| Reviewer Jest selection | 15 passed in 3 suites | PASS |

---

## 7. Code Quality Checks

| Check | Command | Result | Status |
|---|---|---|---|
| PowerShell format and analyzer | `Invoke-PoshQCFormat`, `Invoke-PoshQCAnalyze` | 0 findings | PASS |
| Python static | Black, Ruff, Pyright | 0 findings | PASS |
| TypeScript static | Prettier, ESLint, `tsc` | 0 findings | PASS |
| Leak scan | `Invoke-PoshQCLeakScan` | 0 failures | PASS |
| Generator | `Invoke-HarnessGeneration.ps1 -Check` | no drift | PASS |
| Whitespace | `git diff --check` | no finding | PASS |

---

## CI Cross-check

This epic child has no pull request and no child CI run, so each row compares with the committed local final-QC evidence. CI runs on the integration pull request and is pending there.

| Check | Claimed outcome | Claimed figure | Head | Source |
|---|---|---|---|---|
| poshqc / PowerShell QC static | pass | 0 findings | cffa7b9b7cca2f13d7844668a1c75d5bbee15bb2 | final-qc-static-powershell.2027-01-02T11-06.md |
| poshqc / PowerShell QC | pass | 97.34% line; 0 failures | cffa7b9b7cca2f13d7844668a1c75d5bbee15bb2 | final-qc-pester.2027-01-02T11-06.md |
| quality-checks7 / Code Quality & Tests (3.13) static steps | pass | 0 findings | cffa7b9b7cca2f13d7844668a1c75d5bbee15bb2 | final-qc-static-python.2027-01-02T11-06.md |
| quality-checks7 / Code Quality & Tests (3.13), step Enforce Python coverage thresholds | pass | 98.04% line, 95.60% branch; 0 failures | cffa7b9b7cca2f13d7844668a1c75d5bbee15bb2 | final-qc-pytest.2027-01-02T11-06.md |
| drm-harness extension tests, static steps | pass | 0 findings | cffa7b9b7cca2f13d7844668a1c75d5bbee15bb2 | final-qc-static-typescript.2027-01-02T11-06.md |
| drm-harness extension tests | pass | 97.79% line, 95.41% branch; 0 failures | cffa7b9b7cca2f13d7844668a1c75d5bbee15bb2 | final-qc-jest-extension.2027-01-02T11-06.md |

---

## 8. Gaps and Exceptions

### Identified Gaps
- F1, F2, and F3 (blocking): see the code review and the remediation inputs.
- F4 to F8 of the code review. Not blocking.
- The Windows jobs, the integration lane, and the required checks are pending on the integration pull request.
- Two owner-session items stay open: the live `/ux-approve` check and the interrupted Penpot write. Neither is counted as met.

### Approved Exceptions
- Decisions MS-7, MS-8, Q-A to Q-D, CD-1, and CD-2 as recorded in the plan. The review found each implemented or documented as recorded.

### Removed/Skipped Tests
**None.**

---

## 9. Summary of Changes

- Handoff writer: two modules and one entry script, each in three locations.
- Skill `ux-implementation-handoff` for Codex, Claude, and the bundles, with parity-matrix entries.
- Publishers: Python and TypeScript publish `.codex/lib/ux-evidence/`.
- Agent write-scope hook: rule U4 reads relative and respelled names.
- Evidence capture: Codex-only profile folder.
- Synthetic fixture application, acceptance suites, traceability data, user documentation.

---

## 10. Compliance Verdict

### Overall Status: PARTIAL, remediation required

Coverage verdicts: PowerShell PASS, Python PASS, TypeScript PASS. Three blocking findings (F1, F2, F3).

### Policy-by-Policy Summary

- PARTIAL General code change policy (F1, F2)
- PARTIAL General unit test policy (F1, F2, F3)
- PASS Language-specific static checks

### Recommendation

**Not ready for the integration branch.** Correct F1 to F3 on the light path and review again.

---

## Appendix A: Test Inventory

The 166 rows of `## Spec Rule Test Inventory` in the plan were compared with the test sources and the JUnit file. One test name has no match:

- A02: `test files launch no process and create no temporary file`. The suite has `no acceptance or writer test file starts a process, writes a temporary file, or uses the network`.

---

## Appendix B: Toolchain Commands Reference

```bash
# Scope
git -C <worktree> diff --stat 338728e336d28c7570d86e341aa3d08595bc322a..HEAD
# Evidence locations
PYTHONPATH=<worktree> python3 -B <worktree>/scripts/dev_tools/validate_evidence_locations.py --root <worktree>
# Generator
pwsh -NoProfile -File <worktree>/scripts/harness-generation/Invoke-HarnessGeneration.ps1 -Check
# Tests through the launcher
sh <worktree>/.claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest <four changed or related test files>
sh <worktree>/.claude/skills/test-execution-policy/scripts/run-test-suite.sh jest-extension <three push-down test files>
# Probes: pwsh -NoProfile -File <scratch>/writer.ps1, writer2.ps1, hookdiff.ps1, fix.ps1; python3 <scratch>/sections.py, facts.py, inventory.py
# Read from executor evidence, not re-run: format, lint, type check, the three full suites
```

### Probes

| Probe | Result |
|---|---|
| Writer on a real scratch folder, twice | `Created`, then `Unchanged`; LF only; the citation file hash equals the header of the entry |
| Mapping `{"Screen":"Editor","Keys":"Ctrl+S saves"}` | exit 0; the section holds the single line `- Ctrl+S saves: none` (F1) |
| Mapping with the lower-case names `keys`, `count`, `values` | correct |
| Input line `##` with a tab, and `##` alone | exit 0; the promotion section reader loses four subsections (F2) |
| Objects with blank or empty members only | accepted, exit 0 (F4) |
| 40000 generated command texts, base hook against head hook | 2535 additional refusals. The printed sample of the lost refusals holds only longer names such as `ux-state.json.tmp`; a hand probe found one more, a trailing dot (F5) |
| Candidate corrections of F1 and F2, in memory | `PSBase.Keys` returns both names; the pattern `^##(?=\s` or end of line`)` matches each line that ends a section and no `###` line |

---

**Audit Completed By:** feature-review
**Audit Date:** 2027-01-02
**Policy Version:** Current (as of audit date)
