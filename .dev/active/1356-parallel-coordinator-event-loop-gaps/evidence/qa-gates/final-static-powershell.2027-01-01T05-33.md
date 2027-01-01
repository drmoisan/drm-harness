Timestamp: 2027-01-01T05-33
Command: the commands of the table below, in order, in check mode
EXIT_CODE: 0
Output Summary:

| Command | Exit code | Findings |
|---|---|---|
| `Invoke-Formatter` with `pssa.settings.psd1`, compared with the text of each tracked PowerShell file | 0 | 2060 files, 0 with format drift |
| `Invoke-PoshQCAnalyze -Root .` | 0 | 0 |
| `Invoke-PoshQCLeakScan -Root .` | 0 | 1006 files, 81 findings, 79 exempt, 2 allowlisted, 0 failures |
| `pwsh -NoProfile -File scripts/harness-generation/Invoke-HarnessGeneration.ps1 -Check` | 0 | harness-generation: no drift |
| `poetry run python -m scripts.dev_tools.generate_codex_agent_variants --check` | 0 | 0 drift lines |

- Working tree: `git status --porcelain` was the same before and after the run.
- This is the final static loop on the last text commit. No step rewrote a file.
