# Scope and acceptance criteria, remediation cycle 1 (issue #1381)

Timestamp: 2027-01-02T08-39
Command: git merge-base origin/epic/ux-gated-workflow-integration HEAD; git diff --name-status 128a6b99208422720a4fca8f44d0ac510fab9cb9; git status --porcelain
EXIT_CODE: 0
Output Summary: Each changed path is in the Write Set of this plan or of the original plan. The four copies of CMD have equal hashes. AC-1 and AC-3 pass and are checked in issue.md; only these two checkboxes change there.
Merge base: 128a6b99208422720a4fca8f44d0ac510fab9cb9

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

Each other changed path is under .dev/active/1381-ux-boundary-heredoc-operand/. No copy of enforce-ux-write-boundary.ps1, ux-write-boundary-command-scan.ps1, ux-write-boundary-policy.ps1, or hook-command-scanner.ps1 is listed. At the time of the check, git status lists only issue.md, the plan, and this file.

## Hashes

The four copies of ux-write-boundary-command.ps1 have the SHA-256 cc63e5627d1e5824b7b7cf6c40e133eda12a458776898e2e4795d0b02b2e3ec8 and 499 lines each.

## Acceptance criteria

The cases pass in the full run that evidence/qa-gates/ records in its latest pester file.

| Criterion | Status | Test |
| --- | --- | --- |
| AC-1 | PASS | gives a record and no target for <Form>; returns the store path as a word for <Form>; adds one record that names the message heredoc when the blind texts give none (ux-write-boundary-command.PlainForms.Tests.ps1, both hook copies). The failure first: fail-before.R1-P1-T1 under evidence/regression-testing/ |
| AC-3 | PASS | denies <Form> <StateCase> with <Code> (enforce-ux-write-boundary.Tests.ps1 in tests/scripts/claude-hooks and tests/scripts/codex-hooks), with and without a run. The failure first: fail-before.R1-P1-T2 under evidence/regression-testing/ |

AC-2, AC-4, AC-5, AC-6, and AC-7 stay checked. Their tests pass in the same run. The refusal-rate figures of AC-6 were not measured again, for the reason that the plan states.
