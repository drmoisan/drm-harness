# Fail-before proof, manifest extensions/drm-harness (P0-T5)

Timestamp: 2026-12-31T18-33
Command: npx --yes npm@11 ci --ignore-scripts --no-audit --no-fund (in extensions/drm-harness), then pwsh -NoProfile -File scripts/ci/Invoke-NpmAuditGate.ps1 -AuditLevel moderate -ExceptionsPath config/npm-audit-exceptions.json
EXIT_CODE: 1
Output Summary: npm ci exit 0; the audit gate exits 1 with NPM_AUDIT_UNEXCEPTED_ADVISORY: GHSA-c2rc-mfgr-7g6v (glob, moderate), GHSA-hp5p-9wvv-f553 (glob, moderate), GHSA-ph72-6qx5-m2gq (glob, moderate), GHSA-2xrw-5p2q-h55j (js-yaml, high). The hono advisory GHSA-fchq-xxfc-3c5m is low and below the threshold. ExpectedExitCode is omitted, so the expectation is 0 and this artifact records a failing run by design.
