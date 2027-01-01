# Local final QC (#1326)

Timestamp: 2027-01-01T07-09
EXIT_CODE: 0
Head: 8d28ab1c583ca9037e751036b28d4ae3d1eff174

Output Summary: The final loop passed in one pass on the tree of `Head`. Static stages for Python, TypeScript, and PowerShell reported zero findings; full Pester, pytest, and Jest runs reported zero failures. No in-scope file lost coverage against the Phase 0 baseline, every new file exceeds its threshold, and every new or edited production and test file is at or below 800 lines.

- `Head` is the last commit that changed a file outside this feature folder. The Pester run executed at 724f69318d1c92dfbb88d5d00686b08a6d9e7565 and the pytest and Jest runs at a8d16c52877ef96be60f87781b8f89926b024233. `git diff --name-only 8d28ab1c5..HEAD` lists only files under `.dev/active/1326-ux-run-state-and-approval-manifest/`.
- Base for the branch diff: c5d355656f32fceb72e2393beec6489a30059f7c, the merge base with `origin/epic/ux-gated-workflow-integration`.

## Gate Results

| Gate | Evidence | Result | Phase 0 baseline |
|---|---|---|---|
| Static, Python | `final-qc-static-python.2027-01-01T06-38.md` | exit 0, 0 findings | exit 0 |
| Static, TypeScript | `final-qc-static-typescript.2027-01-01T06-38.md` | exit 0, 0 findings | exit 0 |
| Static, PowerShell | `final-qc-static-powershell.2027-01-01T06-38.md` | exit 0, 0 findings | exit 0 |
| Pester, full | `final-qc-pester.2027-01-01T07-00.md` | 36548 passed, 0 failed, 19 skipped | 36071 passed, 0 failed, 19 skipped |
| pytest, full | `final-qc-pytest.2027-01-01T07-09.md` | 17809 passed, 0 failed, 7 skipped | 17543 passed, 0 failed, 7 skipped |
| Jest extension, full | `final-qc-jest-extension.2027-01-01T07-09.md` | 7790 passed, 0 failed, 1 skipped | 7606 passed, 0 failed, 1 skipped |

The baselines were taken before the integration merge. Repository-wide counts therefore also include tests that the merge added. The per-file comparison of this feature's files is not affected.

`HarnessGeneration.RepoGate.Tests.ps1` passed in P3-T2 (3 tests, 0 failures).

## Coverage Comparison

| File | Baseline line / branch | Final line / branch |
|---|---|---|
| `.claude/hooks/enforce-orchestration-preimplementation-gate.ps1` | 96.72% / not measured | 96.74% / not measured |
| `.codex/hooks/enforce-orchestration-preimplementation-gate.ps1` | 100.00% / not measured | 100.00% / not measured |
| `.claude/lib/ux-workflow/UxCommon.psm1` | new file | 98.63% / not measured |
| `.claude/lib/ux-workflow/`, the other eight modules | new files | 100.00% each / not measured |
| `scripts/dev_tools/validate_ux_state.py` | new file | 100.00% / 100.00% |
| `scripts/dev_tools/_ux_state_gates.py` | new file | 100.00% / 100.00% |
| `scripts/dev_tools/validate_orchestration_artifacts.py` | 97.99% / 92.86% | 98.03% / 93.10% |
| `scripts/dev_tools/push_down_codex_and_agents_customizations.py` | 98.20% / 88.89% | 98.21% / 88.89% |
| `extensions/drm-harness/src/lib/validate/ux-state-core.ts` | new file | 100% / 100% |
| `extensions/drm-harness/src/lib/validate/orchestration-artifacts.ts` | 100% / 97.61% | 100% / 97.64% |
| `extensions/drm-harness/src/lib/push-down/codex-agents-customizations.ts` | 98.56% / 95.94% | 98.56% / 95.94% |
| `extensions/drm-harness/src/mcp-tool-inputs.ts` | 94.98% / 95% | 95% / 95% |
| `extensions/drm-harness/src/mcp-tool-definitions.ts` | 100% / 100% | 100% / 100% |
| `extensions/drm-harness/src/mcp-repo-automation-tool-definitions.ts` | 100% / 100% | 100% / 100% |
| Repository, Pester | 97.15% | 97.18% |
| Repository, pytest | 96.70% / 92.75% | 96.74% / 92.88% |
| Repository, Jest | 97.76% / 95.31% | 97.77% / 95.38% |

## Scope Check

Commands: `git diff --name-only c5d355656f32fceb72e2393beec6489a30059f7c...HEAD` and `git status --porcelain` (clean).

- No `package.json`, `package-lock.json`, `config/harness-parity-matrix.json`, `scripts/harness-generation/`, or `.codex/lib/` path: PASS.
- No new Python or TypeScript validator for approval records, manifests, or profiles: PASS. The new production files of those languages are `validate_ux_state.py`, `_ux_state_gates.py`, and `ux-state-core.ts`; each validates the `ux-state` artifact only.
- No generated harness file changed: PASS. The Codex pack manifest `core.json` received the library paths by hand; `generate_codex_agent_variants --check` exits 0 on it. The gate files are `native` in the parity matrix.

