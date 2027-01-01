Timestamp: 2026-12-31T19-50
Command: pwsh -NoProfile -File <W>/.claude/skills/test-execution-policy/scripts/Invoke-PhaseGate.ps1 run 1 9a57dfba21e51db22880c983049f67a0f73a9ea3 --suite pester -TestPath tests/scripts/claude-skills/test-execution-policy/Invoke-PhaseGate.Tests.ps1 --suite pytest tests/scripts/dev_tools/test_push_down_claude_pack_manifest_completeness.py --suite jest-extension test/lib/push-down/push-down-shared-layer.test.ts
EXIT_CODE: 0
Output Summary:
- One attempt, 2026-12-31T19:44:03Z to 19:45:59Z, 116 seconds. This run created the checkout: it cloned, ran `poetry install`, and ran `npm ci` for the repository root and for `extensions/drm-harness`.
- Result file: `artifacts/phase-gates/phase-gate.P1.2026-12-31T19-44-03-636.json`, status `passed`, commit 9a57dfba21e51db22880c983049f67a0f73a9ea3.

| Suite | Exit code | Attempts | Run seconds | Queue seconds | Decision |
|---|---|---|---|---|---|
| pester | 0 | 1 | 98 | 0 | runs in the P2 gate checkout |
| pytest | 0 | 1 | 1 | 1 | runs in the P2 gate checkout |
| jest-extension | 0 | 1 | 1 | 0 | runs in the P2 gate checkout |

- Preparation seconds: about 15 (116 total less the run and queue seconds of the suites). The package caches of the machine were warm.
- `Invoke-PhaseGate.ps1 check`: exit 0.
- `git -C <W> worktree list` names no path under the launcher state directory, so the checkout is not a registered worktree.
- The gate ran without the worktree-local `XDG_STATE_HOME` used by the task checks, so its checkout lies in the user state directory and it holds the machine-wide lock.
- No suite was dropped.
Duration seconds: 116
