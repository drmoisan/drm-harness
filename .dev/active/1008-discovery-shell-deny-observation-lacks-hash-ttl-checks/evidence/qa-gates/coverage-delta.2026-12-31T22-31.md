# P3-T4 coverage delta, scope, and size (issue #1008)

Timestamp: 2026-12-31T22-31
Command: python3 SCRATCH/issue-1008-junit.py cov; git diff --name-status origin/main...HEAD; git status --porcelain
EXIT_CODE: 0
Output Summary: no new failing test, no coverage drop, `MODULE` line coverage 99.51% (threshold 85%), `MODULE` 517 lines (limit 700), and the scope holds only the five scoped files and paths under the feature folder.

## Coverage and test comparison

Baseline: `evidence/baseline/pester-baseline.2026-12-31T21-18.md`. Post-change: `evidence/qa-gates/pester-final.2026-12-31T22-26.md`.

| Measure | Baseline | Post-change | Change |
|---|---|---|---|
| Tests | 34484 | 34505 | +21 (the new cases) |
| Passed | 34466 | 34487 | +21 |
| Failed | 0 | 0 | 0, no new failing test |
| Skipped | 18 | 18 | 0 |
| Repository line coverage | 52059 of 53629, 97.0725% | 52069 of 53639, 97.0730% | +0.0005 points |
| `MODULE` line coverage | 193 of 194, 99.4845% | 203 of 204, 99.5098% | +0.0253 points |
| Changed executable lines of `MODULE` | n/a | all covered | 100% |

PowerShell has no branch-coverage gate, because Pester does not measure branch coverage. The mirrors are not in the coverage population. Their bytes equal the measured module.

## Size

| File | Lines | Limit |
|---|---|---|
| `.claude/lib/discovery-validation/DiscoveryCapability.psm1` | 517 | 700 |
| `tests/scripts/claude-lib/discovery-validation/DiscoveryGate.TestSupport.ps1` | 289 | 500 guidance |
| `tests/scripts/claude-lib/discovery-validation/DiscoveryCapability.Tests.ps1` | 460 | 500 guidance |

## Scope

The diff names against the merge base of `origin/main` and `HEAD`, read after a fetch of `origin/main`, are:

- `.claude/lib/discovery-validation/DiscoveryCapability.psm1` (M)
- `extensions/drm-harness/resources/claude-customizations/.claude/lib/discovery-validation/DiscoveryCapability.psm1` (M)
- `extensions/drm-harness/resources/lib/discovery-validation/DiscoveryCapability.psm1` (M)
- `tests/scripts/claude-lib/discovery-validation/DiscoveryCapability.Tests.ps1` (M)
- `tests/scripts/claude-lib/discovery-validation/DiscoveryGate.TestSupport.ps1` (M)
- `.dev/active/1008-discovery-shell-deny-observation-lacks-hash-ttl-checks/**` (A): `issue.md`, `spec.md`, the plan, the research note, and evidence files

`git status --porcelain` listed only paths under the feature folder. No writer, schema, Python, TypeScript, or manifest file changed.
