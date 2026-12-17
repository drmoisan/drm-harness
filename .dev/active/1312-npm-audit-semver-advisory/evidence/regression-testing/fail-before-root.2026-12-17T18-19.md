# Fail-before proof: manifest `.` (P0-T3)

Timestamp: 2026-12-17T18-19
Command: `npx --yes npm@11 ci --ignore-scripts --no-audit --no-fund` in the repository root (npm 11.21.3), then `pwsh -NoProfile -File scripts/ci/Invoke-NpmAuditGate.ps1 -AuditLevel moderate -ExceptionsPath config/npm-audit-exceptions.json` (worktree-absolute paths, run from a `sh` script under SCRATCH)
EXIT_CODE: 1
Output Summary: `npm ci` exited 0 (512 packages). The gate exited 1: `npm audit --omit=dev` exited 0 with 0 vulnerabilities; the full `npm audit --json` exited 1; summary line "NPM Audit Gate: FAIL NPM_AUDIT_UNEXCEPTED_ADVISORY: advisories at or above 'moderate' with no exception: GHSA-rfgr-cjwv-66j6 (semver, moderate)". Informational: exception GHSA-fc5q-39xc-vjpf (picomatch) unused, expires 2026-12-18.

ExpectedExitCode is omitted (default 0): this artifact records the failing run, which is the fail-before proof.
