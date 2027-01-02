# Policy Compliance Audit: UX engineering handoff and distribution (Issue #1330)

---

**Audit Date:** 2027-01-02 (UTC)
**Code Under Test:** merge base `338728e336d28c7570d86e341aa3d08595bc322a` of `origin/epic/ux-gated-workflow-integration` and reviewed head `67371384390923e2e61f7aaab957155250604786`; the full branch diff (178 files), summarized in section 9

**Coverage Metrics by Language:**

| Language | Files Changed | Tests | Test Result | Baseline Coverage | Post-Change Coverage | New Code Coverage |
|---|---|---|---|---|---|---|
| PowerShell | 41 files (5 production files with their copies, the stored `ux-evidence` copies, and tests) | 45501 tests | 0 failures, 0 errors, 13 skipped | 97.31% lines | 97.34% lines | 100.00% lines |
| Python | 5 files (1 production file) | 18129 passed | 0 failures, 7 skipped | 98.04% lines, 95.60% branches | 98.04% lines, 95.60% branches | 98.25% lines, 88.89% branches |
| TypeScript | 4 files (1 production file) | 7940 passed | 0 failures, 1 skipped | 97.78% lines, 95.41% branches | 97.79% lines, 95.41% branches | 98.58% lines, 95.95% branches |

C# and Bash have no changed files on the branch. The other changed files are Markdown, JSON, templates, and text fixtures.

### Coverage Evidence Checklist

- TypeScript baseline coverage artifact: `.dev/active/1330-ux-engineering-handoff-and-distribution/evidence/baseline/phase0-jest-extension.2027-01-02T09-23.md`
- TypeScript post-change coverage artifact: `.dev/active/1330-ux-engineering-handoff-and-distribution/evidence/qa-gates/final-qc-jest-extension.2027-01-02T11-54.md`
- PowerShell baseline coverage artifact: `.dev/active/1330-ux-engineering-handoff-and-distribution/evidence/baseline/phase0-pester.2027-01-02T09-23.md`
- PowerShell post-change coverage artifact: `.dev/active/1330-ux-engineering-handoff-and-distribution/evidence/qa-gates/final-qc-pester.2027-01-02T11-54.md`
- Per-language comparison summary: section 1.2.1

---

## Executive Summary

The branch adds the handoff writer, the `ux-implementation-handoff` skill, the Codex route of the evidence library, an acceptance suite over a synthetic application, and the user documentation. This is the review after the first remediation cycle. It covers the whole branch diff and not only the cycle.

The five findings that the cycle addressed (F1 to F5 of `code-review.2027-01-02T11-17.md`) are corrected. The review found no blocking defect. One Minor finding is new: an input with an empty list or object inside a list ends the writer with an uncaught exception instead of a refusal line. Nothing is written in that case. Six further observations are informational.

The reviewer parsed the coverage and JUnit files of the final runs, ran the changed pytest and Jest selections through the launcher, and ran probes in memory and on a scratch copy. No Pester selection was run, because a scoped launcher run replaces the final coverage report; the JUnit file of the final full run was read instead. The commits after the gate head `a4441980801bc785a15416338eae73a7bf64952a` change only the feature folder.

**Policy documents evaluated:**
- PASS `.claude/rules/general-code-change.md`
- PASS `.claude/rules/general-unit-test.md`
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

None. The caller requested the whole branch diff. The recorded decisions MS-7, MS-8, Q-A to Q-D, CD-1, and CD-2 narrow no audit scope.

## Evidence Location Compliance

PASS. The branch diff lists no path under `artifacts/`. `scripts/dev_tools/validate_evidence_locations.py --root <worktree>` exited 0.

---

## 1. General Unit Test Policy Compliance

### 1.1 Core Principles

| Requirement | Status | Evidence |
|---|---|---|
| **Independence** | PASS | Each test builds its own in-memory fixture. |
| **Isolation** | PASS | One condition or one rendered rule per case. |
| **Fast Execution** | PASS | 14 pytest and 15 Jest tests of the review run ended in less than one second each. |
| **Determinism** | PASS | Injected clock, byte reader, and receipt lookup. |
| **Readability & Maintainability** | PASS | Case names state the code or the form. |

### 1.2 Coverage and Scenarios

