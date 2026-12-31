# Audit gate, manifest extensions/drm-harness (P2-T3)

Timestamp: 2026-12-31T18-51
Command: npx --yes npm@11 ci --ignore-scripts --no-audit --no-fund (in extensions/drm-harness), then pwsh -NoProfile -File scripts/ci/Invoke-NpmAuditGate.ps1 -AuditLevel moderate -ExceptionsPath config/npm-audit-exceptions.json
EXIT_CODE: 0
Output Summary: npm ci exit 0; audit gate exit 0 ("NPM Audit Gate: PASS"). config/npm-audit-exceptions.json is unchanged.
