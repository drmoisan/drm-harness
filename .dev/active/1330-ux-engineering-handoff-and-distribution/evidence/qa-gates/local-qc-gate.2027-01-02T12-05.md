# Local QC Gate (#1330)

Timestamp: 2027-01-02T12-05
Command: full Pester, pytest, and extension Jest suites through the test-execution launcher, and the static stages (see the table)
EXIT_CODE: 0
Head: 67371384390923e2e61f7aaab957155250604786

Output Summary: `Head` is the commit of the last feature review, which passed (`policy-audit.2027-01-02T12-02.md`). The final gates ran on `a4441980801bc785a15416338eae73a7bf64952a`. The changes from that commit to `Head` lie only in the feature folder, so the tested code is the code of `Head`. This file replaces the per-child CI result, because the epic uses `child_ci: integration_only` and fast mode. No CI run exists for this head.

| Gate | Exit | Result | Coverage | Evidence |
|---|---|---|---|---|
| Pester, full | 0 | 45488 passed, 0 failed, 13 skipped | 97.34% line | `final-qc-pester.2027-01-02T11-54.md` |
| pytest, full | 0 | 18129 passed, 0 failed, 7 skipped | 98.04% line, 95.60% branch | `final-qc-pytest.2027-01-02T11-54.md` |
| Jest extension, full | 0 | 7940 passed, 0 failed, 1 skipped | 97.79% line, 95.41% branch | `final-qc-jest-extension.2027-01-02T11-54.md` |
| Static stages, generator checks, leak scan | 0 | 0 findings | not applicable | the three `final-qc-static-*.2027-01-02T11-54.md` files |

The branch contains the integration tip `338728e336d28c7570d86e341aa3d08595bc322a`, which holds #1381. A fetch directly before this record showed no later integration commit.

## Open

- Criteria that wait for integration CI: `spec.md` lines 254, 255, 268, and 273, and `user-story.md` line 59.
- Owner-session items: the live `/ux-approve` check and the interrupted Penpot write.
- Non-blocking review findings N1 to N7: `code-review.2027-01-02T12-02.md`.
