# Epic file inventory (issue #1330)

Timestamp: 2027-01-02T09-37
Head: 4dd6c88df
Supersedes: `epic-inventory.2027-01-02T09-12.md` ([P0-T3]). [P1-T3] created the second module `UxHandoffDocument.psm1`, so this file repeats the earlier one and adds the paths of that module to both expected lists.
Command: git status --porcelain
EXIT_CODE: 0
Status output: only the uncommitted files of [P1-T5] (the copies, the two manifests, and the parity test)
Command: git diff --name-status --no-renames 633d0cbb45a65eacdcf48aa5bffe05cdf7284954...4e067b323f3284ad7cd7f720ebba74cb9d900e29
EXIT_CODE: 0
Base refs: origin/main at 633d0cbb45a65eacdcf48aa5bffe05cdf7284954, origin/epic/ux-gated-workflow-integration at 4e067b323f3284ad7cd7f720ebba74cb9d900e29 (the merged tip; the command names the commits, so a later move of a ref does not change the result)
Output Summary: 194 rows: 167 paths that the epic added and 27 paths that this plan adds. 117 placements and 65 Codex-only paths.

`claude/` is `extensions/drm-harness/resources/claude-customizations/pack-manifests/`; `codex/` is `extensions/drm-harness/resources/codex-and-agents-customizations/pack-manifests/`. The epic added no `.github/` file, so the Copilot `core.json` is no target. A `virtual:` row is published at the named path and is listed in the Codex `core.json` under it.

## Inventory

