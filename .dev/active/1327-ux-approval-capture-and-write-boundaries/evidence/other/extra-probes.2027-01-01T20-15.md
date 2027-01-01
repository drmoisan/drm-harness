# Extra parser probes before the remediation gate (issue #1327, cycle 2)

Timestamp: 2027-01-01T20-15
Command: `sh SCRATCH/issue-1327-r2-probe.sh .claude/hooks <case file>` for three case files (an in-memory call of `Read-CommandLineSegment` and `Get-UxWriteBoundaryCommandTarget` per command text; no test suite is started), then the static check of the seven cycle files and `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath <the eight files of the task selection>` without coverage
EXIT_CODE: 0

Output Summary: the orchestrator asked for probes beyond the plan's rows for each class of the plan's class table, on the finished parser (after [P1-T6]). 332 command texts were probed: 59 for the command position, 69 for operator spellings, 33 for operand termination, 90 for option-carried targets, and 81 follow-up forms across the four classes. Four forms returned no target, or a wrong token as the target, for a modelled write on a literal path. Each fix is inside a rule of the plan, each form has a new row in both target suites, and the selection passes: 985 tests, 0 failed, 0 skipped (merged JUnit file, 8 test files, run 2027-01-01T20-15 UTC). The static check reports 7 files, 0 with format drift, 0 analyzer findings; the four copies of the parser have one SHA-256 and 479 lines.

## Forms found and fixed

| Class | Form | Before | After | Rule | New row in both target suites |
| --- | --- | --- | --- | --- | --- |
| P6 command position: wrapper words | `/usr/bin/env rm src/a.ts`, `/usr/bin/sudo rm src/a.ts` | no target, no record | target `src/a.ts` | P: the prefix word is compared by its file name part, as the command word already is | rm behind a prefix word named by its path |
| Operator spellings: descriptor duplication | `echo x 2>&1>src/a.ts`, `echo x >&2>src/a.ts` | the target was the token `1>`; the file was not a target | target `src/a.ts` | U: the descriptor goes with the duplication operator and the operator written against it stays | a redirection written against a descriptor duplication |
| Operator spellings: input duplication | `cat <&3>src/a.ts` | no target, no record | target `src/a.ts` | U, same change | a redirection written against an input duplication |
| Option-carried targets: sed | `sed -rni.bak s/a/b/ src/a.ts` | no target, no record | target `src/a.ts` | D: a cluster of flag letters that reaches the in-place letter is in-place, with or without a suffix | sed with a suffix after a cluster that ends in the in-place letter |

The plan's own rows and the cycle 1 probe rows return the same values after these fixes, except the corrected `2>&1>` row.

## Forms that return no target and are outside the plan's rules (reported, not changed)

- `timeout 5 rm src/a.ts`, `stdbuf -o0 rm src/a.ts`, `eval rm src/a.ts`: the wrapper words of rule P are `env`, `sudo`, `time`, `command`, `nohup`, `exec`, `nice`, and `builtin`; any other word that runs its arguments as a command is not modelled, and no record is returned.
- `echo x >src/a\ b.ts`: an operand with an escaped space is split at the space, so the target is `src/a\`. A directory pattern still matches it; a file-name pattern does not.
- `echo x >&$(cmd)` and `echo x >& $(cmd)`: the scanner emits no record between `&` and `$(`, so the first word of the substitution is read as the operand. The path is not literal.

## Forms that fail closed (unresolvable, denied while a run is active)

`nice -5 rm src/a.ts`; `exec -x rm src/a.ts`; `builtin -x rm src/a.ts`; `/usr/bin/env -S rm src/a.ts`; `cat <<EOF>src/a.ts` with the body (a `>` written against the heredoc word); `echo x >| src/a.ts`; `tee src/a.ts < <(cmd)`; `( cd src && rm a.ts )`; `env -C src rm a.ts`.

## Forms that read as expected, by class (examples)

- Command position: `if`, `while`, `until`, `case` branches, function bodies, `! sudo`, `time -p`, `do FOO=1 BAR+=2 rm`, `exec -cl -a n rm`, `nice --adjustment=5 rm`, `builtin command rm`, quoted and escaped names, a line continuation inside the name, a redirection before the word or between a prefix word and the word, `coproc NAME { rm ...; }`.
- Operator spellings: `>`, `>>`, `N>`, `&>`, `&>>`, `>&word`, `<>`, `N<>`, `{fd}>`, `exec N>file`, a heredoc or a here-string before or after the output operator, `<&N` and `N<&M` before the output operator, two output operators on one command, `|&`.
- Operand termination: `;`, `|`, `&&`, `||`, `)`, `<`, `<<<`, `<&N`, `<&-`, `N>&M` between operands, `&>` between operands, a heredoc word, a tab, a line feed, a line continuation.
- Option-carried targets: every `-t` and `--target-directory` spelling of cp and mv in any position, `-T`, `-S` with a separate or attached value, the sed in-place and script options in the separate, attached, inline, and abbreviated spellings, and the value options of tee, touch, mkdir, and rm. `sed` without an in-place option returns no target, as intended.
