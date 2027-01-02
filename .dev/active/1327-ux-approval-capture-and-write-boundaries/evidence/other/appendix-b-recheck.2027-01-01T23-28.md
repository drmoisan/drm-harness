# Recheck of the APPENDIX-B parser probes (issue #1327, [P2-T8])

Timestamp: 2027-01-01T23-28
Command: `python3 SCRATCH/issue-1327-r3-appb-extract.py <policy audit> SCRATCH/issue-1327-r3-appb.jsonl` (every code span of the first column of the tables under `### Parser probes` of `policy-audit.2027-01-01T21-39.md`), then `pwsh -NoProfile -File SCRATCH/issue-1327-r3-appb-run.ps1 -Version before` and `-Version after` (one process each at niceness 15, in memory, no command text run), then `python3 SCRATCH/issue-1327-r3-appb-report.py`
EXIT_CODE: 0
Output Summary: 244 texts were run: the 221 code spans of the five tables and 23 texts composed from rows that describe their text in words. 20 texts have a result that differs from the recorded one, and each is a text of `### Changed rows of APPENDIX-B` of the plan with the result stated there. No other text changed, after one correction that this task made (below).

TEXTS: 244
CHANGED_TEXTS: 20
STATED_TEXTS_NOT_CHANGED: 0
UNSTATED_CHANGES: 0

## Method

- Recorded result: the three result cells of the audit row (listed per row at the end), and, as the exact form of it, the result of the parser before this cycle: the files `hook-command-scanner.ps1`, `hook-command-heredoc.ps1`, and `ux-write-boundary-command.ps1` of `.claude/hooks` at the cycle start commit e57ab81a3, called as the audit states (`Read-CommandLineSegment -CommandText <text>` passed to `Get-UxWriteBoundaryCommandTarget -Cwd /w -ProfilePath /home/u`).
- Observed result: the hook files of the tree that the P2-T8 commit records (parser file SHA-256 5819e0a0c0e9713397a66e13e304382dd6eec28c638164a46f7d72cb9fb018fc, scan file SHA-256 705e45c4159818b331773cb0da3fc089afe3c1b402d3ce8fe9e7f958056fb2c6), called as the entry hooks call them (`Get-UxWriteBoundaryCommandTarget -CommandText <text> -Cwd /w -ProfilePath /home/u`).
- Compared: the ordered target operands, the ordered command, operand, and kind of each unresolvable record, and the ordered uncovered forms. A text is `unchanged` only when all three are equal.
- Some code spans are parts of a command (`>>`, `time -p`, `else`); they were run as they stand and none changed. A row that describes its text in words (a pipe, a heredoc with a body, a line feed) was also run as a composed text, marked `composed from the row text`.

## Changed texts (20), each stated by the plan

| Plan statement | Texts | Result now |
| --- | --- | --- |
| Table `Form of F13`, the command texts above the comparison rows (F13) | the eleven code spans of audit lines 420 to 428, and the text composed for line 424 (`echo y` piped into `tee src/main/a.ts` inside `echo "out: $(...)"`), whose row is one of those rows | the operands of the inner command as targets; the `mkdir` and `cd` row gives `src/main/n` |
| `echo x >&$(cmd)` and `echo x >& $(cmd)` (F14) | 2 | no target and one unresolvable redirection record |
| The four texts with an escaped space (F12) | 4 | one operand each, `src/a b.ts` or `src/my dir/a.ts` |
| `rm src/a.ts # note` (L1) | 1 | the target `src/a.ts` only |
| A heredoc with an unquoted delimiter whose body holds `$(touch src/main/a.ts)` (addendum, L3) | 1 (composed for line 470) | the target `src/main/a.ts` |

The plan counts eleven F13 texts; they are the eleven code spans. Line 424 describes its command in words, so its text is the twelfth text of the same rows.

## Correction made in this task

The first run of this recheck (at commit ff01b563c) showed three texts outside the plan's list whose unresolvable records kept their count, command, and kind but whose `Operand` text had changed: `rm "src/main/$(basename x)"`, `rm "$(echo src/main/a.ts)"`, and `echo >"$(x)"`. Rule L5 writes the interior of a quoted body as spaces before the scanner reads the text, so the operand was returned as, for example, `src/main/$(          )`. The entry hooks print that operand in the denial reason.

Correction, in the scan file and the parser file with their copies: each body of a double-quoted span carries its written form and its blank form; `Add-UxWriteBoundaryCommandOperandText` records, for each token that holds a blank form, the token as it was written; and `Get-UxWriteBoundaryCommandTarget` names the operand of an unresolvable record from that record. Targets, commands, kinds, and the decision are not affected. New cases: `records the written text of a token that holds <Form>` (5 rows), `records a token text that stands for two written texts as itself`, and `records nothing for <Form>` (2 rows) in `ux-write-boundary-command-scan.Tests.ps1`, and `names an operand beside a quoted substitution as it was written` in `ux-write-boundary-command.ProbeTable.Tests.ps1`. After the correction the three texts have their recorded result, the probe table was run again (`probe-table.2027-01-01T23-28.md`, `DIFFERING_ROWS: 0`), and this recheck was run again; the figures above are from that run.

Known limit of the correction, outside APPENDIX-B: when two tokens of one command have the same blank form for different written texts (`rm "$(echo aa)" "$(echo bb)"`), and when the operand is a part of a token (`cp -t"src/$(echo x)" a`), the operand of the unresolvable record keeps the blank form. The record, its command, its kind, and the denial are the same as before the cycle; only the operand text in the reason differs.

## Checks after the correction