| Requirement | Status | Evidence |
|---|---|---|
| **Baseline Coverage Documented** | PASS | Three baseline artifacts in `evidence/baseline/`. |
| **No Coverage Regression** | PASS | `evidence/qa-gates/coverage-comparison.2027-01-02T11-54.md`. |
| **Changed Files Meet Thresholds** | PASS | Read from the reports: write-scope hook 86 of 86, `UxEvidenceCapture.psm1` 150 of 152, Python publisher 112 of 114 lines and 16 of 18 branches, TypeScript publisher 416 of 422 lines and 71 of 74 branches. |
| **New Code Coverage** | PASS | Writer module 174 of 174, document module 166 of 166, entry script 41 of 41 lines. |
| **Positive Flows** | PASS | Golden entry, render suite, CLI success. |
| **Negative Flows** | PASS | Eight refusal codes and seven precedence pairs. |
| **Edge Cases** | PASS | Members named `Keys`, `Values`, and `Count`; markers in 13 input places for two readers. One untested input is N1 of the code review. |
| **Error Handling** | PASS | Exit codes 1 and 2, resolver failure before any write. |
| **Concurrency** | N/A | The writer is a single sequential run. |
| **State Transitions** | PASS | `Created`, `Unchanged`, and refusal on a different target. |

### 1.2.1 Per-Language Coverage Comparison

- PowerShell: Baseline: 97.31% lines -> Post-change: 97.34% lines. Change: +0.03% lines. New/changed-code coverage: 100.00%. Disposition: PASS. Evidence: `.dev/active/1330-ux-engineering-handoff-and-distribution/evidence/qa-gates/coverage-comparison.2027-01-02T11-54.md`.
- Python: Baseline: 98.04% lines, 95.60% branches -> Post-change: 98.04% lines, 95.60% branches. Change: +0.00% lines. New/changed-code coverage: 98.25%. Disposition: PASS. Evidence: `.dev/active/1330-ux-engineering-handoff-and-distribution/evidence/qa-gates/coverage-comparison.2027-01-02T11-54.md`.
- TypeScript: Baseline: 97.78% lines, 95.41% branches -> Post-change: 97.79% lines, 95.41% branches. Change: +0.01% lines. New/changed-code coverage: 98.58%. Disposition: PASS. Evidence: `.dev/active/1330-ux-engineering-handoff-and-distribution/evidence/qa-gates/coverage-comparison.2027-01-02T11-54.md`.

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
| **Pre-submission Review** | PASS | `evidence/qa-gates/self-review.2027-01-02T11-55.md` and this document. |

---

## 2. General Code Change Policy Compliance

### 2.1 Before Making Changes

| Requirement | Status | Evidence |
|---|---|---|
| **Clarify the objective** | PASS | `spec.md` and `user-story.md`. |
| **Read existing change plans** | PASS | `evidence/other/upstream-contracts.2027-01-02T09-11.md`. |
| **Document the plan** | PASS | `plan.2026-12-30T20-19.md` and `remediation-plan.2027-01-02T11-17.md`; no task is open. |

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
| **1. Formatting** | PASS | Three final static artifacts: no file to change. The PowerShell artifact covers the 995 files that PoshQC does not enumerate. |
| **2. Linting** | PASS | Same artifacts: 0 findings. |
| **3. Type checking** | PASS | Pyright and `tsc`: 0 errors. |
| **4. Testing** | PASS | Three full suites, 0 failures. |
| **Full toolchain loop** | PASS | One clean pass at `a4441980801bc785a15416338eae73a7bf64952a`; later commits change records only. |
| **Explicit reporting** | PASS | Each gate has an artifact with its command and exit code. |

### 2.6 Summarize and Document

| Requirement | Status | Evidence |
|---|---|---|
| **Summarize changes** | PASS | One commit per task with the issue scope. |
| **Design choices explained** | PASS | Decisions recorded in the plan. |
| **Update supporting documents** | PASS | `docs/ux-gated-workflow.md` and the root README. |
| **Provide next steps** | PASS | `evidence/other/pending-integration-ci.2027-01-02T11-55.md`. |

### 2.7 Repository-Specific Review Rules

| Requirement | Status | Evidence |
|---|---|---|
| **Mirror parity** | PASS | Reviewer byte comparison of every changed mirrored file and of the three `resources/lib/ux-*` folders: no difference. |
| **Harness generation** | PASS | `Invoke-HarnessGeneration.ps1 -Check` run by the reviewer: no drift, exit 0. |
| **modified-workflow-needs-green-run** | N/A | No path under `.github/` changed. |
| **Process-reduction ledger** | N/A | The branch reduces no evidence, task, gate, or review step. |
| **Documentation surface check** | N/A | `docs/documentation-estate/docs-profile.json` does not exist at the head. |
| **Coverage exclusions** | PASS | No exclusion entry and no push-down manifest changed. |
| **Tier classification** | PASS | `quality-tiers.yml` exists; the branch adds no project, and the tier check exited 0 in the final static artifact. |
| **Dependencies** | PASS | No package, project, or lock file changed. |
| **Requirement Test Inventory** | PASS | 166 rows of the main plan and 26 rows of the remediation plan checked by script: every named test or test file exists. |
| **Windows behavior** | PASS by reading, pending CI | All changed files hold LF bytes and mode 100644; no two tracked paths differ by case only; hashed and cited paths use `/`; the repository key is computed by one rule on both sides; no new code starts a process. The synthetic roots of the acceptance suite have the form that the merged hook suites use. No Windows host was available. |

