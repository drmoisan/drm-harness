# Local QC gate (fast mode, child_ci integration_only)

Timestamp: 2027-01-01T21-13
Command: final QA loop artifacts final-qc-static-powershell.2027-01-01T20-53.md and pester.2027-01-01T21-07.md; review policy-audit.2027-01-01T21-12.md
EXIT_CODE: 0
Head: 642a610bf4c7a5b34a7a90936abc80518d0a0b6e
Output Summary:
- static PowerShell checks: 0 format differences, 0 analyzer findings, 0 leak-scan failures
- full Pester run through the test-execution launcher: 38957 tests, 0 failures, 0 errors, on 9790904b1; the commits after it up to the head change feature-folder files only
- the head contains origin/epic/ux-gated-workflow-integration at 1c48c57cf
- feature review at the head: PASS, 8 of 8 acceptance criteria
- integration CI: not run for this head; it runs when the integration branch targets main
