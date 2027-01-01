# Preflight fixes

Timestamp: 2027-01-01T19-22
Plan: .dev/active/1369-ux-penpot-live-check-corrections/plan.2027-01-01T14-14.md

- P1-T1: stated the fixture shape (one shape, only property `width` 120) and `InModuleScope -Parameters`. The expected fail-before results (`none` and `partial`) hold only for a single-property payload.
- P1-T3: stated that the other cases use `property-change` with one compared property, so the `none` expectation of the above-limit cases is determined.
- P1-T3 and PF-001: added the nested case-variant key difference, which the design step 'every expected key is present (case-sensitive)' needs and no listed case exercised.
- P1-T3 and R-003: replaced the `NO-TEST:` row with a named test; the constant value and the help text are observable in module scope.
- P1-T5: stated the exact sentence token including backticks, so the runbook text and the fixed-string token cannot differ.
- P2-T1: added a per-file SHA-256 comparison; `git status --porcelain` alone does not change when the formatter rewrites an already modified file.
