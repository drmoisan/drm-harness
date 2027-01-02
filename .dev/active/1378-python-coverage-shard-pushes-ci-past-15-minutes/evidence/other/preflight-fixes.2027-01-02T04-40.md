Timestamp: 2027-01-02T04-40
Plan: .dev/active/1378-python-coverage-shard-pushes-ci-past-15-minutes/plan.2027-01-01T23-28.md

- P0-T2 | tool route | actionlint is not installed on the host. The task now names the local devcontainer image with actionlint 1.7.12 and the command form. Checked: version 1.7.12; the current workflow and a copy with `--dist worksteal` each give exit 0 and no output; a faulty sample gives exit 1.
- P1-T3 | test selection | Added `tests/scripts/workflows/CiJobTimeLimit.Tests.ps1`, which reads the changed workflow through `ci.yml`, and the word "read" in the selection rule.
- Requirement Test Inventory R-008 | wrong row | The row said that no test reads the time limits. It now names `TL01-EVERY-JOB-HAS-LIMIT`. The part that only the diff can show moved to PF-001.
- Requirement Test Inventory PF-002 | missing row | Added the unchanged upload of the combined coverage artifact, with its existing test.
