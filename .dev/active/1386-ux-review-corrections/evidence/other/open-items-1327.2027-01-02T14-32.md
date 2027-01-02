# Open items in the texts of #1327, for the epic parent (issue #1386, finding F3)

Timestamp: 2027-01-02T14-32

Recorded in remediation cycle 1 of #1386, [P1-T4].

1. The criterion in `.dev/active/1327-ux-approval-capture-and-write-boundaries/user-story.md` about the covered tools still says that a target that cannot be derived on a modelled write command is denied while a run is active. It does not name the exception for four approved and current gates.
2. AC-36 in `.dev/active/1327-ux-approval-capture-and-write-boundaries/spec.md` says that such a command is not denied with `UX_BOUNDARY_TARGET_NOT_DERIVABLE` once G1 to G4 are all approved and current. It does not say that an unreadable or malformed profile keeps the denial.

Neither text was edited, because no confirmation of the repository owner covers these changes. The code is stricter than AC-36: it keeps the denial with an unreadable profile, as the specification of #1386 states.

No path of `.dev/active/1327-ux-approval-capture-and-write-boundaries/` changed in this cycle.
