# Reused baseline of remediation cycle 1 (issue #1386)

Timestamp: 2027-01-02T14-16
Head: 684f735a581b886768747c730aebb1f325c8fe35
Command: `git diff --name-only <Head of the source> HEAD` for each source, and `git status --porcelain`
EXIT_CODE: 0
Output Summary: each source is valid, so no suite and no static step was run again. Static: 0 findings. Pester: 45920 passed, 0 failed, 13 skipped; repo-wide line coverage 97.34 percent (59242/60859); `.claude/hooks/enforce-ux-write-boundary.ps1` 96.15 percent (150/156); `.codex/hooks/enforce-ux-write-boundary.ps1` 94.41 percent (152/161). pytest: 18129 passed, 0 failed, 7 skipped. Jest: 7940 passed, 0 failed, 1 skipped.

The sources are in `evidence/qa-gates/`. The original `Phase 0 baseline` is `evidence/baseline/pester.2027-01-02T13-11.md`.

## Path Lists

### `final-qc-static-powershell.2027-01-02T13-49.md` (`Head:` eca95b1cc33c7ccb9bbb18a4171cc519c01e7ce7)

11 changed paths, all under `.dev/`; the source is valid.

- `.dev/active/1327-ux-approval-capture-and-write-boundaries/spec.md`
- `.dev/active/1386-ux-review-corrections/evidence/other/ac36-change.2027-01-02T14-04.md`
- `.dev/active/1386-ux-review-corrections/evidence/qa-gates/coverage-and-ac.2027-01-02T14-01.md`
- `.dev/active/1386-ux-review-corrections/evidence/qa-gates/final-qc-jest-extension.2027-01-02T14-01.md`
- `.dev/active/1386-ux-review-corrections/evidence/qa-gates/final-qc-pester.2027-01-02T13-57.md`
- `.dev/active/1386-ux-review-corrections/evidence/qa-gates/final-qc-pytest.2027-01-02T14-00.md`
- `.dev/active/1386-ux-review-corrections/evidence/qa-gates/final-qc-static-powershell.2027-01-02T13-49.md`
- `.dev/active/1386-ux-review-corrections/evidence/qa-gates/self-review.2027-01-02T14-01.md`
- `.dev/active/1386-ux-review-corrections/issue.md`
- `.dev/active/1386-ux-review-corrections/plan.2027-01-02T07-21.md`
- `.dev/active/1386-ux-review-corrections/spec.md`

### `final-qc-pester.2027-01-02T13-57.md` (`Head:` 93b027b172e5d89795cc652f8a1e886bb70af956)

10 changed paths, all under `.dev/`; the source is valid.

- `.dev/active/1327-ux-approval-capture-and-write-boundaries/spec.md`
- `.dev/active/1386-ux-review-corrections/evidence/other/ac36-change.2027-01-02T14-04.md`
- `.dev/active/1386-ux-review-corrections/evidence/qa-gates/coverage-and-ac.2027-01-02T14-01.md`
- `.dev/active/1386-ux-review-corrections/evidence/qa-gates/final-qc-jest-extension.2027-01-02T14-01.md`
- `.dev/active/1386-ux-review-corrections/evidence/qa-gates/final-qc-pester.2027-01-02T13-57.md`
- `.dev/active/1386-ux-review-corrections/evidence/qa-gates/final-qc-pytest.2027-01-02T14-00.md`
- `.dev/active/1386-ux-review-corrections/evidence/qa-gates/self-review.2027-01-02T14-01.md`
- `.dev/active/1386-ux-review-corrections/issue.md`
- `.dev/active/1386-ux-review-corrections/plan.2027-01-02T07-21.md`
- `.dev/active/1386-ux-review-corrections/spec.md`

### `final-qc-pytest.2027-01-02T14-00.md` (`Head:` 863578236e98bc22dfb5d1d928df7ebce15c1667)

9 changed paths, all under `.dev/`; the source is valid.

- `.dev/active/1327-ux-approval-capture-and-write-boundaries/spec.md`
- `.dev/active/1386-ux-review-corrections/evidence/other/ac36-change.2027-01-02T14-04.md`
- `.dev/active/1386-ux-review-corrections/evidence/qa-gates/coverage-and-ac.2027-01-02T14-01.md`
- `.dev/active/1386-ux-review-corrections/evidence/qa-gates/final-qc-jest-extension.2027-01-02T14-01.md`
- `.dev/active/1386-ux-review-corrections/evidence/qa-gates/final-qc-pytest.2027-01-02T14-00.md`
- `.dev/active/1386-ux-review-corrections/evidence/qa-gates/self-review.2027-01-02T14-01.md`
- `.dev/active/1386-ux-review-corrections/issue.md`
- `.dev/active/1386-ux-review-corrections/plan.2027-01-02T07-21.md`
- `.dev/active/1386-ux-review-corrections/spec.md`

### `final-qc-jest-extension.2027-01-02T14-01.md` (`Head:` 863578236e98bc22dfb5d1d928df7ebce15c1667)

9 changed paths, all under `.dev/`; the source is valid.

- `.dev/active/1327-ux-approval-capture-and-write-boundaries/spec.md`
- `.dev/active/1386-ux-review-corrections/evidence/other/ac36-change.2027-01-02T14-04.md`
- `.dev/active/1386-ux-review-corrections/evidence/qa-gates/coverage-and-ac.2027-01-02T14-01.md`
- `.dev/active/1386-ux-review-corrections/evidence/qa-gates/final-qc-jest-extension.2027-01-02T14-01.md`
- `.dev/active/1386-ux-review-corrections/evidence/qa-gates/final-qc-pytest.2027-01-02T14-00.md`
- `.dev/active/1386-ux-review-corrections/evidence/qa-gates/self-review.2027-01-02T14-01.md`
- `.dev/active/1386-ux-review-corrections/issue.md`
- `.dev/active/1386-ux-review-corrections/plan.2027-01-02T07-21.md`
- `.dev/active/1386-ux-review-corrections/spec.md`

### `git status --porcelain`

- ` M .dev/active/1386-ux-review-corrections/spec.md`
- `?? .dev/active/1386-ux-review-corrections/code-review.2027-01-02T14-08.md`
- `?? .dev/active/1386-ux-review-corrections/evidence/other/preflight-fixes.2027-01-02T14-16.md`
- `?? .dev/active/1386-ux-review-corrections/feature-audit.2027-01-02T14-08.md`
- `?? .dev/active/1386-ux-review-corrections/policy-audit.2027-01-02T14-08.md`
- `?? .dev/active/1386-ux-review-corrections/remediation-inputs.2027-01-02T14-08.md`
- `?? .dev/active/1386-ux-review-corrections/remediation-plan.2027-01-02T14-08.md`
