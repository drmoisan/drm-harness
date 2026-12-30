# NPM audit gate re-run, manifest packages/mcp-server (P2-T4)

Timestamp: 2026-12-30T19-34
Command: npm@11 ci --ignore-scripts --no-audit --no-fund (in packages/mcp-server), then pwsh -NoProfile -File scripts/ci/Invoke-NpmAuditGate.ps1 -AuditLevel moderate -ExceptionsPath config/npm-audit-exceptions.json (cwd packages/mcp-server, npm 11.21.3 first on PATH)
EXIT_CODE: 0
Output Summary: npm ci EXIT_CODE 0. Gate EXIT_CODE 0, summary line 'NPM Audit Gate: PASS'. Run on the lockfiles with brace-expansion 5.1.6.
