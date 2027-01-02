# Preflight fixes: remediation plan, cycle 2

Timestamp: 2027-01-02T04-35
Plan: .dev/active/1367-hook-reader-joins-lines-after-escaped-backslash/remediation-plan.2027-01-02T03-11.md

- P1-T1, Test identifiers, Requirement Test Inventory | missing test | Added `LC-24` and row PF-001. AC-5 states that CRLF without a preceding backslash does not select the older join. No existing row fails when that rule is broken: the CRLF row of `LC-15` holds no run before LF.