| Path | Added by | Kind | Surface | Target manifests | Form |
| --- | --- | --- | --- | --- | --- |
| `.agents/skills/ux-approve/SKILL.md` | epic | skill | Codex and AGENTS | `codex/core.json`, `codex/shared.json` | source |
| `.agents/skills/ux-approve/references/standard.md` | epic | skill | Codex and AGENTS | `codex/shared.json` | source |
| `.agents/skills/ux-brief/SKILL.md` | epic | skill | Codex and AGENTS | `codex/core.json`, `codex/shared.json` | source |
| `.agents/skills/ux-brief/references/standard.md` | epic | skill | Codex and AGENTS | `codex/shared.json` | source |
| `.agents/skills/ux-design/SKILL.md` | epic | skill | Codex and AGENTS | `codex/core.json`, `codex/shared.json` | source |
| `.agents/skills/ux-design/references/standard.md` | epic | skill | Codex and AGENTS | `codex/shared.json` | source |
| `.agents/skills/ux-orchestrate/SKILL.md` | epic | skill | Codex and AGENTS | `codex/core.json`, `codex/shared.json` | source |
| `.agents/skills/ux-orchestrate/references/standard.md` | epic | skill | Codex and AGENTS | `codex/shared.json` | source |
| `.agents/skills/ux-review/SKILL.md` | epic | skill | Codex and AGENTS | `codex/core.json`, `codex/shared.json` | source |
| `.agents/skills/ux-review/references/standard.md` | epic | skill | Codex and AGENTS | `codex/shared.json` | source |
| `.claude/agents/ux-brief-facilitator.md` | epic | agent | Claude | `claude/core.json` | source |
| `.claude/agents/ux-designer.md` | epic | agent | Claude | `claude/core.json` | source |
| `.claude/agents/ux-reviewer.md` | epic | agent | Claude | `claude/core.json` | source |
| `.claude/hooks/enforce-orchestration-preimplementation-gate-ux-records.ps1` | epic | hook | Claude | `claude/core.json` | source |
| `.claude/hooks/enforce-ux-agent-write-scope.ps1` | epic | hook | Claude | `claude/core.json` | source |
| `.claude/hooks/enforce-ux-approve-typed-invocation.ps1` | epic | hook | Claude | `claude/core.json` | source |
| `.claude/hooks/enforce-ux-write-boundary.ps1` | epic | hook | Claude | `claude/core.json` | source |
| `.claude/hooks/record-ux-approval.ps1` | epic | hook | Claude | `claude/core.json` | source |
| `.claude/hooks/ux-write-boundary-command-scan.ps1` | epic | hook | Claude | `claude/core.json` | source |
| `.claude/hooks/ux-write-boundary-command-structure.ps1` | epic | hook | Claude | `claude/core.json` | source |
| `.claude/hooks/ux-write-boundary-command.ps1` | epic | hook | Claude | `claude/core.json` | source |
| `.claude/hooks/ux-write-boundary-policy.ps1` | epic | hook | Claude | `claude/core.json` | source |
| `.claude/lib/ux-approval/UxApprovalReceipt.psm1` | epic | library | Claude | `claude/core.json` | source |
| `.claude/lib/ux-approval/UxApprovalReceiptLookup.psm1` | epic | library | Claude | `claude/core.json` | source |
| `.claude/lib/ux-evidence/Invoke-UxEvidenceCapture.ps1` | epic | library | Claude | `claude/core.json` | source |
| `.claude/lib/ux-evidence/Invoke-UxPenpotAdapter.ps1` | epic | library | Claude | `claude/core.json` | source |
| `.claude/lib/ux-evidence/UxChromeResolution.psm1` | epic | library | Claude | `claude/core.json` | source |
| `.claude/lib/ux-evidence/UxEvidenceCapture.psm1` | epic | library | Claude | `claude/core.json` | source |
| `.claude/lib/ux-evidence/UxPenpotJournal.psm1` | epic | library | Claude | `claude/core.json` | source |
| `.claude/lib/ux-evidence/UxPenpotObservation.psm1` | epic | library | Claude | `claude/core.json` | source |
| `.claude/lib/ux-evidence/penpot-live-check-runbook.md` | epic | library | Claude | `claude/core.json` | source |
| `.claude/lib/ux-evidence/templates/ipc-mock-adapter.ts.template` | epic | library | Claude | `claude/core.json` | source |
| `.claude/lib/ux-evidence/templates/msw-handlers.ts.template` | epic | library | Claude | `claude/core.json` | source |
| `.claude/lib/ux-evidence/templates/preview-guidance.md` | epic | library | Claude | `claude/core.json` | source |
| `.claude/lib/ux-evidence/templates/sidecar-mock-adapter.ts.template` | epic | library | Claude | `claude/core.json` | source |
| `.claude/lib/ux-evidence/templates/storybook-story.tsx.template` | epic | library | Claude | `claude/core.json` | source |
| `.claude/lib/ux-workflow/UxApprovalRecord.psm1` | epic | library | Claude | `claude/core.json` | source |
| `.claude/lib/ux-workflow/UxApprovalRecordShape.psm1` | epic | library | Claude | `claude/core.json` | source |
| `.claude/lib/ux-workflow/UxBlockedReason.psm1` | epic | library | Claude | `claude/core.json` | source |
| `.claude/lib/ux-workflow/UxCommon.psm1` | epic | library | Claude | `claude/core.json` | source |
| `.claude/lib/ux-workflow/UxGateState.psm1` | epic | library | Claude | `claude/core.json` | source |
| `.claude/lib/ux-workflow/UxManifest.psm1` | epic | library | Claude | `claude/core.json` | source |
| `.claude/lib/ux-workflow/UxProfile.psm1` | epic | library | Claude | `claude/core.json` | source |
| `.claude/lib/ux-workflow/UxResumption.psm1` | epic | library | Claude | `claude/core.json` | source |
| `.claude/lib/ux-workflow/UxWorkflow.psm1` | epic | library | Claude | `claude/core.json` | source |
| `.claude/lib/ux-workflow/profiles/electron-react-sidecar.json` | epic | library | Claude | `claude/core.json` | source |
| `.claude/lib/ux-workflow/profiles/web-react.json` | epic | library | Claude | `claude/core.json` | source |
| `.claude/skills/ux-approve/SKILL.md` | epic | skill | Claude | `claude/core.json` | source |
| `.claude/skills/ux-brief/SKILL.md` | epic | skill | Claude | `claude/core.json` | source |
| `.claude/skills/ux-design/SKILL.md` | epic | skill | Claude | `claude/core.json` | source |
| `.claude/skills/ux-orchestrate/SKILL.md` | epic | skill | Claude | `claude/core.json` | source |
| `.claude/skills/ux-review/SKILL.md` | epic | skill | Claude | `claude/core.json` | source |
| `.codex/agents/ux-brief-facilitator-c1.toml` | epic | agent | Codex | `codex/core.json` | source |
| `.codex/agents/ux-brief-facilitator-c2.toml` | epic | agent | Codex | `codex/core.json` | source |
| `.codex/agents/ux-brief-facilitator-c3-elevated.toml` | epic | agent | Codex | `codex/core.json` | source |
| `.codex/agents/ux-brief-facilitator-c3.toml` | epic | agent | Codex | `codex/core.json` | source |
| `.codex/agents/ux-brief-facilitator-c4.toml` | epic | agent | Codex | `codex/core.json` | source |
| `.codex/agents/ux-brief-facilitator.toml` | epic | agent | Codex | `codex/core.json` | source |
| `.codex/agents/ux-designer-c1.toml` | epic | agent | Codex | `codex/core.json` | source |
| `.codex/agents/ux-designer-c2.toml` | epic | agent | Codex | `codex/core.json` | source |
| `.codex/agents/ux-designer-c3-elevated.toml` | epic | agent | Codex | `codex/core.json` | source |
| `.codex/agents/ux-designer-c3.toml` | epic | agent | Codex | `codex/core.json` | source |
| `.codex/agents/ux-designer-c4.toml` | epic | agent | Codex | `codex/core.json` | source |
| `.codex/agents/ux-designer.toml` | epic | agent | Codex | `codex/core.json` | source |
| `.codex/agents/ux-reviewer-c1.toml` | epic | agent | Codex | `codex/core.json` | source |
| `.codex/agents/ux-reviewer-c2.toml` | epic | agent | Codex | `codex/core.json` | source |
| `.codex/agents/ux-reviewer-c3-elevated.toml` | epic | agent | Codex | `codex/core.json` | source |
| `.codex/agents/ux-reviewer-c3.toml` | epic | agent | Codex | `codex/core.json` | source |
| `.codex/agents/ux-reviewer-c4.toml` | epic | agent | Codex | `codex/core.json` | source |
| `.codex/agents/ux-reviewer.toml` | epic | agent | Codex | `codex/core.json` | source |
| `.codex/hooks/enforce-orchestration-preimplementation-gate-ux-records.ps1` | epic | hook | Codex | `codex/core.json` | source |
| `.codex/hooks/enforce-ux-write-boundary.ps1` | epic | hook | Codex | `codex/core.json` | source |
| `.codex/hooks/record-ux-approval.ps1` | epic | hook | Codex | `codex/core.json` | source |
| `.codex/hooks/ux-write-boundary-command-scan.ps1` | epic | hook | Codex | `codex/core.json` | source |
| `.codex/hooks/ux-write-boundary-command-structure.ps1` | epic | hook | Codex | `codex/core.json` | source |
| `.codex/hooks/ux-write-boundary-command.ps1` | epic | hook | Codex | `codex/core.json` | source |
| `.codex/hooks/ux-write-boundary-policy.ps1` | epic | hook | Codex | `codex/core.json` | source |
| `extensions/drm-harness/resources/claude-customizations/.claude/agents/ux-brief-facilitator.md` | epic | agent | Claude | `claude/core.json` | bundle copy |
| `extensions/drm-harness/resources/claude-customizations/.claude/agents/ux-designer.md` | epic | agent | Claude | `claude/core.json` | bundle copy |
| `extensions/drm-harness/resources/claude-customizations/.claude/agents/ux-reviewer.md` | epic | agent | Claude | `claude/core.json` | bundle copy |
| `extensions/drm-harness/resources/claude-customizations/.claude/hooks/enforce-orchestration-preimplementation-gate-ux-records.ps1` | epic | hook | Claude | `claude/core.json` | bundle copy |
| `extensions/drm-harness/resources/claude-customizations/.claude/hooks/enforce-ux-agent-write-scope.ps1` | epic | hook | Claude | `claude/core.json` | bundle copy |
| `extensions/drm-harness/resources/claude-customizations/.claude/hooks/enforce-ux-approve-typed-invocation.ps1` | epic | hook | Claude | `claude/core.json` | bundle copy |
| `extensions/drm-harness/resources/claude-customizations/.claude/hooks/enforce-ux-write-boundary.ps1` | epic | hook | Claude | `claude/core.json` | bundle copy |
| `extensions/drm-harness/resources/claude-customizations/.claude/hooks/record-ux-approval.ps1` | epic | hook | Claude | `claude/core.json` | bundle copy |
| `extensions/drm-harness/resources/claude-customizations/.claude/hooks/ux-write-boundary-command-scan.ps1` | epic | hook | Claude | `claude/core.json` | bundle copy |
| `extensions/drm-harness/resources/claude-customizations/.claude/hooks/ux-write-boundary-command-structure.ps1` | epic | hook | Claude | `claude/core.json` | bundle copy |
| `extensions/drm-harness/resources/claude-customizations/.claude/hooks/ux-write-boundary-command.ps1` | epic | hook | Claude | `claude/core.json` | bundle copy |
| `extensions/drm-harness/resources/claude-customizations/.claude/hooks/ux-write-boundary-policy.ps1` | epic | hook | Claude | `claude/core.json` | bundle copy |
| `extensions/drm-harness/resources/claude-customizations/.claude/lib/ux-approval/UxApprovalReceipt.psm1` | epic | library | Claude | `claude/core.json` | bundle copy |
| `extensions/drm-harness/resources/claude-customizations/.claude/lib/ux-approval/UxApprovalReceiptLookup.psm1` | epic | library | Claude | `claude/core.json` | bundle copy |
| `extensions/drm-harness/resources/claude-customizations/.claude/lib/ux-evidence/Invoke-UxEvidenceCapture.ps1` | epic | library | Claude | `claude/core.json` | bundle copy |
| `extensions/drm-harness/resources/claude-customizations/.claude/lib/ux-evidence/Invoke-UxPenpotAdapter.ps1` | epic | library | Claude | `claude/core.json` | bundle copy |
| `extensions/drm-harness/resources/claude-customizations/.claude/lib/ux-evidence/UxChromeResolution.psm1` | epic | library | Claude | `claude/core.json` | bundle copy |
| `extensions/drm-harness/resources/claude-customizations/.claude/lib/ux-evidence/UxEvidenceCapture.psm1` | epic | library | Claude | `claude/core.json` | bundle copy |
| `extensions/drm-harness/resources/claude-customizations/.claude/lib/ux-evidence/UxPenpotJournal.psm1` | epic | library | Claude | `claude/core.json` | bundle copy |
| `extensions/drm-harness/resources/claude-customizations/.claude/lib/ux-evidence/UxPenpotObservation.psm1` | epic | library | Claude | `claude/core.json` | bundle copy |
| `extensions/drm-harness/resources/claude-customizations/.claude/lib/ux-evidence/penpot-live-check-runbook.md` | epic | library | Claude | `claude/core.json` | bundle copy |
| `extensions/drm-harness/resources/claude-customizations/.claude/lib/ux-evidence/templates/ipc-mock-adapter.ts.template` | epic | library | Claude | `claude/core.json` | bundle copy |
| `extensions/drm-harness/resources/claude-customizations/.claude/lib/ux-evidence/templates/msw-handlers.ts.template` | epic | library | Claude | `claude/core.json` | bundle copy |
| `extensions/drm-harness/resources/claude-customizations/.claude/lib/ux-evidence/templates/preview-guidance.md` | epic | library | Claude | `claude/core.json` | bundle copy |
| `extensions/drm-harness/resources/claude-customizations/.claude/lib/ux-evidence/templates/sidecar-mock-adapter.ts.template` | epic | library | Claude | `claude/core.json` | bundle copy |
| `extensions/drm-harness/resources/claude-customizations/.claude/lib/ux-evidence/templates/storybook-story.tsx.template` | epic | library | Claude | `claude/core.json` | bundle copy |
| `extensions/drm-harness/resources/claude-customizations/.claude/lib/ux-workflow/UxApprovalRecord.psm1` | epic | library | Claude | `claude/core.json` | bundle copy |
| `extensions/drm-harness/resources/claude-customizations/.claude/lib/ux-workflow/UxApprovalRecordShape.psm1` | epic | library | Claude | `claude/core.json` | bundle copy |
| `extensions/drm-harness/resources/claude-customizations/.claude/lib/ux-workflow/UxBlockedReason.psm1` | epic | library | Claude | `claude/core.json` | bundle copy |
| `extensions/drm-harness/resources/claude-customizations/.claude/lib/ux-workflow/UxCommon.psm1` | epic | library | Claude | `claude/core.json` | bundle copy |
| `extensions/drm-harness/resources/claude-customizations/.claude/lib/ux-workflow/UxGateState.psm1` | epic | library | Claude | `claude/core.json` | bundle copy |
| `extensions/drm-harness/resources/claude-customizations/.claude/lib/ux-workflow/UxManifest.psm1` | epic | library | Claude | `claude/core.json` | bundle copy |
| `extensions/drm-harness/resources/claude-customizations/.claude/lib/ux-workflow/UxProfile.psm1` | epic | library | Claude | `claude/core.json` | bundle copy |
| `extensions/drm-harness/resources/claude-customizations/.claude/lib/ux-workflow/UxResumption.psm1` | epic | library | Claude | `claude/core.json` | bundle copy |
| `extensions/drm-harness/resources/claude-customizations/.claude/lib/ux-workflow/UxWorkflow.psm1` | epic | library | Claude | `claude/core.json` | bundle copy |
| `extensions/drm-harness/resources/claude-customizations/.claude/lib/ux-workflow/profiles/electron-react-sidecar.json` | epic | library | Claude | `claude/core.json` | bundle copy |
| `extensions/drm-harness/resources/claude-customizations/.claude/lib/ux-workflow/profiles/web-react.json` | epic | library | Claude | `claude/core.json` | bundle copy |
| `extensions/drm-harness/resources/claude-customizations/.claude/skills/ux-approve/SKILL.md` | epic | skill | Claude | `claude/core.json` | bundle copy |
| `extensions/drm-harness/resources/claude-customizations/.claude/skills/ux-brief/SKILL.md` | epic | skill | Claude | `claude/core.json` | bundle copy |
| `extensions/drm-harness/resources/claude-customizations/.claude/skills/ux-design/SKILL.md` | epic | skill | Claude | `claude/core.json` | bundle copy |
| `extensions/drm-harness/resources/claude-customizations/.claude/skills/ux-orchestrate/SKILL.md` | epic | skill | Claude | `claude/core.json` | bundle copy |
| `extensions/drm-harness/resources/claude-customizations/.claude/skills/ux-review/SKILL.md` | epic | skill | Claude | `claude/core.json` | bundle copy |
| `extensions/drm-harness/resources/codex-and-agents-customizations/.agents/skills/ux-approve/SKILL.md` | epic | skill | Codex and AGENTS | `codex/core.json`, `codex/shared.json` | bundle copy |
| `extensions/drm-harness/resources/codex-and-agents-customizations/.agents/skills/ux-approve/references/standard.md` | epic | skill | Codex and AGENTS | `codex/shared.json` | bundle copy |
| `extensions/drm-harness/resources/codex-and-agents-customizations/.agents/skills/ux-brief/SKILL.md` | epic | skill | Codex and AGENTS | `codex/core.json`, `codex/shared.json` | bundle copy |
| `extensions/drm-harness/resources/codex-and-agents-customizations/.agents/skills/ux-brief/references/standard.md` | epic | skill | Codex and AGENTS | `codex/shared.json` | bundle copy |
| `extensions/drm-harness/resources/codex-and-agents-customizations/.agents/skills/ux-design/SKILL.md` | epic | skill | Codex and AGENTS | `codex/core.json`, `codex/shared.json` | bundle copy |
| `extensions/drm-harness/resources/codex-and-agents-customizations/.agents/skills/ux-design/references/standard.md` | epic | skill | Codex and AGENTS | `codex/shared.json` | bundle copy |
| `extensions/drm-harness/resources/codex-and-agents-customizations/.agents/skills/ux-orchestrate/SKILL.md` | epic | skill | Codex and AGENTS | `codex/core.json`, `codex/shared.json` | bundle copy |
| `extensions/drm-harness/resources/codex-and-agents-customizations/.agents/skills/ux-orchestrate/references/standard.md` | epic | skill | Codex and AGENTS | `codex/shared.json` | bundle copy |
| `extensions/drm-harness/resources/codex-and-agents-customizations/.agents/skills/ux-review/SKILL.md` | epic | skill | Codex and AGENTS | `codex/core.json`, `codex/shared.json` | bundle copy |
| `extensions/drm-harness/resources/codex-and-agents-customizations/.agents/skills/ux-review/references/standard.md` | epic | skill | Codex and AGENTS | `codex/shared.json` | bundle copy |
| `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/agents/ux-brief-facilitator-c1.toml` | epic | agent | Codex | `codex/core.json` | bundle copy |
| `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/agents/ux-brief-facilitator-c2.toml` | epic | agent | Codex | `codex/core.json` | bundle copy |
| `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/agents/ux-brief-facilitator-c3-elevated.toml` | epic | agent | Codex | `codex/core.json` | bundle copy |
| `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/agents/ux-brief-facilitator-c3.toml` | epic | agent | Codex | `codex/core.json` | bundle copy |
| `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/agents/ux-brief-facilitator-c4.toml` | epic | agent | Codex | `codex/core.json` | bundle copy |
| `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/agents/ux-brief-facilitator.toml` | epic | agent | Codex | `codex/core.json` | bundle copy |
| `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/agents/ux-designer-c1.toml` | epic | agent | Codex | `codex/core.json` | bundle copy |
| `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/agents/ux-designer-c2.toml` | epic | agent | Codex | `codex/core.json` | bundle copy |
| `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/agents/ux-designer-c3-elevated.toml` | epic | agent | Codex | `codex/core.json` | bundle copy |
| `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/agents/ux-designer-c3.toml` | epic | agent | Codex | `codex/core.json` | bundle copy |
| `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/agents/ux-designer-c4.toml` | epic | agent | Codex | `codex/core.json` | bundle copy |
| `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/agents/ux-designer.toml` | epic | agent | Codex | `codex/core.json` | bundle copy |
| `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/agents/ux-reviewer-c1.toml` | epic | agent | Codex | `codex/core.json` | bundle copy |
| `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/agents/ux-reviewer-c2.toml` | epic | agent | Codex | `codex/core.json` | bundle copy |
| `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/agents/ux-reviewer-c3-elevated.toml` | epic | agent | Codex | `codex/core.json` | bundle copy |
| `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/agents/ux-reviewer-c3.toml` | epic | agent | Codex | `codex/core.json` | bundle copy |
| `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/agents/ux-reviewer-c4.toml` | epic | agent | Codex | `codex/core.json` | bundle copy |
| `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/agents/ux-reviewer.toml` | epic | agent | Codex | `codex/core.json` | bundle copy |
| `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks/enforce-orchestration-preimplementation-gate-ux-records.ps1` | epic | hook | Codex | `codex/core.json` | bundle copy |
| `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks/enforce-ux-write-boundary.ps1` | epic | hook | Codex | `codex/core.json` | bundle copy |
| `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks/record-ux-approval.ps1` | epic | hook | Codex | `codex/core.json` | bundle copy |
| `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks/ux-write-boundary-command-scan.ps1` | epic | hook | Codex | `codex/core.json` | bundle copy |
| `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks/ux-write-boundary-command-structure.ps1` | epic | hook | Codex | `codex/core.json` | bundle copy |
| `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks/ux-write-boundary-command.ps1` | epic | hook | Codex | `codex/core.json` | bundle copy |
| `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks/ux-write-boundary-policy.ps1` | epic | hook | Codex | `codex/core.json` | bundle copy |
| `extensions/drm-harness/resources/lib/ux-approval/UxApprovalReceipt.psm1` | epic | library | Codex | `codex/core.json` | virtual: .codex/lib/ux-approval/UxApprovalReceipt.psm1 |
| `extensions/drm-harness/resources/lib/ux-approval/UxApprovalReceiptLookup.psm1` | epic | library | Codex | `codex/core.json` | virtual: .codex/lib/ux-approval/UxApprovalReceiptLookup.psm1 |
| `extensions/drm-harness/resources/lib/ux-workflow/UxApprovalRecord.psm1` | epic | library | Codex | `codex/core.json` | virtual: .codex/lib/ux-workflow/UxApprovalRecord.psm1 |
| `extensions/drm-harness/resources/lib/ux-workflow/UxApprovalRecordShape.psm1` | epic | library | Codex | `codex/core.json` | virtual: .codex/lib/ux-workflow/UxApprovalRecordShape.psm1 |
| `extensions/drm-harness/resources/lib/ux-workflow/UxBlockedReason.psm1` | epic | library | Codex | `codex/core.json` | virtual: .codex/lib/ux-workflow/UxBlockedReason.psm1 |
| `extensions/drm-harness/resources/lib/ux-workflow/UxCommon.psm1` | epic | library | Codex | `codex/core.json` | virtual: .codex/lib/ux-workflow/UxCommon.psm1 |
| `extensions/drm-harness/resources/lib/ux-workflow/UxGateState.psm1` | epic | library | Codex | `codex/core.json` | virtual: .codex/lib/ux-workflow/UxGateState.psm1 |
| `extensions/drm-harness/resources/lib/ux-workflow/UxManifest.psm1` | epic | library | Codex | `codex/core.json` | virtual: .codex/lib/ux-workflow/UxManifest.psm1 |
| `extensions/drm-harness/resources/lib/ux-workflow/UxProfile.psm1` | epic | library | Codex | `codex/core.json` | virtual: .codex/lib/ux-workflow/UxProfile.psm1 |
| `extensions/drm-harness/resources/lib/ux-workflow/UxResumption.psm1` | epic | library | Codex | `codex/core.json` | virtual: .codex/lib/ux-workflow/UxResumption.psm1 |
| `extensions/drm-harness/resources/lib/ux-workflow/UxWorkflow.psm1` | epic | library | Codex | `codex/core.json` | virtual: .codex/lib/ux-workflow/UxWorkflow.psm1 |
| `extensions/drm-harness/resources/lib/ux-workflow/profiles/electron-react-sidecar.json` | epic | library | Codex | `codex/core.json` | virtual: .codex/lib/ux-workflow/profiles/electron-react-sidecar.json |
| `extensions/drm-harness/resources/lib/ux-workflow/profiles/web-react.json` | epic | library | Codex | `codex/core.json` | virtual: .codex/lib/ux-workflow/profiles/web-react.json |
| `.agents/skills/ux-implementation-handoff/SKILL.md` | this plan | skill | Codex and AGENTS | `codex/core.json`, `codex/shared.json` | source |
| `.agents/skills/ux-implementation-handoff/references/standard.md` | this plan | skill | Codex and AGENTS | `codex/shared.json` | source |
| `.claude/lib/ux-workflow/Invoke-UxImplementationHandoff.ps1` | this plan | library | Claude | `claude/core.json` | source |
| `.claude/lib/ux-workflow/UxHandoffDocument.psm1` | this plan | library | Claude | `claude/core.json` | source |
| `.claude/lib/ux-workflow/UxImplementationHandoff.psm1` | this plan | library | Claude | `claude/core.json` | source |
| `.claude/skills/ux-implementation-handoff/SKILL.md` | this plan | skill | Claude | `claude/core.json` | source |
| `extensions/drm-harness/resources/claude-customizations/.claude/lib/ux-workflow/Invoke-UxImplementationHandoff.ps1` | this plan | library | Claude | `claude/core.json` | bundle copy |
| `extensions/drm-harness/resources/claude-customizations/.claude/lib/ux-workflow/UxHandoffDocument.psm1` | this plan | library | Claude | `claude/core.json` | bundle copy |
| `extensions/drm-harness/resources/claude-customizations/.claude/lib/ux-workflow/UxImplementationHandoff.psm1` | this plan | library | Claude | `claude/core.json` | bundle copy |
| `extensions/drm-harness/resources/claude-customizations/.claude/skills/ux-implementation-handoff/SKILL.md` | this plan | skill | Claude | `claude/core.json` | bundle copy |
| `extensions/drm-harness/resources/codex-and-agents-customizations/.agents/skills/ux-implementation-handoff/SKILL.md` | this plan | skill | Codex and AGENTS | `codex/core.json`, `codex/shared.json` | bundle copy |
| `extensions/drm-harness/resources/codex-and-agents-customizations/.agents/skills/ux-implementation-handoff/references/standard.md` | this plan | skill | Codex and AGENTS | `codex/shared.json` | bundle copy |
| `extensions/drm-harness/resources/lib/ux-evidence/Invoke-UxEvidenceCapture.ps1` | this plan | library | Codex | `codex/core.json` | virtual: .codex/lib/ux-evidence/Invoke-UxEvidenceCapture.ps1 |
| `extensions/drm-harness/resources/lib/ux-evidence/Invoke-UxPenpotAdapter.ps1` | this plan | library | Codex | `codex/core.json` | virtual: .codex/lib/ux-evidence/Invoke-UxPenpotAdapter.ps1 |
| `extensions/drm-harness/resources/lib/ux-evidence/UxChromeResolution.psm1` | this plan | library | Codex | `codex/core.json` | virtual: .codex/lib/ux-evidence/UxChromeResolution.psm1 |
| `extensions/drm-harness/resources/lib/ux-evidence/UxEvidenceCapture.psm1` | this plan | library | Codex | `codex/core.json` | virtual: .codex/lib/ux-evidence/UxEvidenceCapture.psm1 |
| `extensions/drm-harness/resources/lib/ux-evidence/UxPenpotJournal.psm1` | this plan | library | Codex | `codex/core.json` | virtual: .codex/lib/ux-evidence/UxPenpotJournal.psm1 |
| `extensions/drm-harness/resources/lib/ux-evidence/UxPenpotObservation.psm1` | this plan | library | Codex | `codex/core.json` | virtual: .codex/lib/ux-evidence/UxPenpotObservation.psm1 |
| `extensions/drm-harness/resources/lib/ux-evidence/penpot-live-check-runbook.md` | this plan | library | Codex | `codex/core.json` | virtual: .codex/lib/ux-evidence/penpot-live-check-runbook.md |
| `extensions/drm-harness/resources/lib/ux-evidence/templates/ipc-mock-adapter.ts.template` | this plan | library | Codex | `codex/core.json` | virtual: .codex/lib/ux-evidence/templates/ipc-mock-adapter.ts.template |
| `extensions/drm-harness/resources/lib/ux-evidence/templates/msw-handlers.ts.template` | this plan | library | Codex | `codex/core.json` | virtual: .codex/lib/ux-evidence/templates/msw-handlers.ts.template |
| `extensions/drm-harness/resources/lib/ux-evidence/templates/preview-guidance.md` | this plan | library | Codex | `codex/core.json` | virtual: .codex/lib/ux-evidence/templates/preview-guidance.md |
| `extensions/drm-harness/resources/lib/ux-evidence/templates/sidecar-mock-adapter.ts.template` | this plan | library | Codex | `codex/core.json` | virtual: .codex/lib/ux-evidence/templates/sidecar-mock-adapter.ts.template |
| `extensions/drm-harness/resources/lib/ux-evidence/templates/storybook-story.tsx.template` | this plan | library | Codex | `codex/core.json` | virtual: .codex/lib/ux-evidence/templates/storybook-story.tsx.template |
| `extensions/drm-harness/resources/lib/ux-workflow/Invoke-UxImplementationHandoff.ps1` | this plan | library | Codex | `codex/core.json` | virtual: .codex/lib/ux-workflow/Invoke-UxImplementationHandoff.ps1 |
| `extensions/drm-harness/resources/lib/ux-workflow/UxHandoffDocument.psm1` | this plan | library | Codex | `codex/core.json` | virtual: .codex/lib/ux-workflow/UxHandoffDocument.psm1 |
| `extensions/drm-harness/resources/lib/ux-workflow/UxImplementationHandoff.psm1` | this plan | library | Codex | `codex/core.json` | virtual: .codex/lib/ux-workflow/UxImplementationHandoff.psm1 |

