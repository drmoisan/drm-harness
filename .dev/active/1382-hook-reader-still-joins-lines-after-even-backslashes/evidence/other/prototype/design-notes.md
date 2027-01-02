# Issue 1382: measured design notes (orchestrator, preparation)

Design. T is the command text, T' is the shell reading of T. `ConvertTo-HookCommandShellReadingText` inserts one blank between
the backslash run and the line break wherever a shell does NOT join, so the unchanged reader (`\\\r?\n` -> blank) no longer joins
there. No reader or gate file changes. The PreToolUse dispatcher of each runtime runs all hooks on T as today; when that gives no
deny, the tool is `Bash` (Codex: also `shell_command`) and T' differs from T, it runs the hooks again on the payload with
`tool_input.command` = T'. deny = deny(T) OR deny(T').
Only deny, defer and ask results of the second run are used; when there are none the output is byte-identical to today.
A deny found by the second run keeps the gate token first in its reason and adds one sentence that names the shell reading.
Rewriter failure -> deny `HOOK_DISPATCH_BLOCKED:`; missing helper file -> the existing dependency-failure deny.

Consumer outside the dispatcher: `.claude/hooks/enforce-pr-author-command-allowlist.ps1` (frontmatter hook of
.claude/agents/pr-author.md; no Codex twin). It is an allowlist: `git log BSBS LF rm x` is read as `git log` arguments. It must
evaluate T and then T' itself and deny when either denies. `.github/hooks/*` do not use the reader.

Two-reading rule for helpers that return a value: no value crosses readings. Each run is one complete decision with its own
values (pull request number, selector, target worktree, runner). When the verdicts differ the call is denied. When both allow,
each value was authorized in its own run, and the value of T' is the one the shell uses.

Rewrite rules: CRLF always breaks. A comment (word-start unquoted `#`) always breaks, and quotes in it do not open a span.
Unquoted even run breaks, odd joins. Double quotes: odd joins, even breaks, except run%4==2 when the segment is led by a POSIX
shell or eval and the span has no `#`, backtick or `$(`. Single-quoted spans and heredoc bodies are rewritten recursively
(depth <= 4). A single-quoted payload of pwsh/powershell always breaks. Last body line of a quoted-delimiter heredoc breaks.


Measurements (main 5dcb9339e, both sides same process settings; each control denied alone on both sides):
- Gate functions, 8 gates x 14 separators, Claude 112 rows, Codex 84 rows: all even, four, comment, CRLF, sh -c, pwsh and
  substitution forms that were admitted are denied; odd runs (1, 3) unchanged; no deny -> allow.
- Direct leg corpus 5773 texts: 355 allow -> deny, 3024 deny kept, 0 lost (both runtimes identical).
- Merge corpus 2472: 44 allow -> deny, 1803 kept, 0 lost. Author corpus 1375 (Claude): 132 allow -> deny, 690 kept, 0 lost.
- 20 named direct texts of #1367: 15 denied today stay denied; 6 of those 15 are allowed when the shell reading stands ALONE,
  which is why it can only be added; 3 allow -> deny; 2 stay allowed (payload lines 1 and 2 alone; encoded payload alone).
- Real commands of this project: 25362 distinct commands, 12 hold a backslash before a line break, 0 change decision.
- End to end through the real dispatcher processes, 31 texts x 2 runtimes x 2 sides + 12 real x 2 x 2: 0 lost. `echo a` and an odd
  continuation: no second run. Second run adds 0.24 s median, 0.48 s maximum for short texts (one dispatcher run is about 1.2 s);
  about 1.0 s for the largest real text on Codex. Rewriter alone: 92000 characters 67 ms; adversarial 21001 characters 101 ms.
- The test-execution hook only probes the machine lock; it does not hold it or wait, so a second run has no side effect.
- Codex dispatcher timeout in config.toml: 750 s; Claude 600 s. The largest measured total is under 6 s.

Known limits (unchanged from today, no lost denial): a command formed only by concatenated quoted parts; `-EncodedCommand`;
heredoc delimiter word with an attached even run; comments inside `"$(...)"`; ANSI-C quotes; a command after
if/then/do/else/!/{ (separate follow-up); a plain line break after a comment with an apostrophe.

Decisions after research (they govern over the prototype):
1. Fail closed. In both dispatchers the whole second-reading step (trigger, rewrite, payload build, second run) is in try/catch with
   ErrorActionPreference Stop; any error returns a deny that starts `HOOK_DISPATCH_BLOCKED:` and names issue 1382's reading step.
2. One parser for the trigger. The command is read with the parser the gates use (ConvertFrom-Json on the payload text, the same
   property access). No backslash directly before a line break (`\\\r?\n`) -> no rewrite, no JsonNode, output as today. Only when
   T' differs is the payload rebuilt; the rebuilt payload must be read back with the gates' parser and give exactly T', otherwise
   deny as in 1. An input payload the gates' parser cannot read keeps today's behavior.
3. Each second-run deny is copied, the sentence that names the shell reading is appended after its reason, then the unchanged join
   function combines the results. ask and defer of the second run are kept; its allow results and additional context are dropped.
4. Claude hook timeout is 600 s by the current documentation (not 60 s); Codex 750 s. A timed-out hook does not block, so the cost
   limit matters: at most one extra run.
5. The allowlist hook loads the new helper guarded and denies with its own prefix PR_AUTHOR_COMMAND_NOT_ALLOWED: when the helper
   cannot be loaded or the rewriter fails. It evaluates T, and only when T is allowed and T' differs, T'.
   Measured in scratch: `git log BSBS LF rm x`, `git log BS CRLF rm x`, `git log # cBS LF rm x` are allowed today and denied with T';
   `git log BS LF --oneline` and a `gh pr create` continued by BS LF are unchanged.
6. Codex gates registered for `Bash` only are not added to `shell_command` (existing registration, out of scope).
Cost limits for acceptance: no second run without the trigger; at most one extra run; rewriter at most 1000 ms for a
100000-character text and for a 20000-character adversarial text (measured 67 ms and 101 ms) as a recorded measurement, not a unit
test with a wall clock; end to end median added time at most 1.0 s for texts below 1000 characters (measured 0.24 s).
