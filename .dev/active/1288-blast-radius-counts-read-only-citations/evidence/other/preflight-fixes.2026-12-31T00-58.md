# Preflight Fixes

Timestamp: 2026-12-31T00-58
Plan: .dev/active/1288-blast-radius-counts-read-only-citations/plan.2026-12-30T19-33.md

## Fixes

1. [P1-T1] | literal correction (case numbering) | The sentence "Cases 3 to 6 also carry a prose-cited companion path" named bullet 6, which is the fallback bullet that must pass before [P2-T1], and omitted bullets 7 and 8. It now names bullets 3, 4, 5, 7, and 8, which matches the stated intent that every case except the fallback cases fails before [P2-T1].
2. [P1-T1] | fixture clarification (non-vacuous assertion) | The fallback cases now require each plan text to cite, only in prose, a radius path that no entry names, so a case fails if a malformed section is applied as a write set. The asserted value (the title-heuristic list) is unchanged.
3. [P1-T1] | fixture clarification (non-vacuous assertion) | The ordering case now passes a `RadiusPath` that names one read-only path twice, so the "without repeats" part of the assertion can fail. The asserted value is unchanged.
4. [P3-T6] | validator-blind class (test selection) | The explicit Pester and pytest union omitted contract tests that read the changed `atomic-plan-contract`, `parallel-plan`, and `parallel-planner` paths. The task now states that the unit stage runs the union of the task-check selections of [P3-T1] to [P3-T5], names the omitted readers found by a test-tree search, and keeps the original list as a minimum.
