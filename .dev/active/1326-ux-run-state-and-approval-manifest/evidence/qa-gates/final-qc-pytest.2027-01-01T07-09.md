# Final QC: pytest

Timestamp: 2027-01-01T07-09
Command: `env -u VIRTUAL_ENV sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest -n auto --cov=scripts.dev_tools --cov-branch --cov-report=term-missing --cov-report=json:SCRATCH/issue-1326-pytest-final.json`
EXIT_CODE: 0
Pass type: full
Tier: CURRENT
Restart reason: final loop restarted at P3-T1 after the integration merge (see `final-qc-pester` of this loop)
Trigger files: none
Duration seconds: 133
Head: a8d16c52877ef96be60f87781b8f89926b024233 (code identical to the merge commit 8d28ab1c583ca9037e751036b28d4ae3d1eff174; only files of this feature folder differ)

Output Summary:

- Passing run: 2027-01-01T07-04 to 07-06 UTC. 17809 passed, 0 failed, 7 skipped (baseline 17543, 0, 7). The increase is 266; a separate verbose run of this feature's five Python test files reported 266 passed.
- Package `scripts.dev_tools`: line 18346 of 18964, 96.74% (baseline 96.70%); branch 6468 of 6964, 92.88% (baseline 92.75%).
- Queue timeouts (exit 75, suite not started, same command re-run): 3, started 2027-01-01T06-57, 07-00, and 07-03 UTC.

| File | Baseline line / branch | Final line / branch |
|---|---|---|
| `scripts/dev_tools/validate_orchestration_artifacts.py` | 97.99% / 92.86% | 98.03% / 93.10% |
| `scripts/dev_tools/push_down_codex_and_agents_customizations.py` | 98.20% / 88.89% | 98.21% / 88.89% |
| `scripts/dev_tools/validate_ux_state.py` | new file | 100.00% / 100.00% |
| `scripts/dev_tools/_ux_state_gates.py` | new file | 100.00% / 100.00% |