- Static (format check and analyzer, 13 files named by path): format drift 0, analyzer findings 0. Line counts: parser file 493, scan file 369, `ux-write-boundary-command-scan.Tests.ps1` 291, `ux-write-boundary-command.ProbeTable.Tests.ps1` 119.
- Four copies of the parser file and of the scan file: one SHA-256 value each.
- Launcher, `pester -TestPath` over 12 files (`ux-write-boundary-command.Tests.ps1`, the probe table suite, the scan suite, both targets suites, both `enforce-ux-write-boundary.Tests.ps1` files, the parity suite, `cross-tree-helper-identity.Tests.ps1`, `ux-approve-skill-contract.Tests.ps1`, `enforcement-hooks-no-python-invocation.Tests.ps1`, `test-name-uniqueness.Tests.ps1`): exit 0, 1815 tests, 0 failures. Two launcher calls returned exit 75 (queue timeout) before a suite started and were repeated unchanged.

## Recorded result cells of each audit row

`line | targets | unresolvable | uncovered form`, as the audit states them.

```text
386 | targets: `src/a.ts` | unresolvable: none | uncovered form: none
387 | targets: `src/a.ts` | unresolvable: none | uncovered form: none
388 | targets: `src/a.ts` | unresolvable: none | uncovered form: none
389 | targets: `/dev/null`, `src/main` | unresolvable: none | uncovered form: none
390 | targets: `src/a.ts` | unresolvable: none | uncovered form: none
391 | targets: `src/a.ts` | unresolvable: none | uncovered form: none
392 | targets: `src/a.ts` | unresolvable: none | uncovered form: none
393 | targets: none | unresolvable: none | uncovered form: none
394 | targets: none | unresolvable: none | uncovered form: none
400 | targets: `src/a.ts` | unresolvable: none | uncovered form: none
401 | targets: each operand | unresolvable: none | uncovered form: none
402 | targets: `src/a.ts` | unresolvable: none | uncovered form: none
403 | targets: `src/a.ts` | unresolvable: none | uncovered form: none
404 | targets: `src/a.ts` | unresolvable: none | uncovered form: none
405 | targets: `src/a.ts` | unresolvable: none | uncovered form: none
406 | targets: `src/a.ts` | unresolvable: none | uncovered form: none
407 | targets: the operand | unresolvable: none | uncovered form: none
408 | targets: none | unresolvable: `rm` operand (substitution) | uncovered form: none
409 | targets: none | unresolvable: none | uncovered form: inline-program
410 | targets: none | unresolvable: none | uncovered form: xargs
411 | targets: each operand | unresolvable: none | uncovered form: none
412 | targets: `src/a.ts` only | unresolvable: none | uncovered form: none
413 | targets: none | unresolvable: none | uncovered form: script-file
414 | targets: none | unresolvable: none | uncovered form: none
420 | targets: none | unresolvable: none | uncovered form: none
421 | targets: none | unresolvable: none | uncovered form: none
422 | targets: none | unresolvable: none | uncovered form: none
423 | targets: none | unresolvable: none | uncovered form: none
424 | targets: none | unresolvable: none | uncovered form: none
425 | targets: none | unresolvable: none | uncovered form: none
426 | targets: none | unresolvable: none | uncovered form: none
427 | targets: none | unresolvable: none | uncovered form: none
428 | targets: none | unresolvable: none | uncovered form: none
429 | targets: `src/main/n` | unresolvable: none | uncovered form: none
430 | targets: none | unresolvable: `src/main/a.ts` (substitution) | uncovered form: none
431 | targets: `src/main/a.ts` | unresolvable: none | uncovered form: none
432 | targets: none | unresolvable: the operand (substitution) | uncovered form: none
433 | targets: none | unresolvable: none | uncovered form: none
434 | targets: none | unresolvable: none | uncovered form: none
440 | targets: `src/a.ts` | unresolvable: none | uncovered form: none
441 | targets: `src/a.ts` | unresolvable: none | uncovered form: none
442 | targets: none | unresolvable: redirection (substitution) | uncovered form: none
443 | targets: the full operand | unresolvable: none | uncovered form: none
444 | targets: `src/a.ts` | unresolvable: none | uncovered form: none
445 | targets: none | unresolvable: the operand (variable) | uncovered form: none
446 | targets: none | unresolvable: redirection (substitution) | uncovered form: none
447 | targets: none | unresolvable: the operand (glob) | uncovered form: none
448 | targets: none | unresolvable: the command (substitution) | uncovered form: none
449 | targets: none | unresolvable: the operand (variable) | uncovered form: none
450 | targets: none | unresolvable: `a.ts` (relative-after-cd) | uncovered form: none
451 | targets: `/abs/a.ts` | unresolvable: none | uncovered form: none
452 | targets: the path under the profile | unresolvable: none | uncovered form: none
453 | targets: `src/a.ts` (and `/dev/null`) | unresolvable: none | uncovered form: none
454 | targets: the operand | unresolvable: none | uncovered form: none
455 | targets: none | unresolvable: none | uncovered form: none
456 | targets: `cmd` | unresolvable: none | uncovered form: none
457 | targets: `src/a\`, `src/my\` | unresolvable: none | uncovered form: none
458 | targets: `src/a\` and `b.ts`; `src/my\` and `dir/a.ts` | unresolvable: none | uncovered form: none
459 | targets: `b`; `2`; `src/a.ts`, `#`, `note` | unresolvable: none | uncovered form: none
467 | targets: none | unresolvable: none | uncovered form: none
468 | targets: none | unresolvable: none | uncovered form: none
469 | targets: none | unresolvable: none | uncovered form: none
470 | targets: none | unresolvable: none | uncovered form: none
471 | targets: none | unresolvable: none | uncovered form: none
```

## Texts

`audit line | source | text | result before the cycle | result now | status`. `T[]` holds the target operands, `U[]` each unresolvable record as `command:operand (kind)`, and `C[]` the uncovered forms. `<LF>` is a line feed and `<TAB>` a tab.

```text
386 | code span | if [ -f x ]; then rm src/a.ts; fi | before T[src/a.ts] U[] C[] | after T[src/a.ts] U[] C[] | unchanged
386 | code span | for f in a; do rm src/a.ts; done | before T[src/a.ts] U[] C[] | after T[src/a.ts] U[] C[] | unchanged
386 | code span | while :; do touch src/a.ts; done | before T[src/a.ts] U[] C[] | after T[src/a.ts] U[] C[] | unchanged
386 | code span | until rm src/a.ts; do :; done | before T[src/a.ts] U[] C[] | after T[src/a.ts] U[] C[] | unchanged
387 | code span | if ! rm src/a.ts; then echo; fi | before T[src/a.ts] U[] C[] | after T[src/a.ts] U[] C[] | unchanged
387 | code span | ! rm src/a.ts | before T[src/a.ts] U[] C[] | after T[src/a.ts] U[] C[] | unchanged
387 | code span | else | before T[] U[] C[] | after T[] U[] C[] | unchanged
387 | code span | elif | before T[] U[] C[] | after T[] U[] C[] | unchanged
387 | code span | select x in a; do rm src/a.ts; done | before T[src/a.ts] U[] C[] | after T[src/a.ts] U[] C[] | unchanged
388 | code span | then sudo rm src/a.ts | before T[src/a.ts] U[] C[] | after T[src/a.ts] U[] C[] | unchanged
388 | code span | do env -u N rm src/a.ts | before T[src/a.ts] U[] C[] | after T[src/a.ts] U[] C[] | unchanged
388 | code span | sudo -E env A=1 nice rm src/a.ts | before T[src/a.ts] U[] C[] | after T[src/a.ts] U[] C[] | unchanged
389 | code span | >/dev/null rm -rf src/main | before T[/dev/null, src/main] U[] C[] | after T[/dev/null, src/main] U[] C[] | unchanged
389 | code span | 2>/dev/null rm -rf src/main | before T[/dev/null, src/main] U[] C[] | after T[/dev/null, src/main] U[] C[] | unchanged
390 | code span | </dev/null rm src/a.ts | before T[src/a.ts] U[] C[] | after T[src/a.ts] U[] C[] | unchanged
391 | code span | cat > src/a.ts<<EOF | before T[] U[redirection:src/a.ts (substitution)] C[] | after T[] U[redirection:src/a.ts (substitution)] C[] | unchanged
391 | code span | cat >src/a.ts<in | before T[src/a.ts] U[] C[] | after T[src/a.ts] U[] C[] | unchanged
391 | code span | cat<in>src/a.ts | before T[src/a.ts] U[] C[] | after T[src/a.ts] U[] C[] | unchanged
391 | code span | tee src/a.ts<<<x | before T[src/a.ts] U[] C[] | after T[src/a.ts] U[] C[] | unchanged
391 | code span | tee src/a.ts <<<x | before T[src/a.ts] U[] C[] | after T[src/a.ts] U[] C[] | unchanged
391 | code span | tee src/a.ts <<< "x y" | before T[src/a.ts] U[] C[] | after T[src/a.ts] U[] C[] | unchanged
392 | code span | echo x >&src/a.ts | before T[src/a.ts] U[] C[] | after T[src/a.ts] U[] C[] | unchanged
392 | code span | echo x >& src/a.ts | before T[src/a.ts] U[] C[] | after T[src/a.ts] U[] C[] | unchanged
392 | code span | echo x>&src/a.ts | before T[src/a.ts] U[] C[] | after T[src/a.ts] U[] C[] | unchanged
393 | code span | echo x >&2 | before T[] U[] C[] | after T[] U[] C[] | unchanged
393 | code span | echo x 1>&2 | before T[] U[] C[] | after T[] U[] C[] | unchanged
393 | code span | echo x >&- | before T[] U[] C[] | after T[] U[] C[] | unchanged
393 | code span | echo x >&3 | before T[] U[] C[] | after T[] U[] C[] | unchanged
394 | code span | for f in rm src/a.ts; do :; done | before T[] U[] C[] | after T[] U[] C[] | unchanged
394 | code span | command -v rm | before T[] U[] C[] | after T[] U[] C[] | unchanged
394 | code span | ls | before T[] U[] C[] | after T[] U[] C[] | unchanged
394 | code span | cat | before T[] U[] C[] | after T[] U[] C[] | unchanged
394 | code span | grep rm src/a.ts | before T[] U[] C[] | after T[] U[] C[] | unchanged
400 | code span | { rm src/a.ts; } | before T[src/a.ts] U[] C[] | after T[src/a.ts] U[] C[] | unchanged
400 | code span | (rm src/a.ts) | before T[src/a.ts] U[] C[] | after T[src/a.ts] U[] C[] | unchanged
400 | code span | f() { rm src/a.ts; } | before T[src/a.ts] U[] C[] | after T[src/a.ts] U[] C[] | unchanged
400 | code span | function f { rm src/a.ts; } | before T[src/a.ts] U[] C[] | after T[src/a.ts] U[] C[] | unchanged
400 | code span | time { rm src/a.ts; } | before T[src/a.ts] U[] C[] | after T[src/a.ts] U[] C[] | unchanged
400 | code span | coproc rm src/a.ts | before T[src/a.ts] U[] C[] | after T[src/a.ts] U[] C[] | unchanged
401 | code span | case x in a) rm src/a.ts;; esac | before T[src/a.ts] U[] C[] | after T[src/a.ts] U[] C[] | unchanged
401 | code span | case | before T[] U[] C[] | after T[] U[] C[] | unchanged
401 | code span | (a) | before T[] U[] C[] | after T[] U[] C[] | unchanged
402 | code span | true && rm src/a.ts | before T[src/a.ts] U[] C[] | after T[src/a.ts] U[] C[] | unchanged
402 | code span | rm | before T[] U[] C[] | after T[] U[] C[] | unchanged
402 | code span | [[ -f x ]] && rm | before T[] U[] C[] | after T[] U[] C[] | unchanged
402 | code span | ((x)) && rm | before T[] U[] C[] | after T[] U[] C[] | unchanged
402 | code span | true;rm src/a.ts | before T[src/a.ts] U[] C[] | after T[src/a.ts] U[] C[] | unchanged
402 | code span | if true;then rm src/a.ts;fi | before T[src/a.ts] U[] C[] | after T[src/a.ts] U[] C[] | unchanged
403 | code span | tee src/a.ts | before T[src/a.ts] U[] C[] | after T[src/a.ts] U[] C[] | unchanged
404 | code span | sleep 1 & rm src/a.ts | before T[src/a.ts] U[] C[] | after T[src/a.ts] U[] C[] | unchanged
404 | code span | rm src/a.ts & | before T[src/a.ts] U[] C[] | after T[src/a.ts] U[] C[] | unchanged
404 | code span | cmd >&2 & rm src/a.ts | before T[src/a.ts] U[] C[] | after T[src/a.ts] U[] C[] | unchanged
404 | code span | cmd 2>&1 & rm src/a.ts | before T[src/a.ts] U[] C[] | after T[src/a.ts] U[] C[] | unchanged
404 | code span | nohup rm src/a.ts & | before T[src/a.ts] U[] C[] | after T[src/a.ts] U[] C[] | unchanged
405 | code span | "rm" src/a.ts | before T[src/a.ts] U[] C[] | after T[src/a.ts] U[] C[] | unchanged
405 | code span | 'rm' src/a.ts | before T[src/a.ts] U[] C[] | after T[src/a.ts] U[] C[] | unchanged
405 | code span | r\m src/a.ts | before T[src/a.ts] U[] C[] | after T[src/a.ts] U[] C[] | unchanged
405 | code span | \rm src/a.ts | before T[src/a.ts] U[] C[] | after T[src/a.ts] U[] C[] | unchanged
405 | code span | /bin/rm src/a.ts | before T[src/a.ts] U[] C[] | after T[src/a.ts] U[] C[] | unchanged
405 | code span | ./rm src/a.ts | before T[src/a.ts] U[] C[] | after T[src/a.ts] U[] C[] | unchanged
405 | code span | rm | before T[] U[] C[] | after T[] U[] C[] | unchanged
406 | code span | time | before T[] U[] C[] | after T[] U[] C[] | unchanged
406 | code span | time -p | before T[] U[] C[] | after T[] U[] C[] | unchanged
406 | code span | command | before T[] U[] C[] | after T[] U[] C[] | unchanged
406 | code span | command -p | before T[] U[] C[] | after T[] U[] C[] | unchanged
406 | code span | exec | before T[] U[] C[] | after T[] U[] C[] | unchanged
406 | code span | nice | before T[] U[] C[] | after T[] U[] C[] | unchanged
406 | code span | nice -n 5 | before T[] U[] C[] | after T[] U[] C[] | unchanged
406 | code span | env FOO=1 | before T[] U[] C[] | after T[] U[] C[] | unchanged
406 | code span | env -i | before T[] U[] C[] | after T[] U[] C[] | unchanged
406 | code span | env -u X | before T[] U[] C[] | after T[] U[] C[] | unchanged
406 | code span | sudo -u root | before T[] U[] C[] | after T[] U[] C[] | unchanged
406 | code span | sudo -- | before T[] U[] C[] | after T[] U[] C[] | unchanged
406 | code span | A=1 B=2 | before T[] U[] C[] | after T[] U[] C[] | unchanged
406 | code span | rm src/a.ts | before T[src/a.ts] U[] C[] | after T[src/a.ts] U[] C[] | unchanged
407 | code span | x=$(rm src/a.ts) | before T[src/a.ts] U[] C[] | after T[src/a.ts] U[] C[] | unchanged
407 | code span | echo $(echo y >src/a.ts) | before T[src/a.ts] U[] C[] | after T[src/a.ts] U[] C[] | unchanged
407 | code span | echo <(rm src/main/a.ts) | before T[src/main/a.ts] U[] C[] | after T[src/main/a.ts] U[] C[] | unchanged
407 | code span | echo ${x:-$(rm src/main/a.ts)} | before T[src/main/a.ts] U[] C[] | after T[src/main/a.ts] U[] C[] | unchanged
408 | code span | echo `rm src/a.ts` | before T[] U[rm: (substitution), rm:src/a.ts (substitution)] C[] | after T[] U[rm: (substitution), rm:src/a.ts (substitution)] C[] | unchanged
409 | code span | bash -c 'rm src/a.ts' | before T[] U[] C[inline-program] | after T[] U[] C[inline-program] | unchanged
409 | code span | sudo sh -c "rm src/a.ts" | before T[] U[] C[inline-program] | after T[] U[] C[inline-program] | unchanged
410 | code span | xargs rm src/a.ts | before T[] U[] C[xargs] | after T[] U[] C[xargs] | unchanged
411 | code span | if x | before T[] U[] C[] | after T[] U[] C[] | unchanged
411 | code span | then | before T[] U[] C[] | after T[] U[] C[] | unchanged
411 | code span | rm src/a.ts | before T[src/a.ts] U[] C[] | after T[src/a.ts] U[] C[] | unchanged
411 | code span | fi | before T[] U[] C[] | after T[] U[] C[] | unchanged
411 | code span | rm | before T[] U[] C[] | after T[] U[] C[] | unchanged
411 | code span | rm | before T[] U[] C[] | after T[] U[] C[] | unchanged
412 | code span | rm src/zzz | before T[src/zzz] U[] C[] | after T[src/zzz] U[] C[] | unchanged
412 | code span | body > src/yyy | before T[src/yyy] U[] C[] | after T[src/yyy] U[] C[] | unchanged
412 | code span | cat > src/a.ts <<EOF | before T[] U[redirection:src/a.ts (substitution)] C[] | after T[] U[redirection:src/a.ts (substitution)] C[] | unchanged
413 | code span | python3 - <<'PY' | before T[] U[] C[script-file] | after T[] U[] C[script-file] | unchanged
414 | code span | # rm src/a.ts | before T[] U[] C[] | after T[] U[] C[] | unchanged
414 | code span | echo "rm src/a.ts" | before T[] U[] C[] | after T[] U[] C[] | unchanged
414 | code span | echo 'x > src/a.ts' | before T[] U[] C[] | after T[] U[] C[] | unchanged
414 | code span | then | before T[] U[] C[] | after T[] U[] C[] | unchanged
414 | code span | fi | before T[] U[] C[] | after T[] U[] C[] | unchanged
420 | code span | echo "$(rm src/a.ts)" | before T[] U[] C[] | after T[src/a.ts] U[] C[] | changed, stated: F13: the operands of the inner command are targets
421 | code span | x="$(touch src/a.ts)" | before T[] U[] C[] | after T[src/a.ts] U[] C[] | changed, stated: F13: the operands of the inner command are targets
422 | code span | x="$(mkdir -p src/main/n && cd src/main/n && pwd)" | before T[] U[] C[] | after T[src/main/n] U[] C[] | changed, stated: F13: the operands of the inner command are targets
423 | code span | x="$(cp a.ts src/main/a.ts)" | before T[] U[] C[] | after T[src/main/a.ts] U[] C[] | changed, stated: F13: the operands of the inner command are targets
423 | code span | x="$(mv src/main/a.ts b.ts)" | before T[] U[] C[] | after T[src/main/a.ts, b.ts] U[] C[] | changed, stated: F13: the operands of the inner command are targets
423 | code span | x="$(sed -i s/a/b/ src/main/a.ts)" | before T[] U[] C[] | after T[src/main/a.ts] U[] C[] | changed, stated: F13: the operands of the inner command are targets
424 | code span | echo "out: $(...)" | before T[] U[] C[] | after T[] U[] C[] | unchanged
424 | code span | echo y | before T[] U[] C[] | after T[] U[] C[] | unchanged
424 | code span | tee src/main/a.ts | before T[src/main/a.ts] U[] C[] | after T[src/main/a.ts] U[] C[] | unchanged
425 | code span | echo "out: $(echo y > src/main/a.ts)" | before T[] U[] C[] | after T[src/main/a.ts] U[] C[] | changed, stated: F13: the operands of the inner command are targets
426 | code span | echo "a $(rm src/main/a.ts) b" && true | before T[] U[] C[] | after T[src/main/a.ts] U[] C[] | changed, stated: F13: the operands of the inner command are targets
427 | code span | echo "`rm src/main/a.ts`" | before T[] U[] C[] | after T[src/main/a.ts] U[] C[] | changed, stated: F13: the operands of the inner command are targets
427 | code span | x="`touch src/main/a.ts`" | before T[] U[] C[] | after T[src/main/a.ts] U[] C[] | changed, stated: F13: the operands of the inner command are targets
428 | code span | cat <<< "$(touch src/main/a.ts)" | before T[] U[] C[] | after T[src/main/a.ts] U[] C[] | changed, stated: F13: the operands of the inner command are targets
429 | code span | x=$(mkdir -p src/main/n && cd src/main/n && pwd) | before T[src/main/n] U[] C[] | after T[src/main/n] U[] C[] | unchanged
430 | code span | echo "$(date)" > src/main/a.ts | before T[] U[redirection:src/main/a.ts (substitution)] C[] | after T[] U[redirection:src/main/a.ts (substitution)] C[] | unchanged
431 | code span | echo "$(date)" | before T[] U[] C[] | after T[] U[] C[] | unchanged
431 | code span | tee src/main/a.ts | before T[src/main/a.ts] U[] C[] | after T[src/main/a.ts] U[] C[] | unchanged
432 | code span | rm "src/main/$(basename x)" | before T[] U[rm: (substitution), rm:src/main/$(basename x) (substitution)] C[] | after T[] U[rm: (substitution), rm:src/main/$(basename x) (substitution)] C[] | unchanged
432 | code span | rm "$(echo src/main/a.ts)" | before T[] U[rm: (substitution), rm:$(echo src/main/a.ts) (substitution)] C[] | after T[] U[rm: (substitution), rm:$(echo src/main/a.ts) (substitution)] C[] | unchanged
433 | code span | x="$(cat src/main/a.ts)" | before T[] U[] C[] | after T[] U[] C[] | unchanged
434 | code span | git commit -m "$(cat <<'X' | before T[] U[] C[] | after T[] U[] C[] | unchanged
434 | code span | rm src/main/a.ts | before T[src/main/a.ts] U[] C[] | after T[src/main/a.ts] U[] C[] | unchanged
440 | code span | echo x>src/a.ts | before T[src/a.ts] U[] C[] | after T[src/a.ts] U[] C[] | unchanged
440 | code span | >> | before T[] U[redirection: (substitution)] C[] | after T[] U[redirection: (substitution)] C[] | unchanged
440 | code span | 2> | before T[] U[redirection: (substitution)] C[] | after T[] U[redirection: (substitution)] C[] | unchanged
440 | code span | 1>  | before T[] U[redirection: (substitution)] C[] | after T[] U[redirection: (substitution)] C[] | unchanged
440 | code span | 2>> | before T[] U[redirection: (substitution)] C[] | after T[] U[redirection: (substitution)] C[] | unchanged
440 | code span | 10> | before T[] U[redirection: (substitution)] C[] | after T[] U[redirection: (substitution)] C[] | unchanged
440 | code span | &> | before T[] U[redirection: (substitution)] C[] | after T[] U[redirection: (substitution)] C[] | unchanged
440 | code span | &>> | before T[] U[redirection: (substitution)] C[] | after T[] U[redirection: (substitution)] C[] | unchanged
440 | code span | &>  | before T[] U[redirection: (substitution)] C[] | after T[] U[redirection: (substitution)] C[] | unchanged
440 | code span | <> | before T[] U[redirection: (substitution)] C[] | after T[] U[redirection: (substitution)] C[] | unchanged
440 | code span | exec 3> | before T[] U[redirection: (substitution)] C[] | after T[] U[redirection: (substitution)] C[] | unchanged
440 | code span | exec 3<> | before T[] U[redirection: (substitution)] C[] | after T[] U[redirection: (substitution)] C[] | unchanged
440 | code span | {fd}> | before T[] U[redirection: (substitution)] C[] | after T[] U[redirection: (substitution)] C[] | unchanged
440 | code span | : > | before T[] U[redirection: (substitution)] C[] | after T[] U[redirection: (substitution)] C[] | unchanged
440 | code span | >src/a.ts | before T[src/a.ts] U[] C[] | after T[src/a.ts] U[] C[] | unchanged
440 | code span | A=1 >src/a.ts | before T[src/a.ts] U[] C[] | after T[src/a.ts] U[] C[] | unchanged
440 | code span | exec >src/a.ts | before T[src/a.ts] U[] C[] | after T[src/a.ts] U[] C[] | unchanged
441 | code span | echo x 2>&1 >src/a.ts | before T[src/a.ts] U[] C[] | after T[src/a.ts] U[] C[] | unchanged
441 | code span | echo x >src/a.ts 2>&1 | before T[src/a.ts] U[] C[] | after T[src/a.ts] U[] C[] | unchanged
441 | code span | echo x 2>&1>src/a.ts | before T[src/a.ts] U[] C[] | after T[src/a.ts] U[] C[] | unchanged
441 | code span | echo x >src/a.ts >&2 | before T[src/a.ts] U[] C[] | after T[src/a.ts] U[] C[] | unchanged
442 | code span | src/a.ts | before T[] U[] C[] | after T[] U[] C[] | unchanged
443 | code span | echo x > "src/a b.ts" | before T[src/a b.ts] U[] C[] | after T[src/a b.ts] U[] C[] | unchanged
443 | code span | echo x >'src/a b.ts' | before T[src/a b.ts] U[] C[] | after T[src/a b.ts] U[] C[] | unchanged
443 | code span | rm "src/a b.ts" | before T[src/a b.ts] U[] C[] | after T[src/a b.ts] U[] C[] | unchanged
443 | code span | rm 'src/my dir/a.ts' | before T[src/my dir/a.ts] U[] C[] | after T[src/my dir/a.ts] U[] C[] | unchanged
443 | code span | sed -i "s/a/b/" "src/a b.ts" | before T[src/a b.ts] U[] C[] | after T[src/a b.ts] U[] C[] | unchanged
444 | code span | echo x >src/"a".ts | before T[src/a.ts] U[] C[] | after T[src/a.ts] U[] C[] | unchanged
444 | code span | echo x>"src/a.ts" | before T[src/a.ts] U[] C[] | after T[src/a.ts] U[] C[] | unchanged
444 | code span | echo x>'src/a.ts' | before T[src/a.ts] U[] C[] | after T[src/a.ts] U[] C[] | unchanged
445 | code span | echo >$F | before T[] U[redirection:$F (variable)] C[] | after T[] U[redirection:$F (variable)] C[] | unchanged
445 | code span | echo >"$F/a.ts" | before T[] U[redirection:$F/a.ts (variable)] C[] | after T[] U[redirection:$F/a.ts (variable)] C[] | unchanged
445 | code span | echo x >&$F | before T[] U[redirection:$F (variable)] C[] | after T[] U[redirection:$F (variable)] C[] | unchanged
445 | code span | echo x &>$F | before T[] U[redirection:$F (variable)] C[] | after T[] U[redirection:$F (variable)] C[] | unchanged
446 | code span | echo >$(x) | before T[] U[redirection: (substitution)] C[] | after T[] U[redirection: (substitution)] C[] | unchanged
446 | code span | echo >"$(x)" | before T[] U[redirection:$(x) (substitution)] C[] | after T[] U[redirection:$(x) (substitution)] C[] | unchanged
446 | code span | echo x &>$(cmd) | before T[] U[redirection: (substitution)] C[] | after T[] U[redirection: (substitution)] C[] | unchanged
447 | code span | echo > src/*.ts | before T[] U[redirection:src/*.ts (glob)] C[] | after T[] U[redirection:src/*.ts (glob)] C[] | unchanged
447 | code span | sed -i s/a/b/g src/*.ts | before T[] U[sed:src/*.ts (glob)] C[] | after T[] U[sed:src/*.ts (glob)] C[] | unchanged
448 | code span | rm src/{a,b}.ts | before T[] U[rm: (substitution), rm:src/ (substitution)] C[] | after T[] U[rm: (substitution), rm:src/ (substitution)] C[] | unchanged
448 | code span | tee >(cat) src/a.ts | before T[] U[redirection: (substitution), tee: (substitution)] C[] | after T[] U[redirection: (substitution), tee: (substitution)] C[] | unchanged
449 | code span | rm $'src/a.ts' | before T[] U[rm:$src/a.ts (variable)] C[] | after T[] U[rm:$src/a.ts (variable)] C[] | unchanged
449 | code span | rm "$HOME/x" | before T[] U[rm:$HOME/x (variable)] C[] | after T[] U[rm:$HOME/x (variable)] C[] | unchanged
450 | code span | cd src && rm a.ts | before T[] U[rm:a.ts (relative-after-cd)] C[] | after T[] U[rm:a.ts (relative-after-cd)] C[] | unchanged
450 | code span | cd src; touch a.ts | before T[] U[touch:a.ts (relative-after-cd)] C[] | after T[] U[touch:a.ts (relative-after-cd)] C[] | unchanged
450 | code span | (cd src && rm a.ts) | before T[] U[rm:a.ts (relative-after-cd)] C[] | after T[] U[rm:a.ts (relative-after-cd)] C[] | unchanged
451 | code span | cd src && rm /abs/a.ts | before T[/abs/a.ts] U[] C[] | after T[/abs/a.ts] U[] C[] | unchanged
452 | code span | rm ~/x | before T[~/x] U[] C[] | after T[~/x] U[] C[] | unchanged
452 | code span | echo x >~/a.ts | before T[~/a.ts] U[] C[] | after T[~/a.ts] U[] C[] | unchanged
452 | code span | rm ~/.claude/ux-approval/x.json | before T[~/.claude/ux-approval/x.json] U[] C[] | after T[~/.claude/ux-approval/x.json] U[] C[] | unchanged
453 | code span | rm src/a.ts>/dev/null | before T[/dev/null, src/a.ts] U[] C[] | after T[/dev/null, src/a.ts] U[] C[] | unchanged
453 | code span | rm src/a.ts 2>/dev/null | before T[/dev/null, src/a.ts] U[] C[] | after T[/dev/null, src/a.ts] U[] C[] | unchanged
453 | code span | rm src/a.ts &>/dev/null | before T[/dev/null, src/a.ts] U[] C[] | after T[/dev/null, src/a.ts] U[] C[] | unchanged
453 | code span | rm src/a.ts | before T[src/a.ts] U[] C[] | after T[src/a.ts] U[] C[] | unchanged
453 | code span | rm src/a.ts&&echo ok | before T[src/a.ts] U[] C[] | after T[src/a.ts] U[] C[] | unchanged
453 | code span | rm src/a.ts; | before T[src/a.ts] U[] C[] | after T[src/a.ts] U[] C[] | unchanged
453 | code span | rm src/a.ts <<< x | before T[src/a.ts] U[] C[] | after T[src/a.ts] U[] C[] | unchanged
454 | code span | { echo a; echo b; } > src/main/a.ts | before T[src/main/a.ts] U[] C[] | after T[src/main/a.ts] U[] C[] | unchanged
454 | code span | ( echo a ) >src/main/a.ts | before T[src/main/a.ts] U[] C[] | after T[src/main/a.ts] U[] C[] | unchanged
454 | code span | for i in 1; do echo $i; done > src/main/a.ts | before T[src/main/a.ts] U[] C[] | after T[src/main/a.ts] U[] C[] | unchanged
454 | code span | if true; then echo a; fi >> src/main/a.ts | before T[src/main/a.ts] U[] C[] | after T[src/main/a.ts] U[] C[] | unchanged
454 | code span | while read l; do echo $l >> src/a.ts; done < in | before T[src/a.ts] U[] C[] | after T[src/a.ts] U[] C[] | unchanged
455 | code span | echo "a > b" | before T[] U[] C[] | after T[] U[] C[] | unchanged
455 | code span | echo a \> src/a.ts | before T[] U[] C[] | after T[] U[] C[] | unchanged
456 | code span | echo x >&$(cmd) | before T[cmd] U[] C[] | after T[] U[redirection: (substitution)] C[] | changed, stated: F14: no target and one unresolvable redirection record
456 | code span | echo x >& $(cmd) | before T[cmd] U[] C[] | after T[] U[redirection: (substitution)] C[] | changed, stated: F14: no target and one unresolvable redirection record
457 | code span | echo x >src/a\ b.ts | before T[src/a\] U[] C[] | after T[src/a b.ts] U[] C[] | changed, stated: F12: one operand with the space
457 | code span | echo x >src/my\ dir/a.ts | before T[src/my\] U[] C[] | after T[src/my dir/a.ts] U[] C[] | changed, stated: F12: one operand with the space
458 | code span | rm src/a\ b.ts | before T[src/a\, b.ts] U[] C[] | after T[src/a b.ts] U[] C[] | changed, stated: F12: one operand with the space
458 | code span | touch src/my\ dir/a.ts | before T[src/my\, dir/a.ts] U[] C[] | after T[src/my dir/a.ts] U[] C[] | changed, stated: F12: one operand with the space
459 | code span | [[ a > b ]] | before T[b] U[] C[] | after T[b] U[] C[] | unchanged
459 | code span | echo $((1>2)) | before T[2] U[] C[] | after T[2] U[] C[] | unchanged
459 | code span | rm src/a.ts # note | before T[src/a.ts, #, note] U[] C[] | after T[src/a.ts] U[] C[] | changed, stated: L1: the comment is not read as operands
467 | code span | timeout 5 rm src/a.ts | before T[] U[] C[] | after T[] U[] C[] | unchanged
467 | code span | stdbuf -o0 rm | before T[] U[] C[] | after T[] U[] C[] | unchanged
467 | code span | ionice -c3 rm | before T[] U[] C[] | after T[] U[] C[] | unchanged
467 | code span | doas rm | before T[] U[] C[] | after T[] U[] C[] | unchanged
467 | code span | setsid rm | before T[] U[] C[] | after T[] U[] C[] | unchanged
467 | code span | flock x rm | before T[] U[] C[] | after T[] U[] C[] | unchanged
467 | code span | busybox rm | before T[] U[] C[] | after T[] U[] C[] | unchanged
467 | code span | watch rm | before T[] U[] C[] | after T[] U[] C[] | unchanged
467 | code span | chronic rm | before T[] U[] C[] | after T[] U[] C[] | unchanged
468 | code span | eval rm src/a.ts | before T[] U[] C[] | after T[] U[] C[] | unchanged
468 | code span | eval "rm src/a.ts" | before T[] U[] C[] | after T[] U[] C[] | unchanged
468 | code span | trap 'rm src/a.ts' EXIT | before T[] U[] C[] | after T[] U[] C[] | unchanged
469 | code span | RM=rm; $RM src/a.ts | before T[] U[] C[] | after T[] U[] C[] | unchanged
470 | code span | $(touch src/main/a.ts) | before T[src/main/a.ts] U[] C[] | after T[src/main/a.ts] U[] C[] | unchanged
471 | code span | git rm | before T[] U[] C[] | after T[] U[] C[] | unchanged
471 | code span | git mv | before T[] U[] C[] | after T[] U[] C[] | unchanged
471 | code span | rmdir | before T[] U[] C[] | after T[] U[] C[] | unchanged
471 | code span | unlink | before T[] U[] C[] | after T[] U[] C[] | unchanged
471 | code span | truncate | before T[] U[] C[] | after T[] U[] C[] | unchanged
471 | code span | dd of= | before T[] U[] C[] | after T[] U[] C[] | unchanged
471 | code span | ln -sf | before T[] U[] C[] | after T[] U[] C[] | unchanged
471 | code span | install | before T[] U[] C[] | after T[] U[] C[] | unchanged
471 | code span | curl -o | before T[] U[] C[] | after T[] U[] C[] | unchanged
471 | code span | chmod | before T[] U[] C[] | after T[] U[] C[] | unchanged
471 | code span | rsync | before T[] U[] C[] | after T[] U[] C[] | unchanged
471 | code span | patch | before T[] U[] C[] | after T[] U[] C[] | unchanged
471 | code span | gsed -i | before T[] U[] C[] | after T[] U[] C[] | unchanged
424 | composed from the row text | echo "out: $(echo y | tee src/main/a.ts)" | before T[] U[] C[] | after T[src/main/a.ts] U[] C[] | changed, stated: F13: the operands of the inner command are targets
431 | composed from the row text | echo "$(date)" | tee src/main/a.ts | before T[src/main/a.ts] U[] C[] | after T[src/main/a.ts] U[] C[] | unchanged
434 | composed from the row text | git commit -m "$(cat <<'X'<LF>rm src/main/a.ts<LF>X<LF>)" | before T[] U[] C[] | after T[] U[] C[] | unchanged
470 | composed from the row text | cat <<EOF<LF>$(touch src/main/a.ts)<LF>EOF | before T[] U[] C[] | after T[src/main/a.ts] U[] C[] | changed, stated: L3 (addendum): the target of the substitution in the expanded heredoc body
412 | composed from the row text | cat > src/a.ts <<EOF<LF>rm src/zzz<LF>body > src/yyy<LF>EOF | before T[src/a.ts] U[] C[] | after T[src/a.ts] U[] C[] | unchanged
391 | composed from the row text | cat > src/a.ts<<EOF<LF>body<LF>EOF | before T[src/a.ts] U[] C[] | after T[src/a.ts] U[] C[] | unchanged
413 | composed from the row text | python3 - <<'PY'<LF>print(1)<LF>PY | before T[] U[] C[script-file] | after T[] U[] C[script-file] | unchanged
403 | composed from the row text | echo x | tee src/a.ts | before T[src/a.ts] U[] C[] | after T[src/a.ts] U[] C[] | unchanged
403 | composed from the row text | echo x |& tee src/a.ts | before T[src/a.ts] U[] C[] | after T[src/a.ts] U[] C[] | unchanged
403 | composed from the row text | echo x|tee src/a.ts | before T[src/a.ts] U[] C[] | after T[src/a.ts] U[] C[] | unchanged
402 | composed from the row text | false || rm src/a.ts | before T[src/a.ts] U[] C[] | after T[src/a.ts] U[] C[] | unchanged
411 | composed from the row text | true<LF>rm src/a.ts | before T[src/a.ts] U[] C[] | after T[src/a.ts] U[] C[] | unchanged
411 | composed from the row text | if x<LF>then<LF>rm src/a.ts<LF>fi | before T[src/a.ts] U[] C[] | after T[src/a.ts] U[] C[] | unchanged
411 | composed from the row text | rm \<LF>src/a.ts | before T[src/a.ts] U[] C[] | after T[src/a.ts] U[] C[] | unchanged
411 | composed from the row text | r\<LF>m src/a.ts | before T[src/a.ts] U[] C[] | after T[src/a.ts] U[] C[] | unchanged
411 | composed from the row text | rm src/a.ts \<LF>src/b.ts | before T[src/a.ts, src/b.ts] U[] C[] | after T[src/a.ts, src/b.ts] U[] C[] | unchanged
401 | composed from the row text | case x in (a) rm src/a.ts;; b|c) rm src/b.ts;; esac | before T[src/a.ts, src/b.ts] U[] C[] | after T[src/a.ts, src/b.ts] U[] C[] | unchanged
442 | composed from the row text | echo x >|src/a.ts | before T[] U[redirection: (substitution)] C[] | after T[] U[redirection: (substitution)] C[] | unchanged
442 | composed from the row text | echo x >| src/a.ts | before T[] U[redirection: (substitution)] C[] | after T[] U[redirection: (substitution)] C[] | unchanged
453 | composed from the row text | rm src/a.ts|cat | before T[src/a.ts] U[] C[] | after T[src/a.ts] U[] C[] | unchanged
387 | composed from the row text | if x; then :; else rm src/a.ts; fi | before T[src/a.ts] U[] C[] | after T[src/a.ts] U[] C[] | unchanged
387 | composed from the row text | if x; then :; elif rm src/a.ts; then :; fi | before T[src/a.ts] U[] C[] | after T[src/a.ts] U[] C[] | unchanged
405 | composed from the row text | rm<TAB>src/a.ts | before T[src/a.ts] U[] C[] | after T[src/a.ts] U[] C[] | unchanged
```
