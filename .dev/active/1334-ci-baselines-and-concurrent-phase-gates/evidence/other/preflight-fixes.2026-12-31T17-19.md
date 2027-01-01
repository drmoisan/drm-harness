# Preflight Fixes

Timestamp: 2026-12-31T17-19
Plan: .dev/active/1334-ci-baselines-and-concurrent-phase-gates/plan.2026-12-31T11-49.md

- `## Script Contract (P1)` | literal precision | The optional split into two files registers a second ecosystem exception, so the text now states that the count asserted in P1-T2 rises from 8 to 9 in that case. The count without a split is unchanged.
- `[P1-T3]` | task-boundary wording | `IPG-RUN-CHECKOUT-UNAVAILABLE` requires the script's own `running` file to exist and be removed on exit 3. The text now states that P1-T3 writes and removes that file and that P1-T4 adds the final states and the full field set. No test or acceptance condition changed.
