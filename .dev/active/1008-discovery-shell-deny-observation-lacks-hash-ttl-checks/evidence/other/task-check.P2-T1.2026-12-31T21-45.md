# Task check P2-T1 (issue #1008)

Timestamp: 2026-12-31T21-43
Command: env PATH="$PATH:.venv/bin" XDG_STATE_HOME=artifacts/test-state sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath (the 31 files of DISCOVERY-SELECTION)
EXIT_CODE: 1
ExpectedExitCode: 1
Output Summary: 618 tests: 616 passed, 2 failed. The two failures are the byte-identity tests that fail by design until P2-T2 copies the mirrors. All P1-T2 to P1-T5 cases pass. `MODULE` is 517 lines (limit 700). Format drift 0 and analyzer findings 0 on the five scoped files.

- Changed file: `.claude/lib/discovery-validation/DiscoveryCapability.psm1`, SHA-256 fc1c24b25e045970de7f99c265d33449886e927398f1255da31e219ccf074860.
- Selection rule: DISCOVERY-SELECTION (31 files, listed in `evidence/other/task-check.P1-T1.*.md`), which contains the mirrored test file of the module and every test file that names it.
- Static command: `sh SCRATCH/issue-1008-static.sh`, exit 0.

Failing tests, both in `DiscoveryValidation.Manifest.Tests.ps1`:

1. `mirrors the DiscoveryValidation module byte-identically into the bundle`
2. `stores each shared helper byte-identically under the Codex resource directory and lists its .codex/lib destination in core.json`
