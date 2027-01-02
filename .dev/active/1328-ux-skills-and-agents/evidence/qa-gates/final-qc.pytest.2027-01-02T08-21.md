# Final QC: pytest

Timestamp: 2027-01-02T08-21
Command: run-test-suite.sh pytest --cov --cov-branch --cov-report=term-missing --cov-report=json:SCRATCH/pytest-final.json (launcher named by its absolute path, VIRTUAL_ENV unset)
EXIT_CODE: 0
Output Summary: 18118 passed, 7 skipped (the same count as the baseline), 0 failed.

Head: ed9410edc1401396c9a34c379453645b2b1a18fb
Pass type: full
Tier: CURRENT
Restart reason: none
Trigger files: none
Duration seconds: 136
Queue timeouts (launcher exit 75): 0
Failing tests: none

| Scope | Lines | Line coverage | Branches | Branch coverage |
| --- | --- | --- | --- | --- |
| Repository | 36156 / 36880 | 98.04% | 13440 / 14058 | 95.60% |
| `scripts/dev_tools/resolve_codex_deployment.py` | 83 / 83 | 100.00% | 18 / 18 | 100.00% |
| `scripts/dev_tools/generate_codex_agent_variants.py` | 121 / 127 | 95.28% | 40 / 44 | 90.91% |
