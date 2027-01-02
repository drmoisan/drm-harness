# ux-boundary-heredoc-operand (Plan)

- **Issue:** #1381
- **Parent (optional):** epic #1325
- **Owner:** drmoisan
- **Last Updated:** 2027-01-02T01-49
- **Status:** Draft
- **Version:** 1.0
- **Work Mode:** minor-audit

## Scope and Design

Requirements come only from `## Acceptance Criteria` of `issue.md` in the feature folder (AC-1 to AC-7). `<FEATURE>` is `.dev/active/1381-ux-boundary-heredoc-operand`. The design is in the research file under `<FEATURE>/research/`; its `## Orchestrator Addendum` takes precedence over the text above it. No `spec.md` or `user-story.md` is created.

Terms:

- SPAN is the word `"$(cat <<'WORD' ... WORD )"`; SPAN(x) is a SPAN whose body is x. STORE is a path under the approval receipt store.
- STRUCT is `ux-write-boundary-command-structure.ps1` and CMD is `ux-write-boundary-command.ps1`. Each has four byte-identical copies, the **four locations**: `.claude/hooks`, `.codex/hooks`, `extensions/drm-harness/resources/claude-customizations/.claude/hooks`, and `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks`.
- H1 is a live `$( )` as an operand or before one, H2 is a live `$( )` attached to a redirection operand, and H3 is a literal STORE path after a prefix word with an option that is not modelled.

Design:

- STRUCT writes each character of a SPAN as `$` instead of `x`, at the same length. A run of 15 or more `$` marks a SPAN, because the shortest one holds 15 characters between its quotes; a user variable such as `rm $NAME` keeps its record of kind `variable`.
- A new pure function of STRUCT, `Test-UxWriteBoundaryCommandSpanOperand`, decides whether a SPAN stands in a counted position. When it does, CMD returns the quote-blind result of rule Q for the whole original text, so rule S sees a STORE path of the body.
- `enforce-ux-write-boundary.ps1` and `ux-write-boundary-command-scan.ps1` are not edited: the entry file already handles an unresolvable record with a `Word` list, and the scan file copies the `$` run unchanged.

**Scope choice (confirmed by the main session, decision MS-6).** In AC-2, "a command-word position" means a command-word position that the reader identifies. [P1-T5] alone holds the choice of counted positions. Changing it means editing that task and its inventory rows R-001 to R-006.

- Counted: operands of modelled write commands (the `cp` source and the target directory of `cp` and `mv` in every spelling included); operands of output redirections; a command word that is or holds a SPAN, which in a text of plain forms always gives at least one record, also for a split name or a body such as `ls`; and each argument after a prefix word with an option that is not modelled.
- Not counted: the `sed` script text, `sed` without an in-place option, other option values (`touch -d`, `touch -r`, `mkdir -m`, `cp -S`), input redirection words, and every argument of a command that is not modelled.
- Accepted consequence: one call that holds both a commit message and a counted SPAN is refused as a whole while a run is active.
- Limits stated in the help block: the exclusions above; an option name of a modelled command that is itself hidden in a SPAN (the `sed` in-place option, or a target-directory option such as `cp -`SPAN(t)); a command word that holds a SPAN where no command word is read, which is a text outside the plain forms and a word after a prefix word with an option that is not modelled: rule Q reads the whole text, so SPAN(rm) gives a record there, and a split name or a body that names no modelled command gives none; a STORE path split between literal text and a SPAN, which gives a record during a run but is not recognized as a STORE path without one; and a text that a shell runs as an argument of `sh -c`, `bash -c`, or `eval`, literal or in a SPAN: the reader does not model this position, so `sh -c` and `bash -c` give only the uncovered form `inline-program`, `eval` gives nothing, and the reader is not extended.

Execution rules:

- Toolchain routes, launchers, command-text limits, and the batch budget are those of the `execution-environment` skill. `SCRATCH` is `<session scratchpad>/issue-1381/`.
- Each task is followed by the task check of `## Test Cadence (Mandatory)` in the `atomic-plan-contract` skill. A task check between [P1-T2] and [P1-T7] may fail only in cases named in the fail-before artifacts.
- Runtime tiers: `pester=CURRENT`, recorded in the `test-cadence-tier` file under `<FEATURE>/evidence/baseline/`. This item is a fast-mode epic child with `child_ci: integration_only`: the Phase 0 Pester baseline and the final QA run are local full runs, and the plan opens no pull request and starts no CI run.
- The scope base is the merge base of `origin/epic/ux-gated-workflow-integration` and `HEAD`. PowerShell is the only changed language.
- Every hook edit changes the `.claude/hooks` file and byte-copies it to the other three locations in the same task.
- All command texts, paths, and names in tests are synthetic fixtures labeled as fixtures; no approval receipt is created or read.
- The records of #1327, the integration worktree, and the epic checkpoint are not edited.
- When a hook refuses a call, only the form that the refusal documents is used; otherwise the executor stops and reports. Probe texts go into files, never into shell command text. Reports describe a refusal without quoting its deny prefix.

