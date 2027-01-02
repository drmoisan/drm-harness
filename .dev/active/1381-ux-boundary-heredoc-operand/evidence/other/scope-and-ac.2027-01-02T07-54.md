# Scope and acceptance criteria (issue #1381)

Timestamp: 2027-01-02T07-54
Command: git merge-base origin/epic/ux-gated-workflow-integration HEAD; git diff --name-status 128a6b99208422720a4fca8f44d0ac510fab9cb9; git status --porcelain
EXIT_CODE: 0
Output Summary: Each changed path is in the Write Set. The four copies of STRUCT and of CMD have equal hashes. AC-1 to AC-7 pass and are checked in issue.md.
Merge base: 128a6b99208422720a4fca8f44d0ac510fab9cb9
Head: 13f19737a3512c99c3712fa430013e5079f43527

## Changed paths outside the feature folder

- M .claude/hooks/ux-write-boundary-command-structure.ps1
- M .claude/hooks/ux-write-boundary-command.ps1
- M .codex/hooks/ux-write-boundary-command-structure.ps1
- M .codex/hooks/ux-write-boundary-command.ps1
- A .dev/potential/promoted/2027-01-02-ux-boundary-heredoc-operand.md
- M extensions/drm-harness/resources/claude-customizations/.claude/hooks/ux-write-boundary-command-structure.ps1
- M extensions/drm-harness/resources/claude-customizations/.claude/hooks/ux-write-boundary-command.ps1
- M extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks/ux-write-boundary-command-structure.ps1
- M extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks/ux-write-boundary-command.ps1
- M tests/scripts/claude-hooks/enforce-ux-write-boundary.Tests.ps1
- M tests/scripts/claude-hooks/ux-write-boundary-command-structure.Tests.ps1
- M tests/scripts/claude-hooks/ux-write-boundary-command.PlainForms.Tests.ps1
- M tests/scripts/codex-hooks/enforce-ux-write-boundary.Tests.ps1

Each other changed path is under .dev/active/1381-ux-boundary-heredoc-operand/. No copy of enforce-ux-write-boundary.ps1 or of ux-write-boundary-command-scan.ps1 is listed. At the time of the check, git status lists only issue.md and this file.

## Hashes

| File | SHA-256 | Lines |
| --- | --- | --- |
| .claude/hooks/ux-write-boundary-command-structure.ps1 | c17a8ae7e8744e02059b9957181de03802b8fc9b74020f794d625c64f53fb074 | 432 |
| .codex/hooks/ux-write-boundary-command-structure.ps1 | c17a8ae7e8744e02059b9957181de03802b8fc9b74020f794d625c64f53fb074 | 432 |
| extensions/drm-harness/resources/claude-customizations/.claude/hooks/ux-write-boundary-command-structure.ps1 | c17a8ae7e8744e02059b9957181de03802b8fc9b74020f794d625c64f53fb074 | 432 |
| extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks/ux-write-boundary-command-structure.ps1 | c17a8ae7e8744e02059b9957181de03802b8fc9b74020f794d625c64f53fb074 | 432 |
| .claude/hooks/ux-write-boundary-command.ps1 | cd6914084a1a084e819468464528b7c17c448e10ec4b51dea9627b4074028948 | 499 |
| .codex/hooks/ux-write-boundary-command.ps1 | cd6914084a1a084e819468464528b7c17c448e10ec4b51dea9627b4074028948 | 499 |
| extensions/drm-harness/resources/claude-customizations/.claude/hooks/ux-write-boundary-command.ps1 | cd6914084a1a084e819468464528b7c17c448e10ec4b51dea9627b4074028948 | 499 |
| extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks/ux-write-boundary-command.ps1 | cd6914084a1a084e819468464528b7c17c448e10ec4b51dea9627b4074028948 | 499 |

## Acceptance criteria

The plain-forms cases are in tests/scripts/claude-hooks/ux-write-boundary-command.PlainForms.Tests.ps1 and run on both hook copies. The hook cases are in tests/scripts/claude-hooks and tests/scripts/codex-hooks, enforce-ux-write-boundary.Tests.ps1. All pass in evidence/qa-gates/pester.2027-01-02T07-54.md.

| Criterion | Status | Test or evidence |
| --- | --- | --- |
| AC-1 | PASS | gives a record and no target for <Form>; decides <Position> as <Expected>; the failure first: evidence/regression-testing/fail-before.P1-T2.2027-01-02T07-23.md |
| AC-2 | PASS | gives a record and no target for <Form> (redirection and command-word rows); decides <Position> as <Expected>. Read as decision MS-6 confirms: at a command-word position that the reader identifies |
| AC-3 | PASS | denies <Form> <StateCase> with <Code>, on both runtimes, with and without a run |
| AC-4 | PASS | keeps <Form> without a record; keeps the exact target of <Form>; gives no output during a run for <Form> |
| AC-5 | PASS | evidence/other/hidden-operand-search.2027-01-02T07-22.md; the corrections: returns the store path as a word for <Form>, and the H2 row of gives a record and no target for <Form> |
| AC-6 | PASS | evidence/other/refusal-rate.2027-01-02T07-28.md: 2561 of 21226 beside 2557 of 21720 |
| AC-7 | PASS | states <Item> in the help block; AC-41 has one hash for <Twin> in every location; the hashes above |
