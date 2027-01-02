# Local QC Gate (#1386)

Timestamp: 2027-01-02T14-53
Command: full Pester, pytest, and extension Jest suites through the test-execution launcher, and the static stages (see the table)
EXIT_CODE: 0
Head: 5c8864b7c5630b76feba76a1de7b6fa3bb082a24

Output Summary: `Head` is the commit of the last feature review, which passed (`policy-audit.2027-01-02T14-51.md`). The final gates ran on `32fc29bd21a14e857334c73527b510d04be50983`. The changes from that commit to `Head` lie only in the feature folder, so the tested code is the code of `Head`. This file replaces the per-child CI result, because the epic uses `child_ci: integration_only` and fast mode. No CI run exists for this head.

| Gate | Exit | Result | Coverage | Evidence |
|---|---|---|---|---|
| Pester, full | 0 | 46125 passed, 0 failed, 13 skipped | 97.34% line | `final-qc-pester.2027-01-02T14-45.md` |
| pytest, full | 0 | 18129 passed, 0 failed, 7 skipped | not measured in this run; no Python file changed. Baseline 98.04% line, 95.60% branch (`final-qc-pytest.2027-01-02T14-00.md`) | `final-qc-pytest.2027-01-02T14-45.md` |
| Jest extension, full | 0 | 7940 passed, 0 failed, 1 skipped | not measured in this run; no TypeScript file changed. Baseline 97.79% line, 95.41% branch (`final-qc-jest-extension.2027-01-02T14-01.md`) | `final-qc-jest-extension.2027-01-02T14-45.md` |
| Static stages, generator check, leak scan | 0 | 0 findings | not applicable | `final-qc-static-powershell.2027-01-02T14-45.md` |

The branch contains the integration tip `6d4355ccad512488bfb8745d783ce4eb06350b5b`. A fetch directly before this record showed no later integration commit.

## Open

- Integration CI, the Windows jobs included, runs on the epic pull request. No criterion of `spec.md` waits for it.
- Two texts of #1327 for the epic parent: `evidence/other/open-items-1327.2027-01-02T14-32.md`.
- Non-blocking review findings F3, F5, F6, and F7: `code-review.2027-01-02T14-51.md`.
- Not tested: a Windows host, a live Codex agent start, a live Penpot check, and the `.gitattributes` effect.