## Overlap with #1328

The plan of #1328 has no `## Write Set` section, so its `Files:` lists and `Existing tests updated` lists were read. Hook files it writes: the new `enforce-ux-agent-write-scope.ps1` and `pretooluse-dispatch.json` in `.claude/hooks` and the Claude bundle. Hook tests it writes: `enforce-ux-agent-write-scope.Tests.ps1`, `ux-hooks.Registration.Tests.ps1`, `hook-dependency-failure.Claude.Tests.ps1`, `cleanup-merged-worktrees-workflow.EndToEnd.Tests.ps1`, and `PreToolUseDispatch.ParityCorpus.Claude.ps1`. It also writes the brief copies, the parity matrix, pack manifests, skills, agents, and routing files.

No path of `## Write Set` below is in those lists, and this plan edits none of those files. `ux-write-boundary.Parity.Tests.ps1` is listed there as unchanged and is unchanged here. The reader behavior that #1328 relies on, a `pwsh` call with one single-quoted argument and no output redirection, holds no SPAN and no live `$( )`, so it does not change.

## Implementation Plan

### Phase 0 — Baseline Capture

- [x] [P0-T1] Record the PowerShell static baseline for the `.claude/hooks` and `.codex/hooks` copies of STRUCT and CMD and the four test files of `## Write Set` in `<FEATURE>/evidence/baseline/static-powershell.<timestamp>.md`: a non-writing format comparison (`Invoke-Formatter` output against file content) and an `Invoke-ScriptAnalyzer` run with `scripts/powershell/PoshQC/settings/pssa.settings.psd1`, both from a helper under `SCRATCH`. Type checking is not applicable. Acceptance: the artifact carries `Timestamp:`, `Command:`, `EXIT_CODE:`, and `Output Summary:` with the count of files that differ and the finding count, and `git status --porcelain` lists no change to these files.
- [x] [P0-T2] Record the `Phase 0 baseline` Pester run (one full `pester` launcher run, lanes excluded) in `<FEATURE>/evidence/baseline/pester.<timestamp>.md`. Acceptance: the artifact carries the four required fields, `Duration seconds:`, pass and fail counts, repo-wide line coverage, and the line coverage of STRUCT and CMD in `.claude/hooks` and `.codex/hooks`, read from `artifacts/pester/powershell-coverage.xml`.
- [x] [P0-T3] Run the before step of the AC-6 measurement and record `<FEATURE>/evidence/other/refusal-rate-before.<timestamp>.md`.
  - Method: the definitions of `### Refusal-rate measurement (R-C)` in `.dev/active/1327-ux-approval-capture-and-write-boundaries/remediation-plan.2027-01-02T03-04.md`: distinct Bash command strings of the Claude Code session transcripts of this machine, compared by SHA-256; a command is refused when its result holds an unresolvable record; nothing is executed. The old reader is the merge-base version of `hook-command-scanner.ps1`, the files it dot-sources, `ux-write-boundary-command-scan.ps1`, STRUCT, and CMD, written to `SCRATCH`.
  - Populations: (a) commands whose earliest entry is at or before 2027-01-02T04-45 UTC, the time of the #1327 snapshot; (b) all commands at the time of this step. The hash, the refused flag, and the population of each command are kept in `SCRATCH` only.
  - Acceptance: the artifact holds the schema fields and, per population, `COMMANDS:` and `REFUSED_OLD:`, with the counts of population (a) stated beside 2557 of 21720; it holds no command text and no transcript text.

### Phase 1 — Constrained Implementation

- [x] [P1-T1] Measure each form of the table under `## Forms for the Search of AC-5` of the research file once on the current reader and record `<FEATURE>/evidence/other/hidden-operand-search.<timestamp>.md`.
  - Method: the list is fixed by the 15 rows of that table, with each example text of a row run once and each row without an example run with one text of the form it names. Example texts use fixture names and stand in a file under `SCRATCH`. There is no second search round.
  - Disposition of a hidden operand: H1, H2, H3, and the SPAN rows are corrected in Phase 1. Another hidden operand that the rules of this plan already reject gets a case in [P1-T2]. One that needs a design beyond the existing rules is recorded, reported to the main session, and not corrected here.
  - Acceptance: the artifact carries the four required fields and one row per example text with the form label, the measured target, record, and `Word` result, hidden yes or no, and the disposition (corrected, with the name of the test that proves it; not hidden; stated limit; or reported).
