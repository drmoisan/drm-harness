Timestamp: 2027-01-01T22-39
Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath <the eight files named below>
EXIT_CODE: 1
ExpectedExitCode: 1
Output Summary:
- State: the committed reader fix of 27f2fcd04, without the CRLF rule of R3 and without G1 to G4. No production file is changed since.
- Files:
  - `tests/scripts/claude-hooks/hook-command-payload.LineContinuation.Tests.ps1`
  - `tests/scripts/claude-hooks/hook-command-consumers.Issue1367.Tests.ps1`
  - `tests/scripts/claude-hooks/enforce-epic-merge-gate.MultipleMerge.Tests.ps1`
  - `tests/scripts/codex-hooks/enforce-epic-merge-gate-multiple-merge.Tests.ps1`
  - `tests/scripts/claude-hooks/enforce-epic-merge-gate-direct.MultipleTarget.Tests.ps1`
  - `tests/scripts/claude-hooks/enforce-pr-author-skill.MultipleCommand.Tests.ps1`
  - `tests/scripts/claude-hooks/enforce-epic-merge-gate.ReviewGuard.Tests.ps1`
  - `tests/scripts/codex-hooks/enforce-epic-merge-gate-review.Tests.ps1`
- Every failure is on an assertion. MM-08, MM-09, DM-02, DM-03, and PA-02 pass in full. All four DM-01 collision rows fail (leg and full gate, both runtimes).
- The six changed review rows fail in both runtimes, because those suites still receive no G1 denial.

Counts for each ID:

- totals pass: 3060, fail: 806 non-assertion failures 0
- DM-01 fail: 24
- DM-02 pass: 16
- DM-03 pass: 4
- GC-01 pass: 14
- GC-02 pass: 16
- GC-03 pass: 16
- GC-04 pass: 2
- GC-05 pass: 2
- GC-06 pass: 4
- GC-07 pass: 4
- GC-08 pass: 2
- GC-09 pass: 4
- GC-10 pass: 2
- GC-11 pass: 4
- GC-12 pass: 2
- GC-13 fail: 2
- LC-01 pass: 4
- LC-02 pass: 4
- LC-03 pass: 4
- LC-04 pass: 4
- LC-05 pass: 4
- LC-06 pass: 16
- LC-07 pass: 12
- LC-08 pass: 88
- LC-09 pass: 88
- LC-10 pass: 16
- LC-11 pass: 12
- LC-12 pass: 12
- LC-13 pass: 16
- LC-14 pass: 1396
- LC-15 pass: 20
- LC-16 pass: 2
- LC-17 pass: 4
- LC-18 pass: 2
- LC-19 pass: 304
- LC-20 pass: 124, fail: 180
- LC-21 pass: 112, fail: 400
- MM-01 fail: 30
- MM-02 fail: 48
- MM-03 fail: 46
- MM-04 fail: 8
- MM-05 fail: 16
- MM-06 fail: 8
- MM-07 fail: 10
- MM-08 pass: 84
- MM-09 pass: 4
- PA-01 fail: 18
- PA-02 pass: 11
- PA-03 fail: 4
- other pass: 625, fail: 12

Failing titles for each ID (LC-20 and LC-21 as contexts and run lengths):

### RG-nokey (6 rows)

- enforce-epic-merge-gate review guard.RG-nokey-chain-semicolon
- enforce-epic-merge-gate review guard.RG-nokey-chain-and
- enforce-epic-merge-gate review guard.RG-nokey-chain-or
- enforce-epic-merge-gate review guard.RG-nokey-chain-background
- enforce-epic-merge-gate review guard.RG-nokey-chain-newline
- enforce-epic-merge-gate review guard.RG-nokey-chain-second-bare

### RGC-nokey (6 rows)

- Codex enforce-epic-merge-gate review guard.RGC-nokey-chain-semicolon
- Codex enforce-epic-merge-gate review guard.RGC-nokey-chain-and
- Codex enforce-epic-merge-gate review guard.RGC-nokey-chain-or
- Codex enforce-epic-merge-gate review guard.RGC-nokey-chain-background
- Codex enforce-epic-merge-gate review guard.RGC-nokey-chain-newline
- Codex enforce-epic-merge-gate review guard.RGC-nokey-chain-second-bare

### DM-01 (24 rows)

- direct leg with more than one target, claude copy.DM-01 the leg denies two merges, semicolon
- direct leg with more than one target, claude copy.DM-01 the leg denies two merges, 2 before LF
- direct leg with more than one target, claude copy.DM-01 the leg denies two pulls, semicolon
- direct leg with more than one target, claude copy.DM-01 the leg denies two pulls, 2 before LF
- direct leg with more than one target, claude copy.DM-01 the leg denies relative and absolute target under a shallow root
- direct leg with more than one target, claude copy.DM-01 the leg denies readable, then unreadable target
- direct leg with more than one target, claude copy.DM-01 the full gate denies two merges, semicolon
- direct leg with more than one target, claude copy.DM-01 the full gate denies two merges, 2 before LF
- direct leg with more than one target, claude copy.DM-01 the full gate denies two pulls, semicolon
- direct leg with more than one target, claude copy.DM-01 the full gate denies two pulls, 2 before LF
- direct leg with more than one target, claude copy.DM-01 the full gate denies relative and absolute target under a shallow root
- direct leg with more than one target, claude copy.DM-01 the full gate denies readable, then unreadable target
- direct leg with more than one target, codex copy.DM-01 the leg denies two merges, semicolon
- direct leg with more than one target, codex copy.DM-01 the leg denies two merges, 2 before LF
- direct leg with more than one target, codex copy.DM-01 the leg denies two pulls, semicolon
- direct leg with more than one target, codex copy.DM-01 the leg denies two pulls, 2 before LF
- direct leg with more than one target, codex copy.DM-01 the leg denies relative and absolute target under a shallow root
- direct leg with more than one target, codex copy.DM-01 the leg denies readable, then unreadable target
- direct leg with more than one target, codex copy.DM-01 the full gate denies two merges, semicolon
- direct leg with more than one target, codex copy.DM-01 the full gate denies two merges, 2 before LF
- direct leg with more than one target, codex copy.DM-01 the full gate denies two pulls, semicolon
- direct leg with more than one target, codex copy.DM-01 the full gate denies two pulls, 2 before LF
- direct leg with more than one target, codex copy.DM-01 the full gate denies relative and absolute target under a shallow root
- direct leg with more than one target, codex copy.DM-01 the full gate denies readable, then unreadable target

### PA-01 (4 rows)

- enforce-pr-author-skill one command for each text.PA-01 denies two creates, semicolon
- enforce-pr-author-skill one command for each text.PA-01 denies two creates, 2 before LF
- enforce-pr-author-skill one command for each text.PA-01 denies create, then label edit, semicolon
- enforce-pr-author-skill one command for each text.PA-01 denies create, then label edit, 2 before LF
