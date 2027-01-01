# Contradiction Read, Phase 1

Timestamp: 2027-01-01T02-48
Command: pwsh -NoProfile -File scripts/harness-generation/Invoke-HarnessGeneration.ps1 -Check; poetry run python -m scripts.dev_tools.generate_codex_agent_variants --check
EXIT_CODE: 0
Output Summary: both checks report no drift; one contradiction was corrected in both contract sources; each contract source equals its bundle copy.

## Files Read

- In full: `.claude/skills/atomic-plan-contract/SKILL.md`; `.claude/skills/orchestrate/SKILL.md`; `.agents/skills/orchestrate/SKILL.md`; `scripts/harness-generation/sources/agents/atomic-executor.md`; `.agents/skills/atomic-executor/SKILL.md`; `.claude/skills/test-execution-policy/SKILL.md`; `.dev/engineering/process-reductions/README.md`.
- `.agents/skills/atomic-plan-contract/SKILL.md`: read as its complete difference from the `.claude` copy, which was read in full.
- Cadence text only: the `general-code-change` and `general-unit-test` rule sources. The second has no cadence text.
- `extensions/drm-harness/jest.config.cjs`: the two added threshold entries. Both are present and name different files.
- The other files that both sides changed are generated agents and bundle copies. The generator checks and the push-down copies cover them.

## Comparisons

| Comparison | Result |
|---|---|
| Preflight and inventory rules (#1332) with the rest of the contract, both executor texts, and both `orchestrate` skills | Consistent. A missing test that an existing task can own is a trivial defect everywhere, and only substantive defects return to the planner. |
| Inventory completion check (#1332) with concurrent phase gates (#1334) | Consistent. The check runs before completion, and the concurrent gate closes before the final QA loop. |
| `ci-merge-base` baselines (#1334) with the executor source and the Claude `orchestrate` coverage gate | Consistent. |
| `ci-merge-base` baselines (#1334) with the other sections of both contracts | Contradiction, corrected. See below. |
| Exit 75 text of the contract with the admission rule (#1339) | Consistent, with one remark. See below. |

## Corrected Contradiction

- Statement 1, `## Phase 0 Requirements` (#1334): "`ci-merge-base` evidence is the baseline" and "the final gate judges a drop only against a local baseline".
- Statement 2, older text of the same contracts:
  - `## Short-Path Minimal Plan Contract`: "one `Phase 0 baseline` run of its test gate (one `Invoke-PoshQCParallelTest`, one `pytest -n auto` with coverage, one Jest coverage run)".
  - `## Coverage Evidence Contract (Mandatory when policy requires coverage)`: "the `Phase 0 baseline` run and the final gate run, each one run of the language's parallel gate".
  - `## Test Cadence (Mandatory)`: "At the CURRENT and T4 cadences the final QA loop in the next section remains a full run with coverage compared with the `Phase 0 baseline`".
- At the CURRENT cadence nothing said which statement applies, because the precedence rule of `### Runtime Tiers` covers only T4 and T6.
- Resolution: one paragraph after the #1334 paragraph in both contract sources says that the #1334 paragraph governs the older wording, and that `### Runtime Tiers` takes precedence at T4 and T6. No rule of either side was removed. Both sources were copied to their bundles.

## Remarks Without an Edit

- `test-execution-policy` says "the gate is re-run after the holder finishes" and also "re-run the same command within 60 seconds of an exit 75 to keep its place". The second states how to keep a reservation and does not forbid a later re-run, so the two can both be followed. The file is outside this branch's diff.
- `scripts/harness-generation/sources/agents/feature-review.md` flags a coverage regression from the `Phase 0 baseline` as FAIL. `feature-review-workflow` says that with a `ci-merge-base` baseline "a local figure below the CI figure is not a finding". Only one side changed each file, so both are outside this read. The workflow sentence is the more specific one.