---

## 3. Language-Specific Code Change Policy Compliance

### Section 3A: Python Code Change Policy Compliance

| Requirement | Status | Evidence |
|---|---|---|
| **Black, Ruff, Pyright** | PASS | `final-qc-static-python.2027-01-02T11-54.md`. |
| **Suppressions** | PASS | None added. |

### Section 3B: PowerShell Code Change Policy Compliance

| Requirement | Status | Evidence |
|---|---|---|
| **Formatting with Invoke-Formatter** | PASS | `final-qc-static-powershell.2027-01-02T11-54.md`. |
| **Linting with PSScriptAnalyzer** | PASS | 0 findings. Attribute suppressions carry a justification and concern pure factories and specified names. |
| **Advanced functions** | PASS | `[CmdletBinding()]` and `[OutputType()]` present. |
| **Error handling** | PASS | Each listed condition has a refusal code. The two conditions that end with an exception (N1, N2) write nothing. |
| **Approved verbs** | PASS | No analyzer finding. |

### Section 3C: TypeScript Code Change Policy Compliance

| Requirement | Status | Evidence |
|---|---|---|
| **Prettier, ESLint, TSC** | PASS | `final-qc-static-typescript.2027-01-02T11-54.md`. |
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
| `UxImplementationHandoff.Refusal.Tests.ps1` (82) | Negative and precedence | PASS |
| `UxImplementationHandoff.Render.Tests.ps1` (62) and `UxHandoffDocument.Tests.ps1` (30) | Positive and boundary | PASS |
| `Invoke-UxImplementationHandoff.Tests.ps1` (37) | Entry script | PASS |
| `UxImplementationHandoff.Parity.Tests.ps1` (12) | Parity | PASS |
| `UxAcceptance.*.Tests.ps1` (9 files, 74) | End to end | PASS |
| `enforce-ux-agent-write-scope.Tests.ps1` (127) | Hook decisions | PASS |
| `test_ux_handoff_potential_consumability.py` and three distribution suites | Promotion and publishing | PASS |
| `codex-only-ux-install.test.ts` and two push-down suites | Publishing | PASS |

**Coverage:** 100.00% lines for the three writer files.

**Not covered:** No line of the writer. The input of N1 has no test.

---

## 6. Test Execution Metrics

| Metric | Value | Status |
|---|---|---|
| Final full Pester run | 45501 tests, 0 failures, 0 errors, 13 skipped | PASS |
| Final full pytest run | 18129 passed, 0 failed, 7 skipped | PASS |
| Final full Jest run | 7940 passed, 0 failed, 1 skipped | PASS |
| Reviewer pytest selection | 14 passed | PASS |
| Reviewer Jest selection | 15 passed in 3 suites | PASS |

---

## 7. Code Quality Checks

| Check | Command | Result | Status |
|---|---|---|---|
| PowerShell format and analyzer | `Invoke-PoshQCFormat`, `Invoke-ScriptAnalyzer` | 0 findings | PASS |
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
| poshqc / PowerShell QC static | pass | 0 findings | 67371384390923e2e61f7aaab957155250604786 | final-qc-static-powershell.2027-01-02T11-54.md |
| poshqc / PowerShell QC | pass | 97.34% line; 0 failures | 67371384390923e2e61f7aaab957155250604786 | final-qc-pester.2027-01-02T11-54.md |
| quality-checks7 / Code Quality & Tests (3.13) static steps | pass | 0 findings | 67371384390923e2e61f7aaab957155250604786 | final-qc-static-python.2027-01-02T11-54.md |
| quality-checks7 / Code Quality & Tests (3.13), step Enforce Python coverage thresholds | pass | 98.04% line, 95.60% branch; 0 failures | 67371384390923e2e61f7aaab957155250604786 | final-qc-pytest.2027-01-02T11-54.md |
| drm-harness extension tests, static steps | pass | 0 findings | 67371384390923e2e61f7aaab957155250604786 | final-qc-static-typescript.2027-01-02T11-54.md |
| drm-harness extension tests | pass | 97.79% line, 95.41% branch; 0 failures | 67371384390923e2e61f7aaab957155250604786 | final-qc-jest-extension.2027-01-02T11-54.md |

