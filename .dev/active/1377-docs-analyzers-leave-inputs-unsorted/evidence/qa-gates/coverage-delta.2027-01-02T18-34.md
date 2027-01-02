# Coverage comparison (issue #1377)

Timestamp: 2027-01-02T18-34
Command: `python3 SCRATCH/cov.py` (reads `artifacts/pester/powershell-coverage.xml` of the final full run, and the changed lines from `git diff -U0 9d5094026 HEAD`)
EXIT_CODE: 0

| Canonical module | Baseline line coverage | Post-change line coverage | Changed executable lines covered |
| --- | --- | --- | --- |
| `.claude/lib/docs/DocsSurface.psm1` | 99.24% | 99.26% (134 of 135) | 4 of 4 |
| `.claude/lib/docs/DocsAnalyzerArchitecture.psm1` | 100.00% | 100.00% (103 of 103) | 1 of 1 |
| `.claude/lib/docs/DocsAnalyzerConfigFiles.psm1` | 99.25% | 99.25% (132 of 133) | 1 of 1 |
| `.claude/lib/docs/DocsAnalyzerPythonApi.psm1` | 100.00% | 100.00% (151 of 151) | 1 of 1 |
| `.claude/lib/docs/DocsAnalyzerPythonCli.psm1` | 100.00% | 100.00% (159 of 159) | 1 of 1 |
| `.claude/lib/docs/DocsAnalyzerPythonHttp.psm1` | 100.00% | 100.00% (137 of 137) | 1 of 1 |
| `.claude/lib/docs/DocsAnalyzerRegistry.psm1` | 100.00% | 100.00% (134 of 134) | 1 of 1 |
| `.claude/lib/ux-workflow/UxHandoffDocument.psm1` | 100.00% | 100.00% (175 of 175) | 1 of 1 |

| Repository | Baseline (CI, merge base) | Post-change (local) |
| --- | --- | --- |
| Line coverage | 97.42% | 97.35% |

Output Summary: PASS.

- Each of the eight modules has at least 85% line coverage, and no module is below its baseline.
- Every changed executable line is covered: 11 of 11.
- The baseline is a CI baseline. S9 compares CI with CI, so this artifact does not judge the repository-wide difference. The local run leaves out the integration lane, which the CI figure includes.
- Pester does not measure branch coverage, so no branch threshold applies.
