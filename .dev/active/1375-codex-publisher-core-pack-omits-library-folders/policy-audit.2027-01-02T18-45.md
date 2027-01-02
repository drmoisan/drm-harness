# Policy Compliance Audit: Codex publisher pack mode omits library files (Issue #1375)

---

**Audit Date:** 2027-01-02
**Audit Type:** Initial review, full branch diff (review_mode: concurrent)
**Code Under Test:** merge base `9d5094026173c950e95c466cda154b52f3f3aa17` of `origin/main` and reviewed head `4841797a006ae09a2068b41094f543fdd35dfcc6`; 41 changed files, 5 of them outside `.dev/`. Pull request 1394 is open into `main`.

**Coverage Metrics by Language:**

| Language | Files Changed | Tests | Test Result | Baseline Coverage | Post-Change Coverage | New Code Coverage |
|---|---|---|---|---|---|---|
| Python | 2 production files (1 added), 1 test file (added) | 18151 tests | 18144 pass, 0 fail, 7 skipped | 98.04% lines, 95.60% branches | 98.04% lines, 95.61% branches | 100.00% lines, 100.00% branches (new module) |
| PowerShell | 1 test file (1 line deleted), 0 production files | 5497 tests (selection) | 0 fail, 2 disabled | 97.42% lines (CI, merge base) | 97.42% lines (CI, head) | 100.00% lines (no production line added or changed) |

TypeScript, C#, and Bash have no changed files. The other changed file outside `.dev/` is `docs/ux-gated-workflow.md`.

- Python baseline coverage artifact: `.dev/active/1375-codex-publisher-core-pack-omits-library-folders/evidence/baseline/ci-baseline.pytest.2027-01-02T17-55.md`
- Python post-change coverage artifact: `.dev/active/1375-codex-publisher-core-pack-omits-library-folders/evidence/qa-gates/pytest.2027-01-02T18-04.md`
- PowerShell baseline coverage artifact: CI run 53330964741 on the merge base, job `poshqc / PowerShell QC`
- PowerShell post-change coverage artifact: CI run 53340896582, job `poshqc / PowerShell QC`; local `artifacts/pester/powershell-coverage.xml` is a selection run with no repository total; gate record `.dev/active/1375-codex-publisher-core-pack-omits-library-folders/evidence/qa-gates/phase-gate.P1.2027-01-02T18-35.md`
- TypeScript baseline coverage artifact: N/A - no TypeScript file in the branch diff
- TypeScript post-change coverage artifact: N/A - no TypeScript file in the branch diff
- Per-language comparison summary: section 1.2.1

---

## Executive Summary

The branch fixes the Python Codex publisher so that pack mode publishes the listed library files of the directory-mapped folders, and fails before any write when a listed path cannot be published. The mapping and the check move into a new module. The change also edits `docs/ux-gated-workflow.md` (the superseded limit on `--packs core` is removed) and `tests/scripts/ux-workflow/acceptance/UxAcceptance.Traceability.Tests.ps1` (the one case that asserted that sentence is removed).

No blocking finding is open. CI on the reviewed head passed during this review. Acceptance criterion 11 stays unchecked because the item run owns that check-off at the CI green gate.

Item 1382 edits an adjacent bullet of the same documentation section on another branch, so a text conflict is possible for whichever merges second.

**Policy documents evaluated:**
- PASS `.claude/rules/general-code-change.md`
- PASS `.claude/rules/general-unit-test.md`
- PASS `.claude/rules/quality-tiers.md`
- PASS `.claude/rules/tonality.md`

**Language-specific policies evaluated:**
- PASS `.claude/rules/python.md`
- PASS `.claude/rules/python-suppressions.md`
- PASS `.claude/rules/powershell.md`
- N/A TypeScript and C#: no changed files

**Temporary artifacts cleanup:**
- PASS No temporary script is in the branch diff, and the worktree was clean before this review.

---

## Rejected Scope Narrowing

None. The caller did not narrow the scope.

## Evidence Location Compliance

PASS. The branch diff lists no path under `artifacts/`. `validate_evidence_locations.py --root` on the worktree exited 0.

---

## 1. General Unit Test Policy Compliance

### 1.1 Core Principles

| Requirement | Status | Evidence |
|---|---|---|
| **Independence** | PASS | Each new test builds its own file system. The cached real reads return immutable tuples and strings. |
| **Isolation** | PASS | Each test checks one behavior. |
| **Fast Execution** | PASS | 15 tests; the plan limit of 10 seconds per per-pack case is met by the recorded runs. |
| **Determinism** | PASS | No clock, random value, network, or wait. |
| **Readability & Maintainability** | PASS | Descriptive names, docstrings, Arrange-Act-Assert. |

