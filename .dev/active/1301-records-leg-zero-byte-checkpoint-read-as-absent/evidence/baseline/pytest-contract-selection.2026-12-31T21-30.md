# Python contract selection baseline (P0-T3)

Timestamp: 2026-12-31T21-30
Command: env XDG_STATE_HOME=<W>/artifacts/test-state env -u VIRTUAL_ENV sh <W>/.claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest <W>/tests/scripts/dev_tools/test_push_down_claude_resource_contracts.py <W>/tests/scripts/dev_tools/test_push_down_claude_pack_manifest_completeness.py <W>/tests/scripts/dev_tools/test_push_down_pack_manifest_dependency_closure.py (<W> is the item worktree root)
EXIT_CODE: 0

Output Summary:
- 34 passed, 0 failed (8 workers).
- Pass type: selection
