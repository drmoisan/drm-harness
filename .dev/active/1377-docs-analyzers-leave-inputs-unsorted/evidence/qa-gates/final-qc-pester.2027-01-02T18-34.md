# Final QC, full Pester run (issue #1377)

Timestamp: 2027-01-02T18-24
Head: 183f0226b
Command: `env PATH="$PATH:$PWD/.venv/bin" sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester`
EXIT_CODE: 0
Pass type: full
Tier: CURRENT (see `evidence/baseline/test-cadence-tier.2027-01-02T16-51.md`)
Restart reason: one failure in the first full run, caused by the host and not by the branch (see "First run")
Trigger files: none; no file changed between the two runs
Duration seconds: 454

Output Summary:

- PASS. 1074 test files, 46440 tests: 46427 passed, 0 failed, 13 skipped. The 13 skips exist on the merge base: the branch adds no skip.
- Repository line coverage: 97.35% (59339 of 60956 lines).
- The launcher leaves out the integration and golden lanes. CI runs them, so the CI counts are higher.

| Canonical module | Baseline | This run | Changed executable lines covered |
| --- | --- | --- | --- |
| `.claude/lib/docs/DocsSurface.psm1` | 99.24% | 99.26% (134 of 135) | 4 of 4 |
| `.claude/lib/docs/DocsAnalyzerArchitecture.psm1` | 100.00% | 100.00% (103 of 103) | 1 of 1 |
| `.claude/lib/docs/DocsAnalyzerConfigFiles.psm1` | 99.25% | 99.25% (132 of 133) | 1 of 1 |
| `.claude/lib/docs/DocsAnalyzerPythonApi.psm1` | 100.00% | 100.00% (151 of 151) | 1 of 1 |
| `.claude/lib/docs/DocsAnalyzerPythonCli.psm1` | 100.00% | 100.00% (159 of 159) | 1 of 1 |
| `.claude/lib/docs/DocsAnalyzerPythonHttp.psm1` | 100.00% | 100.00% (137 of 137) | 1 of 1 |
| `.claude/lib/docs/DocsAnalyzerRegistry.psm1` | 100.00% | 100.00% (134 of 134) | 1 of 1 |
| `.claude/lib/ux-workflow/UxHandoffDocument.psm1` | 100.00% | 100.00% (175 of 175) | 1 of 1 |

## First run

- Started 2027-01-02T18-16, EXIT_CODE 1, 462 seconds, same head, command without the `PATH` prefix.
- 46440 tests: 46426 passed, 1 failed, 13 skipped.
- The failure: `enforce-parallel-drift-gate-helpers.Tests.ps1`, `binds the PowerShell unresolved-drift decision to the Python unresolved_drift_item_keys derivation`. The test calls `Get-Command python`. The host has `python3` but no `python`.
- Correction: `.venv/bin` of the worktree was appended to `PATH` for the run, as earlier items in this repository did. The branch changes neither the test nor its subject. The test alone failed without the prefix and passed with it.
- The loop then restarted at the static stage (`final-qc-static.powershell`).

## Row PF-001 of the requirement test inventory

`DocsReferenceIntegration.Tests.ps1` is an integration-lane file by its name (`lanes.integration.fileNameSuffixes` in `config/test-execution-policy.json`), so no local run executes it. The CI run of the pull request head does, and S9 reads that result. In this run, `Get-DocsReferenceGeneration` `is byte-identical across two runs and a shuffled element order` passes for its five seeds and covers the same property at unit level.
