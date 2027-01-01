# Pester, final QA, first pass (P3-T2)

Timestamp: 2026-12-31T22-53
Command: env XDG_STATE_HOME=<worktree>/artifacts/test-state PATH=<worktree>/.venv/bin:$PATH sh <worktree>/.claude/skills/test-execution-policy/scripts/run-test-suite.sh pester
EXIT_CODE: 1
Output Summary: 35013 tests, 1 failed, 18 skipped, 4 workers, 608.4 s. The failure is a defect of this feature. It is fixed, and phase 3 restarts from P3-T1.

- Pass type: full
- Tier: CURRENT
- Restart reason: none (first pass)
- Trigger files: none
- Duration seconds: 610

## Failure

`tests/scripts/claude-runtime/enforcement-hooks-no-python-invocation.Tests.ps1`: reports no Python invocation beyond the allowlist across the guarded tree. The scan listed 24 call sites in `test-execution-lock-decision.ps1` and `test-execution-lock.ps1` (12 per copy). Each call used `&` with a local variable or a table entry, and the scan accepts only a `[scriptblock]` parameter there. P1-T2 and P1-T4 added these calls. The task checks and phase gates did not show it, because the scan is in none of the plan's selections.

## Fix

- `Invoke-TestExecutionStateOperation` in the lock helper takes the operation as a `[scriptblock]` parameter, and every state-file operation of the helper goes through it.
- The decision helper returns its wait results directly, without a local script block.
- The scan, its allowlist, and all other tests are unchanged. The three copies of each helper are updated.

Scoped check of the fix, before the restart: `run-test-suite.sh pester -TestPath` over SEL-PS, the failed file, and `enforcement-hooks-checkpoint-path-explicit.Tests.ps1`: exit 0, 2740 tests, 0 failed, 2 skipped, 170.5 s. Format and analyzer over the two helpers: 0 files rewritten, 0 findings. The Linux lock probe was repeated with the changed helper and has the same results.
