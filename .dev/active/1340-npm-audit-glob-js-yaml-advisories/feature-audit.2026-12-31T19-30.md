# Feature Audit: npm audit gate failure on glob and js-yaml advisories (#1340)

- Reviewer: feature-review agent
- Audit date: 2026-12-31 (UTC)
- Work mode: `minor-audit` (from `issue.md`); the acceptance-criteria source is the `## Acceptance Criteria` section of `issue.md`

## Scope and Baseline

- Base branch: `main`, resolved as `origin/main` at `e263b616525934a2f9b958e7e3bde4051e751574`.
- Head: `ce0b36436eb40d91da048dcc8f75ffc02f29a9ac`, branch `bug/npm-audit-glob-js-yaml-advisories-1340`, pull request #1341. CI run 53021864694 concluded with success on the head. This is the re-check after the AWAITING_CI review stamped 2026-12-31T19-04, which is left unchanged.
- Scope: the full branch diff against the merge base.
- Baseline behavior: both lockfiles resolve `glob` 14.0.7 and `js-yaml` 4.3.2, and `Invoke-NpmAuditGate.ps1 -AuditLevel moderate` exits non-zero for `.` and `extensions/drm-harness` (evidence/regression-testing/fail-before-root.2026-12-31T18-33.md and fail-before-extension.2026-12-31T18-33.md). Jest baselines: evidence/baseline/jest-baseline.2026-12-31T18-30.md and jest-extension-baseline.2026-12-31T18-32.md.

## Acceptance Criteria Inventory

### Acceptance criteria

- issue.md `## Acceptance Criteria`, AC-1 to AC-6 (6 items), numbered here in order of appearance. AC-1 to AC-5 are marked as delivered at the head; AC-6 is CI-dependent, verified here, and its check-off belongs to the item's orchestrator run.

## Acceptance Criteria Evaluation

| ID | Criterion (short) | Status | Evidence |
|---|---|---|---|
| AC-1 | Overrides are `glob` `^15.0.14`, `js-yaml` `^4.3.3`, `hono` `^4.13.26` in both manifests; both lockfiles refreshed without unrelated changes | PASS | `git diff` shows three changed override lines per manifest with those values. Each lockfile changes in the same six entries (glob, js-yaml, hono, path-scurry, and the removed minipass and nested lru-cache), and the two lockfile diffs are line-identical (reviewer diff). Recorded in evidence/other/lockfile-refresh-glob-js-yaml.2026-12-31T18-35.md |
| AC-2 | `config/npm-audit-exceptions.json` is unchanged and the audit gate is not weakened | PASS | `config/` is not in the diff; `exceptions` is empty on `main` (reviewer `git diff --name-only`, `git show origin/main:config/npm-audit-exceptions.json`); the gate script is not in the diff |
| AC-3 | `npm ci` succeeds from both lockfiles, and the gate script exits 0 for `.`, `extensions/drm-harness`, and `packages/mcp-server` | PASS | evidence/qa-gates/gate-root.2026-12-31T18-51.md, gate-extension.2026-12-31T18-51.md, and gate-mcp-server.2026-12-31T18-51.md record exit 0 for `npm ci` and the gate. CI confirmation is part of AC-6 |
| AC-4 | Both Jest suites pass with the same test and suite counts as the baseline, the same coverage file list, and no coverage drop | PASS | evidence/qa-gates/coverage-delta.2026-12-31T18-55.md: root 453 suites and 7392 passed, 1 skipped; extension 450 suites and 7375 passed, 1 skipped; coverage file lists identical (362 and 326 files); figures 98.54% / 94.9% and 97.73% / 95.26% before and after |
| AC-5 | `c8`, `mocha`, and `@vscode/test-cli` each complete a file-discovery operation on the installed glob 15.x (local check) | PASS | evidence/qa-gates/glob-consumers.2026-12-31T18-59.md: on Node 20.20.0 all three tools exit 0 on glob 15.0.20 with file sets equal to glob 14.0.7. vscode-test on Node 20.19.2 and c8 on Node 26.13.0 fail identically on glob 14.0.7 and 15.0.20, so neither is caused by this change |
| AC-6 | CI-dependent: the `npm audit` jobs, both TypeScript test jobs, and `CI Required Gate` pass on the pull request head | PASS | `gh pr checks` (saved output) for CI run 53021864694, whose head equals the PR head: `CI Required Gate`, the three `NPM Audit Gate` manifests (CI workflow) and the three `npm Audit Gate` workflow manifests, `Root TypeScript Tests` on ubuntu and windows, and `drm-harness Extension Tests` on ubuntu and windows all report SUCCESS. 36 pass, 6 skipping (`harness-self-test` language jobs), 0 fail |

### Interpretation note on AC-5

The criterion says the three tools complete a file-discovery operation on glob 15.x. The artifact selects Node 20.20.0 as the comparison version and shows why: on Node 20.19.2 vscode-test already fails before the change (no discovered file set to compare), and on Node 26.13.0 c8 already fails before the change. The reviewer accepts that two pre-existing, glob-independent failures do not make the criterion fail, because the criterion is about glob 15 compatibility.

## Scope Boundary Check

- Changed files outside the feature folder: `package.json`, `extensions/drm-harness/package.json`, `package-lock.json`, `extensions/drm-harness/package-lock.json`, and the promotion record `.dev/potential/promoted/2026-12-31-npm-audit-glob-js-yaml-advisories.md`.
- No test, source, configuration, or exception file changed. `packages/mcp-server` is untouched and passes the gate.

## Summary

- PASS: 6
- PARTIAL: 0
- FAIL: 0
- UNVERIFIED: 0
- Recommendation: no remediation is required. The item's orchestrator run checks off AC-6 in issue.md and re-runs the CI gate against the final head per `acceptance-criteria-tracking`.

## Acceptance Criteria Check-off

- Newly marked by this review: none. This review does not edit the AC-6 checkbox; the check-off of the CI-dependent criterion belongs to the item's orchestrator run.
- Confirmed PASS and already marked in issue.md: AC-1, AC-2, AC-3, AC-4, and AC-5.
- Verified PASS and still to be checked off by the orchestrator: AC-6.
- Not met: none.

### AC Status Summary

- Source: `.dev/active/1340-npm-audit-glob-js-yaml-advisories/issue.md`
- Total AC items: 6
- Verified as delivered: 6 (5 checked in issue.md; AC-6 awaits the orchestrator check-off)
- Remaining (unchecked in issue.md): 1
- Items remaining: AC-6, verified PASS in this audit
