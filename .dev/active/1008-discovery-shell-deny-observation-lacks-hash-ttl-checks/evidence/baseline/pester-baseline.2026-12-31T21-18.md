# P0-T2 Pester Phase 0 baseline (issue #1008)

Timestamp: 2026-12-31T20-57
Command: env PATH="$PATH:.venv/bin" XDG_STATE_HOME=artifacts/test-state sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester
EXIT_CODE: 0
Output Summary: 34484 tests: 34466 passed, 0 failed, 18 skipped (`artifacts/pester/pester-junit.xml`). Repository line coverage 52059 of 53629, 97.0725% (`artifacts/pester/powershell-coverage.xml`). `DiscoveryCapability.psm1` line coverage 193 of 194, 99.4845%.

- Runner: one `Invoke-PoshQCParallelTest` run, 4 workers, wall-clock 1025.94 s, full scope, unmodified source tree.
- `MODULE` uncovered line: 264 (the unparseable-registration `catch` return in `Get-DiscoveryHostRegistration`), unrelated to this change.
- `MIRROR-C` and `MIRROR-X` are not in the coverage population; the report holds one `DiscoveryCapability.psm1` entry, for `.claude/lib/discovery-validation`.
- PATH addition: the host has no `python` command, so the first attempt failed one unrelated cross-runtime test. That attempt is recorded in `evidence/other/pester-baseline-first-attempt.*.md`. The final gate uses the same command form.
- XDG_STATE_HOME: gives this worktree its own test-suite lock, as the delegation directs, so suites in other worktrees could run at the same time.
