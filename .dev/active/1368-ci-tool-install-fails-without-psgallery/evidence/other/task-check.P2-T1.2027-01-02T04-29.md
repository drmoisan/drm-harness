# Task check P2-T1

Timestamp: 2027-01-02T04-29
Command: mcp run_poshqc_format and run_poshqc_analyze (scan_folders = scripts/powershell/PoshQC, extensions/drm-harness/resources/powershell/PoshQC); launcher pester -TestPath <module test selection>; launcher pytest test_poshqc_bundled_parity.py test_quality_tiers_contract.py -p no:cacheprovider --no-cov
EXIT_CODE: 0
Output Summary:
- Changed files: scripts/powershell/PoshQC/PoshQC.psm1 and its byte-identical bundle copy (copied with cp).
- Selection rule: the module test selection of the plan's Scope and Constraints.
- Format: ok=true; only the two intended files differ from HEAD afterwards. Analyze: ok=true. No finding count is printed (recorded deviation).
- Type check: not applicable to PowerShell.
- Pester: tests 1017, failures 0, errors 0, disabled 7; IG01 to IG08 passed.
- pytest: 46 passed.
