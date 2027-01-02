# Self-review (issue #1377)

Timestamp: 2027-01-02T18-34
Command: `git diff 9d5094026...183f0226b` walked against the three bundled templates from `resolve_policy_audit_template_asset` (`template`, `code-review-template`, `feature-audit-template`)
EXIT_CODE: 0

- Merge base: `9d5094026`; reviewed head: `183f0226b`. Later commits change only the feature folder.
- Languages with code changes: PowerShell. The branch changes no Python and no TypeScript file.
- This is the executor's own review. It does not replace the independent feature review.

Output Summary: no FAIL row remains. The items that need the CI results of the pull request head (AC8, AC9) stay open until S9.

## Effect on older UX handoffs (for the pull request text and the release note)

**A rerun over a UX handoff that was written before this fix can end with `TARGET_EXISTS_DIFFERENT`.** The writer then writes nothing. The cause is the citation order: for a manifest whose citations were out of order, the fix changes `handoff-citations.json`, the "Approved Artifacts" lines, the order of the shared-foundation lines, and `UX Handoff Manifest SHA-256`. For all other manifests the output stays the same. The user compares the named file with the approved scope and asks the owner before replacing an earlier handoff. `extensions/drm-harness/CHANGELOG.md` states this under `## [Unreleased]`, `### Fixed`.

## Policy audit: unit tests

| Item | Status | Evidence |
| --- | --- | --- |
| Independence | PASS | The new cases share no state and passed in two different shard layouts (gate P2 and the full run). |
| Isolation | PASS | Each new case calls one function. |
| Fast execution | PASS | The slowest changed test file took 4.56 s in the full local run. |
| Determinism | PASS | Fixed in-memory inputs; no clock, no random value. |
| Readability | PASS | Each name states the behavior and the input order. |
| Baseline coverage documented | PASS | `evidence/baseline/ci-baseline.pester.2027-01-02T17-56.md`: 97.42% of lines repo-wide. |
| No coverage regression | PASS | Every changed executable line is covered (`coverage-delta`). S9 compares CI with CI. |
| Changed files meet thresholds | PASS | Each of the eight modules has at least 99% line coverage. |
| New code coverage of at least 90% | PASS | 100% of the changed executable lines. |
| Comprehensive coverage | PASS | One case for each of the seven sites and seven cases for the helper. |
| Positive flows | PASS | Items stay with their keys at each site. |
| Negative flows | PASS | Unequal counts throw `DOCS_IDENTITY_INPUT_INVALID`. |
| Edge cases | PASS | Empty collection, one item, null item, empty key, equal keys, uppercase before lowercase. |
| Error handling | PASS | The count check is tested for its message. |
| Concurrency | N/A | The functions are synchronous and hold no shared state. |
| State transitions | N/A | The functions are stateless. |
| Clear failure messages | PASS | The fail-before run shows the expected and the actual list with the differing index. |
| Arrange-Act-Assert | PASS | Inspected in the diff. |
| Document intent | PASS | The names state the intent. |
| No external dependencies | PASS | No file, network, or process access in the new cases. |
| Mocks and stubs | N/A | The new cases use no mock. |
| Environment stability | PASS | No temporary file, environment variable, or working directory is used. |
| Pre-submission review | PASS | This document. |

## Policy audit: code change

| Item | Status | Evidence |
| --- | --- | --- |
| Clarify the objective | PASS | `issue.md` and `spec.md`. |
| Read existing change plans | PASS | The plan of record was executed in order. |
| Document the plan | PASS | `plan.2027-01-02T11-50.md`. |
| Simplicity first | PASS | One helper with a guard, one loop, and a return, and one line changed at each docs site. |
| Reusability | PASS | The six docs sites share one helper; the UX site uses a local cast for the reason given in the spec section "Decisions". |
| Extensibility | PASS | The helper takes named parameters; no existing signature changes. |
| Separation of concerns | PASS | The helper is pure. |
| Cohesive modules | PASS | `DocsSurface.psm1` already holds the shared docs functions. |
| At or below the 800-line hard limit | PASS | `DocsSurface.psm1` has 473 lines and the largest changed test file 496. |
| Public and internal functions | PASS | One new export, in the existing export list. |
| No circular dependencies | PASS | All six analyzer modules already imported `DocsSurface.psm1`. |
| Descriptive names | PASS | `Get-DocsOrdinalSortedItem`, `Item`, `Key`. |
| Docstrings | PASS | The helper has comment-based help. |
| Comments give the reason | PASS | The UX comment states why the casts are necessary. |
| Formatting | PASS | 1351 files, 0 rewritten. |
| Linting | PASS | 1343 files, 0 findings. |
| Type checking | N/A | PowerShell has no type checker. |
| Testing | PASS | Final full run: 46427 passed, 0 failed, 13 skipped of 46440. |
| Full toolchain loop | PASS | The second pass is clean from format to tests. The first pass had one test failure caused by the missing `python` command of the host (`final-qc-pester`). |
| Explicit reporting | PASS | `final-qc-static.powershell` and `final-qc-pester`. |
| Summarize changes | PASS | Commit messages and the changelog entry. |
| Design choices explained | PASS | The spec section "Decisions". |
| Update supporting documents | PASS | The changelog entry, which is the caller's addition to the plan. |
| Provide next steps | PASS | S9 verifies AC8 and AC9, and reads the CI result of `DocsReferenceIntegration.Tests.ps1` (row PF-001), which is an integration-lane file that no local run executes. |
| Temporary artifacts cleanup | PASS | Helper scripts are only under `SCRATCH`; none is committed. |

