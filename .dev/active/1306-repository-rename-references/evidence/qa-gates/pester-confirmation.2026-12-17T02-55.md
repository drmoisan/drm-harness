# Final QC: pester confirmation run (python on PATH)

Timestamp: 2026-12-17T02-55
Command: PATH=<SCRATCH>/pybin:$PATH sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester (one Invoke-PoshQCParallelTest run, 4 workers, wall-clock 503.16 s; the PATH entry is a process-local link named python to the project .venv interpreter)
EXIT_CODE: 0
Output Summary: merged JUnit and coverage written. 34452 tests, 34434 passed, 0 failed, 18 skipped (the same 18 host-condition skips as pester.2026-12-17T02-45.md, which also occur at the merge base). Repo-wide line coverage 97.06% (52012 of 53586 lines; baseline 52011). Per-file line coverage of scripts/product-rename equals the baseline: Invoke-ProductRename.ps1 96.82%, Invoke-ProductRenameGuard.ps1 98.44%, ProductRename.Mapping.psm1 100.00%, ProductRename.Report.psm1 99.22%, ProductRename.Surface.psm1 100.00%.
Pass type: full
Tier: CURRENT
Restart reason: the host lacks a python executable name on PATH, which failed one test in the previous full run (see deviation.P2-T3 under evidence/other)
Trigger files: none
Duration seconds: 504

This run supplies the clean full gate that the previous run could not on this host. No test, hook, or machine configuration was changed, and no tool was installed. The full run without the PATH entry remains recorded in pester.2026-12-17T02-45.md with its failure.
