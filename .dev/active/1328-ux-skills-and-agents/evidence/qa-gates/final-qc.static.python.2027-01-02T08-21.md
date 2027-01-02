# Final QC, static stages: Python

Timestamp: 2027-01-02T08-21
Command: sh SCRATCH/static-all.sh (Python part)
EXIT_CODE: 0
Output Summary: every step exits 0 and no file changed.

Head: ed9410edc1401396c9a34c379453645b2b1a18fb

| Step | Command | Exit code | Findings |
| --- | --- | --- | --- |
| Format | `black --check .` | 0 | 1096 files unchanged, 0 to reformat |
| Lint | `ruff check` | 0 | 0 |
| Types | `pyright` | 0 | 0 errors, 0 warnings |
| Variants | `python -m scripts.dev_tools.generate_codex_agent_variants --check` | 0 | no drift |
| Tiers | `python -m scripts.dev_tools.check_quality_tiers` | 0 | 45 entries, 45 projects |