## Placement expected list

Placement expected list: one line per target manifest and published path.

```text
claude/core.json: .claude/agents/ux-brief-facilitator.md
claude/core.json: .claude/agents/ux-designer.md
claude/core.json: .claude/agents/ux-reviewer.md
claude/core.json: .claude/hooks/enforce-orchestration-preimplementation-gate-ux-records.ps1
claude/core.json: .claude/hooks/enforce-ux-agent-write-scope.ps1
claude/core.json: .claude/hooks/enforce-ux-approve-typed-invocation.ps1
claude/core.json: .claude/hooks/enforce-ux-write-boundary.ps1
claude/core.json: .claude/hooks/record-ux-approval.ps1
claude/core.json: .claude/hooks/ux-write-boundary-command-scan.ps1
claude/core.json: .claude/hooks/ux-write-boundary-command-structure.ps1
claude/core.json: .claude/hooks/ux-write-boundary-command.ps1
claude/core.json: .claude/hooks/ux-write-boundary-policy.ps1
claude/core.json: .claude/lib/ux-approval/UxApprovalReceipt.psm1
claude/core.json: .claude/lib/ux-approval/UxApprovalReceiptLookup.psm1
claude/core.json: .claude/lib/ux-evidence/Invoke-UxEvidenceCapture.ps1
claude/core.json: .claude/lib/ux-evidence/Invoke-UxPenpotAdapter.ps1
claude/core.json: .claude/lib/ux-evidence/UxChromeResolution.psm1
claude/core.json: .claude/lib/ux-evidence/UxEvidenceCapture.psm1
claude/core.json: .claude/lib/ux-evidence/UxPenpotJournal.psm1
claude/core.json: .claude/lib/ux-evidence/UxPenpotObservation.psm1
claude/core.json: .claude/lib/ux-evidence/penpot-live-check-runbook.md
claude/core.json: .claude/lib/ux-evidence/templates/ipc-mock-adapter.ts.template
claude/core.json: .claude/lib/ux-evidence/templates/msw-handlers.ts.template
claude/core.json: .claude/lib/ux-evidence/templates/preview-guidance.md
claude/core.json: .claude/lib/ux-evidence/templates/sidecar-mock-adapter.ts.template
claude/core.json: .claude/lib/ux-evidence/templates/storybook-story.tsx.template
claude/core.json: .claude/lib/ux-workflow/Invoke-UxImplementationHandoff.ps1
claude/core.json: .claude/lib/ux-workflow/UxApprovalRecord.psm1
claude/core.json: .claude/lib/ux-workflow/UxApprovalRecordShape.psm1
claude/core.json: .claude/lib/ux-workflow/UxBlockedReason.psm1
claude/core.json: .claude/lib/ux-workflow/UxCommon.psm1
claude/core.json: .claude/lib/ux-workflow/UxGateState.psm1
claude/core.json: .claude/lib/ux-workflow/UxHandoffDocument.psm1
claude/core.json: .claude/lib/ux-workflow/UxImplementationHandoff.psm1
claude/core.json: .claude/lib/ux-workflow/UxManifest.psm1
claude/core.json: .claude/lib/ux-workflow/UxProfile.psm1
claude/core.json: .claude/lib/ux-workflow/UxResumption.psm1
claude/core.json: .claude/lib/ux-workflow/UxWorkflow.psm1
claude/core.json: .claude/lib/ux-workflow/profiles/electron-react-sidecar.json
claude/core.json: .claude/lib/ux-workflow/profiles/web-react.json
claude/core.json: .claude/skills/ux-approve/SKILL.md
claude/core.json: .claude/skills/ux-brief/SKILL.md
claude/core.json: .claude/skills/ux-design/SKILL.md
claude/core.json: .claude/skills/ux-implementation-handoff/SKILL.md
claude/core.json: .claude/skills/ux-orchestrate/SKILL.md
claude/core.json: .claude/skills/ux-review/SKILL.md
codex/core.json: .agents/skills/ux-approve/SKILL.md
codex/core.json: .agents/skills/ux-brief/SKILL.md
codex/core.json: .agents/skills/ux-design/SKILL.md
codex/core.json: .agents/skills/ux-implementation-handoff/SKILL.md
codex/core.json: .agents/skills/ux-orchestrate/SKILL.md
codex/core.json: .agents/skills/ux-review/SKILL.md
codex/core.json: .codex/agents/ux-brief-facilitator-c1.toml
codex/core.json: .codex/agents/ux-brief-facilitator-c2.toml
codex/core.json: .codex/agents/ux-brief-facilitator-c3-elevated.toml
codex/core.json: .codex/agents/ux-brief-facilitator-c3.toml
codex/core.json: .codex/agents/ux-brief-facilitator-c4.toml
codex/core.json: .codex/agents/ux-brief-facilitator.toml
codex/core.json: .codex/agents/ux-designer-c1.toml
codex/core.json: .codex/agents/ux-designer-c2.toml
codex/core.json: .codex/agents/ux-designer-c3-elevated.toml
codex/core.json: .codex/agents/ux-designer-c3.toml
codex/core.json: .codex/agents/ux-designer-c4.toml
codex/core.json: .codex/agents/ux-designer.toml
codex/core.json: .codex/agents/ux-reviewer-c1.toml
codex/core.json: .codex/agents/ux-reviewer-c2.toml
codex/core.json: .codex/agents/ux-reviewer-c3-elevated.toml
codex/core.json: .codex/agents/ux-reviewer-c3.toml
codex/core.json: .codex/agents/ux-reviewer-c4.toml
codex/core.json: .codex/agents/ux-reviewer.toml
codex/core.json: .codex/hooks/enforce-orchestration-preimplementation-gate-ux-records.ps1
codex/core.json: .codex/hooks/enforce-ux-write-boundary.ps1
codex/core.json: .codex/hooks/record-ux-approval.ps1
codex/core.json: .codex/hooks/ux-write-boundary-command-scan.ps1
codex/core.json: .codex/hooks/ux-write-boundary-command-structure.ps1
codex/core.json: .codex/hooks/ux-write-boundary-command.ps1
codex/core.json: .codex/hooks/ux-write-boundary-policy.ps1
codex/core.json: .codex/lib/ux-approval/UxApprovalReceipt.psm1
codex/core.json: .codex/lib/ux-approval/UxApprovalReceiptLookup.psm1
codex/core.json: .codex/lib/ux-evidence/Invoke-UxEvidenceCapture.ps1
codex/core.json: .codex/lib/ux-evidence/Invoke-UxPenpotAdapter.ps1
codex/core.json: .codex/lib/ux-evidence/UxChromeResolution.psm1
codex/core.json: .codex/lib/ux-evidence/UxEvidenceCapture.psm1
codex/core.json: .codex/lib/ux-evidence/UxPenpotJournal.psm1
codex/core.json: .codex/lib/ux-evidence/UxPenpotObservation.psm1
codex/core.json: .codex/lib/ux-evidence/penpot-live-check-runbook.md
codex/core.json: .codex/lib/ux-evidence/templates/ipc-mock-adapter.ts.template
codex/core.json: .codex/lib/ux-evidence/templates/msw-handlers.ts.template
codex/core.json: .codex/lib/ux-evidence/templates/preview-guidance.md
codex/core.json: .codex/lib/ux-evidence/templates/sidecar-mock-adapter.ts.template
codex/core.json: .codex/lib/ux-evidence/templates/storybook-story.tsx.template
codex/core.json: .codex/lib/ux-workflow/Invoke-UxImplementationHandoff.ps1
codex/core.json: .codex/lib/ux-workflow/UxApprovalRecord.psm1
codex/core.json: .codex/lib/ux-workflow/UxApprovalRecordShape.psm1
codex/core.json: .codex/lib/ux-workflow/UxBlockedReason.psm1
codex/core.json: .codex/lib/ux-workflow/UxCommon.psm1
codex/core.json: .codex/lib/ux-workflow/UxGateState.psm1
codex/core.json: .codex/lib/ux-workflow/UxHandoffDocument.psm1
codex/core.json: .codex/lib/ux-workflow/UxImplementationHandoff.psm1
codex/core.json: .codex/lib/ux-workflow/UxManifest.psm1
codex/core.json: .codex/lib/ux-workflow/UxProfile.psm1
codex/core.json: .codex/lib/ux-workflow/UxResumption.psm1
codex/core.json: .codex/lib/ux-workflow/UxWorkflow.psm1
codex/core.json: .codex/lib/ux-workflow/profiles/electron-react-sidecar.json
codex/core.json: .codex/lib/ux-workflow/profiles/web-react.json
codex/shared.json: .agents/skills/ux-approve/SKILL.md
codex/shared.json: .agents/skills/ux-approve/references/standard.md
codex/shared.json: .agents/skills/ux-brief/SKILL.md
codex/shared.json: .agents/skills/ux-brief/references/standard.md
codex/shared.json: .agents/skills/ux-design/SKILL.md
codex/shared.json: .agents/skills/ux-design/references/standard.md
codex/shared.json: .agents/skills/ux-implementation-handoff/SKILL.md
codex/shared.json: .agents/skills/ux-implementation-handoff/references/standard.md
codex/shared.json: .agents/skills/ux-orchestrate/SKILL.md
codex/shared.json: .agents/skills/ux-orchestrate/references/standard.md
codex/shared.json: .agents/skills/ux-review/SKILL.md
codex/shared.json: .agents/skills/ux-review/references/standard.md
```

