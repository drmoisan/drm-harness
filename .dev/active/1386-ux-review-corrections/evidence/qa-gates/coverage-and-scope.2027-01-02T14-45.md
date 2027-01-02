# Coverage and scope of remediation cycle 1 (issue #1386)

Timestamp: 2027-01-02T14-45
Head: 32fc29bd21a14e857334c73527b510d04be50983
Command: `git diff --name-status 93b027b172e5d89795cc652f8a1e886bb70af956 HEAD`, `git diff --name-status 684f735a581b886768747c730aebb1f325c8fe35 HEAD`, and `git status --porcelain`
EXIT_CODE: 0
Output Summary: every path that cycle 1 changed is in the write set or is a record of the first review. One path of the first comparison, the specification of #1327, was changed before the cycle started. No present test row was removed or changed. Each entry file is above its baseline coverage, and each added line is covered.

## Coverage

| File | Baseline | Post-change | Added executable lines covered |
| --- | --- | --- | --- |
| `.claude/hooks/enforce-ux-write-boundary.ps1` | 96.15% (150/156) | 96.39% (160/166) | 12 of 12 |
| `.codex/hooks/enforce-ux-write-boundary.ps1` | 94.41% (152/161) | 94.74% (162/171) | 12 of 12 |

The bundle copies are equal to these files and are not in the coverage report.

## Scope

The plan names the `Head:` commit of the reused Pester artifact as the base. That commit is older than the reviewed head, so this comparison also lists the work between them. Outside the write set it lists one path, `.dev/active/1327-ux-approval-capture-and-write-boundaries/spec.md`. Only commit 684f735a5, the reviewed head, changed it, with the confirmed text of AC-36. This is a deviation from the literal acceptance text of [P2-T4], which expects no such path. The second comparison starts at the reviewed head, which is the start of the cycle, and lists no path outside the write set and no path of the "Not edited" rule:

- `.claude/hooks/enforce-ux-write-boundary.ps1` (M)
- `.codex/hooks/enforce-ux-write-boundary.ps1` (M)
- `.dev/active/1386-ux-review-corrections/code-review.2027-01-02T14-08.md` (A)
- `.dev/active/1386-ux-review-corrections/evidence/other/open-items-1327.2027-01-02T14-32.md` (A)
- `.dev/active/1386-ux-review-corrections/evidence/other/preflight-fixes.2027-01-02T14-16.md` (A)
- `.dev/active/1386-ux-review-corrections/evidence/other/task-check.R1-P1-T1.2027-01-02T14-24.md` (A)
- `.dev/active/1386-ux-review-corrections/evidence/other/task-check.R1-P1-T2.2027-01-02T14-26.md` (A)
- `.dev/active/1386-ux-review-corrections/evidence/other/task-check.R1-P1-T3.2027-01-02T14-32.md` (A)
- `.dev/active/1386-ux-review-corrections/evidence/qa-gates/phase-gate.R1-P1.2027-01-02T14-34.md` (A)
- `.dev/active/1386-ux-review-corrections/evidence/regression-testing/fail-before.R1-P1-T1.2027-01-02T14-24.md` (A)
- `.dev/active/1386-ux-review-corrections/evidence/regression-testing/pass-after.R1-P1-T2.2027-01-02T14-26.md` (A)
- `.dev/active/1386-ux-review-corrections/evidence/remediation-baseline/reused-baseline.2027-01-02T14-16.md` (A)
- `.dev/active/1386-ux-review-corrections/feature-audit.2027-01-02T14-08.md` (A)
- `.dev/active/1386-ux-review-corrections/policy-audit.2027-01-02T14-08.md` (A)
- `.dev/active/1386-ux-review-corrections/remediation-inputs.2027-01-02T14-08.md` (A)
- `.dev/active/1386-ux-review-corrections/remediation-plan.2027-01-02T14-08.md` (A)
- `.dev/active/1386-ux-review-corrections/spec.md` (M)
- `docs/ux-gated-workflow.md` (M)
- `extensions/drm-harness/resources/claude-customizations/.claude/hooks/enforce-ux-write-boundary.ps1` (M)
- `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks/enforce-ux-write-boundary.ps1` (M)
- `tests/scripts/claude-hooks/enforce-ux-write-boundary.ApprovedGates.Tests.ps1` (M)
- `tests/scripts/claude-runtime/ux-review-corrections-text-contract.Tests.ps1` (M)
- `tests/scripts/codex-hooks/enforce-ux-write-boundary.ApprovedGates.Tests.ps1` (M)

`git status --porcelain` lists only evidence files of this cycle:

- `?? .dev/active/1386-ux-review-corrections/evidence/qa-gates/final-qc-jest-extension.2027-01-02T14-45.md`
- `?? .dev/active/1386-ux-review-corrections/evidence/qa-gates/final-qc-pester.2027-01-02T14-45.md`
- `?? .dev/active/1386-ux-review-corrections/evidence/qa-gates/final-qc-pytest.2027-01-02T14-45.md`
- `?? .dev/active/1386-ux-review-corrections/evidence/qa-gates/final-qc-static-powershell.2027-01-02T14-45.md`

## Test Rows

The removed lines of the three test files are parameter lists, call lines, and one help line of the fixture helpers `Invoke-FixtureEnvelope` and `Invoke-FixtureBoundary`. No `It` block and no data row was removed or changed.
