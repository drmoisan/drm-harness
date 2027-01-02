# Code Review: Release flow selects major or minor bump (#1387)

**Review Date:** 2027-01-02
**Reviewer:** feature-review
**Feature Folder:** `.dev/active/1387-release-flow-selects-major-or-minor-bump`
**Base Branch:** `origin/main` (merge base `0a82ff97b439391dd4c2aa725b8866e88d01c9db`)
**Head Branch:** `feature/release-flow-selects-major-or-minor-bump-1387` (`6019fcd3593ac9e95b94cb29f16ab05a84ce8420`)
**Review Type:** Initial review, full branch diff

---

## Executive Summary

The level goes from the task or command line through both scripts to both `npm version` calls. The set of values is closed and case-sensitive, and the default keeps the former behavior. No step after the bump depends on the patch number.

No blocking or major finding is open. There is one minor finding and three informational findings.

**Top 3 risks:**
1. A repeated major run costs a major number. The documents state the rule; the scripts do not prevent a repeat (M1).
2. The first real use of `major` is a real release, because no test runs npm itself.
3. Consumers that start the MCP package without a version receive 3.0.0 when it becomes `latest`.

**PR readiness recommendation:** **Go.** Open the pull request and merge after the CI gate passes.

---

## Findings Table

| Severity | File | Location | Finding | Recommendation | Rationale | Evidence |
|---|---|---|---|---|---|---|
| Minor | `scripts/dev-tools/Invoke-FullRelease.ps1` | Help, `Recovery:`; step 2 of `Invoke-FullReleaseGuarded` | M1. After a run that is not merged, the checkout stays on the release branch, which already has the bump. This script does not check the branch. If the owner closes the pull request, as the help says, and starts the script or its task again without returning to `main`, the new branch starts from the bumped commit and a second `major` gives 4.0.0. | In a later change, add "and check out an up-to-date `main`" to the help, or refuse a start from another branch. Until then, use the full flow, which refuses a start from any branch other than `main`. | The missing branch check existed before, but a repeat then cost only a patch number. The criterion text for the recovery rule is met. | `checkout -b` uses the current HEAD; `Invoke-FullReleaseFlowGuarded` has the `main` check and this script does not |
| Info | `scripts/dev-tools/Invoke-FullReleaseFlow.ps1` | Help, `Recovery:` | I1. The help of both scripts says never to repeat the flow after the merge. The exception for `VERSION_CONSUMED_ELSEWHERE` is only in `README.md` and `PUBLISHING.md`. | Add the exception to the help if it is edited again. | The message of the tag-push script says to bump again, so a reader of the help alone sees two different instructions. | Comparison of the help with both documents and `Invoke-ReleaseTagPush.ps1` |
| Info | `extensions/drm-harness/PUBLISHING.md` | `## One-Time Setup`, steps 2 and 4; `### Authentication failure` | I2. These sections still describe a personal access token. CI publishes with OIDC, and no local command publishes now. | Correct them in a separate documentation change. | The text existed before this branch and the spec does not include it. The self-review records it. | `## CI/CD` of the same file |
| Info | `extensions/drm-harness/CHANGELOG.md` | `[Unreleased]`, settings migration entry | I3. The entry says that the deprecated command aliases are removed in the next release. They are still registered. | The owner decides this before the 3.0.0 release. | The spec places it out of scope, but a major release is the usual place for such a removal. | Research finding A4; CHANGELOG line 12 |

No covered file reaches the 700-line tier.

---

## Implementation Audit

### `Invoke-FullRelease.ps1`

- Both npm calls use the same variable, so the two packages cannot get different levels in one run.
- The level is one element of an argument array. No command text is built.
- Validation on the function also protects callers that dot-source the script.

### `Invoke-FullReleaseFlow.ps1`

- Only the release child gets the level. `Invoke-ReleaseTagPush.ps1` has no such parameter and is called as before.
- The new parameter is after `RepoRoot`, so positional callers keep their meaning.
- The checks for token, clean tree, branch, `origin/main`, check wait, and merge are unchanged in the diff.

### Steps after the bump

This review read these steps itself and agrees with the research table:

- `Set-CodexMcpVersionPin` and `Get-PinnedMcpServerVersion` accept any major number. The substitution uses a named group, so a version that starts with a digit is safe.
- The tag-push script builds both tags from the manifests and compares exact names.
- `publish-mcp-npm.yml` removes the prefix and requires equality with the manifest.
- Reconciliation compares `[System.Version]` values, and the floor 2.0.4 is below 3.0.0.
- The release allowance file for hooks does not exist in this repository.
- The tags `v3.0.0`, `v3.1.0`, `mcp-server-v3.0.0`, and `mcp-server-v3.1.0` do not exist on origin. The npm registry was not queried.

### Tasks and documents

- Both tasks share one pick list with the default `patch`.
- `PUBLISHING.md` no longer names options that `Publish-DrmHarnessExtension.ps1` does not have.

---

## Test Quality Audit

- The refusal tests assert the error id, so they fail before the change, when the parameter is unknown.
- The entry-point tests detect a level that is accepted but not passed on. The executor found and corrected an error in their first form and recorded a new fail-before run.
- The 2.0.6 to 3.0.0 test uses the real version and pin functions over mocked file access, and checks both configurations, the commit message, the title, and the body.
- The document tests read only the section for the flow, so text elsewhere cannot satisfy them.

---

## Security / Correctness Checks

| Check | Status | Evidence |
|---|---|---|
| No secrets in code | PASS | Diff read; leak scan with 0 failures |
| No unsafe process or command construction | PASS | Closed value set; argument array |
| Input validation at boundaries | PASS | `ValidateSet` with `IgnoreCase = $false` in four places |
| Error handling remains explicit | PASS | Exit 1 for a refused level, 2 for a refused confirmation |
| No release action on the branch | PASS | Both manifests, lockfiles, and Codex configurations are absent from the diff |

---

## Research Log

No external research was required.

---

## Verdict

No correction is required before the merge.
