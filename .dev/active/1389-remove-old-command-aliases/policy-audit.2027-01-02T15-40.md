# Policy Compliance Audit: Remove old command aliases (Issue #1389)

---

**Audit Date:** 2027-01-02
**Audit Type:** Initial review, full branch diff
**Code Under Test:** merge base `0a82ff97b439391dd4c2aa725b8866e88d01c9db` of `origin/main` and reviewed head `5f4eab83a67e6f16b4fc43e6318791c0c4d636db`; 41 changed files, 17 of them outside `.dev/`. No pull request exists yet.

**Coverage Metrics by Language:**

| Language | Files Changed | Tests | Test Result | Baseline Coverage | Post-Change Coverage | New Code Coverage |
|---|---|---|---|---|---|---|
| TypeScript | 4 production files (1 deleted), 10 test files (1 added, 1 deleted) | 7747 tests | 7746 pass, 0 fail, 1 skipped | 97.77% lines, 95.34% branches | 97.76% lines, 95.34% branches | 100.00% lines (all added and changed production lines) |

Python, PowerShell, C#, and Bash have no changed files. The other three files are `jest.legacy-identity-coverage.json`, `README.md`, and `CHANGELOG.md` of the extension.

- TypeScript baseline coverage artifact: `.dev/active/1389-remove-old-command-aliases/evidence/baseline/jest-extension.2027-01-02T15-26.md`
- TypeScript post-change coverage artifact: `.dev/active/1389-remove-old-command-aliases/evidence/qa-gates/final-jest-extension.2027-01-02T15-34.md`
- PowerShell baseline coverage artifact: N/A - no PowerShell file in the branch diff
- PowerShell post-change coverage artifact: N/A - no PowerShell file in the branch diff
- Per-language comparison summary: section 1.2.1

---

## Executive Summary

The branch deletes the registrar of the deprecated `drmCopilotExtension.` command aliases, its wiring, its exports, its tests, and its coverage entry. It adds a test that compares the registered command ids with the manifest, and it updates the README and the changelog. The settings migration and the push-down name table are not changed.

No blocking finding is open. Four informational notes are in the code review. The CI result is not available, because the branch has no pull request yet.

**Policy documents evaluated:**
- PASS `.claude/rules/general-code-change.md`
- PASS `.claude/rules/general-unit-test.md`
- PASS `.claude/rules/quality-tiers.md`
- PASS `.claude/rules/tonality.md`

**Language-specific policies evaluated:**
- PASS `.claude/rules/typescript.md`
- PASS `.claude/rules/typescript-suppressions.md`
- N/A Python, PowerShell, and C#: no changed files

**Temporary artifacts cleanup:**
- PASS No temporary file is in the branch diff, and the worktree was clean before this review.

---

## Rejected Scope Narrowing

None. The caller requested a review of the whole branch diff.

## Evidence Location Compliance

PASS. The branch diff lists no path under `artifacts/`. `validate_evidence_locations --root .` exited 0 for the worktree.

---

## 1. General Unit Test Policy Compliance

### 1.1 Core Principles

| Requirement | Status | Evidence |
|---|---|---|
| **Independence** | PASS | `registered-command-ids.test.ts` resets the harness in `beforeEach`. |
| **Isolation** | PASS | Each changed test checks one behavior. |
| **Fast Execution** | PASS | Full extension suite in 30 seconds. |
| **Determinism** | PASS | No clock, random value, network, or wait. |
| **Readability & Maintainability** | PASS | Test names state the scenario; header comments describe the current behavior. |

### 1.2 Coverage and Scenarios

