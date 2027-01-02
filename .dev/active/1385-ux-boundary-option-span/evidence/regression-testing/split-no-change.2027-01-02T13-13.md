# Split of COMMAND without a change of behavior (issue #1385, P1-T1)

Timestamp: 2027-01-02T13-13
Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath <13 files below>; the same launcher with jest and pytest and the files below; poetry run python -m scripts.dev_tools.generate_codex_agent_variants --check
EXIT_CODE: 0
Output Summary: Pester 3926 passed, 0 failed, 0 skipped; Jest 8 passed, 0 failed; pytest 30 passed, 0 failed; the manifest check exits 0. The eight tables and five functions of WORDS are text-identical to those removed from COMMAND, and the two functions that stay in COMMAND did not change.

- Text identity (syntax-tree comparison of each statement with COMMAND before the split): PrefixWord, ReservedWord, PrefixOption, Shell, Interpreter, InlineFlag, ScriptSuffix, and ValueOption of `$script:UxWriteBoundaryCommand*`; `Get-UxWriteBoundaryCommandLeaf`, `Resolve-UxWriteBoundaryCommandOperand`, `Get-UxWriteBoundaryCommandOperand`, `Get-UxWriteBoundaryCommandUncoveredForm`, `Read-UxWriteBoundaryCommandPrefix`: identical, and removed from COMMAND. No statement is missing.
- Lines: WORDS 258, COMMAND 285 (499 before). No bound is raised.
- Changes of existing tests: load lines (command, structure twice, PlainForms, ProbeTable), list entries (parity, cross-tree identity, skill contract, placement, Jest), the Jest path count 65 to 66, the help text of the parity suite, and WORDS as a second subject of the two purity tests. The scan suite loads no COMMAND and needs no change.
- Pester files: ux-write-boundary-command, -command-scan, -command-structure, -command.PlainForms, -command.ProbeTable, ux-write-boundary.Parity, enforce-ux-write-boundary and enforce-ux-write-boundary.Targets in both hook test folders, cross-tree-helper-identity, ux-approve-skill-contract, hook-dependency-guard-completeness.
- pytest files: test_ux_epic_pack_manifest_placement.py, test_execution_environment_brief_contracts.py. Jest file: codex-only-ux-install.test.ts.
- Brief: the generator reports no drift with and without -Check; the Codex bundle copy equals its source.
- Static: formatter 0 of 39 files to rewrite, analyzer 0 findings, black, ruff, and pyright exit 0, prettier, eslint, and tsc exit 0.
- The queue of the machine test lock was full three times (exit code 75); the same command ran afterwards.
