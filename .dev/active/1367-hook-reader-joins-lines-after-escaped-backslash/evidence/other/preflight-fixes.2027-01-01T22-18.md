Timestamp: 2027-01-01T22-18
Plan: .dev/active/1367-hook-reader-joins-lines-after-escaped-backslash/plan.2027-01-01T17-01.md

- `DM-01` | missing test | Added a row whose first target is readable and whose second is unreadable, with the session root on the integration branch. A probe of both runtimes showed it admitted before G3 and denied at stage T with G3 as the plan states it.
- `DM-03` | missing test | Added a pair of two unreadable targets. The same probe showed one listing call and one session root call before and after G3.
- `## Requirement Test Inventory` | missing row | Added PF-001 for both rows, owned by P1-T4 and P1-T9. The plan has 246 lines.
