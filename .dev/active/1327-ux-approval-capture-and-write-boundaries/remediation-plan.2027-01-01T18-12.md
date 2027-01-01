# 2026-12-30-ux-approval-capture-and-write-boundaries - Remediation Plan, Cycle 1

- **Issue:** #1327
- **Parent (optional):** epic `ux-gated-workflow` (epic issue #1325), wave 1
- **Owner:** drmoisan
- **Last Updated:** 2027-01-01
- **Status:** Draft
- **Version:** 1.0
- **Work Mode:** full-feature
- **Remediation-Mode:** proportionate

**Inputs:** `remediation-inputs.2027-01-01T18-12.md` in the feature folder, with the `policy-audit`, `code-review`, and `feature-audit` files of the same stamp. Scope is the two blocking findings F1 and F2. Observations F3 to F8 are out of scope.

**Fail-closed evidence rule:** if a required baseline artifact, gate artifact, or coverage record is missing, the audit verdict must be BLOCKED or INCOMPLETE, never PASS.

**Runtime tier rule:** Runtime tiers: pester=CURRENT, pytest=CURRENT. Test tasks follow the remediation cadence of `## Test Cadence (Mandatory)` in the `atomic-plan-contract` skill: a task check after each task and one remediation gate. No task runs a full suite.

**Definitions:** `FEATURE` is `.dev/active/1327-ux-approval-capture-and-write-boundaries`. `SCRATCH` is `<session scratchpad>/issue-1327/`; every scratch file lives under it and is recorded as the token `SCRATCH`. `SOURCE` is `.claude/hooks/ux-write-boundary-command.ps1`. `COPIES` are `.codex/hooks/ux-write-boundary-command.ps1`, `extensions/drm-harness/resources/claude-customizations/.claude/hooks/ux-write-boundary-command.ps1`, and `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks/ux-write-boundary-command.ps1`. `CMD` is `tests/scripts/claude-hooks/ux-write-boundary-command.Tests.ps1`, which runs every case against the `.claude/hooks` and `.codex/hooks` copies. `CT` is `tests/scripts/claude-hooks/enforce-ux-write-boundary.Targets.Tests.ps1`. `XT` is `tests/scripts/codex-hooks/enforce-ux-write-boundary.Targets.Tests.ps1`. `AC-nn` and `DD-n` are those of `spec.md`.

**Execution note (stated once):** tool routes, launchers, and command-text forms follow the `execution-environment` skill and are not restated. Test suites run only through the test-execution launcher. The host provides `python3` and no `python` command. For a Pester run the `.venv/bin` folder of the item worktree is appended to `PATH`. The executor works in a sibling worktree, so every command uses the sibling-worktree forms with absolute paths. Each task ends with one commit made with `git -C <item worktree> commit -F <message file>`.

**Scope base:** every diff and changed-file list uses the merge base of `origin/epic/ux-gated-workflow-integration` and `HEAD`. No spec criterion text, reason code, deny prefix, exported name, policy file, or generated file changes. The file set is `SOURCE`, `COPIES`, `CMD`, `CT`, `XT`, the two check-offs of P2-T2, and evidence.

**Fixtures:** every command text, path, and name in a new case is synthetic and carries the word `fixture`. Tests create no file. Row labels are words, not option letters, and two rows whose command texts differ only by letter case carry distinct labels, because `tests/scripts/claude-runtime/test-name-uniqueness.Tests.ps1` folds names to upper case.

## Design Rules

### F1: attached redirection (Finding-Scope design)

Settled facts: `Read-CommandLineSegment` of `hook-command-scanner.ps1` returns, for each segment, `Tokens` (quotes removed), `TokenText` (quoted spans intact), and `MaskedText` (each character of a quoted span replaced by one space). `TokenText` and `MaskedText` have equal length and equal character positions, and a backslash with the character after it is copied to both as one pair. Both entry hooks and `CMD` load the scanner file before the command file.

Rule chosen: read the quote state from the scanner record; no guess is made.

1. A live operator is a run of one or two `>` characters in `MaskedText` that is not the second character of a backslash pair, with pairs read left to right as the scanner reads them. A `>` inside a quoted span is a space in `MaskedText` and is never live.
2. For each live operator, read `TokenText` backward from the operator over digits, or over one `&`. When that reaches the start of the text or a whitespace character, the operator already starts a word and nothing changes. Otherwise one space is inserted in the text directly before the operator.
3. The token list of the segment is `ConvertTo-CommandLineToken` of the scanner over the resulting text. The existing redirection loop, the `>&` duplication rule, the pending-operand rule, and the operand resolution run on that list, with one change: the operand part of the operator pattern admits every character, so an operator token whose quoted operand holds whitespace is read as the operator and its operand (the second case of R-002). Nothing else in the loop changes.
4. Fail-closed fallback: when a record has no `TokenText` or `MaskedText` string, or their lengths differ, the function uses `Tokens` and adds one unresolvable record (`Command` `redirection`, `Kind` `substitution`, empty `Operand`) for the segment when a token holds `>` after a character that is not part of an operator at the start of the token.

False-positive cost, exact: a quoted or backslash-escaped `>` is never read as an operator, so `echo "a>b"`, `git commit -m "a -> b"`, and `echo a\>b` stay unclassified. The attached form is now read exactly as the spaced form already is. The only added denials are commands in which the shell grammar gives an unquoted `>` another meaning, namely a comparison inside `[[ ]]` or an arithmetic group written with no space before `>`: the word after it is checked as a write target (denied only when it resolves to a governed path or the receipt store) or, when it holds a variable, a substitution, or a glob, is denied with `UX_BOUNDARY_TARGET_NOT_DERIVABLE` while a run is active. The spaced spelling of the same comparison has that outcome today. Rule 4 applies to no record that the scanner produces.

### F2: options after a prefix word (Finding-Scope contained)

After each prefix word of `$script:UxWriteBoundaryCommandPrefixWord`, the function consumes that word's option tokens, then `NAME=value` tokens, and repeats for a following prefix word, before it reads the command word. The tables are script-scope data in `SOURCE`:

| Prefix word | Flags (no value) | Options that take the next token | Directory options | Other |
| --- | --- | --- | --- | --- |
| `env` | `-i`, `-`, `-0`, `-v`, `--ignore-environment`, `--null`, `--debug` | `-u`, `--unset` | `-C`, `--chdir` | `-S`, `--split-string`: always unresolvable |
| `sudo` | `-A`, `-b`, `-E`, `-H`, `-k`, `-n`, `-P`, `-S`, `--askpass`, `--background`, `--preserve-env`, `--set-home`, `--reset-timestamp`, `--non-interactive`, `--preserve-groups`, `--stdin` | `-u`, `-g`, `-h`, `-p`, `-C`, `-r`, `-t`, `-T`, `-U`, `--user`, `--group`, `--host`, `--prompt`, `--close-from`, `--role`, `--type`, `--command-timeout`, `--other-user` | `-D`, `--chdir` | none |
| `time` | `-p`, `-v`, `-a`, `-q`, `--portability`, `--verbose`, `--append`, `--quiet` | `-f`, `-o`, `--format`, `--output` | none | none |
| `command` | `-p` | none | none | `-v`, `-V`: a lookup; the segment has no command word |
| `nohup` | none | none | none | none |

- Token forms: `--` ends the options of a prefix word. A long option of the table followed by `=` and a value is one token. A short option that takes a value may carry it attached (`-uNAME`). A token of several short letters is accepted when every letter is a flag of that word.
- Directory option: a relative operand of the command in the same segment is unresolvable with `Kind` `relative-after-cd`; an absolute operand is kept; later segments are not affected.
- Fail-closed rule: when a prefix word is followed by an option token that its table does not hold, the command word of the segment is not read. If a later token of the segment has a leaf name in the modelled set (`cp`, `mv`, `tee`, `sed`, `touch`, `mkdir`, `rm`), the function adds one unresolvable record (`Command` the prefix word, `Operand` the option token, `Kind` `substitution`). The split-string option of `env` adds that record in every case. Redirection targets of the segment are still returned. No new `Kind` value and no new record property is introduced.
- False-positive cost, exact: while a run is active, a command with an unmodelled prefix option and a later token named like a modelled command (for example `sudo -l rm`), and every `env -S` command, is denied with `UX_BOUNDARY_TARGET_NOT_DERIVABLE`. With no run the hook gives no output. A prefix word with modelled options before a command outside the modelled set stays unclassified.

### Existing tests that assert the changed behavior

Found by searching `tests/` for the file name, the function names, and the note text. Disposition of each: unchanged, and it must still pass.

- `CMD`: `reads a redirection with a file descriptor, an attached operand, and a quoted operand` (a quoted argument that holds `>` stays an argument), `returns no target for <Command>`, `reads a command behind a prefix word, an assignment, or a path`, `marks a redirection as unresolvable when its operand is <Form>`, `returns two operands of one command in call order`, and `imports nothing and performs no I/O` (a call of a scanner function is not a dot-source and uses no forbidden name).
- `tests/scripts/claude-hooks/ux-write-boundary.Parity.Tests.ps1`: `AC-41 has one hash for <Twin> in every location` and `keeps <Twin> below 500 lines`.
- `tests/scripts/claude-runtime/ux-approve-skill-contract.Tests.ps1` reads the uncovered section and the limit statement of the help block of the command file, so P1-T5 and P1-T6 edit only the `.NOTES` part of that block.
- `tests/scripts/codex-hooks/cross-tree-helper-identity.Tests.ps1` names the twin file.
- No test asserts the superseded note text, and no case of `CT`, `XT`, or the two parent entry suites uses an attached operator or an option after a prefix word.

## Pre-Mortem

- Review checklists: P2-T3 walks the three templates against the diff from the scope base. Likely findings are a copy that differs from `SOURCE`, a note in the help block that still states the old limit, and a table option without a case; P1-T5 and P1-T6 copy in the same task, and the inventory has one row per rule.
- Coverage: the gate P1-T7 runs its unit stage in coverage mode, and P2-T1 reads the line coverage of both twins from that one run. The twin is a new file of this branch, so it is judged against the 85% line threshold; PowerShell has no branch gate. Rows R-009 and R-018 to R-022 reach the fallback and fail-closed statements.
- Mirror parity: `SOURCE` and `COPIES` change together in P1-T5 and in P1-T6; the parity suite, the identity suite, and both push-down resource contract tests are in the gate union. The cycle changes no fact that the execution-environment brief states, so no brief-update task is needed.
- File size: measured before the cycle, `SOURCE` has 312 lines, `CMD` 286, `CT` 348, and `XT` 379. Each stays below the 500-line guidance tier, which the parity suite asserts for the twin. If a count in P2-T1 shows a test file at that tier, the executor stops and reports; the split would be a part file of a parent that the spec inventory lists, and it needs a plan revision.
- Test isolation: the new cases call pure functions with in-memory fixtures and set no global, environment, or location state. The gate uses one `Invoke-PoshQCParallelTest` run and one `pytest -n auto` run, each re-run only after a fix; no Jest file is in the union, so Jest through its normal parallel workers records no selected tests.
- CI-only behavior: the suites under `tests/scripts/claude-hooks` and `tests/scripts/codex-hooks` also run in `poshqc / PowerShell hook suites (Linux)`; the new cases use forward-slash fixture paths, no drive letter, and no backslash path literal. This fast-mode child has no CI run, so integration CI is pending evidence.
- Evidence: every artifact is under `FEATURE/evidence/<kind>/` with a `<name>.<timestamp>.md` name stamped at the write, with `Timestamp:`, `Command:`, `EXIT_CODE:`, and `Output Summary:`; a consumer selects the lexicographically greatest match. No artifact records a host path.

## Implementation Plan (Atomic Tasks)

### Phase 0 — Static Baselines and Baseline Citation

- [x] [P0-T1] Capture the PowerShell static baseline (format in check mode and the analyzer with the repository settings, each file named by path) of `.claude/hooks/ux-write-boundary-command.ps1`, the three `COPIES`, `CMD`, `CT`, and `XT`; acceptance: `FEATURE/evidence/remediation-baseline/static-powershell.<timestamp>.md` records each command, its exit code, and the finding count per file. No test suite runs.
- [x] [P0-T2] Record `FEATURE/evidence/remediation-baseline/baseline-citation.<timestamp>.md`, which cites the orchestration `Phase 0 baseline` artifacts (the lexicographically greatest `FEATURE/evidence/baseline/pester-baseline.*.md` and `pytest-baseline.*.md`) and copies the line coverage of both twins before this cycle from the greatest `FEATURE/evidence/qa-gates/coverage-delta.*.md`; acceptance: the artifact names the three files and both figures.

### Phase 1 — Fail-Before Cases, Correction, and Remediation Gate

- [ ] [P1-T1] [expect-fail] Add the F1 cases of rows R-001 to R-009 to `tests/scripts/claude-hooks/ux-write-boundary-command.Tests.ps1`; acceptance: the cases of R-001, R-002, R-004, R-008, and the first half of R-009 fail on both copies, the cases of R-003 and R-005 to R-007 pass, and `FEATURE/evidence/regression-testing/fail-before.P1-T1.<timestamp>.md` lists each failing case by name with `ExpectedExitCode:` set to the observed non-zero code. P1-T5 makes them pass.
- [ ] [P1-T2] [expect-fail] Add the F2 cases of rows R-010 to R-022 to `tests/scripts/claude-hooks/ux-write-boundary-command.Tests.ps1`; acceptance: the cases of R-010 to R-015 and R-018 to R-020 fail on both copies (the `nohup` row of R-010 passes), the cases of R-016, R-017, R-021, and R-022 pass, and `FEATURE/evidence/regression-testing/fail-before.P1-T2.<timestamp>.md` lists each failing case by name. P1-T6 makes them pass.
- [ ] [P1-T3] [expect-fail] Add the rows of R-023 to R-026 and PF-001 to the existing `AC-35`, `AC-36`, and `AC-38` tables of `tests/scripts/claude-hooks/enforce-ux-write-boundary.Targets.Tests.ps1`; acceptance: every new row that expects a denial (R-023, R-025, R-026) fails, every new row of R-024 and PF-001 passes, and `FEATURE/evidence/regression-testing/fail-before.P1-T3.<timestamp>.md` lists the failing rows. P1-T5 and P1-T6 make them pass.
- [ ] [P1-T4] [expect-fail] Add the same rows of R-023 to R-026 and PF-001 to the matching tables of `tests/scripts/codex-hooks/enforce-ux-write-boundary.Targets.Tests.ps1`; acceptance: as P1-T3, with the Codex deny form of that suite, recorded in `FEATURE/evidence/regression-testing/fail-before.P1-T4.<timestamp>.md`.
- [ ] [P1-T5] Implement rules 1 to 4 of `### F1` in `Get-UxWriteBoundaryCommandTarget` of `.claude/hooks/ux-write-boundary-command.ps1`, replace the `.NOTES` sentence on the unrecognized form with the new rule, and copy the file byte for byte to the three `COPIES`; acceptance: every case of R-001 to R-009 and every F1 row of R-023 to R-026 passes on both runtimes, the parity suite passes, and the only failing cases of the task selection are the F2 cases named in P1-T2 to P1-T4.
- [ ] [P1-T6] Implement the tables and rules of `### F2` in `.claude/hooks/ux-write-boundary-command.ps1` (script-scope table data and the prefix handling of `Get-UxWriteBoundaryCommandTarget`; a private helper function in the same file is permitted), add the prefix-option note to `.NOTES`, and copy the file byte for byte to the three `COPIES`; acceptance: every case of R-001 to R-026 passes, every existing case of `CMD`, `CT`, and `XT` passes unedited, and the parity suite passes.
- [ ] [P1-T7] [phase-gate] Run the remediation gate in phase-gate form (stages 1 to 6 across the repository; unit stage in coverage mode for PowerShell over the union: `CMD`, `CT`, `XT`, `tests/scripts/claude-hooks/enforce-ux-write-boundary.Tests.ps1`, `tests/scripts/codex-hooks/enforce-ux-write-boundary.Tests.ps1`, `tests/scripts/claude-hooks/ux-write-boundary.Parity.Tests.ps1`, `tests/scripts/claude-hooks/PreToolUseDispatch.Parity.Tests.ps1`, `tests/scripts/codex-hooks/cross-tree-helper-identity.Tests.ps1`, `tests/scripts/claude-runtime/ux-approve-skill-contract.Tests.ps1`, `tests/scripts/claude-runtime/enforcement-hooks-no-python-invocation.Tests.ps1`, `tests/scripts/claude-runtime/test-name-uniqueness.Tests.ps1`, `tests/scripts/claude-hooks/enforce-gate-suites.EpicStateIsolation.Discovery.Tests.ps1`, and the pytest files `tests/scripts/dev_tools/test_push_down_claude_resource_contracts.py` and `tests/scripts/dev_tools/test_push_down_codex_and_agents_resource_contracts.py`; stage 6 also runs `scripts/harness-generation/Invoke-HarnessGeneration.ps1` with `-Check` and the Codex generator check); acceptance: `FEATURE/evidence/qa-gates/phase-gate.P1.<timestamp>.md` records the union, zero failing tests read from the JUnit file, no generation drift, and one clean pass.

### Phase 2 — Coverage Record, Criteria, and Self-Review

- [ ] [P2-T1] Record `FEATURE/evidence/qa-gates/coverage-delta.<timestamp>.md` from `artifacts/pester/powershell-coverage.xml` of the P1-T7 run; acceptance: the line coverage of `.claude/hooks/ux-write-boundary-command.ps1` and of `.codex/hooks/ux-write-boundary-command.ps1` is stated as covered and total counts, each at or above 85%, beside the figures of P0-T2, with the logical line count of `SOURCE`, `CMD`, `CT`, and `XT`, each below the 500-line guidance tier.
- [ ] [P2-T2] Check `AC-35` in `FEATURE/spec.md` and the criterion that begins "Claude `Write`, `Edit`, and `NotebookEdit`, Codex `apply_patch`" in `FEATURE/user-story.md`, with no text change; acceptance: `FEATURE/evidence/qa-gates/ac-status.<timestamp>.md` maps each of the two check-offs to the passing cases of R-001 to R-026 in the P1-T7 run, and the diff of the task commit against its parent commit changes, in those two files, only the checkbox state of those two criteria.
- [ ] [P2-T3] Write `FEATURE/evidence/qa-gates/self-review.<timestamp>.md`: resolve the policy-audit, code-review, and feature-audit templates only through `resolve_policy_audit_template_asset` with the selectors `template`, `code-review-template`, and `feature-audit-template`, walk them against the branch diff from the scope base, and record one PASS, FAIL, or N/A row per checklist item, with the rows `Superseded statements` (the `.NOTES` limit sentence; search the repository for the old wording) and `Multi-runtime edge values` (N/A with the reason that the rule is implemented in PowerShell only); acceptance: the artifact records the selector names, no returned path, and no FAIL row. A FAIL row is fixed and P1-T7 is run again before the artifact is rewritten.

## Requirement Test Inventory

Each row names the `It` of its file; a `-ForEach` row is named by its label in parentheses. Where a task text is shorter, this inventory governs. Expected values are relative to the fixture working directory.

- R-001 | F1, AC-35: an attached `>` or `>>` after an unquoted word is a redirection | P1-T1, P1-T5 | TEST: CMD `returns the target of an attached redirection: <Form>` (the > operator after a word `echo fixture>out/fixture.txt`; the >> operator after a word `echo fixture>>out/fixture.log`; a word that ends in a digit `echo fixture2>out/fixture.txt`; two operators in one word `echo fixture>out/fixture-a.txt>out/fixture-b.txt`)
- R-002 | F1 rules 1 and 2: quote state and backslash pairs come from the scanner record | P1-T1, P1-T5 | TEST: CMD `returns the target of an attached redirection: <Form>` (a quoted word before the operator `echo "fixture text">out/fixture.txt`; a quoted operand after the operator `echo fixture>"out/fixture file.txt"`; an escaped backslash before the operator `echo fixture\\>out/fixture.txt`)
- R-003 | F1 rule 2: a descriptor prefix at the start of a word is not split | P1-T1 | TEST: CMD `keeps a descriptor prefix at the start of a word` (`rm src/fixture-a.ts 2>out/fixture-err.log` returns operands `out/fixture-err.log` and `src/fixture-a.ts` only)
- R-004 | F1 rule 3: the word before an attached operator stays an operand of its command | P1-T1, P1-T5 | TEST: CMD `keeps the operand of rm beside an attached redirection` (`rm src/fixture-a.ts>out/fixture.log` returns `out/fixture.log` then `src/fixture-a.ts`)
- R-005 | F1: a `>` in a double-quoted or single-quoted span is not an operator | P1-T1 | TEST: CMD `returns no target for a > that is not an operator: <Form>` (a double-quoted argument `echo "fixture>out/fixture.txt"`; a single-quoted argument `echo 'fixture>>out/fixture.txt'`; a quoted arrow in a message `git commit -m "fixture -> text"`)
- R-006 | F1 rule 1: a backslash-escaped `>` is not an operator | P1-T1 | TEST: CMD `returns no target for a > that is not an operator: <Form>` (an escaped operator `echo fixture\>out/fixture.txt`)
- R-007 | F1 rule 3: an attached descriptor duplication is not a target | P1-T1 | TEST: CMD `returns no target for a > that is not an operator: <Form>` (an attached descriptor duplication `echo fixture>&2`)
- R-008 | F1, AC-36: an attached operator with a variable, a glob, or no operand is unresolvable | P1-T1, P1-T5 | TEST: CMD `marks an attached redirection as unresolvable when its operand is <Form>` (a variable `echo fixture>$FIXTURE_OUT`, kind `variable`; a glob `echo fixture>out/*.txt`, kind `glob`; absent `echo fixture>`, kind `substitution`)
- R-009 | F1 rule 4: a record without scan text fails closed | P1-T1, P1-T5 | TEST: CMD `fails closed for a record without scan text` (a hand-built record with tokens `echo` and `fixture>out/fixture.txt` gives one `redirection` record of kind `substitution` and no target; a hand-built record with tokens `touch` and `src/fixture.ts` gives that target)
- R-010 | F2, AC-35: `env` options are consumed before the command word | P1-T2, P1-T6 | TEST: CMD `reads the command behind <Prefix>` (env with the unset option `env -u FIXTURE_NAME rm src/fixture.ts`; env with the long unset option `env --unset FIXTURE_NAME rm src/fixture.ts`; env with an inline long value `env --unset=FIXTURE_NAME rm src/fixture.ts`; env with an attached short value `env -uFIXTURE_NAME rm src/fixture.ts`; env with the ignore option and an assignment `env -i FIXTURE=1 rm src/fixture.ts`; nohup without an option `nohup rm src/fixture.ts`)
- R-011 | F2, AC-35: `sudo` options, a flag cluster, and `--` are consumed | P1-T2, P1-T6 | TEST: CMD `reads the command behind <Prefix>` (sudo with the user option `sudo -u fixture-user rm src/fixture.ts`; sudo with a flag and the group option `sudo -n -g fixture-group rm src/fixture.ts`; sudo with a flag cluster `sudo -En rm src/fixture.ts`; sudo with the end-of-options marker `sudo -- rm src/fixture.ts`)
- R-012 | F2, AC-35: `time` and `command` options are consumed | P1-T2, P1-T6 | TEST: CMD `reads the command behind <Prefix>` (time with the portability option `time -p rm src/fixture.ts`; time with the format option `time -f fixture-format rm src/fixture.ts`; command with the default-path option `command -p rm src/fixture.ts`)
- R-013 | F2: two prefix words, each with options | P1-T2, P1-T6 | TEST: CMD `reads the command behind <Prefix>` (two prefix words with options `sudo -u fixture-user env -u FIXTURE_NAME rm src/fixture.ts`)
- R-014 | F2, AC-36: a relative operand behind a directory option is unresolvable | P1-T2, P1-T6 | TEST: CMD `marks a relative operand behind a directory option of <Prefix> as unresolvable` (env short `env -C src rm fixture.ts`; env long inline `env --chdir=src rm fixture.ts`; sudo short `sudo -D src rm fixture.ts`; sudo long `sudo --chdir src rm fixture.ts`; each kind `relative-after-cd`, operand `fixture.ts`)
- R-015 | F2: an absolute operand behind a directory option is kept | P1-T2, P1-T6 | TEST: CMD `resolves an absolute operand behind a directory option`
- R-016 | F2: a directory option does not affect a later segment | P1-T2 | TEST: CMD `limits a directory option to its own segment` (`env -C src true && rm fixture.ts` returns the target `fixture.ts`)
- R-017 | F2: a redirection target beside an unmodelled prefix option is still returned | P1-T2 | TEST: CMD `keeps a redirection target beside an unmodelled prefix option` (`sudo -s ls > out/fixture.txt` returns the target `out/fixture.txt` and no unresolvable record)
- R-018 | F2 fail-closed rule: an unmodelled option before a modelled command word | P1-T2, P1-T6 | TEST: CMD `marks <Form> behind a prefix word as unresolvable` (an unmodelled option `sudo -s rm src/fixture.ts`, operand `-s`; a cluster with an unmodelled letter `sudo -Es rm src/fixture.ts`; an option of nohup `nohup --fixture-option rm src/fixture.ts`; the chroot option `sudo -R /synthetic-root rm src/fixture.ts`; each with `Command` the prefix word, kind `substitution`, and no target)
- R-019 | F2 fail-closed rule: the split-string option of `env` | P1-T2, P1-T6 | TEST: CMD `marks <Form> behind a prefix word as unresolvable` (the split-string option `env -S "rm src/fixture.ts"`; the long split-string option `env --split-string="rm src/fixture.ts"`)
- R-020 | F2, AC-40: an uncovered form behind a prefix option is reported | P1-T2, P1-T6 | TEST: CMD `reports an uncovered form behind a prefix option` (`env -u FIXTURE_NAME npm run fixture-build` gives form `package-script`)
- R-021 | F2 negative: a modelled prefix option before a command outside the modelled set gives no record | P1-T2 | TEST: CMD `returns no record for <Form>` (`env -u FIXTURE_NAME cat src/fixture.ts`; `sudo -u fixture-user ls src`; `time -p ls src`; `nohup sleep 1`; `env -i`; a value option at the end of the segment `env -u`)
- R-022 | F2 negative: a lookup and an unmodelled option with no modelled command word give no record | P1-T2 | TEST: CMD `returns no record for <Form>` (the lookup option of command `command -v rm`; the verbose lookup option of command `command -V rm`; `sudo -l`; `sudo -s ls src`)
- R-023 | AC-35 on both runtimes: attached `>` and `>>` and a prefix option on a production path are denied | P1-T3, P1-T4, P1-T5, P1-T6 | TEST: CT, XT `AC-35 <Outcome> <Command> on a <PathKind> path` (denies the attached > redirection `echo fixture>src/main/fixture.ts`; denies the attached >> redirection `echo fixture>>src/main/fixture.ts`; denies rm behind env with the unset option `env -u FIXTURE_NAME rm -rf src/main/fixture-folder`; denies rm behind sudo with the user option `sudo -u fixture-user rm -rf src/main/fixture-folder`; denies rm behind time with the portability option `time -p rm src/main/fixture.ts`)
- R-024 | AC-35 negative on both runtimes: the same forms on an ungoverned path, a quoted `>`, and a read-only command are not denied | P1-T3, P1-T4 | TEST: CT, XT `AC-35 <Outcome> <Command> on a <PathKind> path` (gives no output for the attached > redirection on an other path `echo fixture>docs/fixture.md`; for a quoted argument that holds > `echo "fixture>src/main/fixture.ts"`; for cat behind env with the unset option `env -u FIXTURE_NAME cat src/main/fixture.ts`)
- PF-001 | F2, AC-35 negative on both runtimes: a modelled command behind a prefix option on an ungoverned path is not denied | P1-T3, P1-T4 | TEST: CT, XT `AC-35 <Outcome> <Command> on a <PathKind> path` (gives no output for touch behind env with the unset option on an other path `env -u FIXTURE_NAME touch docs/fixture.md`)
- R-025 | AC-36 on both runtimes: the new unresolvable forms deny with `UX_BOUNDARY_TARGET_NOT_DERIVABLE` | P1-T3, P1-T4, P1-T5, P1-T6 | TEST: CT, XT `AC-36 denies <Kind>` (an attached redirection to a variable `echo fixture>$FIXTURE_OUT`; an option of a prefix word that is not modelled `sudo -s rm -rf src/main/fixture-folder`; a relative operand behind env with the directory option `env -C src rm fixture.ts`)
- R-026 | AC-38 on both runtimes: an attached redirection into the receipt store is denied with no run | P1-T3, P1-T4, P1-T5 | TEST: CT, XT `AC-38 denies <Tool> under the fixture store <StateCase>` (Bash with an attached redirection, with no run, `echo fixture>~/.drm-harness/ux-approval/fixture.json`)
- R-027 | AC-41: the four copies are byte-identical and the twin stays below the 500-line guidance tier | P1-T5, P1-T6, P1-T7 | TEST: `tests/scripts/claude-hooks/ux-write-boundary.Parity.Tests.ps1` `AC-41 has one hash for <Twin> in every location` and `keeps <Twin> below 500 lines`, unedited
- R-028 | Inputs, Do Not Do: reason codes, the deny prefix, exported names, and the help-block uncovered section are unchanged | P1-T5, P1-T6, P1-T7 | TEST: CT, XT `denies with exactly <Code>` and `tests/scripts/claude-runtime/ux-approve-skill-contract.Tests.ps1`, unedited

## Write Set

- `.claude/hooks/ux-write-boundary-command.ps1` (modify)
- `.codex/hooks/ux-write-boundary-command.ps1` (modify)
- `extensions/drm-harness/resources/claude-customizations/.claude/hooks/ux-write-boundary-command.ps1` (modify)
- `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks/ux-write-boundary-command.ps1` (modify)
- `tests/scripts/claude-hooks/ux-write-boundary-command.Tests.ps1` (modify)
- `tests/scripts/claude-hooks/enforce-ux-write-boundary.Targets.Tests.ps1` (modify)
- `tests/scripts/codex-hooks/enforce-ux-write-boundary.Targets.Tests.ps1` (modify)
- `.dev/active/1327-ux-approval-capture-and-write-boundaries/spec.md` (modify)
- `.dev/active/1327-ux-approval-capture-and-write-boundaries/user-story.md` (modify)
- `.dev/active/1327-ux-approval-capture-and-write-boundaries/evidence/**` (create)

## Test Plan

- Unit: the cases of `## Requirement Test Inventory` in `CMD`, `CT`, and `XT`; fail-before runs in P1-T1 to P1-T4 and the pass-after run in P1-T7.
- Integration: none locally; the integration and golden lanes run in CI only.
- Coverage evidence: `FEATURE/evidence/remediation-baseline/baseline-citation.<timestamp>.md` (before) and `FEATURE/evidence/qa-gates/coverage-delta.<timestamp>.md` (after), both twins against the 85% line threshold.

## Open Questions / Notes

- The `-o` option of `time` names a file that `time` writes. It is consumed as an option value and is not a modelled write command; this is of the class of observation F3 and is out of scope.
- The parser probes of Appendix B of `policy-audit.2027-01-01T18-12.md` for F1 and F2 are the cases of R-001, R-010, R-011, and R-012 with fixture names.
