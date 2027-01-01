# 2026-12-30-ux-approval-capture-and-write-boundaries - Remediation Plan, Cycle 3

- **Issue:** #1327
- **Parent (optional):** epic `ux-gated-workflow` (epic issue #1325), wave 1
- **Owner:** drmoisan
- **Last Updated:** 2027-01-01
- **Status:** Draft
- **Version:** 1.0
- **Work Mode:** full-feature
- **Remediation-Mode:** design

**Inputs:** `remediation-inputs.2027-01-01T21-39.md` in the feature folder, including its `Orchestrator Addendum`, with the `policy-audit`, `code-review`, and `feature-audit` files of the same stamp. Scope: F13 closed as a class, F14, F12 (the escaped-blank operand), the split that F15 recommends, and the generated probe table. F3, F4, and F11 stay observations and have no task. This is the third and last remediation attempt.

**Fail-closed evidence rule:** if a required baseline artifact, gate artifact, probe-table artifact, or coverage record is missing, the audit verdict must be BLOCKED or INCOMPLETE, never PASS.

**Runtime tier rule:** Runtime tiers: none resolved; every suite is at CURRENT. Test tasks follow the remediation cadence of `## Test Cadence (Mandatory)` in the `atomic-plan-contract` skill: a task check after each task, one phase gate for Phase 1, and one remediation gate in coverage mode for Phase 2. Because the tree goes to review after this cycle, Phase 3 adds one full confirmation pass.

**Definitions:** `FEATURE` is `.dev/active/1327-ux-approval-capture-and-write-boundaries`. `SCRATCH` is `<session scratchpad>/issue-1327/`; every scratch file lives under it and is recorded as the token `SCRATCH`. The four hook folders are `.claude/hooks`, `.codex/hooks`, `extensions/drm-harness/resources/claude-customizations/.claude/hooks`, and `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks`. `SOURCE` is `.claude/hooks/ux-write-boundary-command.ps1` and `SCAN` is the new file `.claude/hooks/ux-write-boundary-command-scan.ps1`; each has three byte-identical copies, one in each other hook folder, and "with its copies" means that the task copies the file byte for byte to those three folders. `ENTRY` is `enforce-ux-write-boundary.ps1` in the four hook folders (the Claude file and its bundle copy, the Codex file and its bundle copy). Test files under `tests/scripts/claude-hooks/`: `CMD` is `ux-write-boundary-command.Tests.ps1`, `ST` is the new `ux-write-boundary-command-scan.Tests.ps1`, `PT` is the new `ux-write-boundary-command.ProbeTable.Tests.ps1`, `PC` is the new case helper `ux-write-boundary-command.ProbeTable.Cases.ps1`, `CT` is `enforce-ux-write-boundary.Targets.Tests.ps1`, and `PAR` is `ux-write-boundary.Parity.Tests.ps1`. `XT` is `tests/scripts/codex-hooks/enforce-ux-write-boundary.Targets.Tests.ps1`, `XID` is `tests/scripts/codex-hooks/cross-tree-helper-identity.Tests.ps1`, and `SKC` is `tests/scripts/claude-runtime/ux-approve-skill-contract.Tests.ps1`. `CMD`, `ST`, and `PT` run every case against the `.claude/hooks` and `.codex/hooks` copies. `AC-nn` and `DD-n` are those of `spec.md`. `APPENDIX-B` is the section `### Parser probes` of `policy-audit.2027-01-01T21-39.md`.

**Execution note (stated once):** tool routes, launchers, and command-text forms follow the `execution-environment` and `test-execution-policy` skills and are not restated. These rules bind the executor:

- Test suites run only through the test-execution launcher. `XDG_STATE_HOME` is not overridden. The host has `python3` and no `python`; for a full Pester run the `.venv/bin` folder of the worktree is appended to `PATH`.
- The probe-table evidence run and the `APPENDIX-B` recheck are in-memory PowerShell scripts on the `SCRATCH` route of the `execution-environment` skill. Their text names no suite and no runner word, each starts at niceness 15, and at most two such processes run at one time. Case texts are placed in files with the Write tool, never in Bash command text.
- When a hook refuses an action, the action is not performed with another tool or through a script. The executor uses the form the refusal documents, or stops and reports the exact refusal text.
- Pushes are combined so that CI runs no more often than needed. No credential or approval receipt is committed; no account is created; nothing is published or released.
- Every recorded timestamp is read from the clock. Fixtures are synthetic, and a simulated approval is labelled as a fixture.
- Issue #1329 edits the Claude `core.json` in another worktree at the same time: each shared-file edit adds lines only and reorders nothing. Other agents' worktrees, branches, and processes are left alone.
- The owner is not available. The executor stops only for a change that the approved contracts do not assign to this child, or for a refusal with no documented form.
- The executor works in a sibling worktree, so every command uses the sibling-worktree forms with absolute paths. Each task ends with one commit.

**Scope base:** every diff and changed-file list uses the merge base of `origin/epic/ux-gated-workflow-integration` and `HEAD`. No acceptance criterion text, reason code, deny prefix, `Kind` value, record property, uncovered `Form` value, policy file, or generated file is edited by hand. `hook-command-scanner.ps1` and `hook-command-heredoc.ps1` are not edited. AC-35, DD-8, and the covered-tools text are not narrowed, and no form is added to the uncovered list. No existing test row is removed or weakened.

**Fixtures:** every command text, path, and name in a new case is synthetic and carries the word `fixture`. Tests create no file. Row labels are words, and no two labels of one file differ only by letter case. A line feed in a row text is written with the PowerShell escape, not with a source line break.

## Size Justification

The plan exceeds the size guideline because the cycle must close an input class and not a list of examples. That requires the lexical rules of a new file, a wrapper list from which each probe row and its expected result are derived without executor choice, the inventory of every suite that pins the hook file set, a three-gate ending for the last attempt (remediation gate, full confirmation pass, self-review), and one inventory row per input position that the coordinator names.

## Design Rules

Settled facts, read from `hook-command-scanner.ps1`, `hook-command-heredoc.ps1`, and `SOURCE`: `Read-CommandLineSegment` ends a record at an unquoted `$(`, `(`, `)`, `{`, `}`, and backtick, so the body of an unquoted substitution and of a process substitution is already a record of its own. Inside a double-quoted span it ends no record and only sets `HasLiveSubstitution`. It has no rule for comments, so a quote character inside a comment opens a quoted span. It reads `<<` inside arithmetic as a heredoc header. Its view of a quoted span ends at the first `"`, so a double-quoted string inside a quoted substitution inverts its quote state. `SOURCE` may not dot-source a file (`CMD`, `imports nothing and performs no I/O`), so `ENTRY` loads `SCAN`.

### Rule X (text entry)

`Get-UxWriteBoundaryCommandTarget` gains the optional parameter `-CommandText`. With it, the function calls `ConvertTo-UxWriteBoundaryCommandText` of `SCAN`, passes the returned text to `Read-CommandLineSegment`, and processes the records as today. `-Segment` stays for callers that hold records; with `-Segment` alone no lexical pass runs and the records are processed as before this cycle. `ENTRY` and the `CMD` helper `Get-FixtureWriteTarget` pass `-CommandText`. The exported name and the shape of the result are unchanged.

### Rule L (lexical pass, `ConvertTo-UxWriteBoundaryCommandText` in `SCAN`)

One pass over the command text returns `Text` (same length as the input) and `Body` (objects with `Text` and `Terminated`, in source order). The pass is pure and calls `Read-CommandLineHeredocHeader` and `Read-CommandLineHeredocBody` so that heredoc bodies end where the scanner ends them.

- **Contexts.** Command text; a single-quoted span (ends at the next `'`); a double-quoted span (ends at the next `"` that no backslash precedes); a parameter expansion from `${` to its `}`; a heredoc body. A backslash pair is skipped in every context except a single-quoted span and a heredoc body with a quoted delimiter.
- **L1 comment.** In command text outside a parameter expansion, a `#` at the start of the text or after whitespace, `;`, `&`, a pipe, `(`, or `)` starts a comment that runs to the end of the line. In `Text` each comment character is a space. A `#` in any other place is kept.
- **L2 quoted body.** In a double-quoted span, `$(` opens a body that ends at its matching `)`, and a backtick opens a body that ends at the next backtick that no backslash precedes. Inside a `$(` body the pass reads command text: quotes, backslash pairs, comments (L1), parameter expansions (whose `(` and `)` are literal), heredocs (header, then the body skipped at the next line feed), and a depth that `$(` and `(` raise and `)` lowers. The word `case` pushes the current depth on a stack and `esac` pops it; a `)` read at the depth on top of that stack is a pattern closer and does not lower the depth. Only the outermost body is returned; a nested body is found when the returned text is read again.
- **L3 expanded heredoc body.** In a heredoc body whose delimiter word holds no quote and no backslash, `$(` and a backtick open a body by the rules of L2. A heredoc body with a quoted delimiter is skipped whole.
- **L4 backtick text.** In the text of a backtick body a backslash before a backtick, `$`, or a backslash is removed, as the shell removes it. An unquoted backtick body is returned as a body only when it holds a backslash before a backtick.
- **L5 blanking.** In `Text`, each character inside a quoted body other than a line feed is a space; the opener and the closer stay, so the enclosing record keeps `HasLiveSubstitution` and the existing `Opaque` handling.
- **L6 not terminated.** A body that reaches the end of the text, or the end of its heredoc body, without its closer is returned with `Terminated` false and its text runs to that end.
- **L7 descriptor-join before a substitution (F14).** An unquoted `&` that directly follows `>` and is followed, after optional blanks, by `$(` or a backtick is a space in `Text`. The existing pending-operator rule then returns the unresolvable redirection record, and the substitution body is read as a command.

### Rule T (unit tokens, moved to `SCAN`)

The operator scan that `Get-UxWriteBoundaryCommandTarget` holds inline today (from the read of `TokenText` and `MaskedText` to the fail-closed branch for a record without scan text) moves unchanged into `ConvertTo-UxWriteBoundaryCommandUnitToken` of `SCAN`, which returns the token list and the fail-closed flag of one record. **F12:** in that scan, a backslash pair whose second character is a blank other than a line feed is written as the placeholder U+0002, and after tokenization each placeholder in a token is a space. `rm src/fixture\ file.ts` therefore gives the operand `src/fixture file.ts`, as the quoted spelling does.

### Rule B (bodies) and Rule H (hidden heredoc text), in `SOURCE`

- **B.** After the records of a text are processed, each returned body is read by the same function with `-CommandText` set to the body text, and its targets, unresolvable records, and uncovered forms are appended after those of the enclosing text. The body starts with the directory-change state that the enclosing text has at its end, so a `cd` anywhere in the enclosing command makes a relative operand of the body unresolvable.
- **Fail-closed read.** When a body has `Terminated` false, or when the enclosing read is itself fail-closed, every target of the body is returned as an unresolvable record with the same `Operand` and `Command` and the `Kind` `substitution`. No target is returned.
- **H.** For a record with `Unbalanced` whose `RawText` and `TokenText` have equal length and differ, the characters that `TokenText` replaced are read as command text in a fail-closed read. This covers a line that follows `$((1<<2))`.
- The recursion uses private parameters or a private function; no file other than `SOURCE` and `SCAN` names them. The `.NOTES` block of `SOURCE` is rewritten for rules X, B, and H, and its operator paragraph moves to the help block of `SCAN`. The uncovered section and the limit statements that `SKC` reads stay in `SOURCE` and are repeated in the help block of `SCAN`.

### Input positions and dispositions

| Position | Disposition | Rule |
| --- | --- | --- |
| Unquoted `$( )`, `<( )`, `>( )`, as a value, an argument, or a redirection operand | reads exactly (unchanged) | scanner |
| Unquoted backtick body | a redirection reads exactly; a modelled command word is fail-closed, because a record cannot tell an opening backtick from a closing one (unchanged) | existing open-ended rule |
| Double-quoted `$( )` and backtick, as a value, an argument, a here-string word, a redirection operand, or an argument of a modelled command; nested | reads exactly | L2, L5, B |
| `$( )` and backtick in an expanded heredoc body | reads exactly | L3, B |
| Body whose closer is not found | fail-closed | L6, B |
| Text after a comment that holds a quote character | reads exactly | L1 |
| Text that an unterminated heredoc hides | fail-closed | H |
| `>&` before a substitution | unresolvable redirection record | L7 |
| Single-quoted text, `\$(`, a heredoc body with a quoted delimiter, a comment | no record | L1 to L3 |

### False-positive cost, exact

- L2: the word `case` as an argument inside a quoted body, with no `esac`, keeps the body open to the end of the text. The read is then fail-closed, and a denial follows only when the text holds a modelled command word at a command position or an output operator.
- B: a `cd` after a quoted substitution also makes the relative operands of its body unresolvable.
- L3: a backtick pair in an expanded heredoc body is read as a command, as the shell runs it.
- F12: a command text that holds the character U+0002 has it read as a space.
- Unchanged: an unquoted `>` in `[[ ]]` or arithmetic, the `>|` form, and the unquoted backtick rule.

### Changed rows of APPENDIX-B

Every row of `APPENDIX-B` keeps its recorded result except these, each with its reason:

- Table `Form of F13`, the eleven command texts above the comparison rows: each returns the operands of the inner command as targets, and the `mkdir` and `cd` row returns `src/main/n` (F13).
- `echo x >&$(cmd)` and `echo x >& $(cmd)`: no target and one unresolvable redirection record (F14).
- `echo x >src/a\ b.ts`, `echo x >src/my\ dir/a.ts`, `rm src/a\ b.ts`, and `touch src/my\ dir/a.ts`: one operand each, `src/a b.ts` or `src/my dir/a.ts` (F12).
- `rm src/a.ts # note`: the target `src/a.ts` only, because the comment is no longer read as operands (L1).
- A heredoc with an unquoted delimiter whose body holds `$(touch src/main/a.ts)`: the target `src/main/a.ts` (addendum, L3).

### Probe table (rule E, mechanical)

`PC` builds the table. A row is one write command or one read-only command, one wrapper, and one path; its text is the wrapper template with `{C}` replaced by the command text and `{P}` by the path. The paths are `src/main/fixture.ts` (governed by the production pattern of the fixture profile) and `docs/fixture.md` (ungoverned).

Write commands (kind, name, text, targets in order). `PT` asserts that the names of kind `word` equal the keys of `$script:UxWriteBoundaryCommandValueOption`, so the list follows the code:

- operator, `redirection`, `echo fixture > {P}`, `{P}`
- operator, `redirection`, `echo fixture >> {P}`, `{P}`
- word, `cp`, `cp fixture-in.txt {P}`, `{P}`
- word, `mv`, `mv {P} fixture-out.txt`, `{P}` then `fixture-out.txt`
- word, `tee`, `tee -a {P}`, `{P}`
- word, `sed`, `sed -i s/fixture-a/fixture-b/ {P}`, `{P}`
- word, `touch`, `touch {P}`, `{P}`
- word, `mkdir`, `mkdir -p {P}`, `{P}`
- word, `rm`, `rm -f {P}`, `{P}`

Read-only commands: `cat {P}`, `grep -n fixture {P}`, `ls {P}`, `sed s/fixture-a/fixture-b/ {P}`, `test -f {P}`, `echo {P}`, `git rev-parse HEAD`, and `date`.

Wrappers. `LF` is a line feed. A wrapper with no mode is `exact`. `own` names the records the wrapper itself adds, before those of the command:

- Command position: `{C}`; `if true; then {C}; fi`; `while true; do {C}; done`; `! {C}`; `env FIXTURE=1 {C}`; `sudo -u fixture-user {C}`; `FIXTURE=1 {C}`; `2>out/fixture.log {C}` (own target `out/fixture.log`); `echo fixture | {C}`; `{C} | cat`; `true && {C}`; `true` LF `{C}`; `{C} &`; `({C})`; `{ {C}; }`; `fixture_fn() { {C}; }`; `case fixture in fixture) {C} ;; esac`.
- Unquoted substitution: `FIXTURE=$({C})`; `echo $({C})`; `cat <({C})`; `cat >({C})` (own unresolvable `redirection`); `echo $(echo $({C}))`; `echo fixture > $({C})` (own unresolvable `redirection`); ``echo `{C}` `` (open); ``FIXTURE=`{C}` `` (open).
- Quoted substitution: `FIXTURE="$({C})"`; `echo "fixture $({C}) text"`; `echo "$({C})" && true`; `cat <<< "$({C})"`; `if [ -n "$({C})" ]; then true; fi`; `if true; then FIXTURE="$({C})"; fi`; ``echo "`{C}`"``; ``FIXTURE="`{C}`"``; `echo fixture > "$({C})"` (own unresolvable `redirection`); `echo fixture >&$({C})` (own unresolvable `redirection`); `rm "fixture-$({C})"` (own unresolvable `rm` twice); `echo "$({C})" > out/fixture.log` (own unresolvable `redirection`).
- Nested: `echo "$(echo "$({C})")"`; `FIXTURE=$(echo "$({C})")`; ``echo "$(echo `{C}`)"`` (open); ``echo "`echo \`{C}\``"`` (open).
- Body content: `echo "$(echo fixture | {C})"`; `echo "$(true && {C})"`; `echo "$( ({C}) )"`; `echo "$({ {C}; })"`; `FIXTURE="$(echo "fixture's"; {C})"`; `FIXTURE="$(echo "fixture's")"; {C}`; `FIXTURE="$(case fixture in fixture) {C} ;; esac)"`; `FIXTURE="$(true # fixture )` LF `{C})"`; `FIXTURE="$(echo ${FIXTURE//)/}; {C})"`; `FIXTURE="$(cat <<'FIXTURE'` LF `fixture )` LF `FIXTURE` LF `{C})"`.
- Expanded heredoc body: `cat <<FIXTURE` LF `fixture $({C}) text` LF `FIXTURE`; ``cat <<FIXTURE`` LF `` `{C}` `` LF `FIXTURE`.
- Directory change (after-cd): `FIXTURE="$(cd fixture-folder && {C})"`; `FIXTURE=$(cd fixture-folder && {C})`; `cd fixture-folder && FIXTURE="$({C})"`.
- Scanner state before a later command: `true # fixture's note` LF `{C}`; `echo ${FIXTURE}; {C}`; `echo ${FIXTURE:-fixture}; {C}`; `echo ${#FIXTURE}; {C}`; `echo ${FIXTURE[@]}; {C}`; `echo \"; {C}`; `echo fixture#name; {C}`; `echo "fixture text" 'fixture text'; {C}`; `echo $((1<<2)); {C}` (closed); `echo $((1<<2))` LF `{C}` (closed).
- Inert: `echo '$({C})'`; `echo "\$({C})"`; `echo "{C}"`; `true # {C}`; `cat <<'FIXTURE'` LF `$({C})` LF `FIXTURE`; `git commit -m "$(cat <<'FIXTURE'` LF `{C}` LF `FIXTURE` LF `)"`.

Expected result of a row, compared as the ordered `Operand` list of `Target` and the ordered list of `Command` and `Kind` of `Unresolvable`; `Uncovered` is empty in every row:

- Read-only command, any wrapper: the wrapper's own records and nothing else.
- `exact`: own targets then the command's targets; own unresolvable records only.
- `inert`: no record.
- `after-cd`: own targets; own unresolvable records, then one record with the command name and the kind `relative-after-cd` for each target of the command.
- `closed`: no target, and at least one unresolvable record whose `Command` is the command name.
- `open`: as `closed` for kind `word`, as `exact` for kind `operator`.

A row differs when its result is not the expected one. The executor does not edit an expected result; a differing row is corrected in `SCAN` or `SOURCE`. If a wrapper text above is not valid Bash, the executor stops and reports it.

### Existing tests that assert the changed behavior

Found by searching `tests/`, both `core.json` manifests, the publishers under `scripts/dev_tools/` and `extensions/drm-harness/src/`, `config/harness-parity-matrix.json`, `quality-tiers.yml`, and the brief for `ux-write-boundary-command`, `enforce-ux-write-boundary`, and the function names.

- `CMD`: every case unchanged and passing. Two edits: the `BeforeAll` block dot-sources `SCAN` (P1-T2), and `Get-FixtureWriteTarget` passes `-CommandText` (P2-T6). The two cases that pass records (`fails closed for a record without scan text`, `tolerates a null segment list and a null record`) keep `-Segment`. No `CMD` row holds a comment, an escaped blank, or a quoted substitution with a write command.
- `CT` and `XT`: every existing row unchanged and passing; new rows only (P2-T3, P2-T4).
- `PAR`: `AC-41 has one hash for <Twin> in every location` and `keeps <Twin> below 500 lines` gain the row `ux-write-boundary-command-scan.ps1`; `lists <Path> in <Manifest>` gains one row per manifest; `states <Line> in brief copy <Copy>` gains one line row (P1-T5).
- `XID`: `keeps the Claude and Codex copies of <Helper> byte-identical` gains the new file name (P1-T5).
- `SKC`: `$boundaryHelp` gains the two `SCAN` paths, so the limit, DD-9, and uncovered-class rows also read the help block of `SCAN` (P1-T5). Its other rows are unchanged, because the help section of `SOURCE` that it reads is not edited.
- Unchanged and in the gate unions: `tests/scripts/claude-runtime/hook-dependency-guard-completeness.Tests.ps1` (the new dot-source follows the guarded single-statement form), the two `hook-dependency-failure` suites, `hook-dependency-failure.SpecialCases.Tests.ps1`, `PreToolUseDispatch.Parity.Tests.ps1`, `ux-hooks.Registration.Tests.ps1`, the two `enforce-ux-write-boundary.Tests.ps1` files, `cleanup-merged-worktrees-workflow.EndToEnd.Tests.ps1`, `legacy-codex-hook-contracts.Tests.ps1`, `hook-command-scanner.Tests.ps1` in both trees, and the pytest files `test_push_down_pack_manifest_dependency_closure.py`, `test_push_down_claude_pack_manifest_completeness.py`, `test_push_down_codex_and_agents_pack_manifest_completeness.py`, `test_push_down_claude_resource_contracts.py`, `test_push_down_codex_and_agents_resource_contracts.py`, `test_codex_core_manifest_closure.py`, and `test_execution_environment_brief_contracts.py`.
- No entry: the publishers, `config/harness-parity-matrix.json`, and `quality-tiers.yml` name no twin file (the matrix lists hook registrations, and the tier file lists `.claude/lib` folders), so none is edited.
- The brief names the two twin files in its boundary item and "the two UX write boundary twins" in its parity-suite line; P1-T4 updates both.

## Pre-Mortem

- Review checklists: P3-T8 walks the three templates against the diff from the scope base. Likely findings are a position of `### Input positions and dispositions` without a probe wrapper, a copy that differs from its source, a stale `.NOTES` sentence, and a suite that pins the hook file set without the new file; the wrapper list, the copy rule of each task, P2-T6, and P1-T5 address them.
- Coverage: the remediation gate P2-T9 runs its unit stage in coverage mode, and P3-T1 reads the line coverage of `SOURCE`, `SCAN`, and both `ENTRY` files in both hook trees from that one run against the 85% line threshold and the figures of P0-T2 (`SOURCE` is at 100.00% now). `SCAN` is new and is judged against the threshold. PowerShell has no branch gate. `ST` has a case for each rule L1 to L7 and for rule T.
- Mirror parity: `SOURCE`, `SCAN`, and `ENTRY` change with their copies in the same task; `PAR`, `XID`, both resource contract tests, and both manifest completeness tests are in the gate unions. The cycle changes a fact the brief states (the twin file set), so P1-T4 updates the brief in its four byte-identical copies.
- File size: measured before the cycle, `SOURCE` has 479 lines, `CMD` 492, `CT` 406, `XT` 438, and the `ENTRY` files 306 and 326. `PAR` bounds each twin below 500 lines and gains the `SCAN` row. Rule T moves about 32 code lines and one notes paragraph out of `SOURCE` before rule B adds about 35, so `SOURCE` stays below the bound; `SCAN` is planned near 300 lines. `CMD` gains one line and changes one. New cases go to `ST`, `PT`, and `PC` (each planned below 500 lines) and about 20 rows each to `CT` and `XT`. If P3-T1 counts a file at 500 lines or more, the executor stops and reports.
- Test isolation: the new cases call pure functions with in-memory fixtures and set no global, environment, or location state; `PC` defines functions only. The gates use one `Invoke-PoshQCParallelTest` run, one `pytest -n auto` run, and Jest through its normal parallel workers, each re-run only after a fix.
- CI-only behavior: the suites under `tests/scripts/claude-hooks` and `tests/scripts/codex-hooks` also run in `poshqc / PowerShell hook suites (Linux)`; the new cases use forward-slash fixture paths, exact file-name case, and no drive letter. This fast-mode child has no CI run, so integration CI is pending evidence.
- Evidence: every artifact is under `FEATURE/evidence/<kind>/` with a `<name>.<timestamp>.md` name stamped at the write, with `Timestamp:`, `Command:`, `EXIT_CODE:`, and `Output Summary:`; a consumer selects the lexicographically greatest match. The probe table is written in full with its results. No artifact records a host path.

## Implementation Plan (Atomic Tasks)

### Phase 0 — Static Baselines and Baseline Citation

- [x] [P0-T1] Capture the PowerShell static baseline (format in check mode and the analyzer with the repository settings, each file named by path) of `.claude/hooks/ux-write-boundary-command.ps1` and its copies, the four `ENTRY` files, `CMD`, `CT`, `XT`, `PAR`, `XID`, and `SKC`; acceptance: `FEATURE/evidence/remediation-baseline/static-powershell.<timestamp>.md` records each command, its exit code, and the finding count per file. No test suite runs.
- [x] [P0-T2] Record `FEATURE/evidence/remediation-baseline/baseline-citation.<timestamp>.md`, which cites the orchestration `Phase 0 baseline` artifacts (the lexicographically greatest `FEATURE/evidence/baseline/pester-baseline.*.md`, `pytest-baseline.*.md`, and `jest-extension-baseline.*.md`) and copies, from the greatest `FEATURE/evidence/qa-gates/coverage-delta.*.md` and `confirmation-comparison.*.md`, the line coverage of `SOURCE` and of both `ENTRY` files in both hook trees before this cycle; acceptance: the artifact names the five files and each figure.

### Phase 1 — Split, Distribution, and Inventory (no behavior change)

- [ ] [P1-T1] Create `.claude/hooks/ux-write-boundary-command-scan.ps1` with its copies: a functions-only file that imports nothing, dot-sources nothing, performs no I/O, and reads no environment variable, holding `ConvertTo-UxWriteBoundaryCommandUnitToken` with the operator scan of rule T moved unchanged (F12 is added in P2-T5), and a help block that carries the operator notes, the uncovered classes apart from the covered tools, the four DD-12 limit statements, and the two DD-9 statements in the wording of `SOURCE`. The help block is the first block comment of the file, and `SKC` reads it as follows: the uncovered section starts at the words "Uncovered classes", ends at the words "Limit statement (DD-12)", and names none of `NotebookEdit`, `apply_patch`, and `sed -i`; the text of the block outside that section names the covered form "output redirection". Append the file path to both `core.json` pack manifests, one added line each with no reorder or reformat. Acceptance: the four copies have equal SHA-256 file hashes, and `test_push_down_pack_manifest_dependency_closure.py`, the two pack-manifest completeness tests, the two resource contract tests, and the Codex generator `--check` pass.
- [ ] [P1-T2] Load and call the new file: add one guarded dot-source line for `ux-write-boundary-command-scan.ps1` to each of the four `ENTRY` files (`.claude/hooks/enforce-ux-write-boundary.ps1` and the Codex file, each with its bundle copy), in the single-statement form of the neighbouring line for `hook-command-scanner.ps1` and placed directly after it; replace the inline operator scan of `Get-UxWriteBoundaryCommandTarget` in `SOURCE` with a call of `ConvertTo-UxWriteBoundaryCommandUnitToken`, move the operator paragraph out of `.NOTES`, and copy `SOURCE`; add one dot-source line for the file to the `BeforeAll` block of `CMD`. Acceptance: each `ENTRY` file equals its bundle copy, and every case of `CMD`, `CT`, `XT`, the two `enforce-ux-write-boundary.Tests.ps1` files, `hook-dependency-guard-completeness.Tests.ps1`, and the two `hook-dependency-failure` suites passes with no other test edit.
- [ ] [P1-T3] Add the new files to the inventory text of `FEATURE/spec.md` (`## Proposed File Inventory` only): one production row for `ux-write-boundary-command-scan.ps1` in both hook trees (byte-identical twins, loaded by the entry hooks); test rows for `ST`, for `PT` as a part file of `CMD` under AC-57, and for `PC` as its case helper; the `XID` row changed to name three twin file names; and rows in the existing-test-edits table for `PAR` and `SKC`. Acceptance: the diff of the task commit against its parent changes only lines below the heading `## Proposed File Inventory` and above the next level-2 heading, and no acceptance criterion line.
- [ ] [P1-T4] Update the brief at `.agents/skills/execution-environment/SKILL.md` and its Codex bundle copy, then run `scripts/harness-generation/Invoke-HarnessGeneration.ps1` to render the Claude copy and its bundle copy: the boundary item of `## Hook Execution Context` names `ux-write-boundary-command-scan.ps1` beside the two twin files, and the `ux-write-boundary.Parity.Tests.ps1` line of `## Contract Tests That Pin Mirrored Files` reads "the three UX write boundary twin files" where it read "the two UX write boundary twins". Acceptance: the four copies are byte-identical, the generator `-Check` reports no drift, and `tests/scripts/dev_tools/test_execution_environment_brief_contracts.py` passes.
- [ ] [P1-T5] Pin the new file in the three contract suites: in `tests/scripts/claude-hooks/ux-write-boundary.Parity.Tests.ps1` add `ux-write-boundary-command-scan.ps1` to `$script:Twin`, to both manifest loops of `$script:ManifestRow`, and as a line row with the token `ux-write-boundary-command-scan.ps1`; add the name to `$script:IdenticalHelpers` of `XID`; add the `.claude/hooks` and `.codex/hooks` paths of the file to `$boundaryHelp` of `SKC`. Acceptance: the three suites pass, with the new rows counted in the JUnit file of the task check.
- [ ] [P1-T6] [phase-gate] Run the phase gate (stages 1 to 6 across the repository; unit stage over the union: `CMD`, `CT`, `XT`, `PAR`, `XID`, `SKC`, the unchanged suites named in `### Existing tests that assert the changed behavior`, `tests/scripts/claude-runtime/enforcement-hooks-no-python-invocation.Tests.ps1`, `tests/scripts/claude-runtime/test-name-uniqueness.Tests.ps1`, `tests/scripts/harness-generation/HarnessGeneration.RepoGate.Tests.ps1`, each other contract suite that reads a brief copy changed in P1-T4 (found by the task-check selection rule for that task), the pytest files named there, and the Jest file `extensions/drm-harness/test/lib/push-down/push-down-bundle-manifest-completeness.test.ts`); acceptance: `FEATURE/evidence/qa-gates/phase-gate.P1.<timestamp>.md` records the union, zero failing tests read from the result files, no generation drift, and one clean pass.

### Phase 2 — Fail-Before Cases, Corrections, Probe Table, and Remediation Gate

- [ ] [P2-T1] [expect-fail] Create `tests/scripts/claude-hooks/ux-write-boundary-command.ProbeTable.Cases.ps1` (functions only: the command, read-only, and wrapper lists of `### Probe table (rule E, mechanical)`, the row builder with the expected result of each mode, the row comparer, and the regression id list, which starts empty) and `tests/scripts/claude-hooks/ux-write-boundary-command.ProbeTable.Tests.ps1` with the cases of R-001 to R-006, R-017 to R-022, and R-028. Acceptance: `covers every modelled command of the parser` passes; `has no differing row in the generated probe table` and each representative and stated-result case that needs rule L, B, H, F12, or F14 fails on both copies; `FEATURE/evidence/regression-testing/fail-before.P2-T1.<timestamp>.md` lists each failing case by name with `ExpectedExitCode:` set to the observed non-zero code. P2-T5 to P2-T7 make them pass.
- [ ] [P2-T2] [expect-fail] Create `tests/scripts/claude-hooks/ux-write-boundary-command-scan.Tests.ps1` with the cases of R-007 to R-016, which dot-sources `hook-command-scanner.ps1` and `SCAN` of each copy. Acceptance: the moved-scan case of R-016 and the two purity cases pass; every case that names `ConvertTo-UxWriteBoundaryCommandText` or the F12 placeholder fails; `FEATURE/evidence/regression-testing/fail-before.P2-T2.<timestamp>.md` lists the failing cases. P2-T5 makes them pass.
- [ ] [P2-T3] [expect-fail] Add the rows of R-023 to R-027 to the existing `AC-35`, `AC-35 denies <Form> under a file-name pattern`, `AC-36 denies <Kind>`, and `AC-38` tables of `tests/scripts/claude-hooks/enforce-ux-write-boundary.Targets.Tests.ps1`. Acceptance: every new row that expects a denial fails, every new row that expects no output passes, and `FEATURE/evidence/regression-testing/fail-before.P2-T3.<timestamp>.md` lists the failing rows. P2-T6 makes them pass.
- [ ] [P2-T4] [expect-fail] Add the same rows of R-023 to R-027 to the matching tables of `tests/scripts/codex-hooks/enforce-ux-write-boundary.Targets.Tests.ps1`. Acceptance: as P2-T3, with the Codex deny form of that suite, recorded in `FEATURE/evidence/regression-testing/fail-before.P2-T4.<timestamp>.md`.
- [ ] [P2-T5] Implement rule L and F12 in `.claude/hooks/ux-write-boundary-command-scan.ps1` with its copies: the function `ConvertTo-UxWriteBoundaryCommandText` (L1 to L7) and the placeholder step of rule T in `ConvertTo-UxWriteBoundaryCommandUnitToken`, with the lexical rules stated in the help block. Acceptance: every case of `ST` passes on both copies, `PAR` and `XID` pass, and every case of `CMD`, `CT`, and `XT` that passed before the task still passes.
- [ ] [P2-T6] Implement rules X, B, and H in `Get-UxWriteBoundaryCommandTarget` of `.claude/hooks/ux-write-boundary-command.ps1` with its copies; change the call in each of the four `ENTRY` files to pass `-CommandText` with the command string in place of `-Segment`; change `Get-FixtureWriteTarget` of `CMD` to pass `-CommandText`; and rewrite the `.NOTES` sentences of `SOURCE` for the three rules without touching the uncovered section or the limit statements. Acceptance: every case of `CMD`, `CT`, `XT`, `ST`, and `SKC` passes, each `ENTRY` file equals its bundle copy, `PAR` passes with each twin below 500 lines, and the only failing cases of the task selection are probe rows of `PT`, each listed by id in the task-check evidence.
- [ ] [P2-T7] Run the full probe table against both copies and write `FEATURE/evidence/other/probe-table.<timestamp>.md` (one line per row with its id, text, expected result, observed result, and `same` or `differs`, and the summary line `DIFFERING_ROWS:` with the count). For each differing row, correct `SCAN` or `SOURCE` with copies, add the row id to the regression id list of `tests/scripts/claude-hooks/ux-write-boundary-command.ProbeTable.Cases.ps1`, and run the table again into a new file. Acceptance: the lexicographically greatest `probe-table.*.md` holds the line `DIFFERING_ROWS: 0` and every row of the table; every id that differed in any run of the cycle is in the regression id list; and every case of `PT`, `ST`, `CMD`, `CT`, and `XT` passes.
- [ ] [P2-T8] Re-run every command text that stands in a code span in the tables of `APPENDIX-B` of `FEATURE/policy-audit.2027-01-01T21-39.md` and write `FEATURE/evidence/other/appendix-b-recheck.<timestamp>.md` with the recorded and the observed result of each text. Acceptance: the artifact holds the line `UNSTATED_CHANGES: 0`, and the only texts whose result differs from the recorded one are those of `### Changed rows of APPENDIX-B`, each with the result stated there. A text with an unstated change is corrected in `SCAN` or `SOURCE` with copies, and P2-T7 and this task are run again.
- [ ] [P2-T9] [phase-gate] Run the remediation gate in phase-gate form, inline through the launcher (stages 1 to 6 across the repository; unit stage in coverage mode for PowerShell over the union of P1-T6 plus `tests/scripts/claude-hooks/ux-write-boundary-command-scan.Tests.ps1` and `PT`; stage 6 also runs the harness generator with `-Check` and the Codex generator check); acceptance: `FEATURE/evidence/qa-gates/phase-gate.P2.<timestamp>.md` records the union, zero failing tests read from the JUnit file, no `[expect-fail]` case left failing, passing results of `enforcement-hooks-no-python-invocation.Tests.ps1` and `test-name-uniqueness.Tests.ps1`, no generation drift, and one clean pass.

### Phase 3 — Coverage Record, Criteria, Confirmation Pass, and Self-Review

- [ ] [P3-T1] Record `FEATURE/evidence/qa-gates/coverage-delta.<timestamp>.md` from `artifacts/pester/powershell-coverage.xml` of the P2-T9 run; acceptance: the line coverage of `SOURCE`, `SCAN`, and `ENTRY` in `.claude/hooks` and `.codex/hooks` is stated as covered and total counts, each at or above 85%, with no figure of `SOURCE` or `ENTRY` below its figure in P0-T2, beside the logical line count of `SOURCE`, `SCAN`, `CMD`, `ST`, `PT`, `PC`, `CT`, and `XT`, each below 500.
- [ ] [P3-T2] Check `AC-35` in `FEATURE/spec.md` and the criterion that begins "Claude `Write`, `Edit`, and `NotebookEdit`, Codex `apply_patch`" in `FEATURE/user-story.md`, with no text change, only when the greatest `probe-table.*.md` holds `DIFFERING_ROWS: 0` and the greatest `appendix-b-recheck.*.md` holds `UNSTATED_CHANGES: 0`; acceptance: `FEATURE/evidence/qa-gates/ac-status.<timestamp>.md` maps each check-off to the two artifacts, to the passing cases of R-001 to R-028 in the P2-T9 run, and to the position table of this plan, and the diff of the task commit against its parent changes, in those two files, only the checkbox state of those two criteria. If either condition fails, both boxes stay unchecked and the artifact records the reason.
- [ ] [P3-T3] Run the confirmation static stages on the tree that goes to review (format, lint, and type check of PowerShell, Python, and TypeScript, the architecture and contract checks, and both generator checks) and record `FEATURE/evidence/qa-gates/confirmation-static.<timestamp>.md`; acceptance: each step has its command, exit code 0, and finding count, and no step rewrote a file.
- [ ] [P3-T4] Run the full Pester suite once through the launcher with coverage and record `FEATURE/evidence/qa-gates/confirmation-pester.<timestamp>.md`; acceptance: zero failing tests read from `artifacts/pester/pester-junit.xml`, the repo-wide line coverage, the per-file coverage of `SOURCE`, `SCAN`, and `ENTRY` in both hook trees, and the fields `Pass type: confirmation`, `Tier: CURRENT`, and `Duration seconds:`.
- [ ] [P3-T5] Run the full pytest suite once through the launcher with coverage and record `FEATURE/evidence/qa-gates/confirmation-pytest.<timestamp>.md`; acceptance: zero failing tests, the repo-wide line and branch coverage read from the JSON report, and the same three fields.
- [ ] [P3-T6] Run the `jest-extension` suite once through the launcher with coverage and record `FEATURE/evidence/qa-gates/confirmation-jest-extension.<timestamp>.md`; acceptance: zero failing tests, the coverage summary, and the same three fields.
- [ ] [P3-T7] Record `FEATURE/evidence/qa-gates/confirmation-comparison.<timestamp>.md`, which compares the three confirmation runs with the `Phase 0 baseline` artifacts cited in P0-T2; acceptance: no new failing test, no repo-wide coverage drop in any suite, and no per-file drop for a changed production file. A failure or a file change in P3-T3 to P3-T7 is fixed, and the pass restarts at P3-T3; a change outside `FEATURE/evidence/` after this task requires a new pass.
- [ ] [P3-T8] Write `FEATURE/evidence/qa-gates/self-review.<timestamp>.md`: resolve the policy-audit, code-review, and feature-audit templates only through `resolve_policy_audit_template_asset` with the selectors `template`, `code-review-template`, and `feature-audit-template`, walk them against the branch diff from the scope base, and record one PASS, FAIL, or N/A row per checklist item, with the rows `Superseded statements` (the `.NOTES` sentences, the brief wording of P1-T4, and the spec inventory; search the repository for the old wording) and `Multi-runtime edge values` (N/A with the reason that the rule is implemented in PowerShell only); acceptance: the artifact records the selector names, no returned path, and no FAIL row. A FAIL row is fixed, P2-T9 and P3-T3 to P3-T7 are run again, and the artifact is rewritten.

## Requirement Test Inventory

Each row names the `It` of its file; a `-ForEach` row is named by its label in parentheses. Where a task text is shorter, this inventory governs. `TABLE` is the `PT` case `has no differing row in the generated probe table`, which builds every row of rule E and fails with the ids of the differing rows. `ROW` is the `PT` case `gives the derived result for probe row <Id>`, whose rows are derived as follows: for each write command, its row under the wrapper `{C}` with the governed path; for each wrapper, its rows with `touch` and with the `>` redirection on the governed path and with `touch` on the ungoverned path; for each read-only command, its row under `FIXTURE="$({C})"`; and every id of the regression id list. `STATED` is the `PT` case `returns the stated result for <Form>`.

- R-001 | Addendum item 4: the write command list follows the parser | P2-T1 | TEST: PT `covers every modelled command of the parser`
- R-002 | F13, AC-35: each modelled write command in each position of the wrapper list, governed and ungoverned path, gives the result of rule E | P2-T1, P2-T5, P2-T6, P2-T7 | TEST: PT TABLE
- R-003 | F13: one named case per command, per wrapper, and per row that ever differed | P2-T1, P2-T7 | TEST: PT ROW
- R-004 | Inputs, results that must not change: a read-only body, a heredoc message in a quoted substitution, and single-quoted text give no record | P2-T1, P2-T6 | TEST: PT STATED (a read-only quoted body `FIXTURE="$(cat src/main/fixture.ts)"`; a revision lookup `FIXTURE="$(git rev-parse HEAD)"`; a message heredoc that names rm, the inert message wrapper with `rm src/main/fixture.ts`; single-quoted text `echo '$(rm src/main/fixture.ts)'`)
- R-005 | F14: `>&` before a substitution gives one unresolvable redirection record and no target | P2-T1, P2-T5, P2-T6 | TEST: PT STATED (the descriptor-join operator before a substitution `echo fixture >&$(echo fixture-name)`; with a blank `echo fixture >& $(echo fixture-name)`; before a backtick body)
- R-006 | F12: an operand with an escaped blank is one operand | P2-T1, P2-T5, P2-T6 | TEST: PT STATED (rm with an escaped space `rm src/fixture\ file.ts` gives `src/fixture file.ts`; a redirection with an escaped space `echo fixture >src/fixture\ folder/fixture.ts` gives `src/fixture folder/fixture.ts`; touch with an escaped space in a folder name)
- R-007 | L1: a comment is blanked and the text length is kept | P2-T2, P2-T5 | TEST: ST `blanks <Form> and keeps the text length` (a trailing comment; a whole-line comment; a comment that holds an apostrophe; a comment after a semicolon with no space)
- R-008 | L1: a `#` that starts no comment is kept | P2-T2, P2-T5 | TEST: ST `keeps <Form> that is not a comment` (a hash inside a word; the argument count `$#`; the length expansion `${#FIXTURE}`; a hash after a blank inside `${ }`; a hash in double quotes; a hash in single quotes; a hash in a heredoc body; an escaped hash)
- R-009 | L2: the body of a quoted substitution | P2-T2, P2-T5 | TEST: ST `returns the body of <Form>` (a quoted `$( )`; a quoted backtick pair; a body with a quoted string that holds an apostrophe; a body with a case pattern; a body with a comment that holds a closer; a body with `${ }` that holds a closer; a body with a heredoc that holds a closer; a body with a subshell; two bodies in one string, in source order)
- R-010 | L3: bodies in an expanded heredoc body, and none in a quoted-delimiter heredoc | P2-T2, P2-T5 | TEST: ST `returns the body of <Form>` (a `$( )` in an expanded heredoc body; a backtick pair in an expanded heredoc body) and ST `returns no body for <Form>` (a heredoc with a single-quoted delimiter; a heredoc with a backslash in the delimiter)
- R-011 | L2 negative: no body outside a live substitution | P2-T2, P2-T5 | TEST: ST `returns no body for <Form>` (single-quoted text; an escaped dollar in double quotes; an escaped backtick in double quotes; an unquoted `$( )`; an unquoted backtick pair with no escaped backtick; an empty text)
- R-012 | L4: backtick text is unescaped, and an unquoted backtick body with an escaped backtick is returned | P2-T2, P2-T5 | TEST: ST `returns the body of <Form>` (a quoted backtick body with escaped backticks, text without the backslashes; an unquoted backtick body with escaped backticks)
- R-013 | L5: the interior of a quoted body is blanked, line feeds and the opener and closer stay | P2-T2, P2-T5 | TEST: ST `blanks the interior of a quoted body and keeps line feeds`
- R-014 | L6: a body without its closer | P2-T2, P2-T5 | TEST: ST `marks the body of <Form> as not terminated` (a missing closer; the word case without esac; an expanded heredoc body that ends inside a substitution)
- R-015 | L7: the ampersand before a substitution | P2-T2, P2-T5 | TEST: ST `replaces the ampersand of a descriptor-join operator before <Form>` (a `$( )`; a blank and a `$( )`; a backtick) and ST `keeps the ampersand of <Form>` (a descriptor-join operator before a word; a descriptor duplication; a background operator before a substitution)
- R-016 | Rule T: the moved scan gives the tokens it gave inline, and F12 keeps the operand whole | P1-T1, P2-T2, P2-T5 | TEST: ST `returns the tokens of <Form> as before the split` (an attached output operator; an input operator marker; a line continuation; a record without scan text with its fail-closed flag) and ST `keeps an operand whole across <Form>` (an escaped space; an escaped tab)
- R-017 | Rule B: the directory-change state of the enclosing command | P2-T1, P2-T6 | TEST: PT ROW (the three after-cd wrappers with `touch`)
- R-018 | Rule B, fail-closed read: a body that is not terminated gives unresolvable records and no target | P2-T1, P2-T6 | TEST: PT STATED (a quoted body with the word case and no esac before rm: no target and one unresolvable record with the command rm)
- R-019 | Rule H and the probe duty of the inputs: scanner state after quoted text, parameter expansions, arithmetic, an escaped quote, and a hash inside a word | P2-T1, P2-T6 | TEST: PT ROW (the ten wrappers of the group `Scanner state before a later command`, each with `touch`)
- R-020 | Rule X: `-Segment` alone runs no lexical pass and keeps the fail-closed result for a record without scan text | P2-T6 | TEST: CMD `fails closed for a record without scan text` and `tolerates a null segment list and a null record`, unedited
- R-021 | Changed rows of APPENDIX-B: the comment row and the expanded heredoc row | P2-T1, P2-T5, P2-T6 | TEST: PT STATED (rm before a trailing comment `rm src/fixture.ts # fixture note` gives `src/fixture.ts` only; an expanded heredoc body that holds a touch substitution gives its operand)
- R-022 | Unchanged rows of APPENDIX-B beside a substitution | P2-T1, P2-T6 | TEST: PT STATED (a redirection beside a quoted read-only substitution `echo "$(date)" > src/main/fixture.ts`: one unresolvable redirection record; rm with a substitution in a quoted operand: unresolvable; an unquoted backtick body that holds rm: unresolvable with the command rm)
- R-023 | F13, AC-35 on both runtimes: a modelled command in a quoted substitution on a production path is denied | P2-T3, P2-T4, P2-T6 | TEST: CT, XT `AC-35 <Outcome> <Command> on a <PathKind> path` (denies touch in a quoted substitution value `FIXTURE="$(touch src/main/fixture.ts)"`; denies mkdir before cd in a quoted substitution `FIXTURE="$(mkdir -p src/main/fixture-folder && cd src/main/fixture-folder && pwd)"`; denies rm in a quoted argument `echo "fixture $(rm src/main/fixture.ts) text"`; denies tee in a quoted backtick body; denies a redirection in a nested quoted substitution; denies touch in an expanded heredoc body; denies rm after a comment that holds an apostrophe)
- R-024 | AC-35 negative on both runtimes | P2-T3, P2-T4 | TEST: CT, XT `AC-35 <Outcome> <Command> on a <PathKind> path` (gives no output for touch in a quoted substitution on an other path; for cat in a quoted substitution on a production path; for a message heredoc that names rm; for single-quoted text that holds a substitution; for a comment that names rm)
- R-025 | F12, AC-35 on both runtimes: the whole operand matches a file-name pattern | P2-T3, P2-T4, P2-T5 | TEST: CT, XT `AC-35 denies <Form> under a file-name pattern` (rm with an escaped space in the file name `rm src/main/fixture\ file.ts`)
- R-026 | F14 and rule B, AC-36 on both runtimes | P2-T3, P2-T4, P2-T5, P2-T6 | TEST: CT, XT `AC-36 denies <Kind>` (the descriptor-join operator before a substitution `echo fixture >&$(echo fixture-name)`; a relative operand after a cd inside a quoted substitution `FIXTURE="$(cd src && rm fixture.ts)"`; rm on the line after an arithmetic shift)
- R-027 | AC-38 on both runtimes: a quoted substitution into the receipt store is denied with no run | P2-T3, P2-T4, P2-T6 | TEST: CT, XT `AC-38 denies <Tool> under the fixture store <StateCase>` (Bash with rm in a quoted substitution, with no run, `FIXTURE="$(rm -rf ~/.drm-harness/ux-approval)"`)
- R-028 | AC-40: an uncovered form inside a quoted substitution is reported and not denied | P2-T1, P2-T6 | TEST: PT STATED (a package script in a quoted substitution `FIXTURE="$(npm run fixture-build)"`: one uncovered record with the form `package-script`, no target)
- R-029 | AC-41, AC-57: the new twin is byte-identical in four locations and below 500 lines | P1-T1, P1-T5 | TEST: PAR `AC-41 has one hash for <Twin> in every location` and `keeps <Twin> below 500 lines` (the row `ux-write-boundary-command-scan.ps1`); XID `keeps the Claude and Codex copies of <Helper> byte-identical`
- R-030 | AC-47: both `core.json` manifests list the new file | P1-T1, P1-T5 | TEST: PAR `lists <Path> in <Manifest>`; `test_push_down_pack_manifest_dependency_closure.py`, unedited
- R-031 | AC-49: the brief names the new file in four byte-identical copies | P1-T4, P1-T5 | TEST: PAR `states <Line> in brief copy <Copy>`; `test_execution_environment_brief_contracts.py`, unedited
- R-032 | AC-50, AC-51, AC-52: the help block of the new file states the limits, the uncovered classes, and the DD-9 statements | P1-T1, P1-T5 | TEST: SKC, the rows that `$boundaryHelp` generates for the two new paths
- R-033 | The new file is pure and the entry hooks load it under a guard | P1-T1, P1-T2, P2-T2 | TEST: ST `imports nothing and performs no I/O` and `reads no environment variable`; `hook-dependency-guard-completeness.Tests.ps1`, unedited
- R-034 | Inputs, Do Not Do: reason codes, the deny prefix, exported names, and existing rows are unchanged | P2-T6, P2-T9 | TEST: CT, XT `denies with exactly <Code>`; every existing case of `CMD`, `CT`, and `XT`, unedited apart from the `CMD` helper
- R-035 | Constraints: new PowerShell files invoke no Python and test names are unique | P1-T6, P2-T9 | TEST: `enforcement-hooks-no-python-invocation.Tests.ps1` and `test-name-uniqueness.Tests.ps1`, unedited
- R-036 | Every row of APPENDIX-B keeps its result unless stated | P2-T8 | NO-TEST: the recheck runs the audit's own command texts, which are not fixture-named; evidence is `FEATURE/evidence/other/appendix-b-recheck.<timestamp>.md`, and the changed rows have the cases of R-005, R-006, and R-021
- PF-001 | Inputs, probe duty: a quoted substitution beside a redirection of the enclosing command, and a group inside the body | P2-T1, P2-T6 | TEST: PT ROW (the wrappers `echo "$({C})" > out/fixture.log` and `echo "$({ {C}; })"`, each with `touch`)

## Write Set

- `.claude/hooks/ux-write-boundary-command.ps1` (modify)
- `.codex/hooks/ux-write-boundary-command.ps1` (modify)
- `extensions/drm-harness/resources/claude-customizations/.claude/hooks/ux-write-boundary-command.ps1` (modify)
- `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks/ux-write-boundary-command.ps1` (modify)
- `.claude/hooks/ux-write-boundary-command-scan.ps1` (create)
- `.codex/hooks/ux-write-boundary-command-scan.ps1` (create)
- `extensions/drm-harness/resources/claude-customizations/.claude/hooks/ux-write-boundary-command-scan.ps1` (create)
- `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks/ux-write-boundary-command-scan.ps1` (create)
- `.claude/hooks/enforce-ux-write-boundary.ps1` (modify)
- `.codex/hooks/enforce-ux-write-boundary.ps1` (modify)
- `extensions/drm-harness/resources/claude-customizations/.claude/hooks/enforce-ux-write-boundary.ps1` (modify)
- `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks/enforce-ux-write-boundary.ps1` (modify)
- `extensions/drm-harness/resources/claude-customizations/pack-manifests/core.json` (modify)
- `extensions/drm-harness/resources/codex-and-agents-customizations/pack-manifests/core.json` (modify)
- `.agents/skills/execution-environment/SKILL.md` (modify)
- `.claude/skills/execution-environment/SKILL.md` (modify)
- `extensions/drm-harness/resources/claude-customizations/.claude/skills/execution-environment/SKILL.md` (modify)
- `extensions/drm-harness/resources/codex-and-agents-customizations/.agents/skills/execution-environment/SKILL.md` (modify)
- `tests/scripts/claude-hooks/ux-write-boundary-command.Tests.ps1` (modify)
- `tests/scripts/claude-hooks/ux-write-boundary-command-scan.Tests.ps1` (create)
- `tests/scripts/claude-hooks/ux-write-boundary-command.ProbeTable.Tests.ps1` (create)
- `tests/scripts/claude-hooks/ux-write-boundary-command.ProbeTable.Cases.ps1` (create)
- `tests/scripts/claude-hooks/enforce-ux-write-boundary.Targets.Tests.ps1` (modify)
- `tests/scripts/codex-hooks/enforce-ux-write-boundary.Targets.Tests.ps1` (modify)
- `tests/scripts/claude-hooks/ux-write-boundary.Parity.Tests.ps1` (modify)
- `tests/scripts/codex-hooks/cross-tree-helper-identity.Tests.ps1` (modify)
- `tests/scripts/claude-runtime/ux-approve-skill-contract.Tests.ps1` (modify)
- `.dev/active/1327-ux-approval-capture-and-write-boundaries/spec.md` (modify)
- `.dev/active/1327-ux-approval-capture-and-write-boundaries/user-story.md` (modify)
- `.dev/active/1327-ux-approval-capture-and-write-boundaries/evidence/**` (create)

## Test Plan

- Unit: the cases of `## Requirement Test Inventory` in `ST`, `PT`, `CMD`, `CT`, `XT`, `PAR`, `XID`, and `SKC`; fail-before runs in P2-T1 to P2-T4 and the pass-after run in P2-T9.
- Probe: the full table of rule E in `FEATURE/evidence/other/probe-table.<timestamp>.md` and the recheck in `FEATURE/evidence/other/appendix-b-recheck.<timestamp>.md`.
- Integration: none locally; the integration and golden lanes run in CI only.
- Coverage evidence: `FEATURE/evidence/remediation-baseline/baseline-citation.<timestamp>.md` (before), `FEATURE/evidence/qa-gates/coverage-delta.<timestamp>.md` (remediation gate), and `FEATURE/evidence/qa-gates/confirmation-comparison.<timestamp>.md` (full pass against the `Phase 0 baseline`).

## Open Questions / Notes

- F3, F4, and F11 stay observations by the coordinator's instruction. `timeout`, `stdbuf`, `eval`, and `trap` are not read through and not reported.
- Limits that stay as the help block states them: a command word that comes from a variable, a substitution, an alias, or a function; a shell that reads its program from a pipe; and an unquoted `>` in `[[ ]]` or in arithmetic.
- The unquoted backtick position stays fail-closed for a modelled command word. Reading it exactly would change a recorded `APPENDIX-B` row and the cycle 1 row `a backtick substitution`, and the denial holds either way while a run is active.
- Every unresolvable record gives no output when no run is active, so a receipt-store target behind a fail-closed read is not denied with no run. This is the existing AC-36 rule.
- `-Segment` without `-CommandText` reads no quoted body. Both entry hooks pass `-CommandText`, and the entry rows of R-023 and R-026 fail if either stops doing so.
- The spec inventory edit of P1-T3 adds file rows only. DD-8 names two twin files in prose; that sentence is a design decision and is not edited, and AC-41 is satisfied for the new file by the `PAR` row.