## Codex-only expected list

Codex-only expected list: one published path per line.

```text
.agents/skills/ux-approve/SKILL.md
.agents/skills/ux-approve/references/standard.md
.agents/skills/ux-brief/SKILL.md
.agents/skills/ux-brief/references/standard.md
.agents/skills/ux-design/SKILL.md
.agents/skills/ux-design/references/standard.md
.agents/skills/ux-implementation-handoff/SKILL.md
.agents/skills/ux-implementation-handoff/references/standard.md
.agents/skills/ux-orchestrate/SKILL.md
.agents/skills/ux-orchestrate/references/standard.md
.agents/skills/ux-review/SKILL.md
.agents/skills/ux-review/references/standard.md
.codex/agents/ux-brief-facilitator-c1.toml
.codex/agents/ux-brief-facilitator-c2.toml
.codex/agents/ux-brief-facilitator-c3-elevated.toml
.codex/agents/ux-brief-facilitator-c3.toml
.codex/agents/ux-brief-facilitator-c4.toml
.codex/agents/ux-brief-facilitator.toml
.codex/agents/ux-designer-c1.toml
.codex/agents/ux-designer-c2.toml
.codex/agents/ux-designer-c3-elevated.toml
.codex/agents/ux-designer-c3.toml
.codex/agents/ux-designer-c4.toml
.codex/agents/ux-designer.toml
.codex/agents/ux-reviewer-c1.toml
.codex/agents/ux-reviewer-c2.toml
.codex/agents/ux-reviewer-c3-elevated.toml
.codex/agents/ux-reviewer-c3.toml
.codex/agents/ux-reviewer-c4.toml
.codex/agents/ux-reviewer.toml
.codex/hooks/enforce-orchestration-preimplementation-gate-ux-records.ps1
.codex/hooks/enforce-ux-write-boundary.ps1
.codex/hooks/record-ux-approval.ps1
.codex/hooks/ux-write-boundary-command-scan.ps1
.codex/hooks/ux-write-boundary-command-structure.ps1
.codex/hooks/ux-write-boundary-command.ps1
.codex/hooks/ux-write-boundary-policy.ps1
.codex/lib/ux-approval/UxApprovalReceipt.psm1
.codex/lib/ux-approval/UxApprovalReceiptLookup.psm1
.codex/lib/ux-evidence/Invoke-UxEvidenceCapture.ps1
.codex/lib/ux-evidence/Invoke-UxPenpotAdapter.ps1
.codex/lib/ux-evidence/UxChromeResolution.psm1
.codex/lib/ux-evidence/UxEvidenceCapture.psm1
.codex/lib/ux-evidence/UxPenpotJournal.psm1
.codex/lib/ux-evidence/UxPenpotObservation.psm1
.codex/lib/ux-evidence/penpot-live-check-runbook.md
.codex/lib/ux-evidence/templates/ipc-mock-adapter.ts.template
.codex/lib/ux-evidence/templates/msw-handlers.ts.template
.codex/lib/ux-evidence/templates/preview-guidance.md
.codex/lib/ux-evidence/templates/sidecar-mock-adapter.ts.template
.codex/lib/ux-evidence/templates/storybook-story.tsx.template
.codex/lib/ux-workflow/Invoke-UxImplementationHandoff.ps1
.codex/lib/ux-workflow/UxApprovalRecord.psm1
.codex/lib/ux-workflow/UxApprovalRecordShape.psm1
.codex/lib/ux-workflow/UxBlockedReason.psm1
.codex/lib/ux-workflow/UxCommon.psm1
.codex/lib/ux-workflow/UxGateState.psm1
.codex/lib/ux-workflow/UxHandoffDocument.psm1
.codex/lib/ux-workflow/UxImplementationHandoff.psm1
.codex/lib/ux-workflow/UxManifest.psm1
.codex/lib/ux-workflow/UxProfile.psm1
.codex/lib/ux-workflow/UxResumption.psm1
.codex/lib/ux-workflow/UxWorkflow.psm1
.codex/lib/ux-workflow/profiles/electron-react-sidecar.json
.codex/lib/ux-workflow/profiles/web-react.json
```
