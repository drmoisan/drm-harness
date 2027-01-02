# Task check P2-T1 (issue #1377)

Timestamp: 2027-01-02T18-06
Command: `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/claude-lib/docs/DocsSurface.Tests.ps1`
EXIT_CODE: 0

Changed files:
- `.claude/lib/docs/DocsSurface.psm1`

Selection and rule: the folder `tests/scripts/claude-lib/docs` (which holds the mirrored test file and every other docs test that imports the module) and the five `tests/scripts/claude-hooks` files that name the module. The first run of this selection found a defect, described below. After the correction, the mirrored file was run again; the P2-T2 and P2-T3 checks and gate P2 run the importing files on the corrected module.

| Step | EXIT_CODE | Result |
| --- | --- | --- |
| `Invoke-PoshQCFormat` | 0 | 0 files rewritten |
| `Invoke-PoshQCAnalyze` | 0 | 0 findings |
| `pester`, first try | 75 | queue timeout: the machine lock was busy; not a failure |
| `pester`, full selection, before the correction | 1 | 142 files, 3375 tests: 3367 passed, 8 failed |
| `pester`, mirrored file, after the correction | 0 | 0 failures |

Output Summary: the seven P1-T1 cases pass, and the module has 473 lines. In the full selection, six failures were the expect-fail cases of P1-T2 to P1-T4, one was the byte-identity case of `Docs.Manifest.Tests.ps1` (expected under "Interim parity"), and one was the null item case: a mandatory object array refuses a null element without `[AllowNull()]`. The attribute was added to `Item`.
