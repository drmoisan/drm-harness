Timestamp: 2027-01-01T10-42
Command: python3 SCRATCH/issue-1292-post.py (reads artifacts/pester/powershell-coverage.xml of the [P4-T2] run)
EXIT_CODE: 0
Output Summary: every changed file and the repository-wide figure meet the 85% line threshold. Pester does not measure branch coverage.

Baseline source: `ci-merge-base`, run 53113133626 (`../baseline/ci-baseline.pester.2027-01-01T08-46.md`). Because the baseline comes from CI, the drop comparison is CI-with-CI at S9 and is owned by the orchestrator. The baseline column is for information.

| File | Baseline line | Post-change line | Lines covered | Result |
|---|---|---|---|---|
| `.claude/hooks/enforce-orchestration-preimplementation-gate-foreign.ps1` | new file | 95.00% | 38 of 40 | PASS |
| `.codex/hooks/enforce-orchestration-preimplementation-gate-foreign.ps1` | new file | 95.00% | 38 of 40 | PASS |
| `.claude/hooks/enforce-orchestration-preimplementation-gate.ps1` | 96.72% | 96.74% | 178 of 184 | PASS |
| `.codex/hooks/enforce-orchestration-preimplementation-gate.ps1` | 100% | 100% | 189 of 189 | PASS |
| `.claude/hooks/enforce-orchestration-preimplementation-gate-epic-scope.ps1` | 98.01% | 98.03% | 149 of 152 | PASS |
| `.codex/hooks/enforce-orchestration-preimplementation-gate-epic-scope.ps1` | 98.12% | 98.14% | 158 of 161 | PASS |
| Repository | 97.23% (CI) | 97.15% (local) | 53484 of 55052 | PASS against the threshold; the two figures come from different hosts |

- Changed lines: the pattern, the exit line, and the dot-source line are covered in every copy. The two uncovered lines of the sibling (43 and 44) are the body of `Invoke-OrchestrationGateForeignGitExe`, the one real git call, which a unit test may not run (R-039).
- The bundle copies are byte-identical to the measured copies and are not measured.

Physical line counts (limit 500):

| File | Lines (repository and bundle) | Result |
|---|---|---|
| Codex gate | 500 | PASS |
| Codex `-epic-scope.ps1` | 498 | PASS |
| `-foreign.ps1` (four copies) | 162 | PASS |
