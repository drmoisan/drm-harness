# Self-Review (P2-T4)

Timestamp: 2027-01-02T14-34
Command: git diff origin/main...HEAD; git grep -niE "patch-bump|patch bump|-VersionBump"; template selectors template, code-review-template, feature-audit-template
EXIT_CODE: 0
Output Summary: no FAIL row.

The templates were resolved only through resolve_policy_audit_template_asset with the three selectors above. Scope: the diff from the merge base of origin/main and HEAD.

## Policy Audit (selector: template)

| Item | Result | Evidence |
|---|---|---|
| 1.1 Independence, isolation, speed, determinism, readability | PASS | Each test sets its own mocks; the 53 new cases run in under 10 seconds with the rest of the phase gate; no clock, network, or random input is asserted |
| 1.2 Baseline coverage documented | PASS | evidence/baseline/ci-baseline |
| 1.2 No coverage regression | PASS | Both scripts have the baseline figure (91.35 and 94.37). The repository comparison is CI against CI at S9 |
| 1.2 Changed files meet thresholds | PASS | 91.35 and 94.37, threshold 85 |
| 1.2 New code coverage | N/A | No new production file. Of 6 changed executable lines, 5 are covered. The sixth is the existing RepoRoot default, which gained a trailing comma and has no recorded hit; see the pester artifact |
| 1.2 Positive, negative, edge, and error flows | PASS | Levels patch, minor, major, and omitted; refused values Major, MAJOR, premajor, and empty |
| 1.2 Concurrency and state transitions | N/A | The scripts are sequential and keep no state |
| 1.3 Clear messages, Arrange-Act-Assert, documented intent | PASS | Exact argument-list assertions; refusal tests assert the error id |
| 1.4 External dependencies and environment | PASS | All git, gh, npm, and child-script seams are mocked; no temporary file; no process is started |
| 1.5 Pre-submission review | PASS | This file |
| 2.1 Objective and plan | PASS | spec.md, user-story.md, and the approved plan |
| 2.2 Design principles | PASS | One validated parameter with a default; no new abstraction |
| 2.3 File structure and size | PASS | 377 and 468 lines for the scripts; 203, 138, and 124 for the new tests |
| 2.4 Naming, docs, comments | PASS | Comment-based help states the level, the default, and the recovery rule |
| 2.5 Toolchain | PASS | evidence/qa-gates: powershell-static, pester, pytest |
| 2.6 Supporting documents | PASS | README.md and PUBLISHING.md |
| 3A and 4A Python | N/A | No Python file changed |
| 3B.1 Format and analyzer | PASS | 0 rewritten files, 0 findings |
| 3B.1 PowerShell compatibility | PASS | ValidateSet with IgnoreCase works in PowerShell 7, which the repository requires |
| 3B.2 Design and safety | PASS | CmdletBinding, parameter validation, no global state |
| 3B.3 Structure, verbs, comments | PASS | No function was added or renamed |
| 3C Bash | N/A | No shell file changed |
| 3D JSON | N/A | .vscode/tasks.json holds comments and is not a governed strict JSON file; the contract suite parses it |
| 4B Pester use, mocking, location, naming | PASS | Tests mirror scripts/dev-tools and use the existing seams |
| CI cross-check | N/A | No CI run exists before the pull request |

## Code Review (selector: code-review-template)

| Item | Result | Evidence |
|---|---|---|
| Public API compatibility | PASS | The new parameter is optional and last, so named and positional callers keep working |
| No secrets in code | PASS | None in the diff |
| No unsafe command construction | PASS | The level is one element of an argument array and comes from a closed set |
| Input validation at boundaries | PASS | Case-sensitive ValidateSet on both scripts and both guarded functions |
| Error handling remains explicit | PASS | Binding error before any call; exit 1, not 2, in both binding-exit-code artifacts |
| Configuration and path handling | PASS | The task passes an input value from a pick list |
| Test quality | PASS | fail-before artifacts show every new level, refusal, pass-through, and help test failing before the change |
| Release safety | PASS | No release, real bump, tag push, or publish ran; both scripts were started only with the token no and a refused level |

## Feature Audit (selector: feature-audit-template)

| Criterion | Result | Evidence |
|---|---|---|
| AC-1 level reaches npm version for both packages; default patch | PASS | FR "passes the <Level> level to npm version for both packages", "passes patch to npm version for both packages when BumpLevel is omitted" |
| AC-2 other values refused before any call | PASS | FR and FLOW refusal tests, 16 cases; binding-exit-code artifacts |
| AC-3 flow passes the level unchanged | PASS | FLOW "passes the <Level> level unchanged to Invoke-FullRelease.ps1"; the updated default assertion in Invoke-FullReleaseFlow.Tests.ps1 |
| AC-4 existing rules unchanged | PASS | The existing suites pass; the only edited existing assertion is the child argument list |
| AC-5 verdict for every later step; 2.0.6 to 3.0.0 proven | PASS | Research step table, confirmed below; FR "pins and reports 3.0.0 when major is applied to 2.0.6" |
| AC-6 tasks and documents describe the level | PASS | DOC task and "<Document> describes the bump level" tests; both help tests |
| AC-7 recovery rule in help and both documents | PASS | DOC "<Document> states both recovery cases"; both help tests |

Research step table, the seven later steps of AC-5:

| Later step | Verdict in the table |
|---|---|
| Version pins | Safe (Set-CodexMcpVersionPin) |
| Release branch name | Safe (Get-ReleaseBranchName) |
| Pull request title | Safe (commit message, PR title, PR body) |
| Tag push | Safe in code; the retry text needs a document note, which both documents now have |
| Publish workflows | Safe (publish-extension.yml, publish-mcp-npm.yml, Wait-PinnedMcpServerVersion.ps1) |
| Verification | Safe (Invoke-ReleaseVerification.ps1, Invoke-ReleaseReconciliation.ps1, verify-published-releases.yml) |
| Release hooks | Safe; inactive in this repository |

## Additional Rows

| Item | Result | Evidence |
|---|---|---|
| Superseded statements | PASS | Updated: both scripts, both full-release tasks, PUBLISHING.md. No -VersionBump text remains outside the test that forbids it. Still correct: Invoke-MarketplacePublish.ps1 and the task "Release: Open Extension Version-Bump PR", which always bump by patch and are out of scope. Also still correct: the README tag-push text |
| Multi-runtime edge values | N/A | The rule exists in PowerShell only |
| Files that must be absent from the diff | PASS | Both package manifests, both lockfiles, both Codex configurations, Invoke-ReleaseTagPush.ps1, and Invoke-MarketplacePublish.ps1 are absent |
| Requirement test inventory | PASS | Every TEST row exists and passes in the final pester and pytest runs |

## Observation (no action in this item)

- The one-time setup of PUBLISHING.md still describes a personal access token for vsce. The routine flow does not use it, because CI publishes with a short-lived OIDC credential. The plan does not cover that section.
