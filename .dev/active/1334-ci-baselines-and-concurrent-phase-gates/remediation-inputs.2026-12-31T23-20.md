# Remediation Inputs: CI coverage gate (Issue #1334)

Timestamp: 2026-12-31T23-20
Review-Verdict: REMEDIATION_REQUIRED
Remediation-Mode: proportionate
Issue: 1334
Base: main
Head: b4d13fe62ec52e3788f38182a6f365351f9460d3
Source: S9 runtime-tier coverage gate, `Invoke-TestCadence.ps1 compare -HeadRunId 53050181071`, exit 1 (`evidence/qa-gates/ci-coverage-gate.pester.2026-12-31T23-20.md`)
Failing run: https://github.com/drmoisan/drm-harness/actions/runs/53050181071 (every CI check passed; the comparison failed)

## Finding F10

Severity: Blocking
Remediability: autonomous
Remediability-Evidence: the uncovered lines are in a script this branch adds.

- Location: `.agents/skills/test-execution-policy/scripts/Invoke-PhaseGate.ps1`.
- Observed: `COMPARE_REPO_COVERAGE_DROP`. Repo-wide Pester line coverage in CI is 97.13 percent; the baseline of merge base 9aec8aca0 is 97.15 percent. No existing file dropped.
- Cause: CI counts 1528 missed lines on the base and 1545 on the head. The 17 additional lines are exactly the uncovered lines of the new script (173 of 190 covered, 91.05 percent).
- Uncovered: the default process runner (start information, environment changes, start, output reading, wait, kill at the limit, result, dispose); the default `WriteText`, `RemovePath`, `GetLockDirectory`, `Clock`, and `Sleep` seams of `Invoke-PhaseGate`; and the final `exit` line.
- Advanced main: `origin/main` moved after the recorded merge base, and it is merged before this cycle. The cause is in this branch, so the drop is treated as a finding without waiting for another CI run.

## Required result

1. The default process runner is testable without starting a process: the start of the process goes through an injectable seam, and tests with a fake process cover the environment changes (set and removed), captured and inherited output, the normal end, the kill at the limit, and disposal.
2. The default seams are exercised with mocked commands. No test starts a real process, sleeps, or creates a temporary file.
3. At most 3 lines of the script stay uncovered, and each is named with its reason. No file is excluded from measurement.
4. The behavior, exit codes, process allow-list, and command words of the script do not change.
5. The new tests go in a new test file, because `Invoke-PhaseGate.Tests.ps1` is at 748 lines.
6. The four script copies are byte-identical and the generators report no drift.
7. At S9 `compare` exits 0 for pester and pytest against the baseline of the current merge base.

## Do Not Do

- Do not change a threshold, the comparison rule, its rounding, or a baseline file.
- Do not add tests that only execute lines without asserting their behavior.
- Findings F2 to F9 of the code review stay outside this cycle.