## Line Counts

Every file is at or below 800 lines. `jest.config.cjs` has 711 lines, above the 700-line advisory tier; it had 710 at the base and gained one line. This is a non-blocking Warning.

| File | Lines |
|---|---|
| `extensions/drm-harness/jest.config.cjs` | 711 |
| `extensions/drm-harness/src/lib/validate/ux-state-core.ts` | 579 |
| `extensions/drm-harness/resources/claude-customizations/pack-manifests/core.json` | 559 |
| `tests/scripts/dev_tools/test_validate_ux_state.py` | 543 |
| `scripts/dev_tools/validate_orchestration_artifacts.py` | 507 |
| `extensions/drm-harness/resources/claude-customizations/.claude/hooks/enforce-orchestration-preimplementation-gate.ps1` | 504 |
| `.claude/hooks/enforce-orchestration-preimplementation-gate.ps1` | 504 |
| `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.Tests.ps1` | 500 |
| `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks/enforce-orchestration-preimplementation-gate.ps1` | 500 |
| `.codex/hooks/enforce-orchestration-preimplementation-gate.ps1` | 500 |
| `extensions/drm-harness/test/lib/validate/ux-state-core.test.ts` | 499 |
| `extensions/drm-harness/src/mcp-tool-definitions.ts` | 488 |
| `extensions/drm-harness/src/mcp-tool-inputs.ts` | 480 |
| `tests/scripts/dev_tools/ux_state_rule_rows.py` | 479 |
| `scripts/dev_tools/push_down_codex_and_agents_customizations.py` | 457 |
| `scripts/dev_tools/validate_ux_state.py` | 456 |
| `extensions/drm-harness/src/mcp-repo-automation-tool-definitions.ts` | 451 |
| `extensions/drm-harness/src/lib/push-down/codex-agents-customizations.ts` | 419 |
| `extensions/drm-harness/test/lib/validate/ux-state-rule-rows.ts` | 389 |
| `extensions/drm-harness/src/lib/validate/orchestration-artifacts.ts` | 378 |
| `extensions/drm-harness/resources/lib/ux-workflow/UxCommon.psm1` | 349 |
| `extensions/drm-harness/resources/claude-customizations/.claude/lib/ux-workflow/UxCommon.psm1` | 349 |
| `.claude/lib/ux-workflow/UxCommon.psm1` | 349 |
| `tests/scripts/dev_tools/test_validate_ux_state_types.py` | 344 |
| `extensions/drm-harness/resources/codex-and-agents-customizations/pack-manifests/core.json` | 329 |
| `extensions/drm-harness/resources/lib/ux-workflow/UxGateState.psm1` | 317 |
| `extensions/drm-harness/resources/claude-customizations/.claude/lib/ux-workflow/UxGateState.psm1` | 317 |
| `.claude/lib/ux-workflow/UxGateState.psm1` | 317 |
| `tests/scripts/claude-lib/ux-workflow/UxManifest.Tests.ps1` | 316 |
| `extensions/drm-harness/resources/lib/ux-workflow/UxManifest.psm1` | 295 |
| `extensions/drm-harness/resources/claude-customizations/.claude/lib/ux-workflow/UxManifest.psm1` | 295 |
| `.claude/lib/ux-workflow/UxManifest.psm1` | 295 |
| `extensions/drm-harness/test/lib/validate/ux-state-core-types.test.ts` | 282 |
| `tests/scripts/claude-lib/ux-workflow/UxProfile.Tests.ps1` | 260 |
| `tests/scripts/codex-hooks/codex-preimplementation-gate-absolute-paths.Tests.ps1` | 250 |
| `tests/scripts/claude-lib/ux-workflow/UxApprovalRecord.Binding.Tests.ps1` | 237 |
| `scripts/dev_tools/_ux_state_gates.py` | 237 |
| `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-absolute-paths.Tests.ps1` | 236 |
| `tests/scripts/claude-lib/ux-workflow/UxWorkflow.Fixtures.ps1` | 225 |
| `tests/scripts/claude-lib/ux-workflow/UxGateState.Tests.ps1` | 221 |
| `extensions/drm-harness/resources/lib/ux-workflow/UxProfile.psm1` | 203 |
| `extensions/drm-harness/resources/claude-customizations/.claude/lib/ux-workflow/UxProfile.psm1` | 203 |
| `.claude/lib/ux-workflow/UxProfile.psm1` | 203 |
| `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.Parity.Cases.ps1` | 184 |
| `extensions/drm-harness/resources/lib/ux-workflow/UxApprovalRecord.psm1` | 184 |
| `extensions/drm-harness/resources/claude-customizations/.claude/lib/ux-workflow/UxApprovalRecord.psm1` | 184 |
| `.claude/lib/ux-workflow/UxApprovalRecord.psm1` | 184 |
| `tests/scripts/claude-lib/ux-workflow/UxResumption.Tests.ps1` | 160 |
| `extensions/drm-harness/test/mcp-tool-inputs-parallel-validation.test.ts` | 155 |
| `tests/scripts/claude-lib/ux-workflow/UxGateState.Readiness.Tests.ps1` | 152 |
| `tests/scripts/claude-lib/ux-workflow/UxWorkflow.Tests.ps1` | 149 |
| `tests/scripts/claude-lib/ux-workflow/UxApprovalRecord.Tests.ps1` | 129 |
| `quality-tiers.yml` | 129 |
| `extensions/drm-harness/resources/lib/ux-workflow/UxApprovalRecordShape.psm1` | 119 |
| `extensions/drm-harness/resources/claude-customizations/.claude/lib/ux-workflow/UxApprovalRecordShape.psm1` | 119 |
| `.claude/lib/ux-workflow/UxApprovalRecordShape.psm1` | 119 |
| `extensions/drm-harness/resources/lib/ux-workflow/UxResumption.psm1` | 115 |
| `extensions/drm-harness/resources/claude-customizations/.claude/lib/ux-workflow/UxResumption.psm1` | 115 |
| `.claude/lib/ux-workflow/UxResumption.psm1` | 115 |
| `extensions/drm-harness/test/lib/push-down/codex-agents-ux-workflow-directory.test.ts` | 109 |
| `extensions/drm-harness/test/lib/validate/ux-state-parity.test.ts` | 107 |
| `tests/scripts/dev_tools/test_ux_state_parity.py` | 105 |
| `tests/scripts/dev_tools/test_validate_orchestration_artifacts_ux_dispatch.py` | 100 |
| `tests/scripts/dev_tools/ux_state_test_support.py` | 99 |
| `tests/scripts/dev_tools/test_push_down_codex_ux_workflow_virtual_directory.py` | 89 |
| `extensions/drm-harness/test/lib/validate/ux-state-test-support.ts` | 81 |
| `tests/scripts/claude-lib/ux-workflow/UxWorkflow.Manifest.Tests.ps1` | 76 |
| `extensions/drm-harness/test/mcp-ux-state-validation-definitions.test.ts` | 63 |
| `extensions/drm-harness/test/lib/validate/ux-state-core-vocabulary.test.ts` | 60 |
| `tests/scripts/claude-lib/ux-workflow/UxBlockedReason.Tests.ps1` | 59 |
| `extensions/drm-harness/resources/lib/ux-workflow/UxWorkflow.psm1` | 48 |
| `extensions/drm-harness/resources/claude-customizations/.claude/lib/ux-workflow/UxWorkflow.psm1` | 48 |
| `.claude/lib/ux-workflow/UxWorkflow.psm1` | 48 |
| `extensions/drm-harness/resources/lib/ux-workflow/UxBlockedReason.psm1` | 46 |
| `extensions/drm-harness/resources/claude-customizations/.claude/lib/ux-workflow/UxBlockedReason.psm1` | 46 |
| `.claude/lib/ux-workflow/UxBlockedReason.psm1` | 46 |
| `extensions/drm-harness/test/lib/validate/orchestration-artifacts-ux-dispatch.test.ts` | 31 |
| `extensions/drm-harness/resources/lib/ux-workflow/profiles/electron-react-sidecar.json` | 17 |
| `extensions/drm-harness/resources/claude-customizations/.claude/lib/ux-workflow/profiles/electron-react-sidecar.json` | 17 |
| `.claude/lib/ux-workflow/profiles/electron-react-sidecar.json` | 17 |
| `extensions/drm-harness/resources/lib/ux-workflow/profiles/web-react.json` | 12 |
| `extensions/drm-harness/resources/claude-customizations/.claude/lib/ux-workflow/profiles/web-react.json` | 12 |
| `.claude/lib/ux-workflow/profiles/web-react.json` | 12 |
| `extensions/drm-harness/jest.ux-workflow-coverage.json` | 6 |
| `tests/fixtures/ux_state/*.json` (51 files) | 67 at most |

