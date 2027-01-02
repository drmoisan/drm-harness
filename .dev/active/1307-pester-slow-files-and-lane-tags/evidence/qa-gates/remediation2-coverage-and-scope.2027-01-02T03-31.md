Timestamp: 2027-01-02T03-31
Command: SCRATCH/c2/issue-1307-cov.py (report of the final run against the shard reports of CI run 53187705660); SCRATCH/c2/issue-1307-scope.py (git trees of both parents, the merge commit, and HEAD)
EXIT_CODE: 0
Output Summary: every check passes. All changed production files are at or above 85%, none is below its recorded figure, the 17 written paths equal the Write Set, and no changed file reaches 700 lines.

### Coverage of production files that differ from the merge base of `origin/main` and `HEAD`

| File | Baseline line % (CI run 53187705660) | Final line % | New or changed lines |
|---|---|---|---|
| `.claude/lib/blast-radius/BlastRadiusConflict.psm1` | 98.00 (98/100) | 98.20 (109/111) | 100.00 (11/11) |
| `.claude/lib/blast-radius/BlastRadiusSpeedFirst.psm1` | 100.00 (97/97) | 100.00 (102/102) | 100.00 (9/9) |
| `.claude/lib/discovery-validation/DiscoveryEncoding.psm1` | 95.65 (44/46) | 100.00 (53/53) | 100.00 (16/16) |
| `.claude/lib/docs/DocsPythonTokens.psm1` | 100.00 (151/151) | 100.00 (163/163) | 100.00 (24/24) |
| `.claude/lib/docs/DocsSchema.psm1` | 100.00 (132/132) | 100.00 (143/143) | 100.00 (14/14) |
| `.claude/skills/test-execution-policy/scripts/TestCadenceDiagnostic.psm1` | 98.21 (110/112) | 99.25 (133/134) | 100.00 (23/23) |
| `scripts/powershell/PoshQC/PoshQC.Lane.psm1` | new file | 100.00 (22/22) | 100.00 (22/22) |
| `scripts/powershell/PoshQC/PoshQC.Testing.psm1` | 94.42 (220/233) | 94.65 (230/243) | 100.00 (10/10) |
| `scripts/powershell/PoshQC/PoshQC.psm1` | 88.52 (54/61) | 88.52 (54/61) | no instrumented line |

Byte-identical copies of these files are not measured. Repository PowerShell line coverage: 97.24% (55266/56834), and 97.24% (54958/56519) before this cycle. The CI baseline includes the lane files and predates the merge, so S9 compares CI with CI. Pester measures no branch coverage. No production PowerShell or Python file was written by hand in this cycle. Python: line 98.02%, branch 95.56%, both equal to the recorded figures.

### Scope and size

| Check | Result |
|---|---|
| Written in this cycle, other than content of main and the feature folder | 17 paths, equal to the 17 paths of the Write Set |
| `config/test-cadence.json`, `config/test-execution-policy.json`, `config/poshqc-leak-allowlist.json`, `CLAUDE.md`, `AGENTS.md`, `.claude/settings.json` | equal main |
| `.claude/hooks/` and `.codex/hooks/` | equal main |
| Shard count and 60 s limit | unchanged |
| Code files at or above 700 logical lines | none of 69; the highest has 699, as before this cycle |
| Runner modules and the install function | equal main (remediation2-merge-check) |
| Deviation | the Pester item of the brief has the text of main without the addition of DD-7 (remediation2-final-pester) |
