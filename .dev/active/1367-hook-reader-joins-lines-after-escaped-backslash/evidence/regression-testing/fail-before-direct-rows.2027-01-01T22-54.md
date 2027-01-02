Timestamp: 2027-01-01T22-54
Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/claude-hooks/enforce-epic-merge-gate-direct.MultipleTarget.Tests.ps1
EXIT_CODE: 1
ExpectedExitCode: 1
Output Summary:
- State: the committed hooks of P1-T8, without G3. This run replaces the DM-01 pull rows of `fail-before-gate-rules.2027-01-01T22-39.md`, whose text was corrected in P1-T9.
- File: `tests/scripts/claude-hooks/enforce-epic-merge-gate-direct.MultipleTarget.Tests.ps1`.
- 30 passed, 20 failed, all on assertions. DM-02 (20) and DM-03 (4) pass. All four collision rows fail.
- The row "two pulls, 2 before LF" passes without G3. With the fixed reader the first subcommand is the word `pull` with an attached backslash, so the pull of `/int` is the only pull in the text and the first evaluation denies it. The row stays as a control of the spec text.

Failing titles:

- direct leg with more than one target, claude copy.DM-01 the leg denies two merges, semicolon
- direct leg with more than one target, claude copy.DM-01 the leg denies two merges, 2 before LF
- direct leg with more than one target, claude copy.DM-01 the leg denies two pulls, semicolon
- direct leg with more than one target, claude copy.DM-01 the leg denies relative and absolute target under a shallow root
- direct leg with more than one target, claude copy.DM-01 the leg denies readable, then unreadable target
- direct leg with more than one target, claude copy.DM-01 the full gate denies two merges, semicolon
- direct leg with more than one target, claude copy.DM-01 the full gate denies two merges, 2 before LF
- direct leg with more than one target, claude copy.DM-01 the full gate denies two pulls, semicolon
- direct leg with more than one target, claude copy.DM-01 the full gate denies relative and absolute target under a shallow root
- direct leg with more than one target, claude copy.DM-01 the full gate denies readable, then unreadable target
- direct leg with more than one target, codex copy.DM-01 the leg denies two merges, semicolon
- direct leg with more than one target, codex copy.DM-01 the leg denies two merges, 2 before LF
- direct leg with more than one target, codex copy.DM-01 the leg denies two pulls, semicolon
- direct leg with more than one target, codex copy.DM-01 the leg denies relative and absolute target under a shallow root
- direct leg with more than one target, codex copy.DM-01 the leg denies readable, then unreadable target
- direct leg with more than one target, codex copy.DM-01 the full gate denies two merges, semicolon
- direct leg with more than one target, codex copy.DM-01 the full gate denies two merges, 2 before LF
- direct leg with more than one target, codex copy.DM-01 the full gate denies two pulls, semicolon
- direct leg with more than one target, codex copy.DM-01 the full gate denies relative and absolute target under a shallow root
- direct leg with more than one target, codex copy.DM-01 the full gate denies readable, then unreadable target
