# Task check: P1-T4, runbook guidance and bundle copies

Timestamp: 2027-01-01T14-47
Command: `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/claude-lib/ux-evidence/UxPenpotRunbook.Tests.ps1 tests/scripts/claude-lib/ux-evidence/UxEvidence.Manifest.Tests.ps1 tests/scripts/claude-lib/ux-evidence/UxPenpotJournal.Tests.ps1`, then `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest -n auto tests/scripts/dev_tools/test_push_down_claude_resource_contracts.py`
EXIT_CODE: 0 for both
Output Summary: Pester 149 passed, 0 failed; pytest 14 passed, 0 failed. The four changed library files equal their bundle copies.

Changed files: `penpot-live-check-runbook.md` and `UxPenpotJournal.psm1` (line wrapping of one help text only), their bundle copies, and `UxPenpotRunbook.Tests.ps1`. No library file was added, so `core.json` is unchanged.

Selection rule: the contract test of the runbook, the mirrored test of the journal module, and the manifest and resource-contract suites that compare the copies.

The token `-State failed` does not occur in the runbook of the previous commit (0 matches), so the new token case depends on this change.

| File | SHA-256 in `.claude/lib/ux-evidence` | SHA-256 in the bundle | Result |
| --- | --- | --- | --- |
| `UxPenpotObservation.psm1` | `a488bded612f8b3b547b4935099129cdff3218a5185215b6026f0349cda4fad5` | `a488bded612f8b3b547b4935099129cdff3218a5185215b6026f0349cda4fad5` | equal |
| `UxPenpotJournal.psm1` | `6c46e8204496fcfaa2c4826e69deb8ee7fa81d279352b77325807054b15286c8` | `6c46e8204496fcfaa2c4826e69deb8ee7fa81d279352b77325807054b15286c8` | equal |
| `Invoke-UxPenpotAdapter.ps1` | `2260fde0bc71a28c507a497528aef4cac45d67ae3db9ab8254b7006b86bd2a84` | `2260fde0bc71a28c507a497528aef4cac45d67ae3db9ab8254b7006b86bd2a84` | equal |
| `penpot-live-check-runbook.md` | `bc26c9cf24035e3088b1ec329fcbe975180c7daa66648c0cbc445b5edabdd88c` | `bc26c9cf24035e3088b1ec329fcbe975180c7daa66648c0cbc445b5edabdd88c` | equal |

Format and lint of the PowerShell files of both `ux-evidence` folders (library and tests): 0 files rewritten, 0 findings.

Queue timeouts (exit 75, same command repeated, other worktrees held the lock): 2027-01-01T14-14, 2027-01-01T14-15, 2027-01-01T14-17, 2027-01-01T14-18, 2027-01-01T14-20, 2027-01-01T14-21, 2027-01-01T14-23, 2027-01-01T14-24, 2027-01-01T14-26, 2027-01-01T14-28, 2027-01-01T14-29, 2027-01-01T14-31, 2027-01-01T14-32, 2027-01-01T14-34, 2027-01-01T14-35, 2027-01-01T14-37, 2027-01-01T14-38, 2027-01-01T14-40, 2027-01-01T14-41, 2027-01-01T14-43, 2027-01-01T14-44, 2027-01-01T14-46, 2027-01-01T14-49, 2027-01-01T14-51, 2027-01-01T14-52.
