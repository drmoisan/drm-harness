# npm-audit-minimatch-advisory (Issue #1323)

- Date captured: 2026-12-30
- Author: repository owner
- Status: Promoted -> .dev/active/1323-npm-audit-minimatch-advisory/ (Issue #1323)

> Automation note: Keep the section headings below unchanged; the promotion tooling maps each of them into the GitHub bug issue template.

- Issue: #1323
- Issue URL: https://github.com/drmoisan/drm-harness/issues/1323
- Last Updated: 2026-12-30
- Work Mode: minor-audit

## Summary

The npm audit gate fails on `main` and on every branch based on it for the manifests `.` and `extensions/drm-harness`, because both lockfiles resolve `minimatch` 11.0.10, which advisory GHSA-p9q2-3w37-w9wr (moderate, published 2026-12-30) covers. The failure blocks the 2.0.6 release pull request #1322.

## Environment

- OS/version: GitHub Actions ubuntu-latest
- Python version: not applicable
- Command/flags used: `scripts/ci/Invoke-NpmAuditGate.ps1 -AuditLevel moderate`
- Data source or fixture: `package.json`, `package-lock.json`, `extensions/drm-harness/package.json`, `extensions/drm-harness/package-lock.json`

## Steps to Reproduce

1. Run CI on `main` or on any branch based on it.
2. Observe that `npm audit (.)` and `npm audit (extensions/drm-harness)` fail on `minimatch`.

## Expected Behavior

The gate passes for all three manifests.

## Actual Behavior

The gate fails with `NPM_AUDIT_UNEXCEPTED_ADVISORY: advisories at or above 'moderate' with no exception: GHSA-p9q2-3w37-w9wr (minimatch, moderate)`. The locked version is 11.0.10; the advisory covers `>= 11.0.0, < 11.0.25`, and the first patched version is 11.0.25.

## Logs / Screenshots

- [ ] Attached minimal logs or screenshot
- Snippet: CI run 52794526378 on `main` and CI run 52798179725 on pull request #1322, jobs `NPM Audit Gate / npm audit (.)` and `NPM Audit Gate / npm audit (extensions/drm-harness)`

## Impact / Severity

- [x] Blocker
- [ ] High
- [ ] Medium
- [ ] Low

## Suspected Cause / Notes

Both manifests pin `minimatch` through an `overrides` entry of `^11.0.3`, which already admits the patched version, so the lockfile entries are stale. `minimatch` is a development dependency only (eslint, jest, mocha, c8, glob); `npm audit --omit=dev` exits 0. `packages/mcp-server/package-lock.json` holds no `minimatch` entry.

## Acceptance Criteria

- [ ] The `minimatch` override in `package.json` and in `extensions/drm-harness/package.json` is `^11.0.25`, so a lockfile cannot resolve a vulnerable version.
- [ ] Every `minimatch` entry in `package-lock.json` and `extensions/drm-harness/package-lock.json` is 11.0.25 or later, and no unrelated package entry changes.
- [ ] `config/npm-audit-exceptions.json` is unchanged and holds no exception for GHSA-p9q2-3w37-w9wr.
- [ ] `npm ci` succeeds from both changed lockfiles, and the gate script exits 0 for `.`, `extensions/drm-harness`, and `packages/mcp-server`.

## Proposed Fix / Validation Ideas

Raise the `minimatch` override to `^11.0.25` in both manifests and refresh `minimatch` with `npm update minimatch --package-lock-only --ignore-scripts` using a current npm (an older npm drops `license` fields from the lockfile).

## Next Step

- [ ] Promote to GitHub issue (bug-report template)
- [ ] Move to active fix folder / branch