- [x] [P1-T2] [expect-fail] Add to `tests/scripts/claude-hooks/ux-write-boundary-command.PlainForms.Tests.ps1`, before any hook edit, the reader cases for SPAN, H1, H2, and H3 and the cases that must stay admitted.
  - Context:
    - Edit: `tests/scripts/claude-hooks/ux-write-boundary-command.PlainForms.Tests.ps1` | `Context 'message heredoc and live substitution operands'`
    - Match: `.claude/hooks/ux-write-boundary-command.ps1` | `Get-UxWriteBoundaryCommandTarget`
    - Test: `tests/scripts/claude-hooks/ux-write-boundary-command.PlainForms.Tests.ps1` | `gives a record and no target for <Form>`
    - Test: `tests/scripts/claude-hooks/ux-write-boundary-command.PlainForms.Tests.ps1` | `returns the store path as a word for <Form>`
    - Test: `tests/scripts/claude-hooks/ux-write-boundary-command.PlainForms.Tests.ps1` | `keeps <Form> without a record`
    - Test: `tests/scripts/claude-hooks/ux-write-boundary-command.PlainForms.Tests.ps1` | `keeps the exact target of <Form>`
  - `gives a record and no target` rows (fail before): SPAN as the operand of `rm`, `mv`, `tee`, `touch`, `mkdir`, and `sed -i s/a/b/`; `rm src/`SPAN (part of an operand); SPAN as `cp` source, as `cp` destination, after `cp -t`, and in `cp --target-directory=`; SPAN after `>` and after `2>>`; the command words SPAN(rm), SPAN(ls), SPAN(r)`m`, and `r`SPAN(m); `sudo -s` SPAN(rm src/main/fixture.ts); a commit with an ordinary message followed by `&& rm` SPAN; and H2, `echo fixture > src/ma$(echo in/fixture.ts)`.
  - `returns the store path as a word` rows (fail before): `rm` SPAN(STORE/fixture.json), `echo fixture >` SPAN(STORE/fixture.json), the three H1 texts of the research table, and the H3 text.
  - `keeps ... without a record` rows (pass before): `git commit -m` SPAN with a `Co-Authored-By: Fixture Name <fixture@example.com>` trailer; the same with a body that names a governed path and a STORE path; `gh pr create --body` SPAN; `grep` SPAN `fixture-notes.txt`; `sed -n` SPAN `src/main/fixture.ts`; and the stated limit `sh -c` SPAN(rm src/main/fixture.ts), `bash -c` SPAN(rm src/main/fixture.ts), and `eval` SPAN(rm src/main/fixture.ts). Each row asserts no `Target`, no `Unresolvable` record, and the exact `Form` list of `Uncovered`: `inline-program` for the `sh` and `bash` rows, and an empty list for `eval` and every other row.
  - `keeps the exact target` rows (pass before): `sed -i` with SPAN as script, as first operand and after `-e`; `touch -d` SPAN, `mkdir -m` SPAN, and `cp -S` SPAN, each with a literal operand; the trailer commit followed by `&& rm docs/fixture.md`; `echo fixture > out/fixture.log $(date)`; and a here-string SPAN before `> out/fixture.log`.
  - Acceptance: `<FEATURE>/evidence/regression-testing/fail-before.P1-T2.<timestamp>.md` records a non-zero `EXIT_CODE:`, the same `ExpectedExitCode:`, and each failing case by name; every row of the first two cases fails on both copies, and every row of the last two passes.
