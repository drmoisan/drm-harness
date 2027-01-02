# Pester Phase 0 baseline, local fallback (P0-T2)

Timestamp: 2027-01-02T04-10
Command: env -u VIRTUAL_ENV poetry -C <worktree> run sh <worktree>/.claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -DurationLimitMinutes 45
EXIT_CODE: 0
Output Summary:
- source: local-fallback; reason code: CI_BASELINE_UNAVAILABLE; detail: BASELINE_NO_GREEN_RUN.
- merge base: 8ae47115e8fe1efee44c4d5d14f26d2abc15383d.
- pass 39126, fail 0, disabled 13 (JUnit tests=39139, failures=0, errors=0).
- repository-wide line coverage: 55266/56834 = 97.24% (coverage population source=config, 544 files).
- scripts/powershell/PoshQC/PoshQC.psm1 line coverage: 54/61 = 88.52% (missed lines 20-25 and 140).
Duration seconds: 401
- Lanes: the integration and golden lanes are excluded locally, so the run does not include the files that main's `poshqc / PowerShell QC integration lane` job runs. Final-QA comparison against this baseline uses the same lane exclusions.

First attempt (not used as the baseline): the same launcher command without `poetry run` exited 1 on the same unmodified tree. Shard 3 reported 2001 passed, 1 failed: `cross-runtime binding of the unresolved-drift derivation ... binds the PowerShell unresolved-drift decision to the Python unresolved_drift_item_keys derivation`, because the test process found no `python` or `py` on PATH. No merged report was written. `poetry run` puts the worktree `.venv` on PATH; no file changed between the two runs.
