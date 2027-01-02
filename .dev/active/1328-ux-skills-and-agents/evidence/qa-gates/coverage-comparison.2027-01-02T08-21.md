# Coverage comparison with the Phase 0 baseline

Timestamp: 2027-01-02T08-21
Command: comparison of the per-file figures of the three Phase 0 baseline runs with the three final runs (python3 over the saved coverage reports in SCRATCH)
EXIT_CODE: 0
Output Summary: PASS. No new failing test, no per-file drop, and no repo-wide drop. Every changed production file meets 85 percent line coverage, and 75 percent branch coverage where the tool measures it.

| Scope | Baseline lines | Final lines | Baseline branches | Final branches |
| --- | --- | --- | --- | --- |
| PowerShell repository | 97.311% (58586 / 60205) | 97.315% (58670 / 60289) | not measured | not measured |
| `.claude/hooks/enforce-ux-agent-write-scope.ps1` | new file | 100.00% (84 / 84) | not measured | not measured |
| `.claude/lib/codex-routing/CodexDeployment.psm1` | 100.00% (68 / 68) | 100.00% (68 / 68) | not measured | not measured |
| Python repository | 98.04% (36156 / 36880) | 98.04% (36156 / 36880) | 95.60% (13440 / 14058) | 95.60% (13440 / 14058) |
| `scripts/dev_tools/resolve_codex_deployment.py` | 100.00% (83 / 83) | 100.00% (83 / 83) | 100.00% (18 / 18) | 100.00% (18 / 18) |
| `scripts/dev_tools/generate_codex_agent_variants.py` | 95.28% (121 / 127) | 95.28% (121 / 127) | 90.91% (40 / 44) | 90.91% (40 / 44) |
| Extension (TypeScript) | 97.788% (80942 / 82773) | 97.788% (80957 / 82788) | 95.41% (13163 / 13796) | 95.41% (13164 / 13797) |
| `orchestrator-state-codex-model-routing.ts` | 95.70% (468 / 489) | 95.73% (471 / 492) | 94.35% (117 / 124) | 94.35% (117 / 124) |
| `write-scopes.ts` | 100.00% (257 / 257) | 100.00% (269 / 269) | 100.00% (25 / 25) | 100.00% (26 / 26) |

Files that this branch did not change: none of them has another covered or total count in any of the three reports. Failing tests: 0 before and 0 after in each suite. Tests: pester 43838 to 44337, pytest 17971 to 18125, jest-extension 7921 to 7929.
