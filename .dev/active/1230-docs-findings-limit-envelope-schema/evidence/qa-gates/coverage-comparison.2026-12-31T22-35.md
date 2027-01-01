# Coverage comparison (P3-T4)

Timestamp: 2026-12-31T22-35
Command: python3 SCRATCH/issue-1230-junit.py -c -l (reads artifacts/pester/powershell-coverage.xml of the final gate; the baseline figures come from evidence/baseline/pester-gate.*.md)
EXIT_CODE: 0
Output Summary: PASS. `.claude/lib/docs/DocsFinding.psm1` 100.00% before and after; repo-wide 97.07% before and after, with 2 fewer missed lines; changed executable lines 5 of 5 covered.

| Scope | Baseline | Post-change | Change | Threshold |
|---|---|---|---|---|
| `.claude/lib/docs/DocsFinding.psm1` | 100.00% (88 of 88) | 100.00% (91 of 91) | 0.00 points | 85%, met |
| Repo-wide PowerShell | 97.069% (52057 of 53629) | 97.073% (52062 of 53632) | +0.004 points | 85%, met |
| Changed executable lines | n/a | 100.00% (5 of 5) | n/a | no regression, met |

Marker severity statements in `Get-DocsOrderedFinding`, from the line hits of the report (`ci` covered, `mi` missed instructions):

| Statement | ci | mi |
|---|---|---|
| `$markerSeverity = 'warning'` | 1 | 0 |
| `if (Test-DocsFindingHasError ...)` | 1 | 0 |
| `$markerSeverity = 'error'` | 1 | 0 |

Pester does not measure branch coverage, so no branch figure applies. The bundle copy is a byte-identical mirror, not a measured file.