- [x] [P1-T3] [expect-fail] Add the AC-3 and AC-4 decision cases to `tests/scripts/claude-hooks/enforce-ux-write-boundary.Tests.ps1` and `tests/scripts/codex-hooks/enforce-ux-write-boundary.Tests.ps1`, before any hook edit, with the fixture helpers of each file.
  - Context:
    - Edit: `tests/scripts/claude-hooks/enforce-ux-write-boundary.Tests.ps1` | `Describe 'enforce-ux-write-boundary.ps1 (Claude): hidden write operands'`
    - Edit: `tests/scripts/codex-hooks/enforce-ux-write-boundary.Tests.ps1` | `Describe 'enforce-ux-write-boundary.ps1 (Codex): hidden write operands'`
    - Match: `.claude/hooks/enforce-ux-write-boundary.ps1` | `Invoke-UxWriteBoundaryDecision`
    - Test: `tests/scripts/claude-hooks/enforce-ux-write-boundary.Tests.ps1` | `denies <Form> <StateCase> with <Code>`
    - Test: `tests/scripts/codex-hooks/enforce-ux-write-boundary.Tests.ps1` | `denies <Form> <StateCase> with <Code>`
    - Test: `tests/scripts/codex-hooks/enforce-ux-write-boundary.Tests.ps1` | `gives no output during a run for <Form>`
  - `denies` rows per runtime (12, all fail before). With a run and the code `UX_BOUNDARY_TARGET_NOT_DERIVABLE`: `rm` SPAN, `echo fixture >` SPAN, and the command word SPAN(rm), each naming `src/main/fixture.ts`, and H2. With and without a run and the code `UX_BOUNDARY_RECEIPT_STORE_WRITE`: `rm` SPAN and `echo fixture >` SPAN with a STORE body, H1 (`rm $(echo STORE/fixture.json)`), and H3.
  - `gives no output` rows, in both files (pass before): the trailer commit, the commit whose body names a governed path and a STORE path, `gh pr create --body` SPAN, and `grep` SPAN `fixture-notes.txt`.
  - Acceptance: `<FEATURE>/evidence/regression-testing/fail-before.P1-T3.<timestamp>.md` records a non-zero `EXIT_CODE:`, the same `ExpectedExitCode:`, and exactly the 12 failing `denies` cases per runtime; each `gives no output` case passes.
- [x] [P1-T4] In `.claude/hooks/ux-write-boundary-command-structure.ps1` and its three copies, make `Read-UxWriteBoundaryCommandStructure` write each SPAN character as `$` and update the two help statements that name the letter x (the `message-heredoc` item and the `Text` field of `.OUTPUTS`).
  - Context:
    - Edit: `.claude/hooks/ux-write-boundary-command-structure.ps1` | `Read-UxWriteBoundaryCommandStructure`
    - Edit: `tests/scripts/claude-hooks/ux-write-boundary-command-structure.Tests.ps1` | `writes the span of a message heredoc as one quoted word of the same length`
    - Test: `tests/scripts/claude-hooks/ux-write-boundary-command-structure.Tests.ps1` | `writes the span of a message heredoc as one quoted word of the same length`
  - Existing tests: the named test is updated, because its expected character changes from `x` to `$`. Unchanged, because a SPAN there is an argument of `git`: `has no differing row among the plain rows`, `gives the exact result for plain row <Id>`, the ProbeTable row `a message heredoc that names rm`, and the row of the same name in both `enforce-ux-write-boundary.Targets.Tests.ps1` files.
  - Acceptance: the structure test file passes on both copies, the four copies have equal hashes, and no case fails outside the fail-before artifacts.
- [x] [P1-T5] Add `Test-UxWriteBoundaryCommandSpanOperand`, the one place of the scope choice, to `.claude/hooks/ux-write-boundary-command-structure.ps1` and its three copies, with its help statement.
  - Context:
    - Edit: `.claude/hooks/ux-write-boundary-command-structure.ps1` | `Test-UxWriteBoundaryCommandSpanOperand`
    - Edit: `tests/scripts/claude-hooks/ux-write-boundary-command-structure.Tests.ps1` | `decides <Position> as <Expected>`
    - Match: `.claude/hooks/ux-write-boundary-command.ps1` | `UxWriteBoundaryCommandValueOption`
    - Match: `.claude/hooks/ux-write-boundary-command.ps1` | `Get-UxWriteBoundaryCommandOperand`
    - Test: `tests/scripts/claude-hooks/ux-write-boundary-command-structure.Tests.ps1` | `decides <Position> as <Expected>`
    - Test: `tests/scripts/claude-hooks/ux-write-boundary-command-structure.Tests.ps1` | `states <Item> in the help block`
  - Behavior: the inputs are the command word, its arguments, the output redirection operands, the prefix word with an option that is not modelled (or null), and the caller's table of modelled commands with their value options; the output is a Boolean per the counted and not counted lists of **Scope choice**, which decision MS-6 confirms. Option and operand positions, `--`, the `cp` and `mv` target directory, and the `sed` in-place and script options are read as `Get-UxWriteBoundaryCommandTarget` reads them. No modelled name list is copied into STRUCT; the table is passed in.
  - Purity: the function calls no cmdlet and no function, so `imports nothing and performs no I/O` passes unedited.
  - Tests: one `decides` row per counted position and per not counted position, one for `rm` with an ordinary `$NAME` (false), one for an operand after `--` (true), and one for `RM` (true, because the lookup in the table ignores letter case). The help block gains a paragraph that starts with `Rule M (message-heredoc operand):` and states the counted positions, the exclusions, the accepted consequence, and the limits. One statement of that paragraph names the shell-run text as not read and holds `sh -c, bash -c, and eval` on one line. `states <Item> in the help block` gains a row for the label and a row for `sh -c, bash -c, and eval`.
  - Acceptance: the structure test file passes on both copies, the four copies have equal hashes, and each has at most 499 lines.
