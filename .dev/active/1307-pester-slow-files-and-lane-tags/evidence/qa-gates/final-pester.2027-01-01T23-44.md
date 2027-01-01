Timestamp: 2027-01-01T23-44
Command: env -u VIRTUAL_ENV poetry run sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -DurationLimitMinutes 90
EXIT_CODE: 0
Output Summary: cases 38094 failed 0 skipped 13 at 9ea4acc043815294e5569db668f6b55e2393242f; Repository PowerShell line coverage, final local run: 97.24% (54953/56514). Files below 85%: 0 of the changed files.

Pass type: full
Tier: CURRENT
Restart reason: the previous full pass was clean, but its coverage showed the token-limit branch of the non-NAME tokens without a test; a case was added
Trigger files: none
Duration seconds: 427

| Pass | Commit | Result | Seconds | Consequence |
|---|---|---|---|---|
| 1 | 60dc9249f | 38091 cases, 2 failed | 444 | (a) Two rows of the new EdgeMemo suite differed only in letter case, which `test-name-uniqueness.Tests.ps1` rejects; the rows were given distinct names. (b) `enforce-parallel-drift-gate-helpers.Tests.ps1` needs a `python` command, which this host has only inside the Poetry environment; the later passes start the launcher through `poetry run`. |
| 2 | 2912e2be5 | 38091 cases, 0 failed, 13 skipped | 437 | `DocsPythonTokens.psm1` measured 98.77% against 100% in the baseline; `NWP-LIMIT` was added. |
| 3 | 9ea4acc04 | 38094 cases, 0 failed, 13 skipped | 427 | The pass of record. |

The static stages were run again, clean, before each pass. The launcher excludes the integration and golden lanes, so the CI baseline count (37853) is not comparable with these counts.
