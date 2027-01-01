# Final-QC TypeScript static (P2-T1)

Timestamp: 2026-12-31T18-51
Command: npx --yes npm@11 --prefix <root> ci --ignore-scripts --no-audit --no-fund (root and extensions/drm-harness), then npm@11 --prefix run format:check, lint, typecheck (root) and lint, typecheck (extensions/drm-harness)
EXIT_CODE: 0
Output Summary: All steps exit 0 with 0 findings, equal to the P0-T1 baseline. No step changed a file (git status clean before and after). Logs under SCRATCH.

| Step | Manifest | Exit | Findings |
|---|---|---|---|
| ci | . | 0 | 0 |
| ci | extensions/drm-harness | 0 | 0 |
| format:check | . | 0 | 0 |
| lint | . | 0 | 0 |
| typecheck | . | 0 | 0 |
| lint | extensions/drm-harness | 0 | 0 |
| typecheck | extensions/drm-harness | 0 | 0 |
