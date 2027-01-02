# Task check [P1-T1] (issue #1327, remediation cycle 3)

Timestamp: 2027-01-01T22-20
Command: `sh SCRATCH/issue-1327-r3-copy.sh` (byte copies and SHA-256 hashes); `sh SCRATCH/issue-1327-r3-static.sh -List SCRATCH/issue-1327-r3-prod-files.txt` (format check and analyzer); the launcher `pytest` suite with the six files below; `poetry run python -m scripts.dev_tools.generate_codex_agent_variants --check`
EXIT_CODE: 0
Output Summary: the four copies of `ux-write-boundary-command-scan.ps1` have one SHA-256 hash; format drift 0 and analyzer findings 0 for the new file (95 lines); 51 tests passed, 0 failed; the Codex generator check exited 0.

## Changed files

- `.claude/hooks/ux-write-boundary-command-scan.ps1` (new) and its three byte copies in `.codex/hooks` and both bundle hook folders
- `extensions/drm-harness/resources/claude-customizations/pack-manifests/core.json` (one added line)
- `extensions/drm-harness/resources/codex-and-agents-customizations/pack-manifests/core.json` (one added line)

## Selection and rule

Rule: the contract tests that read a changed configuration path (the two `core.json` manifests) and the bundle file set. The new file has no mirrored test yet (`ST` is created in P2-T2), and no suite loads it before P1-T2.

- `tests/scripts/dev_tools/test_push_down_pack_manifest_dependency_closure.py`
- `tests/scripts/dev_tools/test_push_down_claude_pack_manifest_completeness.py`
- `tests/scripts/dev_tools/test_push_down_codex_and_agents_pack_manifest_completeness.py`
- `tests/scripts/dev_tools/test_push_down_claude_resource_contracts.py`
- `tests/scripts/dev_tools/test_push_down_codex_and_agents_resource_contracts.py`
- `tests/scripts/dev_tools/test_codex_core_manifest_closure.py`

## Commands

| Command | Exit code | Result |
| --- | --- | --- |
| byte copy and hash count | 0 | 4 files, 1 distinct hash |
| format check and analyzer | 0 | 0 drift, 0 findings |
| launcher `pytest`, six files | 0 | 51 passed |
| Codex generator `--check` | 0 | no drift |
