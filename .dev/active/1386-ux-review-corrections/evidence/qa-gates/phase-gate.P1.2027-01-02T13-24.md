# Phase gate P1 (issue #1386)

Timestamp: 2027-01-02T13-24
Command: the commands of the stage table
EXIT_CODE: 0
Output Summary: one clean pass with zero failures. Pester 7504 passed of 7504 in 70 files; pytest 50 passed; Jest 11 passed. Static stages: 23 PowerShell files, 0 format differences, 0 findings.

| Stage | Command | Exit code | Result |
| --- | --- | --- | --- |
| 1, 2 format and lint | `issue-1386-static.ps1` on every changed PowerShell file | 0 | 23 files, 0 differ, 0 findings |
| 3 type check | not applicable for PowerShell | - | - |
| 4 architecture | `tests/scripts/harness/*.RepoGate.Tests.ps1` in the Pester union | 0 | passed |
| 5 unit, Pester | `run-test-suite.sh pester -TestPath <union>` | 0 | 7504 passed, 0 failed, 0 skipped |
| 5 unit, pytest | `run-test-suite.sh pytest <7 files>` | 0 | 50 passed |
| 5 unit, Jest | `run-test-suite.sh jest-extension <2 files>` | 0 | 11 passed |
| 6 contract | `Invoke-HarnessGeneration.ps1 -Check`; resource contract tests in stage 5 | 0 | no drift |
| 7 integration | not run locally; CI only | - | - |

Named suites: `enforcement-hooks-no-python-invocation.Tests.ps1` 46 passed, 0 failed; `test-name-uniqueness.Tests.ps1` 5 passed, 0 failed.

Existing tests whose assertion changed: none. In both runtimes, three existing tests use another fixture scope (`preview` in place of `production`), with unchanged expected codes: `AC-36 denies <Kind>`, `denies rm on a production path after <Fragment> during a run`, and the rows of `denies <Form> <StateCase> with <Code>` that expect `UX_BOUNDARY_TARGET_NOT_DERIVABLE`.

Selection rule: the union of the test files that [P1-T8] lists, which covers the test selection of each task of the phase. `PreToolUseDispatch.Parity.Integration.Tests.ps1` belongs to the integration lane and was not run.

pytest and Jest files: the seven and two files that [P1-T8] names.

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
- `claude-lib/discovery-validation/DiscoveryCapability.Tests.ps1`
- `claude-lib/ux-evidence/Invoke-UxEvidenceCapture.Tests.ps1`
- `claude-lib/ux-evidence/Invoke-UxPenpotAdapter.InputFileForm.Tests.ps1`
- `claude-lib/ux-evidence/Invoke-UxPenpotAdapter.Tests.ps1`
- `claude-lib/ux-evidence/UxChromeResolution.Tests.ps1`
- `claude-lib/ux-evidence/UxEvidenceCapture.Contract.Tests.ps1`
- `claude-lib/ux-evidence/UxEvidenceCapture.Process.Tests.ps1`
- `claude-lib/ux-evidence/UxEvidenceCapture.Tests.ps1`
- `claude-lib/ux-evidence/UxEvidenceCapture.Viewport.Tests.ps1`
- `claude-lib/ux-evidence/UxEvidence.Manifest.Tests.ps1`
- `claude-lib/ux-evidence/UxPenpotFixtures.Tests.ps1`
- `claude-lib/ux-evidence/UxPenpotJournal.Tests.ps1`
- `claude-lib/ux-evidence/UxPenpotObservation.Tests.ps1`
- `claude-lib/ux-evidence/UxPenpotReadBack.Tests.ps1`
- `claude-lib/ux-evidence/UxPenpotRunbook.Tests.ps1`
- `claude-lib/ux-evidence/UxPreviewTemplates.Tests.ps1`
- `claude-runtime/enforcement-hooks-no-python-invocation.Tests.ps1`
- `claude-runtime/hook-dependency-guard-completeness.Tests.ps1`
- `claude-runtime/test-name-uniqueness.Tests.ps1`
- `claude-runtime/ux-approve-skill-contract.Tests.ps1`
- `claude-runtime/ux-implementation-handoff-skill-contract.Tests.ps1`
- `claude-runtime/ux-review-corrections-text-contract.Tests.ps1`
- `claude-runtime/ux-skills-and-agents-contract.Tests.ps1`
- `codex-hooks/codex-epic-child-launch-attestation.Coverage.Tests.ps1`
- `codex-hooks/codex-epic-runtime-contracts.Tests.ps1`
- `codex-hooks/cross-tree-helper-identity.Tests.ps1`
- `codex-hooks/discovery-capability.Tests.ps1`
- `codex-hooks/discovery-start.Tests.ps1`
- `codex-hooks/enforce-codex-model-routing.Coverage.Tests.ps1`
- `codex-hooks/enforce-ux-write-boundary.ApprovedGates.Tests.ps1`
- `codex-hooks/enforce-ux-write-boundary.Targets.Tests.ps1`
- `codex-hooks/enforce-ux-write-boundary.Tests.ps1`
- `codex-hooks/epic-child-launch-attestation.Tests.ps1`
- `codex-hooks/epic-provenance.Tests.ps1`
- `codex-hooks/hook-dependency-failure.Codex.Tests.ps1`
- `codex-hooks/model-profile-attestation.Tests.ps1`
- `codex-hooks/record-subagent-routing-attestation.UxState.Tests.ps1`
- `codex-hooks/subagent-attestation-command.Tests.ps1`
- `codex-hooks/subagent-attestation-persistence.Tests.ps1`
- `codex-hooks/validate-codex-subagent-routing.Coverage.Tests.ps1`
- `harness-generation/HarnessGeneration.RepoGate.Tests.ps1`
- `harness-generation/HarnessSkillMirror.Tests.ps1`
- `harness/HarnessHookParity.RepoGate.Tests.ps1`
- `harness/HarnessParityMatrix.RepoGate.Tests.ps1`
- `harness/HarnessSkillContract.Tests.ps1`
- `ux-workflow/acceptance/UxAcceptance.ApprovalValidity.Tests.ps1`
- `ux-workflow/acceptance/UxAcceptance.Candidates.Tests.ps1`
- `ux-workflow/acceptance/UxAcceptance.DesignTools.Tests.ps1`
- `ux-workflow/acceptance/UxAcceptance.DiscoveryToHandoff.Tests.ps1`
- `ux-workflow/acceptance/UxAcceptance.Distribution.Tests.ps1`
- `ux-workflow/acceptance/UxAcceptance.Handoff.Tests.ps1`
- `ux-workflow/acceptance/UxAcceptance.InvalidationResume.Tests.ps1`
- `ux-workflow/acceptance/UxAcceptance.Traceability.Tests.ps1`
- `ux-workflow/acceptance/UxAcceptance.WriteBoundaries.Tests.ps1`