- [x] [P1-T6] In `.claude/hooks/ux-write-boundary-command.ps1` and its three copies, route a text with a counted SPAN to the quote-blind result.
  - Context:
    - Edit: `.claude/hooks/ux-write-boundary-command.ps1` | `Get-UxWriteBoundaryCommandTarget`
    - Edit: `.claude/hooks/ux-write-boundary-command.ps1` | `Text entry paragraph of .NOTES`
    - Match: `.claude/hooks/ux-write-boundary-command-structure.ps1` | `Test-UxWriteBoundaryCommandSpanOperand`
    - Match: `.claude/hooks/ux-write-boundary-command.ps1` | `Get-UxWriteBoundaryCommandBlindTarget`
    - Test: `tests/scripts/claude-hooks/ux-write-boundary-command.PlainForms.Tests.ps1` | `gives a record and no target for <Form>`
  - Behavior: the existing `$` check of the command word moves below the assignment of the arguments and also calls the helper; either one returns `Get-UxWriteBoundaryCommandBlindTarget` on the original text. When a command word of a text of plain forms holds a SPAN and the blind texts give no record, one record of kind `substitution` is added. A text outside the plain forms does not reach this check, because no command word is read there: it goes through rules Q and S as before, and a split name or a body that names no modelled command can give no record. The same holds for a word after a prefix word with an option that is not modelled. Both are stated limits and no row asserts a record for them. The `-Segment` path calls no helper.
  - Help: the `Text entry` paragraph names the counted SPAN beside the other unresolvable texts, in place and without added lines.
  - Existing tests: `reads a plain text fail closed when the command word of a resolved structure holds a variable`, `marks <Kind> as unresolvable`, and `returns no record for <Form>` are unchanged, because a text without a SPAN takes the same path as before.
  - Acceptance: every SPAN row of [P1-T2] and [P1-T3] passes; only the H1, H2, and H3 rows still fail; the four copies have equal hashes, and each has at most 499 lines.
- [x] [P1-T7] Correct H1, H2, and H3 in `.claude/hooks/ux-write-boundary-command.ps1` and its three copies.
  - Context:
    - Edit: `.claude/hooks/ux-write-boundary-command.ps1` | `Get-UxWriteBoundaryCommandTarget`
    - Match: `.claude/hooks/enforce-ux-write-boundary.ps1` | `Get-UxWriteBoundaryEntryTarget`
    - Test: `tests/scripts/claude-hooks/ux-write-boundary-command.PlainForms.Tests.ps1` | `returns the store path as a word for <Form>`
    - Test: `tests/scripts/claude-hooks/ux-write-boundary-command.PlainForms.Tests.ps1` | `keeps the exact target of <Form>`
    - Test: `tests/scripts/claude-hooks/enforce-ux-write-boundary.Tests.ps1` | `denies <Form> <StateCase> with <Code>`
    - Test: `tests/scripts/codex-hooks/enforce-ux-write-boundary.Tests.ps1` | `denies <Form> <StateCase> with <Code>`
  - H1 and H3: when a command text that is read exactly gives a record of kind `substitution`, the result keeps its targets and records and also carries `Word`, the words of the blind texts. H2: in the redirection loop an operand is unresolvable with kind `substitution` when the unit is open-ended, the operand is the last token of the unit, and `RawText` does not end in a blank.
  - Size: [P1-T6] leaves CMD at 499 lines, so each line added here replaces one. The two comment lines that start with `An option that is not modelled hides the command word` may go, because the prefix-option paragraph of `.NOTES` states the same rule; new pure logic may go to STRUCT. No help statement is removed.
  - Side effect, accepted and stated in the `.OUTPUTS` text: such a text that also reads a STORE path is refused without a run, as every quote-blind text already is.
  - Existing tests: unchanged are `marks a redirection as unresolvable when its operand is <Form>`, `returns the words of the blind texts for <Form>` (its plain text has no record), `records the command word of <Form> before its operands`, and the probe rows of `unquoted-redirection-operand` and `descriptor-join`, because every existing record and inner target is kept.
  - Acceptance: every case of the three test files of [P1-T2] and [P1-T3] passes, recorded in `<FEATURE>/evidence/regression-testing/pass-after.<timestamp>.md`; the four copies have equal hashes, and each has at most 499 lines.
