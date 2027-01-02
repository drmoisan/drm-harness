# Final-QC static artifact: TypeScript (issue #1327, [P7-T3])

Timestamp: 2027-01-01T18-01
Command: in `extensions/drm-harness`: `npx prettier --check src/**/*.ts test/**/*.ts *.json *.cjs`; `npm run lint`; `npm run typecheck`
EXIT_CODE: 0
Output Summary: Final pass of the final QA loop on commit 85b6a6360. Every step exited 0 with no finding; the P0-T1 baseline recorded 0 findings, so there is no finding beyond the baseline.

| Step | Command | Exit code | Finding count |
| --- | --- | --- | --- |
| Format | `npx prettier --check src/**/*.ts test/**/*.ts *.json *.cjs` | 0 | 0 (all matched files use the Prettier code style) |
| Lint | `npm run lint` (`eslint --no-error-on-unmatched-pattern src test`) | 0 | 0 |
| Type check | `npm run typecheck` (`tsc -p ./ --noEmit` and `tsc -p tsconfig.jest.json --noEmit`) | 0 | 0 |

Restarts: the final QA loop was restarted twice, each time from its first step: after the first pass (failing Pester tests, `evidence/other/final-qa-restart.*.md`) and after the second pass (repo-wide PowerShell line coverage 0.0052 percentage points below the baseline, `evidence/other/final-qa-restart-2.*.md`). The figures above are those of the third pass. No TypeScript file changed between the passes.

## Log

```text
STEP 2027-01-01T17-44 npx prettier --check src/**/*.ts test/**/*.ts *.json *.cjs
Checking formatting...
All matched files use Prettier code style!
EXIT 0
STEP 2027-01-01T17-44 npm run lint
> drm-harness@2.0.6 lint
> eslint --no-error-on-unmatched-pattern src test
EXIT 0
STEP 2027-01-01T17-44 npm run typecheck
> drm-harness@2.0.6 typecheck
> tsc -p ./ --noEmit && npm run typecheck:test
> drm-harness@2.0.6 typecheck:test
> tsc -p tsconfig.jest.json --noEmit
EXIT 0
```