| Requirement | Status | Evidence |
|---|---|---|
| **Baseline Coverage Documented** | PASS | One full local run before any source change, with the recorded fallback reason. |
| **No Coverage Regression** | PASS | Uncovered lines 1831 and uncovered branches 633, both unchanged. The 0.01-point line drop comes from deleted covered lines. |
| **Changed Files Meet Thresholds** | PASS | Lowest: `extension.ts` with 97.16% lines and 88.46% branches. |
| **New Code Coverage** | PASS | The uncovered lines of `extension.ts` (92, 93, 320 to 326, 361, 362, 368, 369) are not changed by this branch. |
| **Comprehensive Coverage** | PASS | Registered ids, migration, synchronous failure, push-down report, README. |
| **Positive Flows** | PASS | Registered ids equal the manifest ids; the migration copies a value. |
| **Negative Flows** | PASS | No id with the old prefix; `US-AC-3` keeps a value set under the new key. |
| **Edge Cases** | PASS | Previous extension absent and installed. |
| **Error Handling** | PASS | `throws synchronously when getConfiguration throws`. |
| **Concurrency** | PASS | `activate returns while the migration promise is pending`. |
| **State Transitions** | PASS | Both migration markers are checked. |

### 1.2.1 Per-Language Coverage Comparison

- TypeScript: Baseline: 97.77% lines -> Post-change: 97.76% lines. Change: -0.01% lines. New/changed-code coverage: 100.00% lines. Disposition: PASS. Evidence: `.dev/active/1389-remove-old-command-aliases/evidence/baseline/jest-extension.2027-01-02T15-26.md` and `.dev/active/1389-remove-old-command-aliases/evidence/qa-gates/final-jest-extension.2027-01-02T15-34.md`. Branches are 95.34% before and after.

This review read the raw report `extensions/drm-harness/coverage/lcov.info` of the final run. Its totals are 80201 of 82032 lines and 12962 of 13595 branches, which agree with the recorded figures. This review also ran a selection through the root `jest` suite, which wrote `coverage/lcov.info` at the worktree root. That file is a selection report and has no repository total.

### 1.3 Test Structure and Diagnostics

| Requirement | Status | Evidence |
|---|---|---|
| **Clear Failure Messages** | PASS | The prefix assertion prints each old id; the fail-before run listed 40. |
| **Arrange-Act-Assert Pattern** | PASS | New and changed cases keep this order. |
| **Document Intent** | PASS | File headers and test names. |

### 1.4 External Dependencies and Environment

| Requirement | Status | Evidence |
|---|---|---|
| **Avoid External Dependencies** | PASS | `vscode`, `node:fs`, and `node:child_process` are mocked. |
| **Use Mocks/Stubs** | PASS | The host and mementos are in-memory doubles. |
| **Environment Stability** | PASS | No temporary file. The only real reads are of committed files. |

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
| **Read existing change plans** | PASS | Research file in the feature folder. |
| **Document the plan** | PASS | `plan.2027-01-02T10-04.md`; all tasks are checked. |

### 2.2 Design Principles

| Requirement | Status | Evidence |
|---|---|---|
| **Simplicity first** | PASS | One module, one type parameter, and one result type are removed. |
| **Reusability** | PASS | The shared pair builder stays. |
| **Extensibility** | PASS | The breaking change is marked in the commit, the changelog, and the README. |
| **Separation of concerns** | PASS | The host is still injected; no `vscode` import was added. |

### 2.3 Module & File Structure

| Requirement | Status | Evidence |
|---|---|---|
| **Cohesive modules** | PASS | The entry now has the single task of starting the migration. |
| **At or below the 800-line hard limit** | PASS | Largest changed code file: 551 logical lines. `config/file-size-baseline.json` is unchanged. |
| **Public vs internal** | PASS | No remaining import of a deleted export. |
| **No circular dependencies** | PASS | One import was removed; none was added in `src/`. |

### 2.4 Naming, Docs, and Comments

| Requirement | Status | Evidence |
|---|---|---|
| **Descriptive names** | PASS | See note I2 of the code review on `LEGACY_COMMAND_PREFIX`, which the spec keeps. |
| **Docs/docstrings** | PASS | No comment in `src/legacy-identity/` or `extension.ts` mentions aliases. |
| **Comment why, not what** | PASS | The comment on the function that is not `async` gives the reason. |

