# Audit gate, manifest packages/mcp-server (P2-T4)

Timestamp: 2026-12-31T18-51
Command: npx --yes npm@11 ci --ignore-scripts --no-audit --no-fund (in packages/mcp-server), then pwsh -NoProfile -File scripts/ci/Invoke-NpmAuditGate.ps1 -AuditLevel moderate -ExceptionsPath config/npm-audit-exceptions.json
EXIT_CODE: 0
Output Summary: npm ci exit 0; audit gate exit 0 ("NPM Audit Gate: PASS"). config/npm-audit-exceptions.json is unchanged. The npm audit --json child exits 1 for the low-severity hono advisory GHSA-fchq-xxfc-3c5m, which is below the moderate threshold; the gate itself passes. No file of this manifest changed (no-regression check).
