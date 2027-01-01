# Task check P2-T2 (issue #1008)

Timestamp: 2026-12-31T21-47
Command: launcher `pester` suite with `-TestPath` over DISCOVERY-SELECTION (31 files, including `DiscoveryValidation.Manifest.Tests.ps1`); then the launcher `pytest` suite over the pytest selection
EXIT_CODE: 0
Output Summary: Pester 618 passed, 0 failed (exit 0); pytest 45 passed, 0 failed (exit 0). The three module copies have equal SHA-256 values and LF line endings. Format drift 0 and analyzer findings 0 on the five scoped files.

| File | Lines | SHA-256 |
|---|---|---|
| `.claude/lib/discovery-validation/DiscoveryCapability.psm1` | 517 | fc1c24b25e045970de7f99c265d33449886e927398f1255da31e219ccf074860 |
| `extensions/drm-harness/resources/claude-customizations/.claude/lib/discovery-validation/DiscoveryCapability.psm1` | 517 | fc1c24b25e045970de7f99c265d33449886e927398f1255da31e219ccf074860 |
| `extensions/drm-harness/resources/lib/discovery-validation/DiscoveryCapability.psm1` | 517 | fc1c24b25e045970de7f99c265d33449886e927398f1255da31e219ccf074860 |

- Changed files: the two mirrors, copied from the module.
- Selection rule: DISCOVERY-SELECTION, listed in `evidence/other/task-check.P1-T1.*.md`, plus the two mirror contract files `test_discovery_publication_contracts.py` and `test_push_down_claude_resource_contracts.py`.
- Commands in full: `env PATH="$PATH:.venv/bin" XDG_STATE_HOME=artifacts/test-state sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath <31 files>` and `env -u VIRTUAL_ENV XDG_STATE_HOME=artifacts/test-state sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest <2 files>`.
- Static command: `sh SCRATCH/issue-1008-static.sh`, exit 0.