### 1.2 Coverage and Scenarios

| Requirement | Status | Evidence |
|---|---|---|
| **Baseline Coverage Documented** | PASS | CI merge-base baseline, run 53327032536. |
| **No Coverage Regression** | PASS | Main module 98.25/88.89 to 98.68/90.00 (line/branch). All changed executable lines are covered. |
| **Changed Files Meet Thresholds** | PASS | Section 5. |
| **New Code Coverage** | PASS | New module 48 of 48 lines and 12 of 12 branches. |
| **Comprehensive Coverage** | PASS | Six pack selections, unlisted file, three unpublishable cases, legacy source, error order, CLI entry, full-tree mode. |
| **Positive Flows** | PASS | Per-pack test and listed-library test. |
| **Negative Flows** | PASS | Absent source and unmapped folder. |
| **Edge Cases** | PASS | Legacy C# read source, multiple missing paths, full tree. |
| **Error Handling** | PASS | `ManifestError` content, order, and no write. |
| **Concurrency** | N/A | Synchronous single-run code. |
| **State Transitions** | N/A | No stateful workflow. |

### 1.2.1 Per-Language Coverage Comparison

- Python: Baseline: 98.04% lines -> Post-change: 98.04% lines. Change: 0.00% lines. New/changed-code coverage: 100.00% lines. Disposition: PASS. Evidence: `.dev/active/1375-codex-publisher-core-pack-omits-library-folders/evidence/baseline/ci-baseline.pytest.2027-01-02T17-55.md` and `.dev/active/1375-codex-publisher-core-pack-omits-library-folders/evidence/qa-gates/coverage-delta.2027-01-02T18-04.md`. Branches 95.60% to 95.61%.
- PowerShell: Baseline: 97.42% lines -> Post-change: 97.42% lines. Change: 0.00% lines. New/changed-code coverage: 100.00% lines (vacuous: no production line is added or changed, so no changed line is uncovered). Disposition: PASS. Evidence: `.dev/active/1375-codex-publisher-core-pack-omits-library-folders/evidence/qa-gates/phase-gate.P1.2027-01-02T18-35.md`. The baseline figure is from CI run 53330964741 on the merge base and the post-change figure from CI run 53340896582 on the reviewed head (59378 of 60953 lines in both).

The Python per-file figures were read from `artifacts/python/lcov.info`, written by the final full run. The commits after that run, including the merge of `origin/main`, change no Python file.

### 1.3 Test Structure and Diagnostics

| Requirement | Status | Evidence |
|---|---|---|
| **Clear Failure Messages** | PASS | The per-pack assertions print the missing and unexpected paths. |
| **Arrange-Act-Assert Pattern** | PASS | All new tests keep this order. |
| **Document Intent** | PASS | Module docstring and one docstring per test. |

### 1.4 External Dependencies and Environment

| Requirement | Status | Evidence |
|---|---|---|
| **Avoid External Dependencies** | PASS | Only tracked repository files are read. |
| **Use Mocks/Stubs** | PASS | In-memory recording and overlay file systems. |
| **Environment Stability** | PASS | No temporary file; all writes stay in memory. |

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
| **Document the plan** | PASS | Main plan and correction plan; all tasks are checked. |

### 2.2 Design Principles

| Requirement | Status | Evidence |
|---|---|---|
| **Simplicity first** | PASS | Selection is applied to destination paths; one check function. |
| **Reusability** | PASS | Reuses `ManifestError` and `resolve_variant_source_path`. |
| **Extensibility** | PASS | `published_paths` is a keyword parameter with a default. |
| **Separation of concerns** | PASS | Mapping and check are in their own module. |

### 2.3 Module & File Structure

| Requirement | Status | Evidence |
|---|---|---|
| **Cohesive modules** | PASS | The new module holds the shared-resource mapping and its completeness check. |
| **At or below the 800-line hard limit** | PASS | 325, 308, 392, and 233 logical lines. `config/file-size-baseline.json` is unchanged. |
| **Public vs internal** | PASS | The three constants that tests import stay importable from the main module. |
| **No circular dependencies** | PASS | The new module imports nothing from the main module. |

### 2.4 Naming, Docs, and Comments

| Requirement | Status | Evidence |
|---|---|---|
| **Descriptive names** | PASS | Diff read. |
| **Docs/docstrings** | PASS | Every new class and function has a docstring. |
| **Comment why, not what** | PASS | The branches and comprehensions carry intent comments. |

