# Remediation Inputs: CI baselines and concurrent phase gates (Issue #1334)

Timestamp: 2026-12-31T21-38
Review-Verdict: REMEDIATION_REQUIRED
Remediation-Path: light
Remediation-Mode: light
Issue: 1334
Base: main
Merge-Base: 9aec8aca0c049a696bccdf256633b5d6cb268453
Reviewed-Head: 3bf0d87799abab572c0cccf1bdce3fc0a7a1b04d
Source review artifacts:
- `.dev/active/1334-ci-baselines-and-concurrent-phase-gates/policy-audit.2026-12-31T21-38.md`
- `.dev/active/1334-ci-baselines-and-concurrent-phase-gates/code-review.2026-12-31T21-38.md`
- `.dev/active/1334-ci-baselines-and-concurrent-phase-gates/feature-audit.2026-12-31T21-38.md`

The path is light because there is one finding, it is autonomous and contained, and the fix restores the exit code that the spec already states. It touches one line of the branch's script, its three copies, and its test file. No earlier remediation cycle exists.

## Finding F1

Severity: Blocking
Remediability: autonomous
Remediability-Evidence: the script, its copies, and its tests are on this branch, and the failure reproduces locally without CI, an external party, or an owner decision.
Finding-Scope: contained

- Location: `.agents/skills/test-execution-policy/scripts/Invoke-PhaseGate.ps1`, default `ListResult` parameter of `Invoke-PhaseGate` (line 468).
- Observed: for an existing `artifacts/phase-gates` folder with no JSON file, `check` prints `PHASE_GATE_NOT_CLEAN:  names no phase` and exits 1. A `run` that exits 3 with no earlier result leaves exactly this state.
- Expected (`spec.md`, API table and Behavior B1): `check` exits 0 with no results, and a gate whose checkout cannot be prepared runs inline without blocking later steps.
- Cause: `(Get-ChildItem ...).Name` emits `$null` when no file matches, and `Invoke-PhaseGateCheck` reads it as a file name.
- Reproduction: dot-source the script and call `Invoke-PhaseGate` with a scratch `-ItemRoot`, a `-StartProcess` that returns 128 for `git clone`, and `run 1 <sha> --suite pester`. It exits 3 and leaves an empty folder; `check` with the same item root then exits 1.

Required result:

1. The default listing emits one name per file and nothing for an empty folder. The change was tried in review: `Get-ChildItem ... | ForEach-Object { $_.Name }` returns 0 names for the empty folder and 2 for the real one.
2. A file whose name holds no phase still blocks `check`.
3. New tests fail before the fix and pass after it: the default listing over an existing, empty folder (mock the file commands; create no temporary file), and `check` after an exit 3 with no earlier result through that default listing.
4. The four script copies are byte-identical, and the generator check reports no drift.
5. The script's line coverage stays at or above 85 percent, and no file exceeds 800 lines.

## Light Fix Tasks

- [x] [P0-T1] Fix finding F1 in `.agents/skills/test-execution-policy/scripts/Invoke-PhaseGate.ps1` (default `ListResult`), regenerate the `.claude` copy, refresh both bundle copies, add the two tests to `tests/scripts/claude-skills/test-execution-policy/Invoke-PhaseGate.Tests.ps1`, and run the task check with the generator check and the parity tests of the changed paths, recording the evidence.

## Do Not Do

- Do not make `check` ignore unreadable or wrongly named result files.
- Do not change the exit codes, the contract text, or any acceptance criterion.

## Notes Outside This Cycle

- Minor findings F2 to F5 and Info findings F6 to F8 are in the code review. They need no change before the pull request.
- AC-6 and AC-23 are verified at S9.
- The owner should receive the measurement in `evidence/other/concurrent-gate-measurement.2026-12-31T20-07.md`, because the gate was 6 seconds slower than its inline equivalent.
