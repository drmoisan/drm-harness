Timestamp: 2027-01-01T06-16
Plan: .dev/active/1291-owner-directive-ledger-no-recovery-for-malformed-line/plan.2027-01-01T01-01.md

## Fixes made in place

1. [P3-T4] | observation point of the porcelain comparison | The executor commits each task, so the edits of earlier tasks can be in neither listing, and a listing read after the commit of [P3-T4] would hold none of the eight paths. The condition now states that the second listing is read before the task commit and that committed earlier edits are in neither listing. The asserted set of eight paths is unchanged.

## Returned, not fixed

None.
