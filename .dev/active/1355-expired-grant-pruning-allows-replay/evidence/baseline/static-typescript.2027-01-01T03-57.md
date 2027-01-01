# Static baseline, extensions/drm-harness (P0-T1)

Timestamp: 2027-01-01T03-49
Command: npx prettier --check "src/**/*.ts" "test/**/*.ts" "*.json" "*.cjs"
EXIT_CODE: 0
Output Summary: All three steps are clean on the unchanged tree.

| Step | Command (in `extensions/drm-harness`) | Exit code | Findings |
|---|---|---|---|
| Format | `npx prettier --check` with the globs of the `format` script | 0 | 0 files to rewrite ("All matched files use Prettier code style!") |
| Lint | `npm run lint` (JSON output) | 0 | 821 files, 0 errors, 0 warnings |
| Type check | `npm run typecheck` | 0 | 0 |

No step writes a source file.
