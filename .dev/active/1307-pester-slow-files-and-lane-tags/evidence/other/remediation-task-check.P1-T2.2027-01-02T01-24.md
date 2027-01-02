Timestamp: 2027-01-02T01-24
Command: mcp run_poshqc_format and run_poshqc_analyze on the changed test folder; `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath enforce-gate-suites.EpicStateIsolation.{SyntaxIndex,HookReference,Branches,Predicate}.Tests.ps1 (in tests/scripts/claude-hooks)`
EXIT_CODE: 1
ExpectedExitCode: 1
Output Summary: format changed no file, analyze has no finding; 159 cases, 154 passed, 5 failed as expected because their code is added in P1-T3 and P1-T4; HookReference, Branches, and Predicate pass unedited (76 cases).

## Chosen forms (DD-1)

- Plain type lists (commands, assignments, hashtables, member invocations, functions, constant strings, expandable strings, variables): `FindAll` with a native delegate of `IsInstanceOfType`.
- The mixed string list and every subset list (literals without barewords, hook candidates, dot-source and load commands, commands by name, member assignments, member calls, conditional statements): one predicate per kind, compiled from a `System.Linq.Expressions` lambda. No script filter was needed.

## List comparison

A SCRATCH script compares each list with a `FindAll` call that uses a script predicate, by node identity and order, over the 456 saved suites: 22 kinds, both nesting settings, 20064 comparisons, 545151 nodes, 0 differences.

## Hook-reference records

The epic guard snapshot of this step (581 reference records, and every other line) has SHA-256 `16cbb566462e592acb10c4ba895c0607ac8b3d5dc550e4ee43c43246c5ad750f`, equal to the before value of [P0-T2].

## Expected failures that remain

- SIX-RESET (the library-directory memo, P1-T4)
- SIX-FINDING-REUSE (P1-T3)
- SIX-SUITE-REUSE, SIX-SUCCESSOR-ONCE, SIX-CLOSURE-SHARED-NODE (P1-T4)
