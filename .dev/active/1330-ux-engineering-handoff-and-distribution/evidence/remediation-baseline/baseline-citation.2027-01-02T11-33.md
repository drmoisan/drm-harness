# Baseline citation of remediation cycle 1 (issue #1330)

Timestamp: 2027-01-02T11-33
Command: `git diff --name-only 39b9cd202ff5d7965ae517e0393d277e987fc4aa HEAD`; `git status --porcelain`
EXIT_CODE: 0
Output Summary: the cycle starts from the static results and the `Phase 0 baseline` of the main plan. No suite ran for this task.

## Static baselines

`Head:` of the three files is 39b9cd202ff5d7965ae517e0393d277e987fc4aa.

| Artifact under `evidence/qa-gates/` | Result |
| --- | --- |
| `final-qc-static-powershell.2027-01-02T11-06.md` | 5 steps, exit 0 each, 0 findings |
| `final-qc-static-python.2027-01-02T11-06.md` | 5 steps, exit 0 each, 0 findings |
| `final-qc-static-typescript.2027-01-02T11-06.md` | 3 steps, exit 0 each, 0 findings |

## Phase 0 baseline

| Artifact under `evidence/baseline/` | Tests | Repository coverage |
| --- | --- | --- |
| `phase0-pester.2027-01-02T09-23.md` | 44324 passed, 0 failed, 13 skipped | 97.31% line |
| `phase0-pytest.2027-01-02T09-23.md` | 18118 passed, 0 failed, 7 skipped | 98.04% line, 95.60% branch |
| `phase0-jest-extension.2027-01-02T09-23.md` | 7928 passed, 0 failed, 1 skipped | 97.78% line, 95.41% branch |

## State of the tree

- Changes from the static `Head:` to the present `HEAD` (324b0a2ea37a70a71eabeac50d64e76a9dd89630): only paths under `.dev/active/1330-ux-engineering-handoff-and-distribution/`.
- `git status --porcelain` lists the remediation plan and the preflight record of this run, both under the same folder, and no path outside it.
- `origin/epic/ux-gated-workflow-integration`, fetched before this task, is at 338728e336d28c7570d86e341aa3d08595bc322a, which `HEAD` contains.