### 2.5 After Making Changes - Toolchain Execution

| Requirement | Status | Evidence |
|---|---|---|
| **1. Formatting** | PASS | `python-static.2027-01-02T18-36.md` and `powershell-static.2027-01-02T18-36.md`: no file rewritten. |
| **2. Linting** | PASS | Same artifacts: 0 findings. |
| **3. Type checking** | PASS | Pyright 0 errors. |
| **4. Testing** | PASS | `pytest.2027-01-02T18-04.md` and `phase-gate.P1.2027-01-02T18-35.md`: 0 failures. |
| **Full toolchain loop** | PASS | One clean pass on the merged tree. |
| **Explicit reporting** | PASS | Each gate has an artifact with its command and exit code. |

### 2.6 Summary and Documents

| Requirement | Status | Evidence |
|---|---|---|
| **Design choices explained** | PASS | `spec.md` and the plans. |
| **Update supporting documents** | PASS | The superseded limit is removed from `docs/ux-gated-workflow.md`. |

### 2.7 Repository-Specific Review Rules

| Requirement | Status | Evidence |
|---|---|---|
| **Mirror parity** | PASS | No changed file has a bundle copy. The TypeScript publisher mirrors the two constants, whose values and order are unchanged. |
| **modified-workflow-needs-green-run** | N/A | No workflow, action, or benchmark path changed. |
| **Process-reduction ledger** | PASS | The removed test case asserted a sentence that is no longer true. No gate, evidence, or review step is reduced. |
| **Documentation surface check** | N/A | `docs/documentation-estate/docs-profile.json` does not exist at the head. |
| **Coverage exclusions** | PASS | No exclusion entry and no push-down manifest hash changed. The fallback import branch uses the existing `# pragma: no cover` form of the sibling modules. |
| **Tier classification** | PASS | `scripts/dev_tools` is T4 in `quality-tiers.yml`. |
| **Requirement test inventory** | PASS | All rows of both plans hold: each named test exists and asserts the requirement, or the reason for no test holds. |
| **Suppressions** | PASS | Only the fallback-import coverage pragma noted above. |

---

## 3. Language-Specific Code Change Policy Compliance

### Section 3A: Python Code Change Policy Compliance

| Requirement | Status | Evidence |
|---|---|---|
| **Black, Ruff, Pyright** | PASS | 0 findings. |
| **Strong typing** | PASS | Full type hints, no `Any`. |
| **Specific exceptions** | PASS | `ManifestError`; no broad handler. |
| **Protocols** | PASS | The new class satisfies `PushDownFileSystem`. |

### Section 3B: PowerShell Code Change Policy Compliance

| Requirement | Status | Evidence |
|---|---|---|
| **Format and analyze** | PASS | 0 files rewritten, 0 analyzer findings. |
| **Logic change** | N/A | One data row of a test case is deleted. |

---

## 4. Language-Specific Unit Test Policy Compliance

| Requirement | Status | Evidence |
|---|---|---|
| **Python: pytest, mirrored test tree** | PASS | `tests/scripts/dev_tools/test_push_down_codex_pack_publication.py`. |
| **PowerShell: Pester** | PASS | The remaining four present-behavior cases are unchanged. |

---

## 5. Test Coverage Detail

| Unit | Line coverage | Branch coverage | Status |
|---|---|---|---|
| `scripts/dev_tools/push_down_codex_virtual_resources.py` (new) | 100.00% (48 of 48) | 100.00% (12 of 12) | PASS |
| `scripts/dev_tools/push_down_codex_and_agents_customizations.py` | 98.68% (75 of 76) | 90.00% (9 of 10) | PASS |

---

## 6. Test Execution Metrics

| Metric | Value | Status |
|---|---|---|
| Pytest, full suite, local | 18144 passed, 0 failed, 7 skipped, 146 seconds | PASS |
| Pester, selection | 5497 tests, 0 failed, 2 disabled | PASS |
| New test file, pass-after run | 15 passed, 0 failed | PASS |

---

## 7. Code Quality Checks

| Check | Command | Result | Status |
|---|---|---|---|
| Python format | `poetry run black --check .` | 0 findings | PASS |
| Python lint | `poetry run ruff check .` | 0 findings | PASS |
| Python types | `poetry run pyright` | 0 errors | PASS |
| PowerShell format | `mcp__drm-harness__run_poshqc_format` | 0 files rewritten | PASS |
| PowerShell analyze | `Invoke-PoshQCAnalyze` | 0 findings | PASS |

