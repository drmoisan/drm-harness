# NPM audit gate, manifest extensions/drm-harness (P2-T3)

Timestamp: 2026-12-30T19-29
Command: npm@11 ci --ignore-scripts --no-audit --no-fund (in extensions/drm-harness), then pwsh -NoProfile -File scripts/ci/Invoke-NpmAuditGate.ps1 -AuditLevel moderate -ExceptionsPath config/npm-audit-exceptions.json (cwd extensions/drm-harness, npm 11.21.3 first on PATH)
EXIT_CODE: 0
Output Summary: npm ci EXIT_CODE 0. Gate EXIT_CODE 0, summary line 'NPM Audit Gate: PASS'. Fail-before at P0-T5 was exit 1 on GHSA-p9q2-3w37-w9wr.
