# Coverage comparison with the Phase 0 baseline (issue #1385, P2-T6)

Timestamp: 2027-01-02T15-29
Command: python3 SCRATCH/issue-1385-cov.py final base (the merged JaCoCo reports of the baseline run and of the final run), and the totals of the pytest and Jest reports
EXIT_CODE: 0
Output Summary: PASS. No repo-wide value and no file falls, each subject is above the thresholds, and no changed line that was covered is now uncovered. No coverage exclusion is added.

| Suite | Baseline lines | Final lines | Baseline branches | Final branches |
| --- | --- | --- | --- | --- |
| Pester | 97.342% (59216 / 60833) | 97.347% (59336 / 60953) | not measured by Pester | not measured by Pester |
| pytest | 98.04% (36157 / 36881) | 98.04% (36157 / 36881) | 95.60% (13440 / 14058) | 95.60% (13440 / 14058) |
| Jest, extension | 97.79% (80959 / 82790) | 97.79% (80959 / 82790) | 95.41% (13164 / 13797) | 95.41% (13164 / 13797) |

| Production file | Baseline | Final |
| --- | --- | --- |
| COMMAND, `.claude/hooks` and `.codex/hooks` | 100.00% (233 / 233) | 100.00% (146 / 146) |
| WORDS, `.claude/hooks` and `.codex/hooks` | new file | 100.00% (107 / 107) |
| STRUCTURE, both folders | 100.00% (202 / 202) | 100.00% (213 / 213) |
| SCAN, both folders (comment text only) | 100.00% | 100.00% (148 / 148) |
| ENTRY, Claude text | 95.86% (139 / 145) | 96.41% (161 / 167) |
| ENTRY, Codex text | 94.00% (141 / 150) | 94.77% (163 / 172) |
| `enforce-ux-agent-write-scope.ps1` | 100.00% (86 / 86) | 100.00% (87 / 87) |
| `UxHandoffDocument.psm1` | 100.00% (166 / 166) | 100.00% (175 / 175) |

Files that the merge of #1386 brought: `ux-write-boundary-policy.ps1` in both folders 100.00%, `Invoke-UxPenpotAdapter.ps1` 100.00%, and `record-subagent-routing-attestation.ps1` 93.06%, each equal to its baseline.

- Moved lines: all 107 measured lines of WORDS come from COMMAND, where they were covered, and all are covered in WORDS.
- ENTRY: the 6 uncovered lines of the Claude text and the 9 of the Codex text hold the same statements as in the baseline, in another position. The lines that this item added are covered.
- No file of the repository has a lower line percentage than in the baseline.