### 2.5 After Making Changes - Toolchain Execution

| Requirement | Status | Evidence |
|---|---|---|
| **1. Formatting** | PASS | `final-static-typescript.2027-01-02T15-33.md`: 0 files to rewrite. |
| **2. Linting** | PASS | Same artifact: 0 findings. |
| **3. Type checking** | PASS | Same artifact: 0 errors, including `typecheck:test`. |
| **4. Testing** | PASS | `final-jest-extension.2027-01-02T15-34.md`: 0 failures. |
| **Full toolchain loop** | PASS | One clean pass. Later commits change only the feature folder. |
| **Explicit reporting** | PASS | Each gate has an artifact with its command and exit code. |

### 2.6 Summary and Documents

| Requirement | Status | Evidence |
|---|---|---|
| **Design choices explained** | PASS | `spec.md` and the research file. |
| **Update supporting documents** | PASS | README section replaced; two changelog entries corrected and one added. |

### 2.7 Repository-Specific Review Rules

| Requirement | Status | Evidence |
|---|---|---|
| **Mirror parity** | PASS | No changed file has a bundle copy. |
| **modified-workflow-needs-green-run** | N/A | No workflow, action, or benchmark path changed. |
| **Process-reduction ledger** | PASS | The deleted tests and the deleted threshold entry belong to deleted code. No gate or evidence is reduced. |
| **Documentation surface check** | N/A | `docs/documentation-estate/docs-profile.json` does not exist at the head. |
| **Coverage exclusions** | PASS | No exclusion entry and no push-down manifest hash changed. |
| **Tier classification** | PASS | `extensions/drm-harness` is T3; `quality-tiers.yml` is unchanged. |
| **Requirement test inventory** | PASS | All 16 rows hold: each named test exists and asserts the requirement, or the reason for no test holds. |
| **Suppressions** | PASS | None added. |
| **Product rename guard** | PASS | Run again by this review: exit 0, zero findings. |

---

## 3. Language-Specific Code Change Policy Compliance

### Section 3A: TypeScript Code Change Policy Compliance

| Requirement | Status | Evidence |
|---|---|---|
| **Prettier, ESLint, TSC** | PASS | 0 findings. |
| **No untyped escape hatch** | PASS | No `any` and no suppression in the added lines. |
| **Floating promises** | PASS | `void activateLegacyIdentity({...})` marks the promise as not awaited. |

---

## 4. Language-Specific Unit Test Policy Compliance

| Requirement | Status | Evidence |
|---|---|---|
| **TypeScript: Jest, `.test.ts`, separate test tree** | PASS | New file `extensions/drm-harness/test/legacy-identity/registered-command-ids.test.ts`. |

---

## 5. Test Coverage Detail

| Unit | Line coverage | Branch coverage | Status |
|---|---|---|---|
| `extensions/drm-harness/src/extension.ts` | 97.16% (445 of 458) | 88.46% (46 of 52) | PASS |
| `extensions/drm-harness/src/legacy-identity/legacy-identity-activation.ts` | 100.00% (71 of 71) | 100.00% (4 of 4) | PASS |
| `extensions/drm-harness/src/legacy-identity/legacy-identity-map.ts` | 100.00% (52 of 52) | 100.00% (2 of 2) | PASS |

---

## 6. Test Execution Metrics

| Metric | Value | Status |
|---|---|---|
| Jest, full extension suite, local | 7746 passed, 0 failed, 1 skipped (also skipped in the baseline) | PASS |
| Jest, selection run by this review | 102 passed, 0 failed, 11 files | PASS |
| Pester, changelog contract test | 24 passed, 0 failed | PASS |

---

## 7. Code Quality Checks