---

## 8. Gaps and Exceptions

### Identified Gaps
- N1 (Minor) and N2 to N7 (Info) of the code review. None is blocking.
- The Windows jobs, the integration lane, and the required checks are pending on the integration pull request.
- Two owner-session items stay open: the live `/ux-approve` check and the interrupted Penpot write. Neither is counted as met.

### Approved Exceptions
- Decisions MS-7, MS-8, Q-A to Q-D, CD-1, and CD-2 as recorded in the plan. The review judged each on its merits and found no defect in its implementation or documentation.

### Removed/Skipped Tests
**None.**

---

## 9. Summary of Changes

- Handoff writer: two modules and one entry script, each in three locations.
- Skill `ux-implementation-handoff` for Codex, Claude, and the bundles, with parity-matrix entries.
- Publishers: Python and TypeScript publish `.codex/lib/ux-evidence/`.
- Agent write-scope hook: rule U4 reads relative and respelled names, and names with trailing dots.
- Evidence capture: Codex-only profile folder.
- Synthetic fixture application, acceptance suites, traceability data, user documentation.
- Remediation cycle 1: complete rendering of object members, backslash guard for section markers, refusal of objects that state nothing, and the corrected inventory row A02.

---

## 10. Compliance Verdict

### Overall Status: PASS

Coverage verdicts: PowerShell PASS, Python PASS, TypeScript PASS. No blocking finding.

### Policy-by-Policy Summary

- PASS General code change policy
- PASS General unit test policy
- PASS Language-specific policies

### Recommendation

**Ready for the integration branch.** Five criteria stay open until the integration pull request has run. N1 can be corrected in a later change.

---

## Appendix A: Test Inventory

The 166 rows of `## Spec Rule Test Inventory` in the main plan and the 26 rows of the remediation plan were compared with the test sources and the JUnit file of the final run. Row A02 names an existing test. No row is without a match.

---

## Appendix B: Toolchain Commands Reference

```bash
# Scope
git -C <worktree> diff --numstat 338728e336d28c7570d86e341aa3d08595bc322a..HEAD
# Evidence locations
PYTHONPATH=<worktree> python3 -B <worktree>/scripts/dev_tools/validate_evidence_locations.py --root <worktree>
# Generator
pwsh -NoProfile -File <worktree>/scripts/harness-generation/Invoke-HarnessGeneration.ps1 -Check
# Tests through the launcher
sh <worktree>/.claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest <four changed or related test files>
sh <worktree>/.claude/skills/test-execution-policy/scripts/run-test-suite.sh jest-extension <three push-down test files>
# Probes: python3 <scratch>/facts.py, inventory.py, cli.py; pwsh -NoProfile -File <scratch>/writer.ps1, hookdiff.ps1
# Read from executor evidence, not re-run: format, lint, type check, the three full suites
```

### Probes

| Probe | Result |
|---|---|
| 1200 generated handoff inputs: nested objects, lists, member names such as `Keys` and `SyncRoot`, section markers, CRLF, and control and non-ASCII characters | 1049 entries and 151 refusals. In each entry both section readers count six sections, every key and text is present, and every character is ASCII. Each second run reports `Unchanged`. No refusal wrote a file |
| `{"screen":"Editor","rows":[[]]}`, `{"screen":"Editor","rows":[{}]}`, `{"name":"Panel","tokens":[[]]}` | uncaught `IndexOutOfRangeException`, nothing written (N1) |
| Object with a filled member beside an empty list, empty object, null, and blank text | `Created`; each member name is in the entry |
| G3 record approved after its receipt expired; the same for G4 | G3 is accepted; G4 is refused with `RECEIPT_EXPIRED` (N3) |
| 11520 generated command texts, rule U4 at the merge base against the head | 3560 additional refusals. The lost refusals have 20 distinct endings, and each makes a longer name, for example `ux-state.json.tmp` or `approvals-old`. No ending is only dots |
| 15 spellings of a protected name: letter case, quotes, backslash, line continuation, trailing dots | 14 refused; `-xCapprovals` is admitted, because only a one-letter option is read before a name, as the help text states |
| Entry script from a scratch copy of the stored Codex libraries | the modules load; missing and unknown arguments exit 2; an option without a value and a repeated option exit 1 with the message of PowerShell (N5) |

---

**Audit Completed By:** feature-review
**Audit Date:** 2027-01-02
**Policy Version:** Current (as of audit date)
