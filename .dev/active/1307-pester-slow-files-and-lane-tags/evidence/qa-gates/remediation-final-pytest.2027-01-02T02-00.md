Timestamp: 2027-01-02T02-00
Command: env -u VIRTUAL_ENV sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest tests/scripts/dev_tools/test_push_down_claude_resource_contracts.py tests/scripts/dev_tools/test_push_down_claude_pack_manifest_completeness.py tests/scripts/dev_tools/test_blast_radius_historical_runs.py tests/scripts/dev_tools/test_blast_radius_speed_first.py tests/scripts/dev_tools/test_blast_radius_parity.py
EXIT_CODE: 0
Output Summary: 158 passed, 1 skipped, 0 failed in 10.29 s at 863316dbaa8ac2f160616b0379766b163535f057. No Python file changed, so no coverage run applies.

Pass type: selection
Tier: CURRENT
Restart reason: none
Trigger files: none
Duration seconds: 10

The skip exists before this change: the absent-key fixture of test_blast_radius_speed_first.py is decided by the entry point.