## Deviations

1. Helper modules that the plan does not name: `.claude/lib/ux-workflow/UxCommon.psm1`, `tests/scripts/dev_tools/ux_state_test_support.py`, `tests/scripts/dev_tools/ux_state_rule_rows.py`, `extensions/drm-harness/test/lib/validate/ux-state-test-support.ts`, and `extensions/drm-harness/test/lib/validate/ux-state-rule-rows.ts`. They hold shared code, so that no file exceeds the size limit and no logic is duplicated.
2. The integration branch was merged into this branch during the final phase, because the first final loop failed in a test outside this feature (`evidence/other/final-loop-blocker.P3-T2.2027-01-01T06-33.md`). The loop was restarted at P3-T1 on the merged tree.
3. The Python Codex publisher with `--packs` does not publish `.codex/lib/ux-workflow/`. The gap existed before this feature and affects three other libraries (`evidence/other/codex-python-pack-mode-gap.2027-01-01T04-03.md`). It needs a separate issue; this run filed none.
4. Queue timeouts (exit 75, the suite did not start): 4 for Pester, 3 for pytest, 0 for Jest. Each was followed by the same command.

## Acceptance Criteria Pending Integration CI

- `spec.md`: the full toolchain loop on the integration branch after merge; the quality-checks and test workflows for the merge commit.
- `user-story.md`: the full toolchain and CI on `epic/ux-gated-workflow-integration` after the merge.
