# Research addendum 2: premises re-checked on main 245f8a0f1 (Issue #1307)

This note supplements `research.2026-12-31T01-25.md` and `research-addendum.2027-01-01T06-53.md`. Where they differ, the newest note is authoritative. The facts come from the merged tree and from the CI runs in the newest `evidence/baseline/pester-diagnostic-timings.*.md`.

## 1. What #1364 (PR #1366) changed, and what it did not

- `Invoke-PoshQCParallelTest`, the local runner, now starts many short batches (`PoshQC.ParallelSchedule.psm1`), has a duration limit of 20 minutes and a progress limit of 10 minutes, and prepares coverage once for all workers (`PoshQC.ParallelCoverage.psm1`).
- A full local run always measures coverage. A scoped run (`-TestPath`) measures none unless `-Coverage` follows the paths. The `test-execution-policy` skill permits `-Coverage` only for a remediation gate, the T6 selection run, and a reviewer's re-run.
- `Invoke-PoshQCTest` gained `-DisableCoverage`, `-CoveragePointPath`, and `-CoverageHitPath`, and throws when only one of the last two is given.
- The CI shards are unchanged. `_poshqc.yml` still calls `Invoke-PoshQCTest -ShardIndex -ShardCount` with Pester's own coverage and no lane exclusion, and no workflow or `config/` file of this item changed.
- No file named in the earlier notes became faster in CI because of #1364. Nothing in the design is already provided by `main`, so no rule is dropped.

## 2. CI evidence

- The fifteen outlier files and the nine lane files are the same as before. The run on the #1364 tree reports 632 s for the epic-state isolation guard, 254 s for `hook-imported-modules-no-stdout`, and eleven outliers in total.
- The epic-state isolation guard is still the slowest file, by a factor of more than two in the #1364 run. #1292 and #1331 added hook suites, which the guard also scans.

## 3. Consequences

- Local times (R1, R13): a scoped run carries no coverage cost, while the CI shards do. Before and after figures must be taken in the same mode, which is the scoped mode without `-Coverage`, and the 60-second limit applies to CI figures only. A local time below 60 s therefore proves nothing about the CI limit. The one further pass is decided with the slowest CI figure of the file multiplied by the ratio of local after to local before. That product is a decision rule, and it is not recorded as a result.
- Baseline (AC-2, AC-16, AC-20): the merge base moved. The baseline run is the `CI` push run on the merge base that `Invoke-TestCadence.ps1 baseline` reports, so no run id is fixed in the requirements.
- `PoshQC.Testing.psm1` has 585 lines now (567 before). The lane wiring still fits below the 700 tier.
- `test_execution_environment_brief_contracts.py` has 677 lines now (676 before).
- New tests that exercise `Invoke-PoshQCTest` parameters exist: `PoshQC.TestingDisableCoverage.Tests.ps1`, `PoshQC.ParallelCoverage.Tests.ps1`, `PoshQC.ParallelCoverageReport.Tests.ps1`, `PoshQC.ParallelCoverageSwitch.Tests.ps1`, `PoshQC.ParallelLimits.Tests.ps1`, and `PoshQC.ParallelSchedule.Tests.ps1`. Default parameter values keep their behavior.
- `test_poshqc_bundled_parity.py` and the sub-module list of `PoshQC.psm1` each gained two entries.
- Brief (R14): `main` edited the batch-budget, hook-context, and contract-test sections. The sections that R14 edits did not change. Ledger patch 0020 records the batch-budget hunk of the brief and one hunk of `test_execution_environment_brief_contracts.py` (`test_brief_batch_budget_section_states_cap_codes_and_exemptions`). Patches 0001, 0006, and 0014 also record hunks of the brief.
- `Install-PoshQCTools` in `PoshQC.psm1` belongs to #1368 and is not edited by this item.
- #1336 changed the plan contract: a plan stamped at or after `PLAN_CONTEXT_CUTOFF` needs a `Context:` block on each code task (rule G15).
