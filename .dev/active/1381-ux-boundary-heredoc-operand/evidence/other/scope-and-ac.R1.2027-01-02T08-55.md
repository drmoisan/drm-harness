# Scope and acceptance criteria, after the integration sync (issue #1381)

Timestamp: 2027-01-02T08-55
Command: git merge-base origin/epic/ux-gated-workflow-integration HEAD; git diff --name-status 4e067b323f3284ad7cd7f720ebba74cb9d900e29; git status --porcelain; sha256sum of the four copies of CMD
EXIT_CODE: 0
Output Summary: Each changed path is in the Write Set of this plan or of the original plan, and no file of issue #1328 is listed. The four copies of CMD have equal hashes. AC-1 to AC-7 stay checked; no evidence contradicts them, and issue.md is not changed by this run.
Merge base: 4e067b323f3284ad7cd7f720ebba74cb9d900e29
Head: ad1feb3a49588e11f8c9cbf1c772a73e3a32e799

## Changed paths outside the feature folder

Changed by remediation cycle 1:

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

Each other changed path is under .dev/active/1381-ux-boundary-heredoc-operand/. No copy of enforce-ux-write-boundary.ps1, ux-write-boundary-command-scan.ps1, ux-write-boundary-policy.ps1, or hook-command-scanner.ps1 is listed. The list is the same as in scope-and-ac.R1.2027-01-02T08-39.md.

## Hashes

The four copies of ux-write-boundary-command.ps1 have the SHA-256 cc63e5627d1e5824b7b7cf6c40e133eda12a458776898e2e4795d0b02b2e3ec8 and 499 lines each.

## Acceptance criteria

The cases pass in the full run on the merged tree, which the latest pester file under evidence/qa-gates/ records.

| Criterion | Status | Test |
| --- | --- | --- |
| AC-1 | PASS | gives a record and no target for <Form>; returns the store path as a word for <Form>; adds one record that names the message heredoc when the blind texts give none (ux-write-boundary-command.PlainForms.Tests.ps1, both hook copies) |
| AC-3 | PASS | denies <Form> <StateCase> with <Code> (enforce-ux-write-boundary.Tests.ps1 in tests/scripts/claude-hooks and tests/scripts/codex-hooks), with and without a run |
| AC-2, AC-4, AC-5, AC-7 | PASS | The tests that scope-and-ac.2027-01-02T07-54.md names; each passes in the same run |
| AC-6 | PASS | Not measured again, for the reason that the plan states. The merge changed no file of the reader |
