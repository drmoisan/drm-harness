# CI-dependent acceptance criteria (issue #1377)

Timestamp: 2027-01-02T18-52
Command: gh run view 53340540663; gh run download 53340540663 -p 'poshqc-test-results*'; per-file times read from the JUnit testsuite elements
EXIT_CODE: 0
Head: 018dbcf1a0831eff95049b6e1a048acc3d629b1a

Output Summary: AC8, AC9, and inventory row PF-001 pass on this head.

## AC8: changed test files

| Test file | CI job | Time in seconds | Lines | Failures |
| --- | --- | --- | --- | --- |
| DocsSurface.Tests.ps1 | shard 4 | 1.544 | 496 | 0 |
| DocsAnalyzerArchitecture.Tests.ps1 | shard 2 | 22.276 | 235 | 0 |
| DocsAnalyzerConfigFiles.Tests.ps1 | shard 3 | 11.168 | 335 | 0 |
| DocsAnalyzerPythonApi.Tests.ps1 | shard 2 | 8.246 | 224 | 0 |
| DocsAnalyzerPythonCli.Tests.ps1 | shard 1 | 8.653 | 222 | 0 |
| DocsAnalyzerPythonHttp.Tests.ps1 | shard 2 | 9.272 | 207 | 0 |
| DocsAnalyzerRegistry.Tests.ps1 | shard 2 | 0.839 | 394 | 0 |
| UxHandoffDocument.Tests.ps1 | shard 2 | 0.493 | 138 | 0 |

## AC9: full CI run

Run 53340540663 started at 18:38:21Z and ended at 18:51:32Z: 13 minutes 11 seconds. The conclusion is success, and the job `CI full run` succeeded. Later commits change only this feature folder.

## PF-001: integration lane

DocsReferenceIntegration.Tests.ps1 ran in `poshqc / PowerShell QC integration lane`: 15 tests, 0 failures, 11.768 seconds.

## CI Cross-check

The five checks that the policy audit claims as pass are all reported as pass on the reviewed head.
