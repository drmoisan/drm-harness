Timestamp: 2027-01-02T07-39
Command: pwsh -NoProfile -File SCRATCH/issue-1367-files.ps1 <the 26 files> (Invoke-Formatter on the text, and Invoke-ScriptAnalyzer with scripts/powershell/PoshQC/settings/pssa.settings.psd1)
EXIT_CODE: 0
Output Summary:
Result for the 26 files below: the formatter would change no file, and the analyzer reports 0 findings (severities Error, Warning, Information). No file was written and no test suite ran.

| File | Lines | SHA-256 | Formatter differs | Findings |
|---|---|---|---|---|
| `.claude/hooks/enforce-epic-merge-gate-command.ps1` | 281 | `0a803a30eaeb0ca1adbb03c14d59ce15d18026ab3fbfde951218b6b48cbb6aac` | no | 0 |
| `.claude/hooks/enforce-epic-merge-gate-direct.ps1` | 692 | `6685a2879eff8bab664fd4c32c3fd1c16135d31db2be23bbc4c6dc2466b1e5af` | no | 0 |
| `.claude/hooks/enforce-epic-merge-gate.ps1` | 499 | `5031b7f96fffec159496ddf04aaa8aad0d1b4b6b47bca1fdb9e935bfc682e631` | no | 0 |
| `.claude/hooks/enforce-pr-author-skill.ps1` | 410 | `28ddb413e6f6d4b7019319d4e4ad83e516cc304bb4c96664eebf03dbed80fe9b` | no | 0 |
| `.claude/hooks/hook-command-payload.ps1` | 499 | `885cf45d4f701d5733830df346bc04f0a6d4b6a073a252ba81a35a9fb3e657b4` | no | 0 |
| `.codex/hooks/enforce-epic-merge-gate-command.ps1` | 281 | `0a803a30eaeb0ca1adbb03c14d59ce15d18026ab3fbfde951218b6b48cbb6aac` | no | 0 |
| `.codex/hooks/enforce-epic-merge-gate-direct.ps1` | 692 | `6685a2879eff8bab664fd4c32c3fd1c16135d31db2be23bbc4c6dc2466b1e5af` | no | 0 |
| `.codex/hooks/enforce-epic-merge-gate.ps1` | 477 | `070c9f0762e80d1f8474e834a808c2126bca02b33f7045dd617234d46f629c95` | no | 0 |
| `.codex/hooks/hook-command-payload.ps1` | 499 | `885cf45d4f701d5733830df346bc04f0a6d4b6a073a252ba81a35a9fb3e657b4` | no | 0 |
| `extensions/drm-harness/resources/claude-customizations/.claude/hooks/enforce-epic-merge-gate-command.ps1` | 281 | `0a803a30eaeb0ca1adbb03c14d59ce15d18026ab3fbfde951218b6b48cbb6aac` | no | 0 |
| `extensions/drm-harness/resources/claude-customizations/.claude/hooks/enforce-epic-merge-gate-direct.ps1` | 692 | `6685a2879eff8bab664fd4c32c3fd1c16135d31db2be23bbc4c6dc2466b1e5af` | no | 0 |
| `extensions/drm-harness/resources/claude-customizations/.claude/hooks/enforce-epic-merge-gate.ps1` | 499 | `5031b7f96fffec159496ddf04aaa8aad0d1b4b6b47bca1fdb9e935bfc682e631` | no | 0 |
| `extensions/drm-harness/resources/claude-customizations/.claude/hooks/enforce-pr-author-skill.ps1` | 410 | `28ddb413e6f6d4b7019319d4e4ad83e516cc304bb4c96664eebf03dbed80fe9b` | no | 0 |
| `extensions/drm-harness/resources/claude-customizations/.claude/hooks/hook-command-payload.ps1` | 499 | `885cf45d4f701d5733830df346bc04f0a6d4b6a073a252ba81a35a9fb3e657b4` | no | 0 |
| `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks/enforce-epic-merge-gate-command.ps1` | 281 | `0a803a30eaeb0ca1adbb03c14d59ce15d18026ab3fbfde951218b6b48cbb6aac` | no | 0 |
| `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks/enforce-epic-merge-gate-direct.ps1` | 692 | `6685a2879eff8bab664fd4c32c3fd1c16135d31db2be23bbc4c6dc2466b1e5af` | no | 0 |
| `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks/enforce-epic-merge-gate.ps1` | 477 | `070c9f0762e80d1f8474e834a808c2126bca02b33f7045dd617234d46f629c95` | no | 0 |
| `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks/hook-command-payload.ps1` | 499 | `885cf45d4f701d5733830df346bc04f0a6d4b6a073a252ba81a35a9fb3e657b4` | no | 0 |
| `tests/scripts/claude-hooks/enforce-epic-merge-gate-direct.MainPush.Tests.ps1` | 169 | `f6303d477acbc91a0bb5ff699a52f01f1eb0f0a515f3a86bc5a27549abd99230` | no | 0 |
| `tests/scripts/claude-hooks/enforce-epic-merge-gate-direct.MultipleTarget.Tests.ps1` | 163 | `bc978d3d3456a593fbfa9e2a6537864df8f0a5c73ed476e9784ef43b14c1e01e` | no | 0 |
| `tests/scripts/claude-hooks/enforce-epic-merge-gate.MultipleMerge.Tests.ps1` | 227 | `1a4a0f23554b7962b6b439a8feccd197cc169e04fea44580773da87543c89f99` | no | 0 |
| `tests/scripts/claude-hooks/enforce-pr-author-skill.MultipleCommand.Tests.ps1` | 123 | `75b62972ef3b0d0c0758d48bfe878b36d3e57e46913a084108e5f6bf5707ef05` | no | 0 |
| `tests/scripts/claude-hooks/hook-command-consumers.Issue1367.Tests.ps1` | 342 | `bb961df3bd0fe415e590e1f279d4b5ecadeb4a42dd15060a20f6d678c3a2b3f1` | no | 0 |
| `tests/scripts/claude-hooks/hook-command-payload.LineContinuation.Tests.ps1` | 303 | `e599269488134352442ee7a81087d4e9d1a0e26205af2b3996524e326b30d4fc` | no | 0 |
| `tests/scripts/codex-hooks/enforce-epic-merge-gate-direct-main-push.Tests.ps1` | 168 | `6c54f838db5cbb54006a2497818e6e7d3e9c509a62c93c7aef7f3c8173efc45d` | no | 0 |
| `tests/scripts/codex-hooks/enforce-epic-merge-gate-multiple-merge.Tests.ps1` | 205 | `557ec07b5c24d805421ece9d16fb404becfeb8e8530b18792ab3e5d0e730723b` | no | 0 |

Phase 0 baseline of the Pester suite: `evidence/baseline/ci-baseline.pester.2027-01-02T06-46.md`, the green CI run 53255454025 on the merge base `633d0cbb4`. It passed 39277 tests with 0 failures; repository line coverage 97.32 percent. No local baseline run was made.

| Measured gate copy | Baseline line coverage, percent |
|---|---|
| `.claude/hooks/enforce-epic-merge-gate-command.ps1` | 100 |
| `.claude/hooks/enforce-epic-merge-gate-direct.ps1` | 100 |
| `.claude/hooks/enforce-epic-merge-gate.ps1` | 98.68 |
| `.claude/hooks/enforce-pr-author-skill.ps1` | 91.23 |
| `.codex/hooks/enforce-epic-merge-gate-command.ps1` | 100 |
| `.codex/hooks/enforce-epic-merge-gate-direct.ps1` | 100 |
| `.codex/hooks/enforce-epic-merge-gate.ps1` | 99.48 |
