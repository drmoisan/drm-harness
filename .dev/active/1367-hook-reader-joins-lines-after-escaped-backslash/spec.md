# hook-reader-joins-lines-after-escaped-backslash (Spec)

- **Issue:** #1367
- **Parent (optional):** none
- **Owner:** drmoisan
- **Last Updated:** 2027-01-01
- **Status:** Draft
- **Version:** 0.2
- **Work Mode:** full-bug (this file is the sole acceptance-criteria source)

Notation: `BS` is one backslash, `LF` a line feed, `CRLF` a carriage return and a line feed. A "run" is the maximal sequence of backslashes directly before a line break.

## Context

- The shared command reader of the enforcement hooks joins two lines whenever the first ends in a backslash. It does not check whether that backslash is itself escaped. A POSIX shell runs the second line as its own command, so a gate evaluates text that differs from what runs.
- Impact: a governed command on the second line is read as operands of the first command and is admitted. Severity is Medium (`issue.md`).
- Environment: every host on which the hooks read POSIX command text. Found on Linux.
- Inputs: `research/research.2027-01-01T19-55.md` and `evidence/other/gate-measurement.2027-01-01T19-46.md`. "Measured" below refers to the second file; other findings are static.

## Repro & Evidence

- Text: `echo a BS BS LF <governed command>`, passed to `ConvertTo-CommandLineNormalizedText`.
- Expected: the line break stays and the reader reports two commands. Actual: the second backslash and the break become a space and the reader reports one command headed by `echo`.
- The result is deterministic. The measured gates in the table under Gate cases admit this form today. Codex gates were not measured; they load the byte-identical reader.
- `pwsh -NoProfile -Command 'Set-Location C:BS LF poetry install'` is also admitted today, and so is the same text with `pytest tests` (measured).

## Scope & Non-Goals

- In scope: `ConvertTo-CommandLineNormalizedText` with its help text, in the copies listed under Files to change, and new regression tests.
- Out of scope: settings, permissions, hook registrations, manifests, gate scripts, skills, and rules. No ledger entry is needed, because no gate or evidence requirement is reduced.
- Out of scope: every item under Follow-ups. A remaining wrong reading listed there is a known limitation of this change, not a gap in it.

## Root Cause Analysis

- Confirmed: `[regex]::Replace($CommandText, '\\\r?\n', ' ')` matches the last backslash of any run without counting the run. The scanner `Read-CommandLineSegment`, which runs afterwards, already consumes a backslash together with the next character and is correct.
- The same expression ignores quoting, so it also rewrites single-quoted text, which a shell passes on literally.

## Proposed Fix

### Behavior rules

- **R1 Parity.** An odd run directly before LF or CRLF is a continuation: the last backslash and the break become one space, and the other backslashes stay. An even run is not a continuation: the text and the break stay unchanged. This applies to unquoted text and inside double quotes.
- **R2 Single quotes.** A closed single-quoted span is copied unchanged. A single quote inside double quotes, or one preceded by an escaping backslash, does not open a span.
- **R3 Fail-closed fallback.** R1 alone applies, including inside single quotes, in two cases:
  - to the whole text, when the text holds `<<` or a word-start `#`;
  - from an unclosed quote to the end of the text.

  A `#` is at a word start at the beginning of the text or directly after whitespace or one of `;`, `&`, `|`, `(`, `)`. Both triggers are tested on the raw text, so `<<` or `#` inside quotes, a here-string, or a shift also selects the fallback.
- **R4 CRLF.** CRLF counts as a line break for a continuation, as today. dash and bash end the command there (measured). This is a recorded limitation and a follow-up.
- **R5 PowerShell payloads.** The PowerShell adapter never joins payload text, so R2 keeps a single-quoted payload literal. A double-quoted payload is joined by the outer shell itself, so joining it is correct. Under the fallback a single-quoted payload is still joined as today (follow-up).

### Reading under the fallback

| Text | Odd run | Even run |
|---|---|---|
| Heredoc body, quoted or unquoted delimiter | Joined. A shell does this only for an unquoted delimiter and LF. | Break kept, as in a shell |
| Comment | Joined, although a shell ends the comment at the break | Break kept, as in a shell |
| After an unclosed quote | Joined, as today | Break kept |

The purpose is that an apostrophe in a heredoc body or a comment cannot make the reader lose its quote position and leave unjoined a continuation that is joined today.

### Boundaries and invariants to preserve

