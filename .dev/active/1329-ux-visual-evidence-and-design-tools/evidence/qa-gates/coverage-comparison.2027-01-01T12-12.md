# Coverage comparison

Timestamp: 2027-01-01T11-56
Command: read from `artifacts/pester/powershell-coverage.xml` of the final Pester run
EXIT_CODE: 0
Head: ad09b6c6340b17af09c75744afc4ea02f20a2c7a
Pass type: full
Tier: CURRENT
Restart reason: none
Trigger files: none
Duration seconds: 620

Output Summary: every new production file is above the 85% line threshold, and the repository-wide figure did not drop.

| Scope | Baseline | Final | Result |
| --- | --- | --- | --- |
| Repository, line | 53978 of 55543, 97.1824% | 54546 of 56126, 97.1849% | no drop |
| Repository without the six new files | 53978 of 55543 | 53979 of 55543 | no drop |

| New file under `.claude/lib/ux-evidence/` | Covered lines | Line coverage | Threshold |
| --- | --- | --- | --- |
| `Invoke-UxEvidenceCapture.ps1` | 34 of 34 | 100% | 85%, met |
| `Invoke-UxPenpotAdapter.ps1` | 92 of 92 | 100% | 85%, met |
| `UxChromeResolution.psm1` | 44 of 46 | 95.65% | 85%, met |
| `UxEvidenceCapture.psm1` | 148 of 150 | 98.67% | 85%, met |
| `UxPenpotJournal.psm1` | 135 of 147 | 91.84% | 85%, met |
| `UxPenpotObservation.psm1` | 114 of 114 | 100% | 85%, met |

The new files have no pre-change run and are judged against the threshold. Twelve of the 16 uncovered lines are the body of `Add-UxPenpotJournalLine`, which writes a file; a unit test may not create one. The branch changes no existing PowerShell file. Pester measures no branch coverage, so no branch gate applies.
