# Feature Audit: npm audit gate failure on minimatch advisory GHSA-p9q2-3w37-w9wr (#1323)

- Reviewer: feature-review agent
- Audit date: 2026-12-30 (UTC)
- Work mode: `minor-audit` (from `issue.md`); the acceptance-criteria source is the `## Acceptance Criteria` section of `issue.md`

## Scope and Baseline

- Base branch: `main`, resolved as `origin/main` at `696130fdbac9402238f509e40afe9416520ed2b7`.
- Head: `73d332ccc4aa12450e7d3198cefe4e37a96403dd`, branch `bug/npm-audit-minimatch-advisory-1323`. No pull request exists yet.
- Scope: the full branch diff against the merge base.
- Baseline behavior: both lockfiles resolve `minimatch` 11.0.10, and `Invoke-NpmAuditGate.ps1 -AuditLevel moderate` exits 1 for `.` and `extensions/drm-harness` with `NPM_AUDIT_UNEXCEPTED_ADVISORY` naming GHSA-p9q2-3w37-w9wr (evidence/regression-testing/fail-before-root.2026-12-30T19-26.md and fail-before-extension.2026-12-30T19-26.md).

## Acceptance Criteria Inventory

### Acceptance criteria

- issue.md `## Acceptance Criteria`, AC-1 to AC-4 (4 items), numbered here in order of appearance. All four are marked as delivered at the head.

## Acceptance Criteria Evaluation

| ID | Criterion (short) | Status | Evidence |
|---|---|---|---|
| AC-1 | `overrides.minimatch` is `^11.0.25` in `package.json` and `extensions/drm-harness/package.json` | PASS | `git diff` shows one changed line per file, `"minimatch": "^11.0.3"` to `"minimatch": "^11.0.25"`; reviewer read of both diffs |
| AC-2 | Every `minimatch` entry in both lockfiles is 11.0.25 or later, and no unrelated package entry changes | PASS | One `node_modules/minimatch` entry per lockfile, at 11.0.31 (reviewer grep and diff). Two further entries change: `@isaacs/nonrecursive-glob-match` 1.1.0 to 1.1.14 and `brace-expansion` 5.0.12 to 5.1.6. Both are dependencies that the new `minimatch` entry declares (`^1.1.14`, `^5.1.6`), and `brace-expansion` is required by no other lockfile entry, so neither is unrelated. Recorded in evidence/other/lockfile-refresh-deviation.2026-12-30T19-26.md and lockfile-refresh-brace-expansion.2026-12-30T19-34.md |
| AC-3 | `config/npm-audit-exceptions.json` is unchanged and holds no exception for GHSA-p9q2-3w37-w9wr | PASS | Zero diff lines in `config/`; zero occurrences of `GHSA-p9q2` in the file (reviewer `git diff` and `grep -c`) |
| AC-4 | `npm ci` succeeds from both changed lockfiles, and the gate script exits 0 for `.`, `extensions/drm-harness`, and `packages/mcp-server` | PASS | evidence/qa-gates/gate-root.2026-12-30T19-34.md, gate-extension.2026-12-30T19-34.md, and gate-mcp-server.2026-12-30T19-34.md record exit 0 for `npm ci` and the gate on the final lockfiles. The CI job will confirm on the pull request; that confirmation is not a precondition of this criterion as written |

### Interpretation note on AC-2

The criterion reads "no unrelated package entry changes". The two transitive moves are related: each is a declared dependency of the patched `minimatch`, and the old versions do not satisfy the declared ranges. The plan anticipated this case ("a dependency of the new minimatch that npm requires to change is recorded there as well") and the evidence records it. The reviewer evaluated the criterion on that reading and rates it PASS. A stricter reading, in which only the `minimatch` entry may change, cannot be met by any lockfile that satisfies `npm ci`.

## Scope Boundary Check

- Changed files outside the feature folder: `package.json`, `extensions/drm-harness/package.json`, `package-lock.json`, `extensions/drm-harness/package-lock.json`, and the promotion record `.dev/potential/promoted/2026-12-30-npm-audit-minimatch-advisory.md`.
- No test, source, configuration, or exception file changed. `packages/mcp-server` is untouched and passes the gate.

## Summary

- PASS: 4
- PARTIAL: 0
- FAIL: 0
- UNVERIFIED: 0
- Recommendation: proceed to push, pull request, and CI. No remediation required.

## Acceptance Criteria Check-off

- Newly marked by this review: none.
- Confirmed PASS and already marked in issue.md: AC-1, AC-2, AC-3, and AC-4.
- Not met: none.

### AC Status Summary

- Source: `.dev/active/1323-npm-audit-minimatch-advisory/issue.md`
- Total AC items: 4
- Verified as delivered: 4
- Remaining: 0
- Items remaining: none