- The function is idempotent, because the top-level path applies it twice.
- Its name, parameters, output type, null and empty handling, and `{}` quoting are unchanged, including for a `{}` directly before a continuation.
- Text with no backslash before a line break yields today's output.
- No correct denial becomes an allowance.
- **Accepted effect.** One class of incorrect denial disappears: a quoted-delimiter heredoc whose last body line ends in an escaped backslash, followed by a command the gate does not govern. Today the delimiter line is joined to the body and the heredoc reads as unterminated. The gate that governs the following command still denies it (measured).

### Files/modules to change

The same edit goes into each copy; the copies are byte-identical before and after.

- `.claude/hooks/hook-command-payload.ps1`
- `.codex/hooks/hook-command-payload.ps1`
- `extensions/drm-harness/resources/claude-customizations/.claude/hooks/hook-command-payload.ps1`
- `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks/hook-command-payload.ps1`

The help `.DESCRIPTION` of the function states the old rule and must state R1 to R3. All consuming gates receive the fix through this function and need no edit.

### Technical specifications

- Input: one string, possibly null or empty. Output: one string. No configuration key, log output, feature flag, or dependency is added. Errors are handled as today.
- Performance: no timing target is set.
- Rollback: revert the function in every copy.

## Assumptions, Constraints, Dependencies

- Each copy stays at or under 500 lines. `tests/scripts/codex-hooks/legacy-codex-hook-contracts.Tests.ps1` enforces this for the Codex copies. The file has 484 lines today, so the net addition is at most 16 lines including help.
- Compatibility: Windows and Linux hosts run the same code. Tests compose every line break as an escape sequence, so checkout line endings cannot change a case.
- External dependencies: none.

## Test Strategy

- New `tests/scripts/claude-hooks/hook-command-payload.LineContinuation.Tests.ps1`: reader cases on the Claude and Codex copies.
- New `tests/scripts/claude-hooks/hook-command-consumers.Issue1367.Tests.ps1`: gate cases on each runtime that has the gate. Each gate has the faulty text, a one-backslash continuation control, and an ungoverned control.
- The new gate cases are run against the unfixed reader first, and the failing run is recorded under `evidence/regression-testing/`.
- Tests mock the checkpoint and main-checkout readers named in the research, start no governed command, and create no temporary files.
- Toolchain: PowerShell format, analyze, and test in order, restarted after any change.

### Gate cases

Each governed command is the second line after `echo a BS BS LF`, unless a full text is given. The spellings are ones admitted today; plain `git commit` and `gh issue create` are already denied and must not be used as proof of the fix.

| Gate | Governed command | Runtimes | Basis |
|---|---|---|---|
| `enforce-pr-author-skill` | `gh pr create` without a body file | Claude | Measured |
| `enforce-orchestration-preimplementation-gate` | `git -C /tmp/x commit -m x` | Claude, Codex | Measured on Claude |
| `enforce-epic-merge-gate` | `gh pr merge 12 --merge` | Claude, Codex | Measured on Claude |
| `enforce-epic-worktree-removal-gate` | `git worktree` removal of `/tmp/x` | Claude, Codex | Measured on Claude |
| `enforce-parallel-worktree-removal-gate` | `git worktree` removal of `/tmp/x` | Claude | Measured |
| `enforce-worktree-poetry-venv` | `poetry install` with an outside `VIRTUAL_ENV` | Claude, Codex | Measured on Claude |
| `enforce-test-execution-policy` | `pytest tests` | Claude, Codex | Measured on Claude |
| `enforce-promotion-mcp-only` | `gh -R o/r issue create` | Claude, Codex | Measured on Claude |
| `enforce-epic-merge-gate-direct` | a direct `git merge` in the gate's scope | Claude, Codex | Static |
| `enforce-epic-merge-gate-review` | full text `gh pr merge --merge --body x BS BS LF 42` | Claude, Codex | Static |

## Acceptance Criteria

Every criterion is verified locally except AC-20, which depends on CI.

