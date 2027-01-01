# Coverage Comparison (P5-T6)

Timestamp: 2026-12-31T23-14
Command: comparison of the final-QA restart artifacts (final-qc-test-pester.2026-12-31T23-03, final-qc-test-pytest.2026-12-31T23-07, final-qc-test-jest-extension.2026-12-31T23-07, final-qc-test-bats.2026-12-31T23-12) with the Phase 0 baseline artifacts (evidence/baseline/test-pester.2026-12-31T15-23, test-pytest.2026-12-31T15-26, test-jest-extension.2026-12-31T15-27, test-bats.2026-12-31T15-32); per-file values read with SCRATCH/issue-1294-jacoco.py, SCRATCH/issue-1294-pycov.py, SCRATCH/issue-1294-cobertura.py, and the Jest json-summary
EXIT_CODE: 0
Output Summary: no changed production file lost coverage, every changed and new file meets the thresholds (85 line, 75 branch where measured), no repo-wide figure dropped, and no new failing test.

## Thresholds

Line 85%, branch 75% (Python and TypeScript). Pester and kcov measure no branch coverage, so only the line threshold applies to PowerShell and bash.

## Repo-wide

| Suite | Baseline | Final | Drop |
|---|---|---|---|
| Pester line | 97.07% (52015/53586) | 97.09% (52371/53942) | none |
| pytest line | 97.80% (35467/36263) | 98.01% (35657/36381) | none |
| pytest branch | 95.20% (13124/13786) | 95.53% (13214/13832) | none |
| Jest lines | 97.73% (79193/81028) | 97.74% (79436/81271) | none |
| Jest branches | 95.26% (12722/13355) | 95.28% (12760/13392) | none |
| bats (kcov) line | 95.5% (3529/3696) | 95.50% (3543/3710) | none |

## Changed production files

| File | Baseline line | Final line | Baseline branch | Final branch | Verdict |
|---|---|---|---|---|---|
| .claude/lib/blast-radius/BlastRadiusScheduling.psm1 | 100.00% (136/136) | 100.00% (160/160) | n/a | n/a | no drop; meets 85 |
| .claude/lib/parallel-admission/Invoke-ParallelAdmission.ps1 | 96.51% (249/258) | 96.79% (271/280) | n/a | n/a | no drop; meets 85 |
| .claude/lib/parallel-admission/ParallelAdmissionPrecedence.psm1 | 100.00% (179/179) | 100.00% (184/184) | n/a | n/a | no drop; meets 85 |
| .claude/lib/parallel-admission/ParallelAdmissionPrecedenceGate.psm1 | 100.00% (42/42) | 100.00% (82/82) | n/a | n/a | no drop; meets 85 |
| .claude/lib/parallel-drift/ParallelDrift.psm1 | 100.00% (128/128) | 100.00% (141/141) | n/a | n/a | no drop; meets 85 |
| scripts/dev_tools/_blast_radius_scheduling.py | 100.00% (174/174) | 100.00% (199/199) | 100.00% (40/40) | 100.00% (48/48) | no drop; meets 85/75 |
| scripts/dev_tools/_parallel_drift_scheduling.py | 100.00% (47/47) | 100.00% (67/67) | 100.00% (18/18) | 100.00% (26/26) | no drop; meets 85/75 |
| scripts/dev_tools/parallel_drift_detection.py | 100.00% (80/80) | 100.00% (82/82) | 100.00% (26/26) | 100.00% (26/26) | no drop; meets 85/75 |
| scripts/dev_tools/_parallel_state_records.py | 100.00% (191/191) | 100.00% (193/193) | 100.00% (96/96) | 100.00% (96/96) | no drop; meets 85/75 |
| scripts/dev_tools/parallel_manifest_contract.py | 100.00% (168/168) | 100.00% (181/181) | 100.00% (82/82) | 100.00% (88/88) | no drop; meets 85/75 |
| scripts/dev_tools/parallel_drift_detection_cli.py | not recorded per file in P0-T3 | 100.00% (75/75) | not recorded | 100.00% (10/10) | no drop possible at 100%; every changed line covered; meets 85/75 |
| extensions/drm-harness/src/lib/validate/parallel-state-records.ts | 100% (658/658) | 100% (677/677) | 100% (142/142) | 100% (143/143) | no drop; meets 85/75 |
| .claude/lib/bash/parallel-manifest-validate.sh | 100.00% (122/122) | 100.00% (130/130) | n/a | n/a | no drop; meets 85 |
| .claude/lib/bash/parallel-manifest-pairs.sh | 100.00% (68/68) | 100.00% (74/74) | n/a | n/a | no drop; meets 85 |
| .claude/lib/bash/validate-parallel-manifest.sh | 89.13% (41/46) | 89.13% (41/46) | n/a | n/a | no drop; meets 85 |

## New production files (judged against the thresholds)

| File | Line | Branch | Verdict |
|---|---|---|---|
| scripts/dev_tools/_blast_radius_speed_first.py | 100.00% (120/120) | 100.00% (46/46) | meets 85/75 |
| scripts/dev_tools/_parallel_state_scheduling_fields.py | 100.00% (56/56) | 100.00% (24/24) | meets 85/75 |
| extensions/drm-harness/src/lib/validate/parallel-state-scheduling-fields.ts | 100% (224/224) | 100% (35/35) | meets 85/75 |
| .claude/lib/blast-radius/BlastRadiusSpeedFirst.psm1 | 100.00% (97/97) | n/a | meets 85 |
| .claude/lib/parallel-admission/ParallelSchedulingInput.psm1 | 100.00% (112/112) | n/a | meets 85 |

## Failing tests

| Suite | Baseline failures | Final failures |
|---|---|---|
| Pester | 0 | 0 |
| pytest | 0 | 0 |
| Jest | 0 | 0 |
| bats | 0 | 0 |

No new failing test.

## Notes

- The Phase 0 raw coverage reports named in the baseline artifacts were kept in an earlier session's scratch location and are no longer available. The comparison uses the figures each baseline artifact records. `parallel_drift_detection_cli.py` is the one changed production file the P0-T3 artifact did not list per file; its final line and branch coverage is 100%, so no line it changed is uncovered.
- The changed-file set is the branch diff from the merge base of `origin/main` and `HEAD` (9aec8aca0), restricted to production code.
