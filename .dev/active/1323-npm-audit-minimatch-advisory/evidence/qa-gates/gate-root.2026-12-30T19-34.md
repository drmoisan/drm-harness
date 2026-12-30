# NPM audit gate re-run, manifest . (P2-T2)

Timestamp: 2026-12-30T19-34
Command: npm@11 ci --ignore-scripts --no-audit --no-fund (in .), then pwsh -NoProfile -File scripts/ci/Invoke-NpmAuditGate.ps1 -AuditLevel moderate -ExceptionsPath config/npm-audit-exceptions.json (cwd ., npm 11.21.3 first on PATH)
EXIT_CODE: 0
Output Summary: npm ci EXIT_CODE 0. Gate EXIT_CODE 0, summary line 'NPM Audit Gate: PASS'. Run on the lockfiles with brace-expansion 5.1.6.