- [ ] [P1-T8] Run the after step of the AC-6 measurement with the new reader over the commands recorded in [P0-T3] and record `<FEATURE>/evidence/other/refusal-rate.<timestamp>.md`.
  - Lines per population: `COMMANDS:`, `REFUSED_OLD:`, `REFUSED_NEW:`, `NEWLY_REFUSED:` with a count per cause (SPAN, H2) and per ordinary class, `NO_LONGER_REFUSED:`, `HASHES_NOT_FOUND:`, `NEWLY_REFUSED_GIT_COMMIT:`, and `NEWLY_REFUSED_GIT_COMMIT_UNEXPLAINED:`.
  - Unexplained rule: each newly refused text with a `git commit` is classified again with every SPAN that is the value of `-m` or `--message` of that `git commit` replaced by a plain word. A text that is then not refused was refused for its message alone and counts as unexplained.
  - Comparison: the new figure stands beside 2557 of 21720. The populations are stated as comparable only when population (a) has 21720 commands and 2557 refused by the old reader; otherwise both differences are stated and the conclusion compares old with new only.
  - Acceptance: `HASHES_NOT_FOUND: 0`, `NO_LONGER_REFUSED: 0`, and `NEWLY_REFUSED_GIT_COMMIT_UNEXPLAINED: 0` for both populations; a higher unexplained count is a failure of AC-4 and returns to [P1-T5]. The artifact holds counts and shapes only, and the scratch script, the old reader files, and the hash data are deleted, which the artifact records.
- [ ] [P1-T9] [phase-gate] Run stages 1 to 6 with the unit stage over this union and record `<FEATURE>/evidence/qa-gates/phase-gate.P1.<timestamp>.md`.
  - Pester, `tests/scripts/claude-hooks/`: `ux-write-boundary-command-structure.Tests.ps1`, `ux-write-boundary-command.PlainForms.Tests.ps1`, `ux-write-boundary-command.ProbeTable.Tests.ps1`, `ux-write-boundary-command.Tests.ps1`, `ux-write-boundary-command-scan.Tests.ps1`, `ux-write-boundary.Parity.Tests.ps1`, `enforce-ux-write-boundary.Tests.ps1`, `enforce-ux-write-boundary.Targets.Tests.ps1`, `hook-dependency-failure.Claude.Tests.ps1`, and `PreToolUseDispatch.Parity.Tests.ps1`.
  - Pester, `tests/scripts/codex-hooks/`: `enforce-ux-write-boundary.Tests.ps1`, `enforce-ux-write-boundary.Targets.Tests.ps1`, `cross-tree-helper-identity.Tests.ps1`, and `hook-dependency-failure.Codex.Tests.ps1`.
  - Pester, `tests/scripts/claude-runtime/`: `ux-approve-skill-contract.Tests.ps1`, `hook-dependency-guard-completeness.Tests.ps1`, `enforcement-hooks-no-python-invocation.Tests.ps1`, and `test-name-uniqueness.Tests.ps1`.
  - pytest, `tests/scripts/dev_tools/`: `test_push_down_claude_resource_contracts.py`, `test_push_down_codex_and_agents_resource_contracts.py`, `test_push_down_claude_pack_manifest_completeness.py`, `test_push_down_codex_and_agents_pack_manifest_completeness.py`, `test_push_down_pack_manifest_dependency_closure.py`, and `test_codex_core_manifest_closure.py`.
  - Jest (`jest-extension`): `extensions/drm-harness/test/lib/push-down/push-down-bundle-manifest-completeness.test.ts`.
  - Acceptance: the artifact records the union, the selection rule, and one clean pass with zero failures.

### Phase 2 — Final QC Loop

A failure or a file rewrite in [P2-T1] or [P2-T2] restarts the loop at [P2-T1]. No Python or TypeScript file changes, so no full pytest or Jest run is planned.

