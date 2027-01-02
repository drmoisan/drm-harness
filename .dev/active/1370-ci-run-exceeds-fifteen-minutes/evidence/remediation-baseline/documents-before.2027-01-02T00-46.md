# Documents before the remediation

Timestamp: 2027-01-02T00-46
Command: validate_orchestration_artifacts (plan, plan.2027-01-01T15-56.md); grep for AC3 in spec.md; grep for issue #1370 in extensions/drm-harness/CHANGELOG.md
EXIT_CODE: 0
Output Summary: the plan passes validation before the change. AC3 is unchecked in spec.md. The changelog has no entry for issue #1370 (0 matches).

- HEAD: the commit "docs(1370): record the independent review". Apart from the untracked remediation plan, the tree is clean.
- Checked criteria: AC1, AC2, AC4 to AC9, and AC15. Unchecked: AC3 and AC10 to AC14.
- The item's baseline stays valid, and no suite ran for this record:
  - `evidence/baseline/ci-baseline.2027-01-01T21-00.md`
  - `evidence/baseline/powershell-static.2027-01-01T21-19.md`
