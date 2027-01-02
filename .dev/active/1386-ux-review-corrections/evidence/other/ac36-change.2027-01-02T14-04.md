# Change of AC-36 of #1327

Timestamp: 2027-01-02T14-04

- Decision: the repository owner confirmed on 2027-01-02 that a modelled write command whose target cannot be derived is permitted again once G1 to G4 are all approved. The main session relayed the confirmation to this run. It replaces the earlier instruction that the text of AC-36 is not edited.
- Changed: in the spec of #1327, AC-36, the reason code table, the description of the Bash tools, rule Q, and the summary of the Bash writes; in this folder, the scope, the decision table, and AC-5 of `spec.md`, the notes of `issue.md`, and the plan (the "Not edited" rule, [P2-T6], R-016, and the write set).
- Not changed: the behavior, the hooks, the tests, and the user guide. They already hold the exception, so no test run was repeated.
- Dated evidence and research keep their text. This note replaces three statements in them: that AC-36 is not edited, that the decision is open with the repository owner, and the `Superseded statements` row of `evidence/qa-gates/self-review.2027-01-02T14-01.md`, which lists AC-36 as out of scope. AC-36 is now updated.
- Checks: the repository plan validator, and a comparison of the changed passages with the hook help and the user guide.