- [ ] [P2-T1] Run PoshQC format, analyze, and `Invoke-PoshQCLeakScan` for the changed PowerShell files and record `<FEATURE>/evidence/qa-gates/final-qc-static-powershell.<timestamp>.md` with each step's command, exit code, and finding count. Acceptance: the SHA-256 of each changed PowerShell file and `git status --porcelain` are identical before and after the format step, the analyzer reports zero findings, the leak scan exits 0, and type checking is recorded as not applicable.
- [ ] [P2-T2] Run one full `pester` launcher run on the final tree and record `<FEATURE>/evidence/qa-gates/pester.<timestamp>.md`. Acceptance: zero failures; the artifact carries the four required fields, `Head:`, `Pass type:`, `Tier: CURRENT`, `Restart reason:`, `Trigger files:`, `Duration seconds:`, pass and fail counts, repo-wide line coverage, and the line coverage of STRUCT and CMD in both hook trees.
- [ ] [P2-T3] Write `<FEATURE>/evidence/qa-gates/coverage-comparison.<timestamp>.md` from the latest `pester.*.md` under `evidence/baseline/` and under `evidence/qa-gates/`. Acceptance: it states baseline, post-change, and changed-line coverage; each of the four measured files is at least 85% with no drop, every executable line added by [P1-T4] to [P1-T7] is covered, repo-wide coverage does not drop, and there is no new failing test. PowerShell has no branch gate.
- [ ] [P2-T4] Verify scope and check off AC-1 to AC-7 in `<FEATURE>/issue.md`, recording `<FEATURE>/evidence/other/scope-and-ac.<timestamp>.md`. Use `git merge-base origin/epic/ux-gated-workflow-integration HEAD`, then `git diff --name-status <merge base>` together with `git status --porcelain`. Acceptance: every listed path is covered by `## Write Set`; the four copies of STRUCT and of CMD have equal hashes; no file of `enforce-ux-write-boundary.ps1` or `ux-write-boundary-command-scan.ps1` is listed; and each checked criterion names its test or evidence file.
- [ ] [P2-T5] Resolve the audit templates only through `resolve_policy_audit_template_asset` with the selectors `template`, `code-review-template`, and `feature-audit-template`, walk them against the branch diff from the scope base, and write `<FEATURE>/evidence/qa-gates/self-review.<timestamp>.md` with one PASS, FAIL, or N/A row per checklist item, including the `Superseded statements` and `Multi-runtime edge values` rows and the selector names without returned paths. The `Superseded statements` row lists the plain-forms paragraph in the spec of #1327 as out of scope, because records of #1327 are not edited. Acceptance: no FAIL row; a FAIL row is fixed, the QA loop is re-run from [P2-T1], and the self-review is rewritten.

## Requirement Test Inventory

- R-001 | AC-1: a SPAN as the operand, or part of an operand, of a modelled write command gives a record and no target | P1-T2, P1-T5, P1-T6 | TEST: gives a record and no target for <Form>
- R-002 | AC-1: the cp source and the cp and mv target directory count in every spelling | P1-T2, P1-T5 | TEST: decides <Position> as <Expected>
- R-003 | AC-1: the sed script, sed without an in-place option, and other option values do not count | P1-T2, P1-T5 | TEST: keeps the exact target of <Form>
- R-004 | AC-2: a SPAN as the operand of an output redirection gives a record and no target | P1-T2, P1-T5, P1-T6 | TEST: gives a record and no target for <Form>
- R-005 | AC-2: in a text of plain forms a command word that is or holds a SPAN always gives a record, also for a split name or the body ls | P1-T2, P1-T6 | TEST: gives a record and no target for <Form>
- R-006 | AC-2: an argument after a prefix word with an option that is not modelled counts | P1-T2, P1-T5 | TEST: decides <Position> as <Expected>
- R-007 | AC-3: a protected path in the body is refused with a run on both runtimes, UX_BOUNDARY_TARGET_NOT_DERIVABLE | P1-T3, P1-T6 | TEST: denies <Form> <StateCase> with <Code>
- R-008 | AC-3: a STORE path in the body is refused with and without a run on both runtimes, UX_BOUNDARY_RECEIPT_STORE_WRITE | P1-T3, P1-T6 | TEST: denies <Form> <StateCase> with <Code>
- R-009 | AC-4: a commit message with a trailer, also with a governed path and a STORE path in the body, gives no record | P1-T2, P1-T3 | TEST: keeps <Form> without a record
- R-010 | AC-4: a pull-request body and a read-only command give no record and no output during a run | P1-T2, P1-T3 | TEST: gives no output during a run for <Form>
- R-011 | AC-4: a trailer commit followed by rm of an ungoverned path keeps its exact target | P1-T2 | TEST: keeps the exact target of <Form>
- R-012 | AC-5: each listed form was searched once and its result is recorded | P1-T1 | NO-TEST: a one-time search record; evidence is hidden-operand-search.<timestamp>.md, and each correction has its own test row
- R-013 | AC-5: H1 and H3 carry the STORE path as a word and are refused without a run | P1-T2, P1-T3, P1-T7 | TEST: returns the store path as a word for <Form>
- R-014 | AC-5: H2 gives a record and no exact target, and a detached substitution keeps the exact target | P1-T2, P1-T7 | TEST: gives a record and no target for <Form>
- R-015 | AC-6: the refusal rate is measured with the #1327 method and reported beside 2557 of 21720 | P0-T3, P1-T8 | NO-TEST: a measurement over local transcripts that no unit test may read; evidence is refusal-rate.<timestamp>.md
- R-016 | AC-7: the help block states the new rule | P1-T5 | TEST: states <Item> in the help block
- R-017 | AC-7: the four copies of each changed file are byte-identical and below 500 lines | P1-T4, P1-T5, P1-T6, P1-T7 | TEST: AC-41 has one hash for <Twin> in every location
- R-018 | Design: the structure file stays pure and writes a SPAN as a run of $ of the same length | P1-T4, P1-T5 | TEST: writes the span of a message heredoc as one quoted word of the same length
- R-019 | Limit: a SPAN that sh -c, bash -c, or eval runs gives no target and no unresolvable record; sh and bash give inline-program, eval gives no uncovered form | P1-T2 | TEST: keeps <Form> without a record
- R-020 | Limit: the help block names sh -c, bash -c, and eval as a position that is not read | P1-T5 | TEST: states <Item> in the help block

