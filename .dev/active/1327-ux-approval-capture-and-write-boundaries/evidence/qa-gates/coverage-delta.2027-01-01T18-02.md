# Coverage delta against the Phase 0 baseline (issue #1327, [P7-T7])

Timestamp: 2027-01-01T18-01
Command: comparison of the coverage files of the final pass (P7-T4 `artifacts/pester/powershell-coverage.xml`, P7-T5 `SCRATCH/issue-1327-pytest-final.json`, P7-T6 `SCRATCH/jcov-final/coverage-summary.json`) with the copies kept from the Phase 0 baseline runs (`SCRATCH/issue-1327-base-cov.xml`, `SCRATCH/issue-1327-pytest-baseline.json`, `SCRATCH/jcov-base/coverage-summary.json`), by `python3 SCRATCH/issue-1327-p7ev.py`
EXIT_CODE: 0
Output Summary: Commit under test: 85b6a6360. Each of the thirteen new PowerShell production files is present in the coverage file and at or above 85% line coverage; no file is excluded from measurement. Each gate file is at or above its P0-T4 figure with both added lines covered. Repo-wide PowerShell line coverage is 55223 of 56823 (97.1842%) against a baseline of 53978 of 55543 (97.1824%): no drop. The changed Python and TypeScript files show no drop.

## New PowerShell production files (line coverage, final pass)

| File | Covered lines | Line coverage | Result |
| --- | --- | --- | --- |
| `.claude/lib/ux-approval/UxApprovalReceipt.psm1` | 70 of 70 | 100.00% | at or above 85% |
| `.claude/lib/ux-approval/UxApprovalReceiptLookup.psm1` | 145 of 145 | 100.00% | at or above 85% |
| `.claude/hooks/record-ux-approval.ps1` | 66 of 73 | 90.41% | at or above 85% |
| `.codex/hooks/record-ux-approval.ps1` | 68 of 79 | 86.08% | at or above 85% |
| `.claude/hooks/ux-write-boundary-policy.ps1` | 171 of 171 | 100.00% | at or above 85% |
| `.codex/hooks/ux-write-boundary-policy.ps1` | 171 of 171 | 100.00% | at or above 85% |
| `.claude/hooks/ux-write-boundary-command.ps1` | 138 of 138 | 100.00% | at or above 85% |
| `.codex/hooks/ux-write-boundary-command.ps1` | 138 of 138 | 100.00% | at or above 85% |
| `.claude/hooks/enforce-ux-write-boundary.ps1` | 116 of 122 | 95.08% | at or above 85% |
| `.codex/hooks/enforce-ux-write-boundary.ps1` | 118 of 127 | 92.91% | at or above 85% |
| `.claude/hooks/enforce-ux-approve-typed-invocation.ps1` | 34 of 36 | 94.44% | at or above 85% |
| `.claude/hooks/enforce-orchestration-preimplementation-gate-ux-records.ps1` | 3 of 3 | 100.00% | at or above 85% |
| `.codex/hooks/enforce-orchestration-preimplementation-gate-ux-records.ps1` | 3 of 3 | 100.00% | at or above 85% |

PowerShell has no branch-coverage measurement (Pester), so only the line threshold applies.

## Edited gate files

| File | P0-T4 baseline | Final pass | Added lines | Result |
| --- | --- | --- | --- | --- |
| `.claude/hooks/enforce-orchestration-preimplementation-gate.ps1` | 178 of 184, 96.74% | 180 of 186, 96.77% | line 52: hit count 3; line 146: hit count 2 | no drop; both added lines covered |
| `.codex/hooks/enforce-orchestration-preimplementation-gate.ps1` | 189 of 189, 100.00% | 191 of 191, 100.00% | line 50: hit count 3; line 148: hit count 2 | no drop; both added lines covered |

## Repo-wide and per-file comparison

| Suite | Metric | Phase 0 baseline | Final pass | Result |
| --- | --- | --- | --- | --- |
| Pester | repo-wide line | 53978 of 55543, 97.1824% | 55223 of 56823, 97.1842% | no drop |
| pytest | `scripts.dev_tools` line | 18346 of 18964, 96.7412% | 18347 of 18965, 96.7414% | no drop |
| pytest | `scripts.dev_tools` branch | 6468 of 6964, 92.8777% | 6468 of 6964, 92.8777% | no drop |
| pytest | `scripts/dev_tools/push_down_codex_and_agents_customizations.py` line | 110 of 112, 98.21% | 111 of 113, 98.23% | no drop |
| pytest | `scripts/dev_tools/push_down_codex_and_agents_customizations.py` branch | 16 of 18, 88.89% | 16 of 18, 88.89% | no drop |
| Jest (extension) | total line | 80530 of 82361, 97.7769% | 80531 of 82362, 97.7769% | no drop |
| Jest (extension) | total branch | 13049 of 13680, 95.3874% | 13049 of 13680, 95.3874% | no drop |
| Jest (extension) | `src/lib/push-down/codex-agents-customizations.ts` line | 413 of 419, 98.57% | 414 of 420, 98.57% | no drop |
| Jest (extension) | `src/lib/push-down/codex-agents-customizations.ts` branch | 71 of 74, 95.95% | 71 of 74, 95.95% | no drop |

Files present in both coverage files whose percentage is below its baseline figure: PowerShell: none. Python: none. TypeScript: none.

## Corrections made in this loop

The second pass of the loop measured 55219 of 56823 PowerShell lines (97.1772%), 0.0052 percentage points below the baseline. Tests for four uncovered logic lines were added (`evidence/other/final-qa-restart-2.*.md`) and the loop was restarted; the figures above are those of the third pass. The uncovered lines that remain in the new hook files are the default file, directory, and profile seams, module import lines of the Codex entries, and the process tail of each entry; they stay in the denominator.
