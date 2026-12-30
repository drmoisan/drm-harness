# Fail-before proof, manifest extensions/drm-harness (P0-T5)

Timestamp: 2026-12-30T19-26
Command: npm@11 ci --ignore-scripts --no-audit --no-fund (in extensions/drm-harness), then pwsh -NoProfile -File scripts/ci/Invoke-NpmAuditGate.ps1 -AuditLevel moderate -ExceptionsPath config/npm-audit-exceptions.json (cwd extensions/drm-harness, npm 11.21.3 first on PATH)
EXIT_CODE: 1
Output Summary: npm ci exit 0. Gate exit 1 with NPM_AUDIT_UNEXCEPTED_ADVISORY: advisories at or above 'moderate' with no exception: GHSA-p9q2-3w37-w9wr (minimatch, moderate). The strict production-only audit exited 0.
