# Preflight fixes: remediation plan, cycle 1 (issue #1307)

Timestamp: 2027-01-02T00-40
Plan: .dev/active/1307-pester-slow-files-and-lane-tags/remediation-plan.2027-01-02T00-14.md

1. DD-1 | outdated fact | The native delegate form is stated as confirmed by the preflight probe, with the overload condition for `CreateDelegate`.
2. DD-1 | unclear wording | A caller that needs a subset of a list, such as `Get-EpicStateParsedSource`, filters the list and does not walk again.
3. DD-3 | unclear wording | Pair findings are kept per block and requirement, and the order of the load finding and the pair findings is stated. A memo per tree and requirement list could change that order.
4. P1-T2, P1-T3 | wrong task for a symbol | `Get-EpicStateIsolationBoundConstant` is in `EpicStateIsolation.Helpers.ps1`, which [P1-T3] edits. The task text now states this.
5. Requirement Test Inventory | missing test | Row PF-001 (SIX-FINDING-ORDER) added to [P1-T1] and [P1-T3].

Substantive defects are not fixed here. They are returned to the planner.
