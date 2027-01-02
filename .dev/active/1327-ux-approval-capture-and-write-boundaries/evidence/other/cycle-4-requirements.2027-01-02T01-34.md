# Cycle 4 Requirements - Issue #1327

Timestamp: 2027-01-02T01-34
Source: instructions of the epic coordinator to the item orchestrator for remediation attempt 4. They are coordinator instructions, not owner directives. They supplement `remediation-inputs.2027-01-02T00-30.md` (findings F16, F17, F18; optional F19, F20), whose `Results that must not change`, `Probe Duty Before the Gate`, `Verification`, and `Do Not Do` sections stay in force.

## R-A: design rule (F16, F17, F18 fixed by design)

- The reader has an explicit, documented list of the constructs it models.
- When the reader cannot determine where a quoted, nested, or expanded part ends, or meets a construct that is not on the list, the command is unresolvable and is refused.
- The refusal does not depend on the shared scanner's quote state.
- Where the lexical pass and the shared scanner read the same text differently, the command is unresolvable unless the difference is listed and proven harmless.
- The list is stated in the design text of `spec.md` and in the code help.
- The acceptance criteria text is unchanged. If the stricter rule cannot be met without changing a criterion, stop and report that.
- Take F19 and F20 where the design covers them.

## R-B: probe table from a grammar

- Generate nested forms from a grammar: plain and double quotes, `$'...'`, `${...}`, `$(...)`, backticks, arithmetic, here-documents (quoted and unquoted delimiter), `case`, comments, and combinations to depth 3.
- Extend the earlier 2448 rows; keep those rows.
- Targets include the protected approval records under `~/.drm-harness/ux-approval`, beside governed and ungoverned paths.
- Compare the expected structure with what bash parses, using parsing only (for example `bash -n`, or the parsed form of a function definition that is never called). Never run a probe command. Do not redirect, write, or delete anything at a probe target.
- Keep the committed suite within the repository's runtime limits: generate rows in memory; sample or split when the full product is too large, and state what is not covered. Add no dependency.
- Do not edit an expected result of the probe table by hand.

## R-C: refusal-rate measurement

- Measure how many ordinary commands the stricter rule refuses, using the Bash commands of Claude Code session transcripts on this machine (under `~/.claude/projects/`), read locally only.
- Classify them with the reader; execute none of them.
- Commit only counts and generic shapes (for example "unmodelled construct: process substitution, 12 of 9000"). Commit no transcript text, command text, path, name, or other transcript content, and send none to any outside service.
- Keep working files in SCRATCH and delete them when the measurement is recorded.
- Compare the refusal count before and after the change.
- Ordinary reads and ordinary test, git, lint, and build commands stay allowed: where one is refused, model the construct it needs instead of weakening the rule, and record the remaining refusals by shape.

## R-D: merged head

- The branch head contains the `--no-ff` merge of `origin/epic/ux-gated-workflow-integration` (made by the orchestrator before planning). The final QA and the review run on a head that contains it. The remediation gate includes the sync check for the paths the merge changed.

## R-E: refused actions

- A refused command or report is not reworded, wrapped in a script, sent through another tool, or respelled so that a hook does not match it. Use a form that the refusal or the skill documents, or leave the action undone and report the exact refusal text. DEV-1 and DEV-3 of this feature were breaches of this rule.

## Hard limits

- Do not narrow AC-35, DD-8, or the covered-tools text; do not move a form to the uncovered list in place of a correction.
- Do not change `hook-command-scanner.ps1` or `hook-command-heredoc.ps1`.
- Do not change reason codes, the deny prefix, an exported name, or the policy file.
- Do not weaken or remove an existing test row except the one scan-suite row that F16 names.
- The parser file and its test file stay below the 500-line bound of the parity suite; all hook and bundle copies stay byte-identical.

## After verification

- Check AC-35 in `spec.md` and the covered-tools criterion in `user-story.md` again with no text change. Criteria that depend on integration CI stay unchecked and are recorded as pending.
- CD-1, CD-2, and DEV-1 to DEV-3 stay listed for the owner and are not marked approved. A new deviation is recorded the same way.

## Working rules for every worker

- Run test suites only through the launcher, as the `test-execution-policy` skill states. Do not override `XDG_STATE_HOME`. At most two heavy test processes at the same time. Use scoped runs without `-Coverage` where no coverage evidence is needed, and keep the default 20-minute limit.
- This host has `python3` but no `python`. For full Pester runs, append the worktree's `.venv/bin` to `PATH`. Reinstall Poetry or npm dependencies only if missing.
- Include `enforcement-hooks-no-python-invocation.Tests.ps1` and `test-name-uniqueness.Tests.ps1` in each gate.
- Combine pushes, so that CI runs no more often than needed.
- Use synthetic fixtures only, and label simulated approvals as fixtures.
- Never commit credentials or approval receipts, create accounts, publish, or release.
- Read the clock for every timestamp recorded.
- Leave other agents' worktrees, branches, and processes alone.
- Leave no uncommitted files in the worktree on return.
- End commit messages with the two trailer lines the delegation prompt gives.
