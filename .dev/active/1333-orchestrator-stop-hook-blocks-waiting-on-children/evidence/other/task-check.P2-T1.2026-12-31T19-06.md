# Task check: P2-T1

Timestamp: 2026-12-31T19-02
Command: run-test-suite.sh pytest <2 files>; run-test-suite.sh jest-extension <4 files>; run-test-suite.sh pester -TestPath tests/scripts/claude-hooks/subagentstop-running-child.Tests.ps1
EXIT_CODE: 0
Output Summary: RC-1 to RC-13 pass; the push-down contract selections pass.

| Run | Selection | Exit code | Passed | Failed |
|---|---|---|---|---|
| pytest | `test_push_down_claude_resource_contracts.py`, `test_push_down_claude_pack_manifest_completeness.py` | 0 | 16 | 0 |
| Jest | the four bundle-reading files of the Jest contract selection | 0 | 134 | 0 |
| Pester | `subagentstop-running-child.Tests.ps1` | 0 | 63 (62 RC cases and the isolation probe) | 0 |

Formatter check and PSScriptAnalyzer on `.claude/hooks/subagentstop-running-child.ps1`: exit 0, 0 findings. The bundle copy is byte-identical and `core.json` lists the file.
