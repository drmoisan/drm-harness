# Code Review: Parallel default maximum concurrency (Issue #1294)

---

**Review Date:** 2026-12-31
**Reviewer:** feature-review
**Feature Folder:** `.dev/active/1294-parallel-default-maximum-concurrency`
**Base Branch:** `main` (merge base `9aec8aca0c049a696bccdf256633b5d6cb268453`)
**Head Branch:** `feature/parallel-default-maximum-concurrency-1294` (head `853b3d3cf517bb7f6d64a5834d2477379d6b3524`, PR #1350)
**Review Type:** Initial review

---

## Executive Summary

The branch implements the speed-first scheduling rule described in the specification. The reviewer read the engine diff in Python, the PowerShell port of the module classification, the drift changes, the configuration change, the coverage configuration change, and the execution evidence, and compared every changed `.claude/` file with its bundle copy. The implementation matches the specification, and the safety-first path is left as the existing code with a defaulted mode argument.

**What changed:**
`decide_pair` and `schedule_conflict_edges` (and their PowerShell counterparts) take a `mode` argument with default `safety_first`. Under `speed_first`, with a `conflict_tolerance` key present, a detected pair is priced by `decide_pair_speed_first`: each overlap element is classified `read_only`, `mergeable`, or `remediation`, each class present contributes once (0, `merge_pass_minutes`, remediation minutes), the benefit is the smaller remaining-minutes estimate, no class is hard, and the aggregate cap is skipped. New modules provide mode resolution and duration estimates, validators accept the new optional fields, and the default `max_concurrency` is 32.

**Top 3 risks:**
1. The speed-first default is a behavior change for every new run; more items run concurrently and more merge-conflict remediation is expected. The specification accepts this and the PR states it.
2. The per-pair config read in `decide_pair_speed_first` re-validates `conflict_tolerance.speed_first` for every pair; the cost is small at the bounded run size (at most 32 items).
3. Shared-module classification requires at least one item path inside the module before it can be `read_only` (see Info finding). The result is the conservative class.

**PR readiness recommendation:** **Go** — there is no Blocker or Major finding; CI at the PR head is pending.

---

## Findings Table

| Severity | File | Location | Finding | Recommendation | Rationale | Evidence |
|---|---|---|---|---|---|---|
| Warning | `.claude/lib/parallel-admission/Invoke-ParallelAdmission.ps1` (and its bundle copy) | whole file | 774 logical lines, at or above the 700-line advisory tier (711 at the merge base). | Move further subcommand bodies into modules when the file next changes. | Non-blocking file-size advisory; below the 800-line limit. | Python `splitlines` count on both copies. |
| Warning | `scripts/dev_tools/_blast_radius_scheduling.py` | whole file | 768 logical lines, at or above the 700-line advisory tier. | Consider moving the aggregate-cap helpers into their own module. | Non-blocking file-size advisory; below the 800-line limit. | Python `splitlines` count. |
| Warning | `tests/scripts/claude-lib/parallel-admission/Invoke-ParallelAdmission.Tests.ps1` | whole file | 756 logical lines, at or above the 700-line advisory tier. | Split by subcommand when next extended. | Non-blocking file-size advisory; the branch changes 4 lines. | Python `splitlines` count. |
| Warning | `extensions/drm-harness/jest.config.cjs` | whole file | 706 logical lines, at or above the 700-line advisory tier; the branch adds 7 lines (one `coverageThreshold` entry). | Consider generating or grouping the per-file threshold entries. | Non-blocking file-size advisory; below the 800-line limit. | Python `splitlines` count. |
| Info | `scripts/dev_tools/_blast_radius_speed_first.py`, `.claude/lib/blast-radius/BlastRadiusSpeedFirst.psm1` | `_module_read_only`, `Test-SpeedFirstModuleReadOnly` | The specification table states that a shared module is `read_only` when every path of one item inside the module matches its `read_paths`. The implementation additionally requires at least one such path; an item that lists the module with no path inside it yields `mergeable`. | Record the at-least-one condition in the specification or the rule text, or accept it as the stated reading. | Both runtimes agree, the module docstring states the condition, and the result is the higher-cost class (15 minutes). With the smallest band duration of 30 minutes the verdict is unchanged for a pair whose other elements are not `remediation`. | Code inspection of both modules. |
| Nit | `scripts/dev_tools/_blast_radius_speed_first.py` | `decide_pair_speed_first` | `speed_first_config(config)` is parsed and validated for every pair, after `config_conflict_tolerance` has already validated the same member. | Pass the validated `SpeedFirstConfig` from the caller when the signature next changes. | Repeated work; no correctness effect. | Code inspection. |

No Blocker, Major, or Minor findings.

---

## Implementation Audit

### Python implementation audit

#### What changed well

- The dispatch in `decide_pair` is one early branch (`_prices_speed_first`), and the existing pricing code below it is unchanged, which supports the byte-identical `safety_first` requirement (AC-3).
- `cost_class` is added with a `None` default and removed from the serialized record when absent (`_without_absent_class`), so `safety_first` output keeps its previous shape.
- `checkpoint_scheduling_mode` reads `speed_first` only for that exact value and falls back to `safety_first` otherwise, which is the fail-closed direction for existing checkpoints.
- Malformed estimates read as absent in drift, so the band duration applies; the validators report the malformed value separately.

#### API and safety notes

- Every new argument is keyword-style with a default that reproduces the previous output.
- `_require_mode` rejects an unknown mode with a `ValueError` naming both modes.

#### Error handling and logging

- Config readers raise `TypeError` or `ValueError` with the key named; unknown members of `speed_first` are rejected so a misspelled name fails fast.

### PowerShell implementation audit

#### What changed well

- `BlastRadiusSpeedFirst.psm1` mirrors the Python classification, including the module rule, and is tested against the same fixture corpus.
- The new subcommands in `Invoke-ParallelAdmission.ps1` are dispatch lines; their bodies live in `ParallelSchedulingInput.psm1`.

#### API and safety notes

- Approved verbs, `CmdletBinding`, and `OutputType`; no 7-only operator in added lines.

### TypeScript implementation audit

- `parallel-state-scheduling-fields.ts` holds the new field validators, keeping `parallel-state-records.ts` at 677 lines, and the parity suite asserts byte-identical messages with the Python authority.

### Bash implementation audit

- `PM_DEFAULT_MAX_CONCURRENCY=32` and the M9 and M10 checks; the shared corpus is used by the Python and bats parity suites.

---

## Test Quality Audit

The tests are fixture-driven and shared across runtimes, so parity is asserted on the same inputs. Property tests cover the invariants of AC-9.

### Reviewed test and QA artifacts

- `tests/fixtures/blast_radius/speed_first/*.json` — 13 fixtures, one per rule, used by pytest and Pester.
- `tests/fixtures/blast_radius/historical-runs/harness-learnings-2026-11-09.json` — replay of the 2026-11-09 run: 28 detected pairs; `safety_first` 28 edges and 8 cohorts; `speed_first` 0 edges and 1 cohort (`evidence/other/replay-harness-learnings-2026-11-09.2026-12-31T19-30.md`).
- `evidence/other/estimate-durations.2026-12-31T23-14.md` — the subcommand on the working tree, with measured review, PR, CI, and remediation medians and `plan_task_count` 36 for this plan.
- `evidence/qa-gates/final-qc-test-*.md` and `coverage-comparison.2026-12-31T23-14.md`.

### Quality assessment prompts

- **Determinism:** seeded generators and injected read seams.
- **Isolation:** one rule per case.
- **Speed:** the full suites complete within the recorded durations.
- **Diagnostics:** assertions name the fixture, pair, or seed.

---

## Security / Correctness Checks

| Check | Status | Evidence |
|---|---|---|
| No secrets in code | PASS | Diff inspection. |
| No unsafe subprocess or command construction | PASS | No `subprocess`, `os.system`, or `Invoke-Expression` added. |
| Input validation at boundaries | PASS | Validators reject out-of-enum, boolean, non-integer, and below-1 values; the mode resolver rejects any other flag or directive value. |
| Error handling remains explicit | PASS | Named errors and exit 1 with a stated reason. |
| Configuration / path handling is safe | PASS | Stage-timing files are listed under the resolved development-docs root and read through a seam; nothing is written. |

---

## Research Log

No external research was required.

---

## Verdict

The change is ready for the normal pull request flow once CI is green at the PR head. The Warnings, the Info finding, and the Nit are non-blocking and suitable for follow-up.
