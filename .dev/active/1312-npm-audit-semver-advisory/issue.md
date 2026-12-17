# npm-audit-semver-advisory (Issue #1312)

- Date captured: 2026-12-17
- Author: repository owner
- Status: Promoted -> .dev/active/1312-npm-audit-semver-advisory/ (Issue #1312)

> Automation note: Keep the section headings below unchanged; the promotion tooling maps each of them into the GitHub bug issue template.

- Issue: #1312
- Issue URL: https://github.com/drmoisan/drm-harness/issues/1312
- Last Updated: 2026-12-17
- Work Mode: minor-audit

## Summary

The npm audit gate fails on every branch for the manifests `.` and `extensions/drm-harness` because the lockfiles resolve `semver` versions covered by advisory GHSA-rfgr-cjwv-66j6 (moderate, published 2026-12-15). Separately, the only entry in `config/npm-audit-exceptions.json` (GHSA-fc5q-39xc-vjpf, `picomatch`) expires on 2026-12-18 and will fail the gate from 2026-12-19, although that advisory was withdrawn on 2026-11-18 and no audit reports it.

## Environment

- OS/version: GitHub Actions ubuntu-latest, Node 26.13.0
- Python version: not applicable
- Command/flags used: `scripts/ci/Invoke-NpmAuditGate.ps1 -AuditLevel moderate`
- Data source or fixture: `package-lock.json`, `extensions/drm-harness/package-lock.json`, `config/npm-audit-exceptions.json`

## Steps to Reproduce

1. Run CI on any branch based on `main`.
2. Observe that `npm audit (.)` and `npm audit (extensions/drm-harness)` fail on `semver`.

## Expected Behavior

The gate passes for all three manifests, and the exception file holds no entry for a withdrawn advisory.

## Actual Behavior

The gate fails with an unexcepted `semver` advisory. The locked versions are 6.3.1 and 7.8.5; the patched versions are 6.3.2 and 7.8.6. An expired exception fails the gate even when no audit reports its advisory.

## Logs / Screenshots

- [ ] Attached minimal logs or screenshot
- Snippet: CI run 49966533481, jobs `NPM Audit Gate / npm audit (.)` and `NPM Audit Gate / npm audit (extensions/drm-harness)`

## Impact / Severity

- [x] Blocker
- [ ] High
- [ ] Medium
- [ ] Low

## Suspected Cause / Notes

Both patched versions satisfy the ranges that the dependents declare, so a lockfile refresh is sufficient and no `package.json` override is needed. The test `NAG-EXC-COMMITTED-FILE` in `tests/scripts/ci/NpmAuditGate.Tests.ps1` pins the single committed exception and changes with it.

## Acceptance Criteria

- [ ] Every `semver` entry in `package-lock.json` and `extensions/drm-harness/package-lock.json` is at 6.3.2 or later in major 6, or 7.8.6 or later in major 7, and no other package entry changes.
- [ ] `config/npm-audit-exceptions.json` keeps `version` 1 and has an empty `exceptions` array.
- [ ] `NAG-EXC-COMMITTED-FILE` asserts that the committed file is valid and has zero entries, and the npm audit gate Pester files pass.
- [ ] `npm ci` succeeds from both changed lockfiles, and the gate script exits 0 for `.`, `extensions/drm-harness`, and `packages/mcp-server`.

## Proposed Fix / Validation Ideas

Refresh `semver` with `npm update semver --package-lock-only --ignore-scripts` using a current npm (the host npm 9 drops `license` fields), empty the exception array, and update the one test that pins it.

## Next Step

- [ ] Promote to GitHub issue (bug-report template)
- [ ] Move to active fix folder / branch
