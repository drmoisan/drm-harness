# Task check [P2-T1]

Timestamp: 2027-01-01T12-14
Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest <18 manifest, closure, and resource-contract files>; then run-test-suite.sh pester -TestPath <the five ledger and chain suites under tests/scripts/dev-tools/>
EXIT_CODE: 0
Output Summary:
- pytest selection: 232 passed, 0 failed. It includes `test_push_down_claude_pack_manifest_completeness.py`, `test_push_down_codex_and_agents_pack_manifest_completeness.py`, and both resource-contract modules.
- Pester selection: 149 tests, 0 failed (ledger and chain suites, 2027-01-01T12-11).
- The four copies of `enforce-epic-merge-gate-direct-planner.ps1` are byte-identical: SHA-256 8d0857fc545c288f1c439b311c2b823c8340f3219f3ec884052b3610726b34a7 in each hook folder. The file has 375 lines.
- Invoke-Formatter changed nothing and PSScriptAnalyzer reported 0 findings on the helper.
- Both `pack-manifests/core.json` files list the helper directly after the leg, and both `core.json` `Current` fences of 0017 changed with them.
- After the ledger run, the helper's comparisons were made ordinal (see the executor-noted addition, ENA-5). The ledger suites do not read the helper; the pytest selection, which compares the copies, ran on the final content.
