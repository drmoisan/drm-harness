Timestamp: 2027-01-02T08-21
Command: run_poshqc_format; run_poshqc_analyze; sh SCRATCH/issue-1367-qc.sh; sh SCRATCH/issue-1367-files.sh <24 files>, before and after
EXIT_CODE: 0
Output Summary:
Commit: 305c6702a (code of 5cdb52308). Both tools ran on the whole repository and then directly on the 14 gate copies, the four reader copies, and the six branch test files.

- Format, repository-wide: 1250 files, 0 would change. `run_poshqc_format` ok; `git status --porcelain` is empty afterwards.
- Analyze, repository-wide: 0 findings. `run_poshqc_analyze` ok.
- Direct `Invoke-Formatter` and `Invoke-ScriptAnalyzer` with the repository settings on the 24 files: no difference, 0 findings. Every SHA-256 is equal before and after.

| File | Logical lines | SHA-256, first 12 |
|---|---|---|
| `.claude/hooks/enforce-epic-merge-gate-command.ps1` | 281 | 0a803a30eaeb |
| `.claude/hooks/enforce-epic-merge-gate-direct.ps1` | 692 | 6685a2879eff |
| `.claude/hooks/enforce-epic-merge-gate.ps1` | 499 | 5031b7f96fff |
| `.claude/hooks/hook-command-payload.ps1` | 484 | 8c833c86cc2e |
| `.codex/hooks/enforce-epic-merge-gate-command.ps1` | 281 | 0a803a30eaeb |
| `.codex/hooks/enforce-epic-merge-gate-direct.ps1` | 692 | 6685a2879eff |
| `.codex/hooks/enforce-epic-merge-gate.ps1` | 477 | 070c9f0762e8 |
| `.codex/hooks/hook-command-payload.ps1` | 484 | 8c833c86cc2e |
| `extensions/drm-harness/resources/claude-customizations/.claude/hooks/enforce-epic-merge-gate-command.ps1` | 281 | 0a803a30eaeb |
| `extensions/drm-harness/resources/claude-customizations/.claude/hooks/enforce-epic-merge-gate-direct.ps1` | 692 | 6685a2879eff |
| `extensions/drm-harness/resources/claude-customizations/.claude/hooks/enforce-epic-merge-gate.ps1` | 499 | 5031b7f96fff |
| `extensions/drm-harness/resources/claude-customizations/.claude/hooks/hook-command-payload.ps1` | 484 | 8c833c86cc2e |
| `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks/enforce-epic-merge-gate-command.ps1` | 281 | 0a803a30eaeb |
| `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks/enforce-epic-merge-gate-direct.ps1` | 692 | 6685a2879eff |
| `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks/enforce-epic-merge-gate.ps1` | 477 | 070c9f0762e8 |
| `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks/hook-command-payload.ps1` | 484 | 8c833c86cc2e |
| `.claude/hooks/enforce-pr-author-skill.ps1` | 410 | 28ddb413e6f6 |
| `extensions/drm-harness/resources/claude-customizations/.claude/hooks/enforce-pr-author-skill.ps1` | 410 | 28ddb413e6f6 |
| `tests/scripts/claude-hooks/enforce-epic-merge-gate-direct.MainPush.Tests.ps1` | 169 | f6303d477acb |
| `tests/scripts/claude-hooks/enforce-epic-merge-gate-direct.MultipleTarget.Tests.ps1` | 162 | 99ca07746600 |
| `tests/scripts/claude-hooks/enforce-epic-merge-gate.MultipleMerge.Tests.ps1` | 230 | a9d28243a152 |
| `tests/scripts/claude-hooks/enforce-pr-author-skill.MultipleCommand.Tests.ps1` | 137 | 5aa5233dfcbc |
| `tests/scripts/codex-hooks/enforce-epic-merge-gate-direct-main-push.Tests.ps1` | 168 | 6c54f838db5c |
| `tests/scripts/codex-hooks/enforce-epic-merge-gate-multiple-merge.Tests.ps1` | 208 | 0e88e03675de |
