# Coverage comparison (P2-T3)

Timestamp: 2027-01-01T04-10
Command: comparison of the `coverage-summary.json` files of the baseline and the final run; added lines from `git diff -U0` against the merge base, matched with `lcov.info`
EXIT_CODE: 0
Output Summary: No figure is below the baseline. Both files meet their thresholds, and every added executable line is covered.

| Scope | Lines, baseline | Lines, final | Branches, baseline | Branches, final | Threshold (lines / branches) |
|---|---|---|---|---|---|
| Repo-wide (the suite) | 97.7539% | 97.7548% | 95.3125% | 95.3146% | none configured |
| `src/discovery-root-grant.ts` | 100% | 100% | 100% | 100% | 90% / 75% |
| `src/repo-automation-service-discovery-agent.ts` | 94.32% | 94.44% | 94.91% | 95% | 90% / 75% |

Added lines (new and changed code):

| File | Added lines | Uncovered | Branches on added lines | Uncovered |
|---|---|---|---|---|
| `src/discovery-root-grant.ts` | 27 | 0 | 5 | 0 |
| `src/repo-automation-service-discovery-agent.ts` | 15 | 0 | 3 | 0 |

The 24 uncovered lines of the second file are the sentinel operation (`discoveryCapabilitySentinelOperation`), which this change does not touch. They were uncovered in the baseline as well (399 of 423 lines).