- [ ] AC-1: For unquoted text, runs of one and three backslashes before LF and before CRLF each become the run without its last backslash, followed by one space in place of the break.
- [ ] AC-2: For unquoted text, runs of two and four backslashes before LF and before CRLF are returned unchanged with the break, and the reader reports the next line as a separate command.
- [ ] AC-3: Inside double quotes, runs of one to four backslashes before LF and before CRLF give the same results as AC-1 and AC-2 for the normalized text.
- [ ] AC-4: With no fallback trigger, a closed single-quoted span holding runs of one to four backslashes before LF and before CRLF is returned unchanged. A single quote inside double quotes and an escaped single quote do not open a span.
- [ ] AC-5: With `<<` in the text, and separately with a word-start `#` at the text start and after whitespace, `;`, `&`, `|`, `(`, and `)`, odd runs are joined and even runs are unchanged, including inside single quotes. A `#` inside a word does not trigger the fallback.
- [ ] AC-6: After an unclosed single quote and after an unclosed double quote, odd runs are joined and even runs are unchanged to the end of the text, while a closed single-quoted span before the unclosed quote is returned unchanged.
- [ ] AC-7: A governed command continued with one backslash stays denied when it follows a heredoc whose body holds an apostrophe, and when it follows a comment that holds an apostrophe.
- [ ] AC-8: Applying the function to its own output returns the same text for every reader case in AC-1 to AC-6.
- [ ] AC-9: Null and empty input, text with no backslash before a line break, and `{}` placeholder text, including `{}` before a continuation, yield the same output as before the change.
- [ ] AC-10: For each gate in the Gate cases table with basis "Measured" or "Measured on Claude", the listed text is now recognized as governed and denied, or classified as governed by the function that decides the denial, in every runtime listed for the gate.
- [ ] AC-11: `enforce-epic-merge-gate-direct` recognizes the direct `git merge` on the second line in both runtimes.
- [ ] AC-12: `enforce-epic-merge-gate-review` binds no PR number for `gh pr merge --merge --body x BS BS LF 42` in both runtimes.
- [ ] AC-13: The gate cases for AC-10 to AC-12 fail against the unfixed reader, and that run is recorded under `evidence/regression-testing/`.
- [ ] AC-14: The single-quoted payloads `pwsh -NoProfile -Command 'Set-Location C:BS LF poetry install'` and the same text with `pytest tests` are recognized as governed by the Poetry and test-execution gates in both runtimes.
- [ ] AC-15: For each gate in the Gate cases table, a governed command continued with one backslash that is denied today stays denied, and the ungoverned control is not denied.
- [ ] AC-16: The full existing PowerShell suite passes with no existing test file changed.
- [ ] AC-17: The copies listed under Files to change are byte-identical, each has at most 500 lines, and the function help states R1 to R3.
- [ ] AC-18: Line coverage of `hook-command-payload.ps1` is at least 85% for each measured copy, does not drop from the baseline, and every changed executable line is covered.
- [ ] AC-19: The branch diff changes no production file other than the listed copies, and changes no settings permission, hook registration, manifest, gate, skill, or rule.
- [ ] AC-20 (CI-dependent): The required CI checks, including the PowerShell tests on Windows and Linux where CI runs them, pass on the pull request head.

## Risks & Mitigations

| Risk | Mitigation |
|---|---|
| Quote tracking loses its position and leaves a continuation unjoined | R3, AC-5 to AC-7 |
| A copy is missed | AC-17 and the existing mirror tests |
| A test uses a spelling that was already denied | Gate cases table and AC-13 |
| The file exceeds its pinned size | Compact the function; do not add a helper file, which would need manifest entries |

## Rollout & Follow-up

The fix takes effect when the branch merges; destination repositories receive it with the next push-down. No monitoring is needed.

### Follow-ups (out of scope, not made worse by this change)

Confirmed readings that stay as today:

- **Comment ending in one backslash:** the next command is joined to the comment, while a shell runs it.
- **One backslash before a quoted-delimiter heredoc terminator:** the terminator is joined, while a shell does not join it.
- **Odd run before CRLF:** joined, while dash and bash end the command (R4).
- **Word split by a continuation** (`comBS LF mit`): joined with a space, while a shell joins with nothing.
- **Single-quoted PowerShell payload under the fallback:** an odd run is still joined (R5).

Static findings, unmeasured:

- **Parallel abandon gate, split option:** `--disposition BS LF abandon` appears to be allowed without the marker, because a stray backslash token separates the words.
- **Parallel abandon gate, marker on another line:** a `--confirm-abandon` on a different line appears to count for the same segment.
- **`validate-bash.ps1`, split phrase:** a blocked phrase split by a continuation, such as `rm BS LF -rf`, appears not to match.
- **ANSI-C quoting** (`$'...'`): an escaped quote inside it appears to desynchronize quote tracking in the reader and the scanner.
