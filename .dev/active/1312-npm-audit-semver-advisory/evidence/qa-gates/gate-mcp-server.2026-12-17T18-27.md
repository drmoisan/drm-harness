# Gate verification: manifest `packages/mcp-server` (P2-T4)

Timestamp: 2026-12-17T18-27
Command: `npx --yes npm@11 ci --ignore-scripts --no-audit --no-fund` in `packages/mcp-server` (npm 11.21.3; its lockfile is unchanged), then `pwsh -NoProfile -File scripts/ci/Invoke-NpmAuditGate.ps1 -AuditLevel moderate -ExceptionsPath config/npm-audit-exceptions.json` (worktree-absolute paths, from a `sh` script under SCRATCH)
EXIT_CODE: 0
Output Summary: `npm ci` EXIT_CODE 0 (95 packages). Gate EXIT_CODE 0: `npm audit --omit=dev` exited 0 (0 vulnerabilities), `npm audit --json` exited 0, "NPM Audit Gate: PASS".