## Policy audit: PowerShell

| Item | Status | Evidence |
| --- | --- | --- |
| Invoke-Formatter and PSScriptAnalyzer | PASS | See "Formatting" and "Linting". |
| Fix all findings | PASS | There was no finding. |
| PowerShell 5.1 compatible | N/A | The repository requires PowerShell 7 or later. |
| Advanced functions | PASS | `CmdletBinding` and `OutputType`. |
| Parameter validation | PASS | Mandatory parameters with explicit empty and null rules; the count check throws. |
| Avoid global state | PASS | None used. |
| Error handling | PASS | A specific error; no catch block. |
| Approved verbs | PASS | `Get`. |
| Pester v6 through PoshQC | PASS | Every run used the launcher suite `pester`. |
| Test location mirrors the source | PASS | The eight existing mirrored test files were extended. |
| Test naming and structure | PASS | One new `Describe`; the other cases are in the existing blocks. |
| No alternative test runner | PASS | Launcher suites only. |
| Python, Bash, and JSON sections | N/A | No such file changes. The mirror tests in pytest and Jest pass. |

## Code review

| Item | Status | Evidence |
| --- | --- | --- |
| Findings table | PASS | No Blocker, Major, or Minor finding. |
| No secrets in code | PASS | Diff inspection, and the leak scan with 0 failures. |
| No unsafe subprocess or command construction | N/A | The diff starts no process. |
| Input validation at boundaries | PASS | The helper checks the counts. |
| Error handling remains explicit | PASS | See above. |
| Configuration and path handling | N/A | The diff changes neither. |
| Test quality | PASS | Each test fails before the fix for the stated reason and passes after it. |
| Research log | PASS | `research/2027-01-02T16-56-unsorted-inputs-research.md`; no external research was needed during execution. |

- Info: the spec states that the PowerShell overload selection was not inspected. The fix does not depend on it, because tests confirm the result.
- Info: a key that contains a line feed is outside the contract of the helper.

## Feature audit

| Item | Status | Evidence |
| --- | --- | --- |
| AC1 | PASS | `fail-before` and `pass-after` name one test for each site. |
| AC2 | PASS | `scope-and-parity`: the search has no match, and each docs site calls the helper. |
| AC3 | PASS | The seven helper cases in `DocsSurface.Tests.ps1`. |
| AC4 | PASS | The golden test passes; no golden file, fixture, or pack manifest changes. |
| AC5 | PASS | `phase-gate.P2` and `scope-and-parity`. |
| AC6 | PASS | The test diff has 135 added and 0 removed lines, and no skip. |
| AC7 | PASS | `final-qc-static.powershell`, `final-qc-pester`, and `coverage-delta`. |
| AC8 | N/A | S9 verifies it on CI. The line limit is met, and the local times are below 60 seconds. |
| AC9 | N/A | S9 verifies it on CI. |
| Scope matches the spec | PASS | Only Write Set and feature-folder paths change, plus the changelog entry that the caller added. |

## Additional rows

| Item | Status | Evidence |
| --- | --- | --- |
| Superseded statements | PASS | Searched tracked Markdown and module files for the two-array sort, the helper name, and the citation order. One other statement exists: the comment in `.claude/lib/docs/DocsPythonNativeProtocol.psm1` that the paired-array overload leaves the items unsorted. It is still correct. No document states the old citation order. |
| Multi-runtime edge values | N/A | The changed rule exists only in PowerShell. The Codex and Claude copies are the same PowerShell files. |
