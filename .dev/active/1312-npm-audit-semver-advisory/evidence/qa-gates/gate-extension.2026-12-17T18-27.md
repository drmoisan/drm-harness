# Gate verification: manifest `extensions/drm-harness` (P2-T3)

Timestamp: 2026-12-17T18-27
Command: `npx --yes npm@11 ci --ignore-scripts --no-audit --no-fund` in `extensions/drm-harness` (npm 11.21.3), then `pwsh -NoProfile -File scripts/ci/Invoke-NpmAuditGate.ps1 -AuditLevel moderate -ExceptionsPath config/npm-audit-exceptions.json` (worktree-absolute paths, from a `sh` script under SCRATCH)
EXIT_CODE: 0
Output Summary: `npm ci` EXIT_CODE 0 (437 packages). Gate EXIT_CODE 0: `npm audit --omit=dev` exited 0 (0 vulnerabilities), `npm audit --json` exited 0, "NPM Audit Gate: PASS". Fail-before at P0-T4 was exit 1 on GHSA-rfgr-cjwv-66j6 (semver).
