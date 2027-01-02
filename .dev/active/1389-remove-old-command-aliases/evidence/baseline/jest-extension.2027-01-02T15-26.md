Timestamp: 2027-01-02T15-24
Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh jest-extension --coverage --coverageReporters=lcov --coverageReporters=text-summary --coverageReporters=json-summary
EXIT_CODE: 0
Output Summary:
- Phase 0 baseline, one full local run before any source change.
- Local run reason: `Invoke-TestCadence.ps1 baseline` reported `local-fallback` with `CI_BASELINE_UNAVAILABLE` and `BASELINE_ARTIFACT_MISSING`.
- Test suites: 458 passed, 0 failed. Tests: 7751 passed, 0 failed, 1 skipped, 7752 total.
- Duration seconds: 41
- Two earlier attempts of the same command, and one attempt after this run, ended with exit 75 (machine lock busy). They ran no test and are queue timeouts, not failures.

| Scope | Lines | Uncovered lines | Branches | Uncovered branches |
| --- | --- | --- | --- | --- |
| Suite total | 97.77% (80354/82185) | 1831 | 95.34% (12969/13602) | 633 |
| `extensions/drm-harness/src/extension.ts` | 97.17% (447/460) | 13 | 88.46% (46/52) | 6 |
| `extensions/drm-harness/src/legacy-identity/legacy-identity-map.ts` | 100% (103/103) | 0 | 100% (2/2) | 0 |
| `extensions/drm-harness/src/legacy-identity/legacy-identity-activation.ts` | 100% (104/104) | 0 | 100% (6/6) | 0 |
| `extensions/drm-harness/src/legacy-identity/command-aliases.ts` (to be deleted) | 100% (67/67) | 0 | 100% (5/5) | 0 |
