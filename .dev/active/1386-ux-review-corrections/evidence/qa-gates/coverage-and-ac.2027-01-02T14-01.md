# Coverage, scope, and acceptance criteria, second pass (issue #1386)

Timestamp: 2027-01-02T14-01
Head: 4ca7826fba6033f44a093c138871af282a39e29b
Command: `git merge-base origin/epic/ux-gated-workflow-integration HEAD`; `git diff --name-status <merge base>`; `git status --porcelain`; a comparison of the added lines with `artifacts/pester/powershell-coverage.xml` of the run in `final-qc-pester.2027-01-02T13-57.md`
EXIT_CODE: 0
Restart reason: correction of [P1-T4] and of the texts of [P1-T5] and [P1-T7] after the check before the review
Trigger files: both `enforce-ux-write-boundary.ps1` files and their bundle copies, both `enforce-ux-write-boundary.ApprovedGates.Tests.ps1` files, `ux-review-corrections-text-contract.Tests.ps1`, `docs/ux-gated-workflow.md`
Output Summary: no coverage drop, every added executable line is covered, no new failing test, every changed path is in `## Write Set`, and AC-1 to AC-8 are met.

## Coverage

| Scope | Baseline | After the change | Executable lines added | Covered |
| --- | --- | --- | --- | --- |
| PowerShell, repository | 59216/60833 (97.34%) | 59242/60859 (97.34%) | 33 | 33 (100%) |
| `.codex/hooks/record-subagent-routing-attestation.ps1` | 201/216 (93.06%) | 201/216 (93.06%) | 1 | 1 |
| `.claude/hooks/ux-write-boundary-policy.ps1` | 171/171 (100%) | 173/173 (100%) | 2 | 2 |
| `.codex/hooks/ux-write-boundary-policy.ps1` | 171/171 (100%) | 173/173 (100%) | 2 | 2 |
| `.claude/hooks/enforce-ux-write-boundary.ps1` | 139/145 (95.86%) | 150/156 (96.15%) | 14 | 14 |
| `.codex/hooks/enforce-ux-write-boundary.ps1` | 141/150 (94.00%) | 152/161 (94.41%) | 14 | 14 |
| `.claude/lib/ux-evidence/Invoke-UxPenpotAdapter.ps1` | 102/102 (100%) | 102/102 (100%) | 0 (comment text only) | 0 |
| Python, repository | 98.04% lines, 95.60% branches (#1330 reference) | 98.04% lines, 95.60% branches | none | - |
| TypeScript, repository | 97.79% lines, 95.41% branches (#1330 reference) | 97.79% lines, 95.41% branches | none | - |

The number of uncovered PowerShell lines in the repository is 1617 before and after. Each file is above the 85 percent line threshold. PowerShell has no branch gate. The bundle copies are not in the coverage scope of the repository configuration; the parity and resource contract tests prove that they equal the measured files.

Failing tests: 0 in the baseline, 0 after the change.

## Scope

Merge base: 6d4355ccad512488bfb8745d783ce4eb06350b5b. `git status --porcelain` is empty. 36 changed paths lie outside the feature folder, and each is in `## Write Set` with the stated kind (`modify` is M, `create` is A). The other changed paths lie under `.dev/active/1386-ux-review-corrections/`. No path of the "Not edited" rule is listed: no reader file, no `enforce-ux-agent-write-scope.ps1`, no `UxHandoffDocument.psm1`, no `.codex/config.toml`, no preimplementation gate file, and no specification of #1327 or #1330. No changed line of the user guide holds the word Penpot.

- `.agents/skills/ux-design/SKILL.md` (M)
- `.agents/skills/ux-orchestrate/SKILL.md` (M)
- `.claude/hooks/enforce-ux-write-boundary.ps1` (M)
- `.claude/hooks/ux-write-boundary-policy.ps1` (M)
- `.claude/lib/ux-evidence/Invoke-UxPenpotAdapter.ps1` (M)
- `.claude/lib/ux-evidence/penpot-live-check-runbook.md` (M)
- `.claude/skills/ux-design/SKILL.md` (M)
- `.claude/skills/ux-orchestrate/SKILL.md` (M)
- `.codex/hooks/enforce-ux-write-boundary.ps1` (M)
- `.codex/hooks/record-subagent-routing-attestation.ps1` (M)
- `.codex/hooks/ux-write-boundary-policy.ps1` (M)
- `.dev/potential/promoted/2027-01-02-ux-review-corrections.md` (A)
- `docs/ux-gated-workflow.md` (M)
- `extensions/drm-harness/resources/claude-customizations/.claude/hooks/enforce-ux-write-boundary.ps1` (M)
- `extensions/drm-harness/resources/claude-customizations/.claude/hooks/ux-write-boundary-policy.ps1` (M)
- `extensions/drm-harness/resources/claude-customizations/.claude/lib/ux-evidence/Invoke-UxPenpotAdapter.ps1` (M)
- `extensions/drm-harness/resources/claude-customizations/.claude/lib/ux-evidence/penpot-live-check-runbook.md` (M)
- `extensions/drm-harness/resources/claude-customizations/.claude/skills/ux-design/SKILL.md` (M)
- `extensions/drm-harness/resources/claude-customizations/.claude/skills/ux-orchestrate/SKILL.md` (M)
- `extensions/drm-harness/resources/codex-and-agents-customizations/.agents/skills/ux-design/SKILL.md` (M)
- `extensions/drm-harness/resources/codex-and-agents-customizations/.agents/skills/ux-orchestrate/SKILL.md` (M)
- `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks/enforce-ux-write-boundary.ps1` (M)
- `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks/record-subagent-routing-attestation.ps1` (M)
- `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks/ux-write-boundary-policy.ps1` (M)
- `extensions/drm-harness/resources/lib/ux-evidence/Invoke-UxPenpotAdapter.ps1` (M)
- `extensions/drm-harness/resources/lib/ux-evidence/penpot-live-check-runbook.md` (M)
- `tests/scripts/claude-hooks/enforce-ux-write-boundary.ApprovedGates.Tests.ps1` (A)
- `tests/scripts/claude-hooks/enforce-ux-write-boundary.Targets.Tests.ps1` (M)
- `tests/scripts/claude-hooks/enforce-ux-write-boundary.Tests.ps1` (M)
- `tests/scripts/claude-hooks/ux-write-boundary-policy.Tests.ps1` (M)
- `tests/scripts/claude-lib/ux-evidence/Invoke-UxPenpotAdapter.InputFileForm.Tests.ps1` (A)
- `tests/scripts/claude-runtime/ux-review-corrections-text-contract.Tests.ps1` (A)
- `tests/scripts/codex-hooks/enforce-ux-write-boundary.ApprovedGates.Tests.ps1` (A)
- `tests/scripts/codex-hooks/enforce-ux-write-boundary.Targets.Tests.ps1` (M)
- `tests/scripts/codex-hooks/enforce-ux-write-boundary.Tests.ps1` (M)
- `tests/scripts/codex-hooks/record-subagent-routing-attestation.UxState.Tests.ps1` (A)

## Acceptance Criteria

All tests below pass in `final-qc-pester.2027-01-02T13-57.md` or `final-qc-pytest.2027-01-02T14-00.md`.

| Criterion | Result | Tests and evidence |
| --- | --- | --- |
| AC-1 | met | `AC-1 <Case> in ux-state.json gives routing_valid <Expected>`; `AC-1 keeps the receipt of <File> over the one in ux-state.json`; `test_bundled_codex_and_agents_payload_contains_all_repo_runtime_contracts`; `fail-before.P1-T1.2027-01-02T13-12.md`; `codex-routing-hooks.2027-01-02T13-14.md` |
| AC-2 | met | `AC-2 does not refuse <Form> with four gates approved`, four commands on both runtimes. "Current" means the recorded status `approved`; no hash is recomputed, as the parent decided. |
| AC-3 | met | `AC-3 refuses <Form> when <StateCase>`; `AC-3 refuses a file tool without a path with four gates approved`; `AC-3 gives no output with no run for <Form>`; `drops only the hidden-target code when every gate is approved: <Case>`; `passes EveryGateApproved <Expected> explicitly for <StateCase>` |
| AC-4 | met, with the stated limits, the letter-case limit included | `AC-4 refuses <Form> as a store write <StateCase>`, now also for the folder name directly after a variable; `fail-before.P1-T4.2027-01-02T13-47.md`; `pass-after.2027-01-02T13-48.md`; `AC-4 does not refuse the near miss <Form> with four gates approved`; `AC-4 gives no output for a readable text that only reads the store <StateCase>`; `decides <Form> as store named <Expected>`; `both entry files hold one function text of Test-UxWriteBoundaryEntryStoreNamed` |
| AC-5 | met | `AC-5 states <Item> in the help block of <Path>`; `AC-5 states <Item> in the user guide`; `issue.md` of this item states the exception to AC-36; the path list above shows that the specification of #1327 is not edited |
| AC-6 | met | `AC-6 the <Runtime> gate admits the .json file <Case> and the adapter accepts it`; `AC-6 the <Runtime> gate refuses the .json file <Case> and the adapter accepts it`; `AC-6 states <Item> of the input-file form in <Path>`; `task-check.P1-T6.2027-01-02T13-20.md` |
| AC-7 | met | `AC-7 states the Codex profile rule in <Path>`; `.codex/config.toml` is not in the path list |
| AC-8 | met | `AC-8 states <Item> in the user guide` |

The check-off of AC-1 to AC-8 in the spec stands. No criterion text changed in the correction; the spec changed in `### Write boundary: the store (AC-4)` and in the limits paragraph of `## Decisions`.
