Timestamp: 2026-12-31T21-31
Command: git -C <W> merge-base origin/main HEAD; git -C <W> diff --name-status <merge base>; git -C <W> diff --numstat <merge base>; git -C <W> status --porcelain; line, word, and section comparison of the four atomic-plan-contract copies against the merge base
EXIT_CODE: 0
Output Summary:

## Base

- Merge base of origin/main and HEAD: 9aec8aca0c049a696bccdf256633b5d6cb268453 (equal to origin/main after a fetch).
- The Phase 0 baselines describe the earlier merge base e263b616525934a2f9b958e7e3bde4051e751574. The branch merged origin/main at 9a57dfba2, which moved the base. Phase 0 was not rewritten. The CI baseline of the new base is read at S9.

## Scope

- 87 changed paths at 800b485e2 with a clean working tree; none deleted or renamed. Later commits change only evidence, the plan, and the spec check marks.
- Paths under `.github/workflows/`: none.
- No test, threshold, review step, or CI check is removed. No existing test title is removed.

| Changed test | Lines added, removed | Reason |
|---|---|---|
| tests/scripts/claude-skills/test-execution-policy/Invoke-PhaseGate.Tests.ps1 | 689, 0 | New: rules of the phase-gate script. The last commit to it adds two cases for default seam bodies that no earlier case ran. |
| tests/scripts/claude-runtime/ci-baseline-gate-wording.Tests.ps1 | 136, 0 | New: baseline and gate wording in every copy. |
| tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1 | 20, 0 | Adds CI-to-CI comparison for tier CURRENT: equal coverage passes, a lower file figure fails. |
| tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 | 1, 1 | The expected CURRENT baseline is `ci-merge-base`, the changed rule. |
| tests/scripts/claude-runtime/runtime-tier-ledger.Tests.ps1 | 54, 11 | RTL-BLOCK-ORDER reads the text left by the revert chain, so a later entry can record a change inside a 0016 region. RTL-BLOCK-ORDER-UNRECORDED-CHANGE proves that an unrecorded change still fails. |
| extensions/drm-harness/test/lib/push-down/push-down-shared-layer.test.ts | 1, 1 | The exception list has eight entries; the new one is Invoke-PhaseGate.ps1. |

## Contract budget

Limits: at most 2 net lines and 250 net words per copy.

| Copy of atomic-plan-contract/SKILL.md | Net lines | Net words | Preflight section byte-equal |
|---|---|---|---|
| .agents/skills | 0 | 247 | yes |
| .claude/skills | 0 | 247 | yes |
| extensions/drm-harness/resources/claude-customizations/.claude/skills | 0 | 247 | yes |
| extensions/drm-harness/resources/codex-and-agents-customizations/.agents/skills | 0 | 247 | yes |

The compared section is `## Preflight Validation (Planner ↔ Executor)` with its subsections.

## Coverage

| Language | Baseline (source, e263b616) | Post-change (local full run) | Changed production files | Drop judgment |
|---|---|---|---|---|
| PowerShell | lines 97.15 (CI) | lines 97.05 (52231 of 53819) | Invoke-PhaseGate.ps1 91.05 (new); TestCadenceTier.psm1 99.64, baseline 99.64 | Made at S9, CI against CI |
| Python | lines 98, branches 95.49 (CI) | lines 98.00, branches 95.50 | none | Made at S9, CI against CI |
| TypeScript | lines 97.73, branches 95.26 (local) | lines 97.73, branches 95.26 | push-down-shared-layer.ts lines 100, branches 100; baseline 100 and 100 | No drop |

- Thresholds: 85 percent lines and 75 percent branches; each figure above meets them. Pester measures no branch coverage.
- Six unchanged files read lower locally than in CI (five PowerShell, one Python). final-pester and final-pytest list them. The cause was not established; S9 compares CI figures and settles whether a drop exists.
