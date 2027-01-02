# Scope and acceptance criteria, remediation cycle 2 (issue #1381)

Timestamp: 2027-01-02T09-46
Command: git merge-base origin/epic/ux-gated-workflow-integration HEAD; git diff --name-status 4e067b323f3284ad7cd7f720ebba74cb9d900e29; git status --porcelain; sha256sum of the four copies of CMD
EXIT_CODE: 0
Output Summary: Each changed path is in the Write Set of this plan or of the original plan. The four copies of CMD have equal hashes. AC-1, AC-3, AC-6, and AC-7 stay checked, and issue.md is not changed by this cycle.
Merge base: 4e067b323f3284ad7cd7f720ebba74cb9d900e29

## Changed paths outside the feature folder

Changed by this cycle:

- M .claude/hooks/ux-write-boundary-command.ps1
- M .codex/hooks/ux-write-boundary-command.ps1
- M extensions/drm-harness/resources/claude-customizations/.claude/hooks/ux-write-boundary-command.ps1
- M extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks/ux-write-boundary-command.ps1
- M tests/scripts/claude-hooks/ux-write-boundary-command.PlainForms.Tests.ps1
- M tests/scripts/claude-hooks/enforce-ux-write-boundary.Tests.ps1
- M tests/scripts/codex-hooks/enforce-ux-write-boundary.Tests.ps1

Changed by the original plan only:

- M .claude/hooks/ux-write-boundary-command-structure.ps1, and its copies in .codex/hooks and both bundles
- M tests/scripts/claude-hooks/ux-write-boundary-command-structure.Tests.ps1
- A .dev/potential/promoted/2027-01-02-ux-boundary-heredoc-operand.md

Each other changed path is under .dev/active/1381-ux-boundary-heredoc-operand/. No copy of enforce-ux-write-boundary.ps1, ux-write-boundary-command-scan.ps1, ux-write-boundary-policy.ps1, or hook-command-scanner.ps1 is listed.

## Hashes

The four copies of ux-write-boundary-command.ps1 have the SHA-256 102f206f6cb16fb49a759c5ef7ec50e875b886d05b086f2ca176a93d2d9e2c90 and 499 lines each.

## Acceptance criteria

The cases pass in the full run that the latest pester file under evidence/qa-gates/ records.

| Criterion | Status | Test or evidence |
| --- | --- | --- |
| AC-1 | PASS | gives a record and no target for <Form>; returns the store path as a word for <Form>; returns the exact operand as a word for <Form> (ux-write-boundary-command.PlainForms.Tests.ps1, both hook copies). The failure first: fail-before.R2-P1-T1 under evidence/regression-testing/. The comparison: reader-comparison.R2 under evidence/other/ |
| AC-3 | PASS | denies <Form> <StateCase> with <Code> (enforce-ux-write-boundary.Tests.ps1 in tests/scripts/claude-hooks and tests/scripts/codex-hooks), with and without a run. The failure first: fail-before.R2-P1-T2 under evidence/regression-testing/ |
| AC-6 | PASS | evidence/other/refusal-rate.2027-01-02T07-28.md. Not measured again: the measurement counts a command whose result holds an unresolvable record, and the comparison shows equal records of the uncorrected and the corrected reader in 15000 texts |
| AC-7 | PASS | states <Item> in the help block; AC-41 has one hash for <Twin> in every location; the hashes above |

AC-2, AC-4, and AC-5 stay checked. Their tests, which scope-and-ac.2027-01-02T07-54.md names, pass in the same run.

Limit: a span inside an option name of cp, mv, or sed, with no counted span in the text, is not an operand position of rule M. The criteria speak of operands, redirection operands, and command words, so they do not cover this form. reader-comparison.R2 records its effect.
