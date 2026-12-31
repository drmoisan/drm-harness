# Lockfile refresh audit (P1-T4)

Timestamp: 2026-12-31T18-35
Command: npx --yes npm@11 --prefix <manifest dir> update glob js-yaml hono --package-lock-only --ignore-scripts --no-audit --no-fund (root and extensions/drm-harness), then the SCRATCH helper issue-1340-x-audit2.py comparing each lockfile with its merge-base version
EXIT_CODE: 0
Output Summary: Both lockfiles changed in the same six entries. Zero range violations introduced, zero lost license fields, zero entries outside the lockfile acceptance rule. No narrowing was needed, so no deviation record exists. The npm 11 refresh resolved glob 15.0.20 and hono 4.13.28, the latest versions that satisfy the raised overrides.

Entries per lockfile (identical in package-lock.json and extensions/drm-harness/package-lock.json):

| Entry | Change | Reason |
|---|---|---|
| node_modules/glob | 14.0.7 to 15.0.20 (version, resolved, integrity, dependencies, engines) | Override raised to ^15.0.14; clears GHSA-c2rc-mfgr-7g6v, GHSA-hp5p-9wvv-f553, GHSA-ph72-6qx5-m2gq, GHSA-w4g8-mp59-hhc3. Declares minimatch ^11.0.31 and path-scurry ^4.1.8 and drops minipass; engines node 20 or >=22 |
| node_modules/js-yaml | 4.3.2 to 4.3.3 (version, resolved, integrity) | Override raised to ^4.3.3; clears GHSA-2xrw-5p2q-h55j |
| node_modules/hono | 4.13.18 to 4.13.28 (version, resolved, integrity) | Override raised to ^4.13.26; clears GHSA-fchq-xxfc-3c5m |
| node_modules/path-scurry | 3.0.0 to 4.1.8 (version, resolved, integrity, dependencies, engines) | Range ^4.1.8 declared by glob 15; the 4.x line has no dependencies |
| node_modules/minipass | removed (7.1.3) | Orphaned: glob 15 no longer declares it and path-scurry 4.1.8 drops it |
| node_modules/path-scurry/node_modules/lru-cache | removed (11.5.3) | Orphaned: path-scurry 4.1.8 declares no dependencies |

Checks:
- minimatch stays at 11.0.31 (satisfies ^11.0.31), brace-expansion stays at 5.1.6 (satisfies minimatch's ^5.1.6), so the #1323 held-back transitive pitfall does not recur.
- Declared ranges of every changed entry are satisfied by the locked versions; overrides govern the consumer ranges of glob and js-yaml (for example ^13.0.6 declared by @jest/reporters).
- Range violations before and after the change are both 0 once override-governed ranges are excluded; introduced 0.
- License fields lost: none. Entries added: none.
