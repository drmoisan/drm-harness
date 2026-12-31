# 0018: CI baselines and concurrent phase gates

## Summary

reduction: 0018
Date: 2026-12-31
Issue: #1334
Merge commit: pending (PR #1334)

Records two reductions of local waiting time in an orchestrated item:

- R1: for a suite at the CURRENT cadence, the local `Phase 0 baseline` test-suite run is replaced by the CI run on the merge base of `origin/main` and `HEAD` when that run is usable. The strict no-drop comparison of such a suite moves from the local final gate to S9, which compares CI with CI. The local final gate still requires zero failing tests, the thresholds, and tests for new behavior.
- R2: the unit stage of an eligible phase gate runs on a fixed commit in a separate checkout through `Invoke-PhaseGate.ps1`, while the next phase proceeds. The gate still runs the same selection and still blocks later gates, the pre-review commit, and the pull request.

## Reason and Evidence

In the #1294 run on 2026-12-31, the Phase 0 baseline and the first phase gate used about 40 of 75 working minutes, mostly repeating test runs already done. This is one sample. The owner approved both changes.

- Measured on one machine: a local baseline took 520 s for pester and 127 s for pytest, and the CI baseline read took 4 s and 6 s.
- CI runs Pester on Windows. On an unchanged base, 5 of 520 files had lower local coverage than CI, so a local comparison with CI figures would report false drops. A comparison of CI with CI gave no finding for pester and pytest on six recent CI runs. A Pester coverage drop visible only on Linux is no longer compared with a baseline; the thresholds still apply to it locally.
- The research estimates a saving of at most about 11 minutes per item from R2 and about 10.5 minutes from R1, from one sample each.

## Files Changed

Every path the item changes outside its feature folder. Each path carries one kind marker: `source`, `generated`, or `bundle copy`; a path this item creates is also marked `created`.

- `.agents/skills/test-execution-policy/scripts/Invoke-PhaseGate.ps1`, source (created)
- `.agents/skills/test-execution-policy/scripts/TestCadenceTier.psm1`, source
- `.claude/skills/test-execution-policy/scripts/Invoke-PhaseGate.ps1`, generated (created)
- `.claude/skills/test-execution-policy/scripts/TestCadenceTier.psm1`, generated
- `.dev/engineering/process-reductions/0018-ci-baselines-and-concurrent-phase-gates.md`, source (created)
- `.dev/engineering/process-reductions/README.md`, source
- `.dev/potential/promoted/2026-12-31-ci-baselines-and-concurrent-phase-gates.md`, source (created)
- `extensions/drm-harness/resources/claude-customizations/.claude/skills/test-execution-policy/scripts/Invoke-PhaseGate.ps1`, bundle copy (created)
- `extensions/drm-harness/resources/claude-customizations/.claude/skills/test-execution-policy/scripts/TestCadenceTier.psm1`, bundle copy
- `extensions/drm-harness/resources/claude-customizations/pack-manifests/core.json`, source
- `extensions/drm-harness/resources/codex-and-agents-customizations/.agents/skills/test-execution-policy/scripts/Invoke-PhaseGate.ps1`, bundle copy (created)
- `extensions/drm-harness/resources/codex-and-agents-customizations/.agents/skills/test-execution-policy/scripts/TestCadenceTier.psm1`, bundle copy
- `extensions/drm-harness/resources/codex-and-agents-customizations/pack-manifests/core.json`, source
- `extensions/drm-harness/src/lib/push-down/push-down-shared-layer.ts`, source
- `extensions/drm-harness/test/lib/push-down/push-down-shared-layer.test.ts`, source
- `tests/scripts/claude-runtime/runtime-tier-ledger.Tests.ps1`, source
- `tests/scripts/claude-skills/test-execution-policy/Invoke-PhaseGate.Tests.ps1`, source (created)
- `tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1`, source
- `tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1`, source

## Prior Text

### Revert Block: .agents/skills/test-execution-policy/scripts/TestCadenceTier.psm1

````Current
        'CURRENT' = @('ci-merge-base', 'local-full')
````

````Prior
        'CURRENT' = @('local-full', 'local-full')
````

### Revert Block: extensions/drm-harness/resources/claude-customizations/pack-manifests/core.json

````Current
    ".claude/skills/test-execution-policy/scripts/Invoke-PhaseGate.ps1",
````

````Prior
````

### Revert Block: extensions/drm-harness/resources/codex-and-agents-customizations/pack-manifests/core.json

````Current
    ".agents/skills/test-execution-policy/scripts/Invoke-PhaseGate.ps1",
````

````Prior
````

### Revert Block: extensions/drm-harness/src/lib/push-down/push-down-shared-layer.ts

````Current
    Object.freeze({
      path: ".agents/skills/test-execution-policy/scripts/Invoke-PhaseGate.ps1",
      layer: "codex",
      reason:
        "dot-sources the sibling Invoke-TestSuite.ps1 and helpers from .claude/hooks or .codex/hooks, none of which is in the shared set",
    }),
````

````Prior
````

### Revert Block: extensions/drm-harness/test/lib/push-down/push-down-shared-layer.test.ts

````Current
    expect(SHARED_LAYER_ECOSYSTEM_EXCEPTIONS).toHaveLength(8);
````

````Prior
    expect(SHARED_LAYER_ECOSYSTEM_EXCEPTIONS).toHaveLength(7);
````

### Revert Block: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1

````Current
    $script:CadenceRow = @{ CURRENT = @('ci-merge-base', 'local-full'); T4 = @('ci-merge-base', 'local-full-scoped-restart'); T6 = @('ci-merge-base', 'local-selection-ci-gate') }
````

````Prior
    $script:CadenceRow = @{ CURRENT = @('local-full', 'local-full'); T4 = @('ci-merge-base', 'local-full-scoped-restart'); T6 = @('ci-merge-base', 'local-selection-ci-gate') }
````

## Revert Steps

1. Apply the blocks: replace each `Current` fence with its `Prior` fence in the named file. Then delete each file marked `created` in `## Files Changed`, and remove the 0018 row from `README.md`.
2. Re-copy mirrors and bundles: run `scripts/harness-generation/Invoke-HarnessGeneration.ps1` (write), then copy each source and generated file in `## Files Changed` to its bundle copy.
3. Regenerate Codex variants: run `scripts/dev_tools/generate_codex_agent_variants.py` in module form, then `Invoke-HarnessGeneration.ps1 -Check` and the Codex generator `--check`, each reporting no drift.
4. Restore pinned hashes: not applicable, because no pinned hash covers a file this entry changes.
5. Restore contract-test literals: the blocks restore the exception count of `push-down-shared-layer.test.ts` and the other edited tests; the created tests are deleted in step 1. The chain-based `RTL-BLOCK-ORDER` check and `ITC-COMPARE-CURRENT-CI-BASELINE` stay valid after the revert, so they carry no block.
6. Run the contract tests: run `tests/scripts/harness-generation/HarnessGeneration.RepoGate.Tests.ps1`, the wording tests under `tests/scripts/claude-runtime/`, the ledger tests under `tests/scripts/dev-tools/`, the push-down resource contract and pack-manifest tests, and the three push-down Jest files that read the exception list.

## Revert Signals

- A coverage drop reaches main after a passing S9.
- S9 comparisons fail repeatedly because main advanced.
- Most items fall back to a local baseline.
- Failed or timed-out concurrent gates cost more time than the overlap saves.
