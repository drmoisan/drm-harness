# Final QC: jest-extension full coverage run

Timestamp: 2026-12-17T02-36
Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh jest-extension --coverage --coverageReporters=json-summary --coverageReporters=text-summary
EXIT_CODE: 0
Output Summary: Test Suites 450 passed, 450 total; Tests 7375 passed, 1 skipped, 0 failed, 7376 total. Repo-wide coverage: lines 97.73% (79193/81028), branches 95.26% (12722/13355), statements 97.73%, functions 93.54% (2422/2589). No new failing test; no per-file or repo-wide coverage drop attributable to this change (see the cross-host control below).
Pass type: full
Tier: CURRENT
Restart reason: none
Trigger files: none
Duration seconds: 37

Host: Linux, Node 20.19.2 (Unicode data 16.0), npm 9.2.0. The Phase 0 baseline was taken on another host; the repository baseline is Node 26.13.0.

## Comparison with the Phase 0 baseline (jest-extension.2026-12-11T18-44)

| Measure | Baseline | Final | Result |
|---|---|---|---|
| Exit code | 0 | 0 | same |
| Suites | 450 passed of 450 | 450 passed of 450 | same |
| Tests | 7375 passed, 0 skipped, 0 failed | 7375 passed, 1 skipped, 0 failed | see skip below |
| Lines | 97.73% (79198/81031) | 97.73% (79193/81028) | no drop in percent |
| Branches | 95.25% (12722/13356) | 95.26% (12722/13355) | no drop |
| Functions | 93.71% | 93.54% (2422/2589) | differs; see control below |
| legacy-name-mapping.ts line / branch | 100 / 94.11 | 100 / 94.11 | same; above 85 and 75 |
| push-down-ci-workflows.ts line / branch | 100 / 97.46 | 100 / 97.46 | same; above 85 and 75 |
| integration-validate-artifacts.ts line / branch | 100 / 93.24 | 100 / 93.24 | same; above 85 and 75 |

## Cross-host control (cause of the skip and of the function figure)

The skipped test is push-down-privacy-lowercase.test.ts, which selects it.skip when process.versions.unicode differs from the committed unicode_version (17.0 in that test). This host reports Unicode 16.0 (Node 20.19.2), so the test is skipped. The same full run was repeated at the merge base (069a0eb4e6f0b88b85d57c823c11820ec1449d60) in a temporary detached worktree under SCRATCH on this same host, with the same node_modules: exit 0, 450 suites passed, 7374 passed, 1 skipped, 0 failed; lines 97.73% (79196/81031), branches 95.26% (12722/13355), functions 93.54% (2422/2589). The final run equals the merge-base run on this host in branches and functions, has one more passing test (7375 against 7374, the added V4 case), and lines differ by 3 covered and 3 total (the removed EXTERNAL_REFERENCE_EXEMPTIONS lines). The skip and the function percentage (93.71% on the baseline host) are therefore properties of the host (Node and Unicode data version), not of this change. The temporary worktree could not be removed because the repository hook denies git worktree remove for a target outside a checkpoint; it remains registered at a path under SCRATCH with no tracked or uncommitted change, and is reported to the orchestrator.
