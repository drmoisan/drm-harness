# Task check [P2-T1] (issue #1330)

Timestamp: 2027-01-02T10-01
Command: format and `Invoke-ScriptAnalyzer` over the new test file; `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/claude-runtime/ux-implementation-handoff-skill-contract.Tests.ps1`; `env -u VIRTUAL_ENV sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest tests/scripts/dev_tools/test_push_down_codex_and_agents_resource_contracts.py --no-cov`
EXIT_CODE: 0 for each command
Output Summary: 0 format or analyzer findings; the new contract test passed (7 cases), pytest 9 passed; 0 failed.

Changed files: `SKILL.md` and `references/standard.md` of `.agents/skills/ux-implementation-handoff/`, their Codex bundle copies, the substitutions file, and the contract test.

Selection rule: the new contract test, and the test that compares the Codex bundle with the source tree. `test_bundled_codex_and_agents_payload_contains_all_repo_runtime_contracts` failed before the bundle copy existed and passes after it.

Deferred to [P2-T2]: `test_push_down_claude_pack_manifest_completeness.py`, `test_push_down_codex_and_agents_pack_manifest_completeness.py`, `push-down-bundle-manifest-completeness.test.ts`, `HarnessParityMatrix.RepoGate.Tests.ps1`, and `HarnessGeneration.RepoGate.Tests.ps1`.
