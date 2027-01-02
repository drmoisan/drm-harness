# Remediation gate of cycle 1, phase 1 (issue #1386)

Timestamp: 2027-01-02T14-34
Head: 4afbf400b9d19a088f6b0ae2c7f9666fc00ff4d2
Command: the commands of the stage table
EXIT_CODE: 0
Output Summary: one clean pass with zero failures, without coverage. Pester 6750 passed of 6750 in 37 files; pytest 25 passed; Jest 8 passed. Static stages: 7 changed PowerShell files, 0 format differences, 0 findings.

| Stage | Command | Exit code | Result |
| --- | --- | --- | --- |
| 1, 2 format and lint | `issue-1386-static.ps1` on every changed PowerShell file, named by path | 0 | 7 files, 0 differ, 0 findings |
| 2 leak scan | `Invoke-PoshQCLeakScan` over the repository | 0 | 1165 files, 0 failures |
| 3 type check | not applicable for PowerShell | - | - |
| 4 architecture | `hook-dependency-guard-completeness.Tests.ps1` and the parity suites in the Pester union | 0 | passed |
| 5 unit, Pester | `run-test-suite.sh pester -TestPath <union>` | 0 | 6750 passed, 0 failed, 0 skipped |
| 5 unit, pytest | `run-test-suite.sh pytest <3 files>` | 0 | 25 passed |
| 5 unit, Jest | `run-test-suite.sh jest-extension test/lib/push-down/codex-only-ux-install.test.ts` | 0 | 8 passed |
| 6 contract | `Invoke-HarnessGeneration.ps1 -Check`; the resource contract tests in stage 5 | 0 | no drift |
| 7 integration | not run locally; CI only | - | - |

Named suites: `enforcement-hooks-no-python-invocation.Tests.ps1` 46 passed, 0 failed; `test-name-uniqueness.Tests.ps1` 5 passed, 0 failed.

Selection rule: the union of the test files that [P1-T5] lists, which covers the test selection of each task of the phase. The gate ran inline, because the next phase is the final phase.

pytest files: `test_push_down_claude_resource_contracts.py`, `test_push_down_codex_and_agents_resource_contracts.py`, and `test_ux_epic_pack_manifest_placement.py`.

Pester union (paths below `tests/scripts/`):

- `claude-hooks/cleanup-merged-worktrees-workflow.EndToEnd.Tests.ps1`
- `claude-hooks/enforce-gate-suites.EpicStateIsolation.Discovery.Tests.ps1`
- `claude-hooks/enforce-ux-write-boundary.ApprovedGates.Tests.ps1`
- `claude-hooks/enforce-ux-write-boundary.Targets.Tests.ps1`
- `claude-hooks/enforce-ux-write-boundary.Tests.ps1`
- `claude-hooks/hook-dependency-failure.Claude.Tests.ps1`
- `claude-hooks/PreToolUseDispatch.Parity.Tests.ps1`
- `claude-hooks/ux-hooks.Registration.Tests.ps1`
- `claude-hooks/ux-write-boundary-command.PlainForms.Tests.ps1`
- `claude-hooks/ux-write-boundary-command.ProbeTable.Tests.ps1`
- `claude-hooks/ux-write-boundary-command-scan.Tests.ps1`
- `claude-hooks/ux-write-boundary-command-structure.Tests.ps1`
- `claude-hooks/ux-write-boundary-command.Tests.ps1`
- `claude-hooks/ux-write-boundary.Parity.Tests.ps1`
- `claude-hooks/ux-write-boundary-path-match.Tests.ps1`
- `claude-hooks/ux-write-boundary-policy.Tests.ps1`
- `claude-runtime/enforcement-hooks-no-python-invocation.Tests.ps1`
- `claude-runtime/hook-dependency-guard-completeness.Tests.ps1`
- `claude-runtime/test-name-uniqueness.Tests.ps1`
- `claude-runtime/ux-approve-skill-contract.Tests.ps1`
- `claude-runtime/ux-implementation-handoff-skill-contract.Tests.ps1`
- `claude-runtime/ux-review-corrections-text-contract.Tests.ps1`
- `claude-runtime/ux-skills-and-agents-contract.Tests.ps1`
- `codex-hooks/cross-tree-helper-identity.Tests.ps1`
- `codex-hooks/enforce-ux-write-boundary.ApprovedGates.Tests.ps1`
- `codex-hooks/enforce-ux-write-boundary.Targets.Tests.ps1`
- `codex-hooks/enforce-ux-write-boundary.Tests.ps1`
- `codex-hooks/hook-dependency-failure.Codex.Tests.ps1`
- `ux-workflow/acceptance/UxAcceptance.ApprovalValidity.Tests.ps1`
- `ux-workflow/acceptance/UxAcceptance.Candidates.Tests.ps1`
- `ux-workflow/acceptance/UxAcceptance.DesignTools.Tests.ps1`
- `ux-workflow/acceptance/UxAcceptance.DiscoveryToHandoff.Tests.ps1`
- `ux-workflow/acceptance/UxAcceptance.Distribution.Tests.ps1`
- `ux-workflow/acceptance/UxAcceptance.Handoff.Tests.ps1`
- `ux-workflow/acceptance/UxAcceptance.InvalidationResume.Tests.ps1`
- `ux-workflow/acceptance/UxAcceptance.Traceability.Tests.ps1`
- `ux-workflow/acceptance/UxAcceptance.WriteBoundaries.Tests.ps1`