These results are read from the final-QC artifacts and were not run again.

---

## CI Cross-check

CI run 53340896582 on the reviewed head completed during this review: 33 checks passed, 6 were skipped, and none failed. The CI green gate still applies to the final pushed head.

| Check | Claimed outcome | Claimed figure | Head | Source |
|---|---|---|---|---|
| quality-checks7 / Python 3.13 static (format, lint, types) | pass | 0 findings, 0 errors | 4841797a006ae09a2068b41094f543fdd35dfcc6 | python-static.2027-01-02T18-36.md; CI run 53340896582 |
| quality-checks7 / Code Quality & Tests (3.11), (3.12), and the 3.13 coverage shards | pass | 18144 passed, 0 failed (local figure) | 4841797a006ae09a2068b41094f543fdd35dfcc6 | pytest.2027-01-02T18-04.md; CI run 53340896582 |
| quality-checks7 / Code Quality & Tests (3.13), step `Enforce Python coverage thresholds` | pass | step succeeded; local 98.04% lines, 95.61% branches | 4841797a006ae09a2068b41094f543fdd35dfcc6 | CI job 165196827721 |
| poshqc / PowerShell QC static | pass | 0 findings | 4841797a006ae09a2068b41094f543fdd35dfcc6 | powershell-static.2027-01-02T18-36.md; CI run 53340896582 |
| poshqc / PowerShell QC (aggregate of the shards) | pass | 97.42% lines (59378 of 60953) | 4841797a006ae09a2068b41094f543fdd35dfcc6 | CI job 165197447979 |
| poshqc / PowerShell QC integration lane | pass | no local figure (lane not run locally) | 4841797a006ae09a2068b41094f543fdd35dfcc6 | CI run 53340896582 |
| drm-harness-extension-tests (ubuntu and windows) | pass | no local figure (no TypeScript change) | 4841797a006ae09a2068b41094f543fdd35dfcc6 | CI run 53340896582 |

---

## 8. Gaps and Exceptions

### Identified Gaps
- Acceptance criterion 11 is checked off by the item run at the CI green gate, on the final pushed head.
- The repository PowerShell coverage of the head is measured by CI only.
- The integration lanes were not run locally, as the test lane rule requires (`local-lane-deviation.2027-01-02T18-35.md`). This is non-blocking.

### Approved Exceptions
**None.**

### Removed/Skipped Tests
One data case, `the Python core packs`, is removed from the traceability test file, together with the documentation sentence it asserted. No skip is added.

---

## 9. Summary of Changes

The Python Codex publisher lists mapped resource directories without the pack filter and applies selection to destination paths. Pack mode checks the manifest set before any write and raises `ManifestError` with every missing path. One new test file covers the behavior. One documentation bullet and its test case are removed.

---

## 10. Compliance Verdict

### Overall Status: COMPLIANT

Coverage verdicts: Python coverage PASS. PowerShell coverage PASS.

### Policy-by-Policy Summary

- PASS General code change policy
- PASS General unit test policy
- PASS Python policies
- PASS PowerShell policies

### Recommendation

**Go. Merge after the CI green gate passes on the final pushed head.**

---

## Appendix A: Test Inventory

`test_push_down_codex_pack_publication.py` (new):
- `test_pack_selection_publishes_every_manifest_path` (six cases)
- `test_listed_library_file_is_published_in_pack_mode`
- `test_unlisted_library_file_is_not_published_in_pack_mode`
- `test_unpublishable_listed_path_raises_before_any_write` (three cases)
- `test_error_names_every_missing_path_in_sorted_order`
- `test_missing_legacy_variant_source_raises_before_any_write`
- `test_main_propagates_manifest_error_for_missing_path`
- `test_full_tree_mode_ignores_unpublishable_manifest_path`

---

## Appendix B: Toolchain Commands Reference

```bash
# Run by this review
git diff 9d5094026173c950e95c466cda154b52f3f3aa17..4841797a006ae09a2068b41094f543fdd35dfcc6
python3 scripts/dev_tools/validate_evidence_locations.py --root <worktree>
gh pr checks 1394 --watch
gh run view --job <id> --log   # CI runs 53330964741 (merge base) and 53340896582 (head)
# Read from artifacts, not repeated
poetry run black --check .
poetry run ruff check .
poetry run pyright
sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest --cov --cov-branch
sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester
```

---

**Audit Completed By:** feature-review
**Audit Date:** 2027-01-02
**Policy Version:** Current (as of audit date)
