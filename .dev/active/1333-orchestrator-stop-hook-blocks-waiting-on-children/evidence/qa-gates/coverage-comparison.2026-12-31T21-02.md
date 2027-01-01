# Coverage and result comparison with the Phase 0 baseline (P3-T4)

Timestamp: 2026-12-31T21-02
Command: python3 SCRATCH/issue-1333-cmp.py (compares the two merged coverage reports; changed lines come from `git diff -U0 origin/main...HEAD`)
EXIT_CODE: 0
Output Summary: each of the three hook files is above 85%, neither existing file nor the repository figure dropped, and no test that passed at baseline fails or is missing.

Sources: `evidence/baseline/pester-full.2026-12-31T18-17.md` and `evidence/qa-gates/pester-full.2026-12-31T20-40.md`.

| Scope | Baseline | Final | Changed or added executable lines covered |
|---|---|---|---|
| `.claude/hooks/validate-orchestrator-output.ps1` | 147 of 148, 99.32% | 163 of 164, 99.39% | 21 of 21, 100% |
| `.claude/hooks/validate-orchestrator-output-routing.ps1` | 27 of 28, 96.43% | 43 of 44, 97.73% | 16 of 16, 100% |
| `.claude/hooks/subagentstop-running-child.ps1` | N/A - no pre-change run (new file) | 34 of 36, 94.44% | 34 of 36, 94.44% |
| Repository | 52015 of 53586, 97.07% (97.068%) | 52125 of 53697, 97.07% (97.073%) | - |

The uncovered lines of the two existing files (189 and 195) are the same statements that were uncovered at baseline (170 and 125), moved by added text. The two uncovered lines of the new file are the body of its outer `catch`, which returns no ids. No branch gate applies to PowerShell.

## Effect of the merge of origin/main

The baseline predates the merge. The repository figure therefore includes a change of main. The per-file comparison of the two reports finds five files that differ:

| File | Baseline | Final | Source |
|---|---|---|---|
| The three hook files | above | above | this change |
| `.claude/hooks/enforce-completion-consistency.ps1` | 155 of 161 | 156 of 161 | this change: the parity test PH-15 runs one more line; the file is not edited |
| `.claude/lib/blast-radius/BlastRadiusAccess.psm1` | 66 of 66 | 109 of 109 | main (issue 1288) |

Without the main file, the figure is 52082 of 53654 lines, 97.07%.

## Test results

Baseline: 34434 passed, 0 failed, 18 skipped. Final: 34599 passed, 0 failed, 18 skipped. Every test case of the baseline report is in the final report with the same result. Of the 165 added cases, 133 belong to this change (65 and 63 in the two new suites, 4 in the epic-state isolation discovery suite, and 1 in `hook-dependency-failure.Claude.Tests.ps1`, all of which discover the new files) and 32 to main.