## Write Set

- `.claude/hooks/ux-write-boundary-command-structure.ps1` (modify)
- `.codex/hooks/ux-write-boundary-command-structure.ps1` (modify)
- `extensions/drm-harness/resources/claude-customizations/.claude/hooks/ux-write-boundary-command-structure.ps1` (modify)
- `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks/ux-write-boundary-command-structure.ps1` (modify)
- `.claude/hooks/ux-write-boundary-command.ps1` (modify)
- `.codex/hooks/ux-write-boundary-command.ps1` (modify)
- `extensions/drm-harness/resources/claude-customizations/.claude/hooks/ux-write-boundary-command.ps1` (modify)
- `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks/ux-write-boundary-command.ps1` (modify)
- `tests/scripts/claude-hooks/ux-write-boundary-command-structure.Tests.ps1` (modify)
- `tests/scripts/claude-hooks/ux-write-boundary-command.PlainForms.Tests.ps1` (modify)
- `tests/scripts/claude-hooks/enforce-ux-write-boundary.Tests.ps1` (modify)
- `tests/scripts/codex-hooks/enforce-ux-write-boundary.Tests.ps1` (modify)
- `.dev/active/1381-ux-boundary-heredoc-operand/**` (modify)
- `.dev/potential/promoted/2027-01-02-ux-boundary-heredoc-operand.md` (create)

## Pre-Mortem

- Review checklists: a reviewer may read AC-1 as covering the `sed` script or an option value, or the whole-call refusal as a defect; **Scope choice** and the `Rule M` paragraph of the help block state both, and [P2-T5] walks the three templates.
- Coverage: a branch of `Test-UxWriteBoundaryCommandSpanOperand` could stay unexecuted; [P1-T5] has one row per position, and [P2-T3] checks every added line against the 85 percent line threshold. PowerShell has no branch gate.
- Mirror parity: each hook edit copies its file to the four locations in the same task, and the parity, identity, and resource contract tests are in the gate union. No file is added, so no pack manifest changes. The brief item `UX write boundary (#1327)` states the file set, the group position, that a store write is denied at all times, the deny prefix, and the limits; none of these facts changes, so no brief task is needed.
- File size: `keeps <Twin> below 500 lines` allows at most 499 lines, and CMD has 498. New logic and help go to STRUCT (339 lines); CMD gains at most one line, and any further line replaces an existing one whose statement is kept elsewhere, as [P1-T7] names. A scratch candidate of both tasks without these replacements had 502 lines. This is stricter than the tiers of `.claude/rules/general-code-change.md`. The four test files stay below 500 lines.
- Test isolation: the new cases call pure functions or the existing in-memory seams and write no file and no global state. The gates are one `Invoke-PoshQCParallelTest` run, one `pytest -n auto` run over the contract files of [P1-T9], and Jest through its normal parallel workers, each re-run only after a fix.
- CI-only behavior: both hook test folders also run in `poshqc / PowerShell hook suites (Linux)`; fixtures use forward-slash paths and line feeds written in the strings. This child starts no CI run; CI runs on the integration pull request into `main`.
- Evidence: [P1-T2] and [P1-T3] record the failing runs before the first hook edit, the two measurement artifacts hold counts and no transcript text, and every artifact is under `<FEATURE>/evidence/<kind>/`.
