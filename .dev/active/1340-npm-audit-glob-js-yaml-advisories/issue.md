# npm-audit-glob-js-yaml-advisories (Issue #1340)

- Date captured: 2026-12-31
- Author: repository owner
- Status: Promoted -> .dev/active/1340-npm-audit-glob-js-yaml-advisories/ (Issue #1340)

> Automation note: Keep the section headings below unchanged; the promotion tooling maps each of them into the GitHub bug issue template.

- Issue: #1340
- Issue URL: https://github.com/drmoisan/drm-harness/issues/1340
- Last Updated: 2026-12-31
- Work Mode: minor-audit

## Summary

The npm audit gate fails for the manifests `.` and `extensions/drm-harness` on every branch, because both lockfiles resolve `glob` 14.0.7 and `js-yaml` 4.3.2, which advisories published on 2026-12-30 cover. The failure blocks every pull request, starting with #1338.

## Environment

- OS/version: GitHub Actions ubuntu-latest
- Python version: not applicable
- Command/flags used: `scripts/ci/Invoke-NpmAuditGate.ps1 -AuditLevel moderate`
- Data source or fixture: `package.json`, `package-lock.json`, `extensions/drm-harness/package.json`, `extensions/drm-harness/package-lock.json`

## Steps to Reproduce

1. Run CI on any branch based on `main`.
2. Observe that `npm audit (.)` and `npm audit (extensions/drm-harness)` fail.

## Expected Behavior

The gate passes for all three manifests.

## Actual Behavior

The gate fails. Advisories that apply to the locked versions:

- `js-yaml` 4.3.2: GHSA-2xrw-5p2q-h55j (high), fixed in 4.3.3.
- `glob` 14.0.7: GHSA-c2rc-mfgr-7g6v (moderate, fixed in 14.0.9 and 15.0.3), GHSA-hp5p-9wvv-f553 (moderate, fixed in 14.0.8 and 15.0.1), GHSA-ph72-6qx5-m2gq (moderate, fixed in 15.0.5), and GHSA-w4g8-mp59-hhc3 (low, fixed in 15.0.14).
- `hono` 4.13.18: GHSA-fchq-xxfc-3c5m (low, below the gate threshold), fixed in 4.13.26.

## Logs / Screenshots

- [ ] Attached minimal logs or screenshot
- Snippet: CI run 53012658285 on pull request #1338

## Impact / Severity

- [x] Blocker
- [ ] High
- [ ] Medium
- [ ] Low

## Suspected Cause / Notes

Both manifests pin these packages through `overrides`: `glob` `^14.0.3`, `js-yaml` `^4.2.0`, and `hono` `^4.12.27`. No 14.x release of `glob` clears every advisory, so its override must move to 15.x. `glob` and `js-yaml` are development dependencies. Packages that use `glob` declare `^13.0.6`, `^13.0.0`, or `^10.4.1`, and already run on 14.x through the override, so Jest, its coverage output, c8, mocha, and the VS Code test CLI need checking on 15.x. `glob` 15.0.20 supports Node 20 and Node 22 or later.

## Proposed Fix / Validation Ideas

- [ ] Raise the overrides in both manifests to `glob` `^15.0.14`, `js-yaml` `^4.3.3`, and `hono` `^4.13.26`, and refresh both lockfiles without unrelated changes.
- [ ] Add no entry to `config/npm-audit-exceptions.json`.
- [ ] `npm ci` succeeds from both lockfiles, and the gate script exits 0 for all three manifests.
- [ ] Both Jest suites pass with the same test count and equivalent coverage, and the CI jobs that use c8, mocha, and the VS Code test CLI pass.

## Acceptance Criteria

- [x] AC-1: The overrides in `package.json` and `extensions/drm-harness/package.json` are `glob` `^15.0.14`, `js-yaml` `^4.3.3`, and `hono` `^4.13.26`, and both lockfiles are refreshed without unrelated changes.
- [x] AC-2: `config/npm-audit-exceptions.json` is unchanged and the audit gate is not weakened.
- [x] AC-3: `npm ci` succeeds from both lockfiles, and the gate script exits 0 for all three manifests (`.`, `extensions/drm-harness`, `packages/mcp-server`).
- [x] AC-4: Both Jest suites pass with the same test and suite counts as the baseline, the same coverage file list, and no coverage drop.
- [ ] AC-5: `c8`, `mocha`, and `@vscode/test-cli` each complete a file-discovery operation on the installed `glob` 15.x. No package script or CI job runs these tools, so this is a local check.
- [ ] AC-6 (CI-dependent): The `npm audit` jobs, both TypeScript test jobs, and `CI Required Gate` pass on the pull request head.

## Next Step

- [ ] Promote to GitHub issue (bug-report template)
- [ ] Move to active fix folder / branch
