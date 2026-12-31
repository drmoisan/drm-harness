# Code Review: npm audit gate failure on glob and js-yaml advisories (#1340)

- Base: `origin/main` at merge base `e263b616525934a2f9b958e7e3bde4051e751574`
- Head: `ce0b36436eb40d91da048dcc8f75ffc02f29a9ac` (branch `bug/npm-audit-glob-js-yaml-advisories-1340`, pull request #1341)
- Reviewer: feature-review agent, 2026-12-31 (UTC)
- Sources: the full branch diff, the PR context artifacts at the head, issue.md, plan.2026-12-31T13-10.md, and the feature evidence under evidence/

## Executive Summary

The change is a dependency security fix with a minimal footprint. Each manifest gains three changed lines (`overrides.glob` to `^15.0.14`, `overrides.js-yaml` to `^4.3.3`, `overrides.hono` to `^4.13.26`). Each lockfile changes in the same six entries, and the two lockfile diffs are line-identical: `glob` 14.0.7 to 15.0.20, `js-yaml` 4.3.2 to 4.3.3, `hono` 4.13.18 to 4.13.28, `path-scurry` 3.0.0 to 4.1.8, and removal of the orphaned `minipass` and `path-scurry/node_modules/lru-cache`. The `path-scurry` move and the two removals follow from the dependency list that glob 15.0.20 declares (`minimatch ^11.0.31`, `path-scurry ^4.1.8`, no `minipass`). No source, test, or configuration file changed, and `config/npm-audit-exceptions.json` is unchanged.

No blocking code finding. This is the re-check after the AWAITING_CI review stamped 2026-12-31T19-04 (left unchanged): the head is unchanged and CI run 53021864694 concluded with success on it, so the pending item PA-1 is closed. Two non-blocking observations are recorded.

## Findings Table

| Severity | File | Location | Finding | Recommendation | Rationale | Evidence |
|---|---|---|---|---|---|---|
| Info | `.dev/active/1340-npm-audit-glob-js-yaml-advisories/plan.2026-12-31T13-10.md` | P1-T2 and P1-T3 | CR-1: two task lines contain the absolute worktree path in the `--prefix` argument, although authored artifacts should avoid absolute paths and host-specific values. | None required for the dependency change. A later plan edit may replace the path with a placeholder. | The plan is a record of commands run; the path carries no secret. Recorded so a reader of the plan knows the commands are worktree-specific. | `grep` of the feature folder for the home-directory prefix |
| Info | `.dev/potential/promoted/2026-12-31-npm-audit-glob-js-yaml-advisories.md` | whole file | CR-2: the promotion record is a branch file outside the feature folder and outside the four scoped files. It is the standard output of promotion tooling and carries no code. | None required. | Recorded so the scope statement "four files plus the feature folder" is read with this one record. | `git diff --name-only` against the merge base |

## Implementation Audit

### Python implementation audit (if applicable)

#### What changed well

No Python file changed.

#### Typing and API notes

Not applicable.

#### Error handling and logging

Not applicable.

### TypeScript implementation audit (if applicable)

#### What changed well

No TypeScript source file changed. The six `package.json` edits change `overrides` ranges only. The new floors are at or above the first patched versions named in the issue (`glob` 15.0.14, `js-yaml` 4.3.3, `hono` 4.13.26), so a later lockfile refresh cannot resolve a version inside an advisory range.

#### Type safety and maintainability

Not applicable. The `overrides` entries are floors; the lockfiles pin 15.0.20, 4.3.3, and 4.13.28.

#### Error handling and logging

Not applicable.

### PowerShell implementation audit (if applicable)

#### What changed well

No PowerShell file changed.

#### API and safety notes

Not applicable.

#### Error handling and logging

Not applicable.

### C# implementation audit (if applicable)

#### What changed well

No C# file changed.

#### Type safety and API notes

Not applicable.

#### Error handling and logging

Not applicable.

## Lockfile Review

- Both lockfiles resolve `glob` 15.0.20 with `resolved` URLs on `registry.npmjs.org` and `integrity` values. The `engines` field moves from `18 || 20 || >=22` to `20 || >=22`; `glob` is a development dependency, and the Node versions installed by the repository workflows (20, 22, 24, 26.13.0) satisfy it.
- `glob` 15 declares `minimatch ^11.0.31`; the lockfile already holds `minimatch` 11.0.31 from #1323, and the diff does not touch it, so the held-back transitive case of #1323 does not recur.
- `path-scurry` 4.1.8 declares no dependencies, so `minipass` and the nested `lru-cache` become orphans and are removed. No other entry in the diff depends on them.
- The recorded lockfile audit reports zero range violations introduced, zero lost `license` fields, and zero entries outside the acceptance rule (evidence/other/lockfile-refresh-glob-js-yaml.2026-12-31T18-35.md).
- `packages/mcp-server/package-lock.json` is not in the diff and passes the gate.

## Test Quality Audit

### Reviewed test and QA artifacts

- evidence/regression-testing/fail-before-root.2026-12-31T18-33.md and fail-before-extension.2026-12-31T18-33.md (gate exit non-zero before the change)
- evidence/qa-gates/gate-root, gate-extension, and gate-mcp-server at 2026-12-31T18-51 (exit 0 for `npm ci` and the gate)
- evidence/qa-gates/jest-final, jest-extension-final, and coverage-delta (equal counts, identical file lists, no drop)
- evidence/qa-gates/final-qc-static-typescript.2026-12-31T18-51.md and phase-gate.P1.2026-12-31T18-49.md
- evidence/qa-gates/glob-consumers.2026-12-31T18-59.md (AC-5 matrix) and self-review.2026-12-31T19-00.md

### Quality assessment prompts

- The fail-before and pass-after artifacts use the same script and arguments as the CI job, so the change is shown to resolve the stated failure.
- The AC-5 matrix compares glob 14.0.7 and 15.0.20 on three Node versions with a fixture kept outside the tree. The comparison version Node 20.20.0 is justified in the artifact: it is the one tested version on which all three tools run on both glob versions. Two failures (vscode-test on Node 20.19.2, c8 on Node 26.13.0) occur identically before and after the change, so they are not regressions from glob 15.
- No test asserts the override values; a test for a dependency floor would duplicate the audit gate that already enforces it, so its absence is not a finding.
- The earlier artifact glob-consumers.2026-12-31T18-56.md is superseded by the 18-59 artifact, which says so; evidence is append-only, so both stay.

## Security / Correctness Checks

| Check | Status | Evidence |
|---|---|---|
| Advisories GHSA-2xrw-5p2q-h55j, GHSA-c2rc-mfgr-7g6v, GHSA-hp5p-9wvv-f553, GHSA-ph72-6qx5-m2gq, GHSA-w4g8-mp59-hhc3 no longer apply | PASS | Gate exit 0 on `.` and `extensions/drm-harness` (evidence/qa-gates/gate-root.2026-12-31T18-51.md, gate-extension.2026-12-31T18-51.md); locked glob 15.0.20 and js-yaml 4.3.3 are at or above the first patched versions |
| No audit exception added | PASS | `config/npm-audit-exceptions.json` not in the diff; `exceptions` is empty on `main` |
| No secrets or unsafe commands | PASS | Diff holds versions, registry URLs, and integrity hashes only |
| Lockfile matches manifests (`npm ci` succeeds) | PASS | `npm ci` exit 0 in all three manifests (evidence/qa-gates/gate-*.2026-12-31T18-51.md) |
| No unrelated package moved | PASS | Changed entries: `glob`, `js-yaml`, `hono`, and `path-scurry` with its two removed dependents; all follow from the raised overrides |
| File size advisory | PASS | No covered code file changed; no file at or above 700 logical lines in the diff |
| Evidence location | PASS | No `artifacts/` file in the diff |
| CI result on the head | PASS | `gh pr checks` (saved output): 36 pass, 6 skipping, 0 fail, 0 pending; `CI Required Gate` SUCCESS; run head equals the PR head |

## Research Log

1. `git diff --name-only` against the merge base: four dependency files, one promotion record, and the feature folder; nothing under `config/` or `artifacts/`.
2. `git diff` of both `package.json` files: three changed override lines each.
3. Full diff of `package-lock.json` read, and compared with the diff of `extensions/drm-harness/package-lock.json`: line-identical.
4. `config/npm-audit-exceptions.json` on `main`: `exceptions` is an empty list.
5. Workflow `node-version` values grepped: 20, 22, 24, and 26.13.0.
6. `gh pr checks` saved output: 36 pass, 6 skipping, no failure; `gh run view` and `gh pr view` confirm the run head equals the PR head.

## Verdict

No blocking code finding. CR-1 and CR-2 are informational and need no action. The review verdict is PASS.