| Check | Command | Result | Status |
|---|---|---|---|
| Format | `npx prettier --check` over the `format` globs | 0 findings | PASS |
| Lint | `npm run lint` | 0 findings | PASS |
| Types | `npm run typecheck` | 0 errors | PASS |
| Root format | `npm run format:check` (this review) | 0 findings | PASS |
| Rename guard | `Invoke-ProductRenameGuard.ps1` (this review) | 0 findings | PASS |

---

## CI Cross-check

CI has not run on this branch. The outcomes are local claims for the comparison at the CI green gate.

| Check | Claimed outcome | Claimed figure | Head | Source |
|---|---|---|---|---|
| drm-harness-extension-tests / drm-harness Extension Tests (type check step) | pass | 0 errors | 5f4eab83a67e6f16b4fc43e6318791c0c4d636db | final-static-typescript.2027-01-02T15-33.md |
| drm-harness-extension-tests / drm-harness Extension Tests (test step) | pass | 0 failed | 5f4eab83a67e6f16b4fc43e6318791c0c4d636db | final-jest-extension.2027-01-02T15-34.md |
| root-typescript-tests / Root TypeScript Tests | pass | selection of 102 tests, 0 failed; root format 0 findings | 5f4eab83a67e6f16b4fc43e6318791c0c4d636db | selection run of this review |
| product-rename-guard / Product Rename Guard | pass | 0 findings | 5f4eab83a67e6f16b4fc43e6318791c0c4d636db | rename-guard.2027-01-02T15-32.md; repeated by this review |

Extension format and lint have no separate CI check; their results rest on the local artifact. No Python file changed, so this review does not rely on the Python total.

---

## 8. Gaps and Exceptions

### Identified Gaps
- No CI result exists for the head. The CI green gate must pass on the final pull request head.
- The integration lane was not run locally, as the test lane rule requires. Both integration files that use the changed doubles were read; they name only current command ids.

### Approved Exceptions
**None.**

### Removed/Skipped Tests
Ten tests of the removed alias behavior are deleted, as the plan lists. No skip is added.

---

## 9. Summary of Changes

The alias registrar, its wiring, and three exports are deleted. `activateLegacyIdentity` returns the migration promise directly. One new test file compares the registered ids with the manifest, and one new case covers the push-down report. README and changelog describe the breaking change.

---

## 10. Compliance Verdict

### Overall Status: COMPLIANT

Coverage verdicts: TypeScript coverage PASS.

### Policy-by-Policy Summary

- PASS General code change policy
- PASS General unit test policy
- PASS TypeScript policies

### Recommendation

**Ready for a pull request. Merge after the CI green gate passes on the final pushed head.**

---

## Appendix A: Test Inventory

- `registered-command-ids.test.ts`: registered ids with the previous extension absent and installed (new)
- `integration-legacy-names.test.ts`: `reports an old command id with the new command prefix token` (new)
- `legacy-identity-activation.test.ts`: `throws synchronously when getConfiguration throws` (new)
- `readme-deprecation-note.test.ts`: removal and examples, update steps, keybindings limit and settings copy (new or replaced)

---

## Appendix B: Toolchain Commands Reference

```bash
# Run by this review
git diff 0a82ff97b439391dd4c2aa725b8866e88d01c9db..HEAD
git grep -lI drmCopilotExtension -- ':!.dev'
poetry run python -m scripts.dev_tools.validate_evidence_locations --root .
pwsh -NoProfile -File scripts/product-rename/Invoke-ProductRenameGuard.ps1
npm run format:check
sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh jest <legacy-identity folder and three test files> --coverage
# Read from artifacts, not repeated
npm run lint
npm run typecheck
sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh jest-extension --coverage
sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/claude-runtime/copilot-layer-retirement.Tests.ps1
```

---

**Audit Completed By:** feature-review
**Audit Date:** 2027-01-02
**Policy Version:** Current (as of audit date)
