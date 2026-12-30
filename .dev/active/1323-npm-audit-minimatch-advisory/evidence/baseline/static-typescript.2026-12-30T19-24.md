# TypeScript static baseline (P0-T1)

Timestamp: 2026-12-30T19-24
Command: npx --yes npm@11 --prefix <root> ci --ignore-scripts --no-audit --no-fund (root and extensions/drm-harness), then npm@11 --prefix run format:check, lint, typecheck (root) and lint, typecheck (extensions/drm-harness)
EXIT_CODE: 0
Output Summary: All steps exit 0 with 0 findings. Logs under SCRATCH.

| Step | Manifest | Exit | Findings |
|---|---|---|---|
| ci | . | 0 | 0 |
| ci | extensions/drm-harness | 0 | 0 |
| format:check | . | 0 | 0 (All matched files use Prettier code style) |
| lint | . | 0 | 0 |
| typecheck | . | 0 | 0 |
| lint | extensions/drm-harness | 0 | 0 |
| typecheck | extensions/drm-harness | 0 | 0 |
