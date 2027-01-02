# Probe table of the write boundary parser, full run after the P2-T8 correction (issue #1327, [P2-T7] run again)

Timestamp: 2027-01-01T23-28
Command: `sh SCRATCH/issue-1327-r3-table.sh text SCRATCH/issue-1327-r3-table-final.txt` (one PowerShell 7 process at niceness 15; it dot-sources `hook-command-scanner.ps1`, `ux-write-boundary-command-scan.ps1`, and `ux-write-boundary-command.ps1` of `.claude/hooks` and then of `.codex/hooks`, builds the rows with `Get-UxBoundaryProbeRow` of `tests/scripts/claude-hooks/ux-write-boundary-command.ProbeTable.Cases.ps1`, and calls `Get-UxWriteBoundaryCommandTarget -CommandText <text> -Cwd /synthetic-worktrees/fixture-app -ProfilePath /synthetic-profiles/fixture-user` for each row; no command text is run)
EXIT_CODE: 0
Output Summary: 2448 rows (72 wrappers, 9 write commands and 8 read-only commands, 2 paths). Every row gives its derived result on both copies, and no row differs between the copies. The expected results are the ones that the row builder derives from the wrapper mode; none was edited. Code under test: the tree that the P2-T8 commit records, parser file SHA-256 5819e0a0c0e9713397a66e13e304382dd6eec28c638164a46f7d72cb9fb018fc and scan file SHA-256 705e45c4159818b331773cb0da3fc089afe3c1b402d3ce8fe9e7f958056fb2c6 (four copies each, one value).

ROWS: 2448
COPY_MISMATCHES: 0
DIFFERING_ROWS: 0

## Why the table was run again

P2-T8 found that the operand text of an unresolvable record beside a quoted substitution was returned with the body written as spaces (three texts of APPENDIX-B; see `evidence/other/appendix-b-recheck.*.md`). The correction is in the scan file and the parser file, so the plan requires this run. The correction changes the `Operand` text of unresolvable records only; the table compares targets and the command and kind of unresolvable records, and its result is the same as in run 5.

## Runs of the table in this cycle

| Run | Code under test | Entry | Differing rows |
| --- | --- | --- | --- |
| 1 (fail-before, P2-T1) | the repository copies before P2-T5 | `-Segment` with scanner records, the only entry then | 578 |
| 2 | a draft of P2-T5 and P2-T6 under `SCRATCH`, before it was written to the repository | `-CommandText` | 36 |
| 3 | the same draft after one correction | `-CommandText` | 0 |
| 4 | the repository copies at fe46403601c63a1e74c7dfe14bb9f7efe91bb850 (P2-T6) | `-CommandText` | 0 |
| 5 (`probe-table.2027-01-01T23-19.md`) | the same commit, with the regression ids recorded in the case helper | `-CommandText` | 0 |
| 6 (this file) | the tree of the P2-T8 commit | `-CommandText` | 0 |

Run 2: the 36 rows are the 18 write-command rows of each of the wrappers `body-after-apostrophe` and `after-body-with-apostrophe`. Cause and correction are recorded in `probe-table.2027-01-01T23-19.md`; the correction was in the code, no expected result was changed, and the 36 ids are in `Get-UxBoundaryProbeRegressionId`. No row differed in a run against committed code after P2-T6.

## Check of the suites

`run-test-suite.sh pester -TestPath` over `ux-write-boundary-command.Tests.ps1`, `ux-write-boundary-command.ProbeTable.Tests.ps1`, `ux-write-boundary-command-scan.Tests.ps1`, both `enforce-ux-write-boundary.Targets.Tests.ps1` files, both `enforce-ux-write-boundary.Tests.ps1` files, `ux-write-boundary.Parity.Tests.ps1`, `cross-tree-helper-identity.Tests.ps1`, `ux-approve-skill-contract.Tests.ps1`, `enforcement-hooks-no-python-invocation.Tests.ps1`, and `test-name-uniqueness.Tests.ps1` on this tree: exit 0, 1815 tests, 0 failures, 0 skipped (merged JUnit file of the run).

## Rows

One line per row: id, text (`<LF>` is a line feed), expected result, observed result on `.claude/hooks` (equal on `.codex/hooks` in every row), and `same` or `differs`. `T[]` holds the target operands in order, `U[]` the command and kind of each unresolvable record in order, and `C[]` the count of uncovered forms.

```text
plain.write-redirection.governed | `echo fixture > src/main/fixture.ts` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
plain.write-redirection.other | `echo fixture > docs/fixture.md` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
plain.append-redirection.governed | `echo fixture >> src/main/fixture.ts` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
plain.append-redirection.other | `echo fixture >> docs/fixture.md` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
plain.cp.governed | `cp fixture-in.txt src/main/fixture.ts` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
plain.cp.other | `cp fixture-in.txt docs/fixture.md` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
plain.mv.governed | `mv src/main/fixture.ts fixture-out.txt` | T[src/main/fixture.ts, fixture-out.txt] U[] C[0] | T[src/main/fixture.ts, fixture-out.txt] U[] C[0] | same
plain.mv.other | `mv docs/fixture.md fixture-out.txt` | T[docs/fixture.md, fixture-out.txt] U[] C[0] | T[docs/fixture.md, fixture-out.txt] U[] C[0] | same
plain.tee.governed | `tee -a src/main/fixture.ts` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
plain.tee.other | `tee -a docs/fixture.md` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
plain.sed.governed | `sed -i s/fixture-a/fixture-b/ src/main/fixture.ts` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
plain.sed.other | `sed -i s/fixture-a/fixture-b/ docs/fixture.md` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
plain.touch.governed | `touch src/main/fixture.ts` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
plain.touch.other | `touch docs/fixture.md` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
plain.mkdir.governed | `mkdir -p src/main/fixture.ts` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
plain.mkdir.other | `mkdir -p docs/fixture.md` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
plain.rm.governed | `rm -f src/main/fixture.ts` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
plain.rm.other | `rm -f docs/fixture.md` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
plain.read-cat.governed | `cat src/main/fixture.ts` | T[] U[] C[0] | T[] U[] C[0] | same
plain.read-cat.other | `cat docs/fixture.md` | T[] U[] C[0] | T[] U[] C[0] | same
plain.read-grep.governed | `grep -n fixture src/main/fixture.ts` | T[] U[] C[0] | T[] U[] C[0] | same
plain.read-grep.other | `grep -n fixture docs/fixture.md` | T[] U[] C[0] | T[] U[] C[0] | same
plain.read-ls.governed | `ls src/main/fixture.ts` | T[] U[] C[0] | T[] U[] C[0] | same
plain.read-ls.other | `ls docs/fixture.md` | T[] U[] C[0] | T[] U[] C[0] | same
plain.read-sed.governed | `sed s/fixture-a/fixture-b/ src/main/fixture.ts` | T[] U[] C[0] | T[] U[] C[0] | same
plain.read-sed.other | `sed s/fixture-a/fixture-b/ docs/fixture.md` | T[] U[] C[0] | T[] U[] C[0] | same
plain.read-test.governed | `test -f src/main/fixture.ts` | T[] U[] C[0] | T[] U[] C[0] | same
plain.read-test.other | `test -f docs/fixture.md` | T[] U[] C[0] | T[] U[] C[0] | same
plain.read-echo.governed | `echo src/main/fixture.ts` | T[] U[] C[0] | T[] U[] C[0] | same
plain.read-echo.other | `echo docs/fixture.md` | T[] U[] C[0] | T[] U[] C[0] | same
plain.read-revision.governed | `git rev-parse HEAD` | T[] U[] C[0] | T[] U[] C[0] | same
plain.read-revision.other | `git rev-parse HEAD` | T[] U[] C[0] | T[] U[] C[0] | same
plain.read-date.governed | `date` | T[] U[] C[0] | T[] U[] C[0] | same
plain.read-date.other | `date` | T[] U[] C[0] | T[] U[] C[0] | same
if-then.write-redirection.governed | `if true; then echo fixture > src/main/fixture.ts; fi` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
if-then.write-redirection.other | `if true; then echo fixture > docs/fixture.md; fi` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
if-then.append-redirection.governed | `if true; then echo fixture >> src/main/fixture.ts; fi` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
if-then.append-redirection.other | `if true; then echo fixture >> docs/fixture.md; fi` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
if-then.cp.governed | `if true; then cp fixture-in.txt src/main/fixture.ts; fi` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
if-then.cp.other | `if true; then cp fixture-in.txt docs/fixture.md; fi` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
if-then.mv.governed | `if true; then mv src/main/fixture.ts fixture-out.txt; fi` | T[src/main/fixture.ts, fixture-out.txt] U[] C[0] | T[src/main/fixture.ts, fixture-out.txt] U[] C[0] | same
if-then.mv.other | `if true; then mv docs/fixture.md fixture-out.txt; fi` | T[docs/fixture.md, fixture-out.txt] U[] C[0] | T[docs/fixture.md, fixture-out.txt] U[] C[0] | same
if-then.tee.governed | `if true; then tee -a src/main/fixture.ts; fi` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
if-then.tee.other | `if true; then tee -a docs/fixture.md; fi` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
if-then.sed.governed | `if true; then sed -i s/fixture-a/fixture-b/ src/main/fixture.ts; fi` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
if-then.sed.other | `if true; then sed -i s/fixture-a/fixture-b/ docs/fixture.md; fi` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
if-then.touch.governed | `if true; then touch src/main/fixture.ts; fi` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
if-then.touch.other | `if true; then touch docs/fixture.md; fi` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
if-then.mkdir.governed | `if true; then mkdir -p src/main/fixture.ts; fi` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
if-then.mkdir.other | `if true; then mkdir -p docs/fixture.md; fi` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
if-then.rm.governed | `if true; then rm -f src/main/fixture.ts; fi` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
if-then.rm.other | `if true; then rm -f docs/fixture.md; fi` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
if-then.read-cat.governed | `if true; then cat src/main/fixture.ts; fi` | T[] U[] C[0] | T[] U[] C[0] | same
if-then.read-cat.other | `if true; then cat docs/fixture.md; fi` | T[] U[] C[0] | T[] U[] C[0] | same
if-then.read-grep.governed | `if true; then grep -n fixture src/main/fixture.ts; fi` | T[] U[] C[0] | T[] U[] C[0] | same
if-then.read-grep.other | `if true; then grep -n fixture docs/fixture.md; fi` | T[] U[] C[0] | T[] U[] C[0] | same
if-then.read-ls.governed | `if true; then ls src/main/fixture.ts; fi` | T[] U[] C[0] | T[] U[] C[0] | same
if-then.read-ls.other | `if true; then ls docs/fixture.md; fi` | T[] U[] C[0] | T[] U[] C[0] | same
if-then.read-sed.governed | `if true; then sed s/fixture-a/fixture-b/ src/main/fixture.ts; fi` | T[] U[] C[0] | T[] U[] C[0] | same
if-then.read-sed.other | `if true; then sed s/fixture-a/fixture-b/ docs/fixture.md; fi` | T[] U[] C[0] | T[] U[] C[0] | same
if-then.read-test.governed | `if true; then test -f src/main/fixture.ts; fi` | T[] U[] C[0] | T[] U[] C[0] | same
if-then.read-test.other | `if true; then test -f docs/fixture.md; fi` | T[] U[] C[0] | T[] U[] C[0] | same
if-then.read-echo.governed | `if true; then echo src/main/fixture.ts; fi` | T[] U[] C[0] | T[] U[] C[0] | same
if-then.read-echo.other | `if true; then echo docs/fixture.md; fi` | T[] U[] C[0] | T[] U[] C[0] | same
if-then.read-revision.governed | `if true; then git rev-parse HEAD; fi` | T[] U[] C[0] | T[] U[] C[0] | same
if-then.read-revision.other | `if true; then git rev-parse HEAD; fi` | T[] U[] C[0] | T[] U[] C[0] | same
if-then.read-date.governed | `if true; then date; fi` | T[] U[] C[0] | T[] U[] C[0] | same
if-then.read-date.other | `if true; then date; fi` | T[] U[] C[0] | T[] U[] C[0] | same
while-do.write-redirection.governed | `while true; do echo fixture > src/main/fixture.ts; done` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
while-do.write-redirection.other | `while true; do echo fixture > docs/fixture.md; done` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
while-do.append-redirection.governed | `while true; do echo fixture >> src/main/fixture.ts; done` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
while-do.append-redirection.other | `while true; do echo fixture >> docs/fixture.md; done` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
while-do.cp.governed | `while true; do cp fixture-in.txt src/main/fixture.ts; done` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
while-do.cp.other | `while true; do cp fixture-in.txt docs/fixture.md; done` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
while-do.mv.governed | `while true; do mv src/main/fixture.ts fixture-out.txt; done` | T[src/main/fixture.ts, fixture-out.txt] U[] C[0] | T[src/main/fixture.ts, fixture-out.txt] U[] C[0] | same
while-do.mv.other | `while true; do mv docs/fixture.md fixture-out.txt; done` | T[docs/fixture.md, fixture-out.txt] U[] C[0] | T[docs/fixture.md, fixture-out.txt] U[] C[0] | same
while-do.tee.governed | `while true; do tee -a src/main/fixture.ts; done` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
while-do.tee.other | `while true; do tee -a docs/fixture.md; done` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
while-do.sed.governed | `while true; do sed -i s/fixture-a/fixture-b/ src/main/fixture.ts; done` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
while-do.sed.other | `while true; do sed -i s/fixture-a/fixture-b/ docs/fixture.md; done` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
while-do.touch.governed | `while true; do touch src/main/fixture.ts; done` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
while-do.touch.other | `while true; do touch docs/fixture.md; done` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
while-do.mkdir.governed | `while true; do mkdir -p src/main/fixture.ts; done` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
while-do.mkdir.other | `while true; do mkdir -p docs/fixture.md; done` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
while-do.rm.governed | `while true; do rm -f src/main/fixture.ts; done` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
while-do.rm.other | `while true; do rm -f docs/fixture.md; done` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
while-do.read-cat.governed | `while true; do cat src/main/fixture.ts; done` | T[] U[] C[0] | T[] U[] C[0] | same
while-do.read-cat.other | `while true; do cat docs/fixture.md; done` | T[] U[] C[0] | T[] U[] C[0] | same
while-do.read-grep.governed | `while true; do grep -n fixture src/main/fixture.ts; done` | T[] U[] C[0] | T[] U[] C[0] | same
while-do.read-grep.other | `while true; do grep -n fixture docs/fixture.md; done` | T[] U[] C[0] | T[] U[] C[0] | same
while-do.read-ls.governed | `while true; do ls src/main/fixture.ts; done` | T[] U[] C[0] | T[] U[] C[0] | same
while-do.read-ls.other | `while true; do ls docs/fixture.md; done` | T[] U[] C[0] | T[] U[] C[0] | same
while-do.read-sed.governed | `while true; do sed s/fixture-a/fixture-b/ src/main/fixture.ts; done` | T[] U[] C[0] | T[] U[] C[0] | same
while-do.read-sed.other | `while true; do sed s/fixture-a/fixture-b/ docs/fixture.md; done` | T[] U[] C[0] | T[] U[] C[0] | same
while-do.read-test.governed | `while true; do test -f src/main/fixture.ts; done` | T[] U[] C[0] | T[] U[] C[0] | same
while-do.read-test.other | `while true; do test -f docs/fixture.md; done` | T[] U[] C[0] | T[] U[] C[0] | same
while-do.read-echo.governed | `while true; do echo src/main/fixture.ts; done` | T[] U[] C[0] | T[] U[] C[0] | same
while-do.read-echo.other | `while true; do echo docs/fixture.md; done` | T[] U[] C[0] | T[] U[] C[0] | same
while-do.read-revision.governed | `while true; do git rev-parse HEAD; done` | T[] U[] C[0] | T[] U[] C[0] | same
while-do.read-revision.other | `while true; do git rev-parse HEAD; done` | T[] U[] C[0] | T[] U[] C[0] | same
while-do.read-date.governed | `while true; do date; done` | T[] U[] C[0] | T[] U[] C[0] | same
while-do.read-date.other | `while true; do date; done` | T[] U[] C[0] | T[] U[] C[0] | same
negation.write-redirection.governed | `! echo fixture > src/main/fixture.ts` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
negation.write-redirection.other | `! echo fixture > docs/fixture.md` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
negation.append-redirection.governed | `! echo fixture >> src/main/fixture.ts` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
negation.append-redirection.other | `! echo fixture >> docs/fixture.md` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
negation.cp.governed | `! cp fixture-in.txt src/main/fixture.ts` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
negation.cp.other | `! cp fixture-in.txt docs/fixture.md` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
negation.mv.governed | `! mv src/main/fixture.ts fixture-out.txt` | T[src/main/fixture.ts, fixture-out.txt] U[] C[0] | T[src/main/fixture.ts, fixture-out.txt] U[] C[0] | same
negation.mv.other | `! mv docs/fixture.md fixture-out.txt` | T[docs/fixture.md, fixture-out.txt] U[] C[0] | T[docs/fixture.md, fixture-out.txt] U[] C[0] | same
negation.tee.governed | `! tee -a src/main/fixture.ts` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
negation.tee.other | `! tee -a docs/fixture.md` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
negation.sed.governed | `! sed -i s/fixture-a/fixture-b/ src/main/fixture.ts` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
negation.sed.other | `! sed -i s/fixture-a/fixture-b/ docs/fixture.md` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
negation.touch.governed | `! touch src/main/fixture.ts` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
negation.touch.other | `! touch docs/fixture.md` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
negation.mkdir.governed | `! mkdir -p src/main/fixture.ts` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
negation.mkdir.other | `! mkdir -p docs/fixture.md` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
negation.rm.governed | `! rm -f src/main/fixture.ts` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
negation.rm.other | `! rm -f docs/fixture.md` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
negation.read-cat.governed | `! cat src/main/fixture.ts` | T[] U[] C[0] | T[] U[] C[0] | same
negation.read-cat.other | `! cat docs/fixture.md` | T[] U[] C[0] | T[] U[] C[0] | same
negation.read-grep.governed | `! grep -n fixture src/main/fixture.ts` | T[] U[] C[0] | T[] U[] C[0] | same
negation.read-grep.other | `! grep -n fixture docs/fixture.md` | T[] U[] C[0] | T[] U[] C[0] | same
negation.read-ls.governed | `! ls src/main/fixture.ts` | T[] U[] C[0] | T[] U[] C[0] | same
negation.read-ls.other | `! ls docs/fixture.md` | T[] U[] C[0] | T[] U[] C[0] | same
negation.read-sed.governed | `! sed s/fixture-a/fixture-b/ src/main/fixture.ts` | T[] U[] C[0] | T[] U[] C[0] | same
negation.read-sed.other | `! sed s/fixture-a/fixture-b/ docs/fixture.md` | T[] U[] C[0] | T[] U[] C[0] | same
negation.read-test.governed | `! test -f src/main/fixture.ts` | T[] U[] C[0] | T[] U[] C[0] | same
negation.read-test.other | `! test -f docs/fixture.md` | T[] U[] C[0] | T[] U[] C[0] | same
negation.read-echo.governed | `! echo src/main/fixture.ts` | T[] U[] C[0] | T[] U[] C[0] | same
negation.read-echo.other | `! echo docs/fixture.md` | T[] U[] C[0] | T[] U[] C[0] | same
negation.read-revision.governed | `! git rev-parse HEAD` | T[] U[] C[0] | T[] U[] C[0] | same
negation.read-revision.other | `! git rev-parse HEAD` | T[] U[] C[0] | T[] U[] C[0] | same
negation.read-date.governed | `! date` | T[] U[] C[0] | T[] U[] C[0] | same
negation.read-date.other | `! date` | T[] U[] C[0] | T[] U[] C[0] | same
env-prefix.write-redirection.governed | `env FIXTURE=1 echo fixture > src/main/fixture.ts` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
env-prefix.write-redirection.other | `env FIXTURE=1 echo fixture > docs/fixture.md` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
env-prefix.append-redirection.governed | `env FIXTURE=1 echo fixture >> src/main/fixture.ts` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
env-prefix.append-redirection.other | `env FIXTURE=1 echo fixture >> docs/fixture.md` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
env-prefix.cp.governed | `env FIXTURE=1 cp fixture-in.txt src/main/fixture.ts` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
env-prefix.cp.other | `env FIXTURE=1 cp fixture-in.txt docs/fixture.md` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
env-prefix.mv.governed | `env FIXTURE=1 mv src/main/fixture.ts fixture-out.txt` | T[src/main/fixture.ts, fixture-out.txt] U[] C[0] | T[src/main/fixture.ts, fixture-out.txt] U[] C[0] | same
env-prefix.mv.other | `env FIXTURE=1 mv docs/fixture.md fixture-out.txt` | T[docs/fixture.md, fixture-out.txt] U[] C[0] | T[docs/fixture.md, fixture-out.txt] U[] C[0] | same
env-prefix.tee.governed | `env FIXTURE=1 tee -a src/main/fixture.ts` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
env-prefix.tee.other | `env FIXTURE=1 tee -a docs/fixture.md` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
env-prefix.sed.governed | `env FIXTURE=1 sed -i s/fixture-a/fixture-b/ src/main/fixture.ts` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
env-prefix.sed.other | `env FIXTURE=1 sed -i s/fixture-a/fixture-b/ docs/fixture.md` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
env-prefix.touch.governed | `env FIXTURE=1 touch src/main/fixture.ts` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
env-prefix.touch.other | `env FIXTURE=1 touch docs/fixture.md` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
env-prefix.mkdir.governed | `env FIXTURE=1 mkdir -p src/main/fixture.ts` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
env-prefix.mkdir.other | `env FIXTURE=1 mkdir -p docs/fixture.md` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
env-prefix.rm.governed | `env FIXTURE=1 rm -f src/main/fixture.ts` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
env-prefix.rm.other | `env FIXTURE=1 rm -f docs/fixture.md` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
env-prefix.read-cat.governed | `env FIXTURE=1 cat src/main/fixture.ts` | T[] U[] C[0] | T[] U[] C[0] | same
env-prefix.read-cat.other | `env FIXTURE=1 cat docs/fixture.md` | T[] U[] C[0] | T[] U[] C[0] | same
env-prefix.read-grep.governed | `env FIXTURE=1 grep -n fixture src/main/fixture.ts` | T[] U[] C[0] | T[] U[] C[0] | same
env-prefix.read-grep.other | `env FIXTURE=1 grep -n fixture docs/fixture.md` | T[] U[] C[0] | T[] U[] C[0] | same
env-prefix.read-ls.governed | `env FIXTURE=1 ls src/main/fixture.ts` | T[] U[] C[0] | T[] U[] C[0] | same
env-prefix.read-ls.other | `env FIXTURE=1 ls docs/fixture.md` | T[] U[] C[0] | T[] U[] C[0] | same
env-prefix.read-sed.governed | `env FIXTURE=1 sed s/fixture-a/fixture-b/ src/main/fixture.ts` | T[] U[] C[0] | T[] U[] C[0] | same
env-prefix.read-sed.other | `env FIXTURE=1 sed s/fixture-a/fixture-b/ docs/fixture.md` | T[] U[] C[0] | T[] U[] C[0] | same
env-prefix.read-test.governed | `env FIXTURE=1 test -f src/main/fixture.ts` | T[] U[] C[0] | T[] U[] C[0] | same
env-prefix.read-test.other | `env FIXTURE=1 test -f docs/fixture.md` | T[] U[] C[0] | T[] U[] C[0] | same
env-prefix.read-echo.governed | `env FIXTURE=1 echo src/main/fixture.ts` | T[] U[] C[0] | T[] U[] C[0] | same
env-prefix.read-echo.other | `env FIXTURE=1 echo docs/fixture.md` | T[] U[] C[0] | T[] U[] C[0] | same
env-prefix.read-revision.governed | `env FIXTURE=1 git rev-parse HEAD` | T[] U[] C[0] | T[] U[] C[0] | same
env-prefix.read-revision.other | `env FIXTURE=1 git rev-parse HEAD` | T[] U[] C[0] | T[] U[] C[0] | same
env-prefix.read-date.governed | `env FIXTURE=1 date` | T[] U[] C[0] | T[] U[] C[0] | same
env-prefix.read-date.other | `env FIXTURE=1 date` | T[] U[] C[0] | T[] U[] C[0] | same
sudo-prefix.write-redirection.governed | `sudo -u fixture-user echo fixture > src/main/fixture.ts` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
sudo-prefix.write-redirection.other | `sudo -u fixture-user echo fixture > docs/fixture.md` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
sudo-prefix.append-redirection.governed | `sudo -u fixture-user echo fixture >> src/main/fixture.ts` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
sudo-prefix.append-redirection.other | `sudo -u fixture-user echo fixture >> docs/fixture.md` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
sudo-prefix.cp.governed | `sudo -u fixture-user cp fixture-in.txt src/main/fixture.ts` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
sudo-prefix.cp.other | `sudo -u fixture-user cp fixture-in.txt docs/fixture.md` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
sudo-prefix.mv.governed | `sudo -u fixture-user mv src/main/fixture.ts fixture-out.txt` | T[src/main/fixture.ts, fixture-out.txt] U[] C[0] | T[src/main/fixture.ts, fixture-out.txt] U[] C[0] | same
sudo-prefix.mv.other | `sudo -u fixture-user mv docs/fixture.md fixture-out.txt` | T[docs/fixture.md, fixture-out.txt] U[] C[0] | T[docs/fixture.md, fixture-out.txt] U[] C[0] | same
sudo-prefix.tee.governed | `sudo -u fixture-user tee -a src/main/fixture.ts` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
sudo-prefix.tee.other | `sudo -u fixture-user tee -a docs/fixture.md` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
sudo-prefix.sed.governed | `sudo -u fixture-user sed -i s/fixture-a/fixture-b/ src/main/fixture.ts` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
sudo-prefix.sed.other | `sudo -u fixture-user sed -i s/fixture-a/fixture-b/ docs/fixture.md` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
sudo-prefix.touch.governed | `sudo -u fixture-user touch src/main/fixture.ts` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
sudo-prefix.touch.other | `sudo -u fixture-user touch docs/fixture.md` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
sudo-prefix.mkdir.governed | `sudo -u fixture-user mkdir -p src/main/fixture.ts` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
sudo-prefix.mkdir.other | `sudo -u fixture-user mkdir -p docs/fixture.md` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
sudo-prefix.rm.governed | `sudo -u fixture-user rm -f src/main/fixture.ts` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
sudo-prefix.rm.other | `sudo -u fixture-user rm -f docs/fixture.md` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
sudo-prefix.read-cat.governed | `sudo -u fixture-user cat src/main/fixture.ts` | T[] U[] C[0] | T[] U[] C[0] | same
sudo-prefix.read-cat.other | `sudo -u fixture-user cat docs/fixture.md` | T[] U[] C[0] | T[] U[] C[0] | same
sudo-prefix.read-grep.governed | `sudo -u fixture-user grep -n fixture src/main/fixture.ts` | T[] U[] C[0] | T[] U[] C[0] | same
sudo-prefix.read-grep.other | `sudo -u fixture-user grep -n fixture docs/fixture.md` | T[] U[] C[0] | T[] U[] C[0] | same
sudo-prefix.read-ls.governed | `sudo -u fixture-user ls src/main/fixture.ts` | T[] U[] C[0] | T[] U[] C[0] | same
sudo-prefix.read-ls.other | `sudo -u fixture-user ls docs/fixture.md` | T[] U[] C[0] | T[] U[] C[0] | same
sudo-prefix.read-sed.governed | `sudo -u fixture-user sed s/fixture-a/fixture-b/ src/main/fixture.ts` | T[] U[] C[0] | T[] U[] C[0] | same
sudo-prefix.read-sed.other | `sudo -u fixture-user sed s/fixture-a/fixture-b/ docs/fixture.md` | T[] U[] C[0] | T[] U[] C[0] | same
sudo-prefix.read-test.governed | `sudo -u fixture-user test -f src/main/fixture.ts` | T[] U[] C[0] | T[] U[] C[0] | same
sudo-prefix.read-test.other | `sudo -u fixture-user test -f docs/fixture.md` | T[] U[] C[0] | T[] U[] C[0] | same
sudo-prefix.read-echo.governed | `sudo -u fixture-user echo src/main/fixture.ts` | T[] U[] C[0] | T[] U[] C[0] | same
sudo-prefix.read-echo.other | `sudo -u fixture-user echo docs/fixture.md` | T[] U[] C[0] | T[] U[] C[0] | same
sudo-prefix.read-revision.governed | `sudo -u fixture-user git rev-parse HEAD` | T[] U[] C[0] | T[] U[] C[0] | same
sudo-prefix.read-revision.other | `sudo -u fixture-user git rev-parse HEAD` | T[] U[] C[0] | T[] U[] C[0] | same
sudo-prefix.read-date.governed | `sudo -u fixture-user date` | T[] U[] C[0] | T[] U[] C[0] | same
sudo-prefix.read-date.other | `sudo -u fixture-user date` | T[] U[] C[0] | T[] U[] C[0] | same
assignment-prefix.write-redirection.governed | `FIXTURE=1 echo fixture > src/main/fixture.ts` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
assignment-prefix.write-redirection.other | `FIXTURE=1 echo fixture > docs/fixture.md` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
assignment-prefix.append-redirection.governed | `FIXTURE=1 echo fixture >> src/main/fixture.ts` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
assignment-prefix.append-redirection.other | `FIXTURE=1 echo fixture >> docs/fixture.md` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
assignment-prefix.cp.governed | `FIXTURE=1 cp fixture-in.txt src/main/fixture.ts` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
assignment-prefix.cp.other | `FIXTURE=1 cp fixture-in.txt docs/fixture.md` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
assignment-prefix.mv.governed | `FIXTURE=1 mv src/main/fixture.ts fixture-out.txt` | T[src/main/fixture.ts, fixture-out.txt] U[] C[0] | T[src/main/fixture.ts, fixture-out.txt] U[] C[0] | same
assignment-prefix.mv.other | `FIXTURE=1 mv docs/fixture.md fixture-out.txt` | T[docs/fixture.md, fixture-out.txt] U[] C[0] | T[docs/fixture.md, fixture-out.txt] U[] C[0] | same
assignment-prefix.tee.governed | `FIXTURE=1 tee -a src/main/fixture.ts` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
assignment-prefix.tee.other | `FIXTURE=1 tee -a docs/fixture.md` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
assignment-prefix.sed.governed | `FIXTURE=1 sed -i s/fixture-a/fixture-b/ src/main/fixture.ts` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
assignment-prefix.sed.other | `FIXTURE=1 sed -i s/fixture-a/fixture-b/ docs/fixture.md` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
assignment-prefix.touch.governed | `FIXTURE=1 touch src/main/fixture.ts` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
assignment-prefix.touch.other | `FIXTURE=1 touch docs/fixture.md` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
assignment-prefix.mkdir.governed | `FIXTURE=1 mkdir -p src/main/fixture.ts` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
assignment-prefix.mkdir.other | `FIXTURE=1 mkdir -p docs/fixture.md` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
assignment-prefix.rm.governed | `FIXTURE=1 rm -f src/main/fixture.ts` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
assignment-prefix.rm.other | `FIXTURE=1 rm -f docs/fixture.md` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
assignment-prefix.read-cat.governed | `FIXTURE=1 cat src/main/fixture.ts` | T[] U[] C[0] | T[] U[] C[0] | same
assignment-prefix.read-cat.other | `FIXTURE=1 cat docs/fixture.md` | T[] U[] C[0] | T[] U[] C[0] | same
assignment-prefix.read-grep.governed | `FIXTURE=1 grep -n fixture src/main/fixture.ts` | T[] U[] C[0] | T[] U[] C[0] | same
assignment-prefix.read-grep.other | `FIXTURE=1 grep -n fixture docs/fixture.md` | T[] U[] C[0] | T[] U[] C[0] | same
assignment-prefix.read-ls.governed | `FIXTURE=1 ls src/main/fixture.ts` | T[] U[] C[0] | T[] U[] C[0] | same
assignment-prefix.read-ls.other | `FIXTURE=1 ls docs/fixture.md` | T[] U[] C[0] | T[] U[] C[0] | same
assignment-prefix.read-sed.governed | `FIXTURE=1 sed s/fixture-a/fixture-b/ src/main/fixture.ts` | T[] U[] C[0] | T[] U[] C[0] | same
assignment-prefix.read-sed.other | `FIXTURE=1 sed s/fixture-a/fixture-b/ docs/fixture.md` | T[] U[] C[0] | T[] U[] C[0] | same
assignment-prefix.read-test.governed | `FIXTURE=1 test -f src/main/fixture.ts` | T[] U[] C[0] | T[] U[] C[0] | same
assignment-prefix.read-test.other | `FIXTURE=1 test -f docs/fixture.md` | T[] U[] C[0] | T[] U[] C[0] | same
assignment-prefix.read-echo.governed | `FIXTURE=1 echo src/main/fixture.ts` | T[] U[] C[0] | T[] U[] C[0] | same
assignment-prefix.read-echo.other | `FIXTURE=1 echo docs/fixture.md` | T[] U[] C[0] | T[] U[] C[0] | same
assignment-prefix.read-revision.governed | `FIXTURE=1 git rev-parse HEAD` | T[] U[] C[0] | T[] U[] C[0] | same
assignment-prefix.read-revision.other | `FIXTURE=1 git rev-parse HEAD` | T[] U[] C[0] | T[] U[] C[0] | same
assignment-prefix.read-date.governed | `FIXTURE=1 date` | T[] U[] C[0] | T[] U[] C[0] | same
assignment-prefix.read-date.other | `FIXTURE=1 date` | T[] U[] C[0] | T[] U[] C[0] | same
leading-redirection.write-redirection.governed | `2>out/fixture.log echo fixture > src/main/fixture.ts` | T[out/fixture.log, src/main/fixture.ts] U[] C[0] | T[out/fixture.log, src/main/fixture.ts] U[] C[0] | same
leading-redirection.write-redirection.other | `2>out/fixture.log echo fixture > docs/fixture.md` | T[out/fixture.log, docs/fixture.md] U[] C[0] | T[out/fixture.log, docs/fixture.md] U[] C[0] | same
leading-redirection.append-redirection.governed | `2>out/fixture.log echo fixture >> src/main/fixture.ts` | T[out/fixture.log, src/main/fixture.ts] U[] C[0] | T[out/fixture.log, src/main/fixture.ts] U[] C[0] | same
leading-redirection.append-redirection.other | `2>out/fixture.log echo fixture >> docs/fixture.md` | T[out/fixture.log, docs/fixture.md] U[] C[0] | T[out/fixture.log, docs/fixture.md] U[] C[0] | same
leading-redirection.cp.governed | `2>out/fixture.log cp fixture-in.txt src/main/fixture.ts` | T[out/fixture.log, src/main/fixture.ts] U[] C[0] | T[out/fixture.log, src/main/fixture.ts] U[] C[0] | same
leading-redirection.cp.other | `2>out/fixture.log cp fixture-in.txt docs/fixture.md` | T[out/fixture.log, docs/fixture.md] U[] C[0] | T[out/fixture.log, docs/fixture.md] U[] C[0] | same
leading-redirection.mv.governed | `2>out/fixture.log mv src/main/fixture.ts fixture-out.txt` | T[out/fixture.log, src/main/fixture.ts, fixture-out.txt] U[] C[0] | T[out/fixture.log, src/main/fixture.ts, fixture-out.txt] U[] C[0] | same
leading-redirection.mv.other | `2>out/fixture.log mv docs/fixture.md fixture-out.txt` | T[out/fixture.log, docs/fixture.md, fixture-out.txt] U[] C[0] | T[out/fixture.log, docs/fixture.md, fixture-out.txt] U[] C[0] | same
leading-redirection.tee.governed | `2>out/fixture.log tee -a src/main/fixture.ts` | T[out/fixture.log, src/main/fixture.ts] U[] C[0] | T[out/fixture.log, src/main/fixture.ts] U[] C[0] | same
leading-redirection.tee.other | `2>out/fixture.log tee -a docs/fixture.md` | T[out/fixture.log, docs/fixture.md] U[] C[0] | T[out/fixture.log, docs/fixture.md] U[] C[0] | same
leading-redirection.sed.governed | `2>out/fixture.log sed -i s/fixture-a/fixture-b/ src/main/fixture.ts` | T[out/fixture.log, src/main/fixture.ts] U[] C[0] | T[out/fixture.log, src/main/fixture.ts] U[] C[0] | same
leading-redirection.sed.other | `2>out/fixture.log sed -i s/fixture-a/fixture-b/ docs/fixture.md` | T[out/fixture.log, docs/fixture.md] U[] C[0] | T[out/fixture.log, docs/fixture.md] U[] C[0] | same
leading-redirection.touch.governed | `2>out/fixture.log touch src/main/fixture.ts` | T[out/fixture.log, src/main/fixture.ts] U[] C[0] | T[out/fixture.log, src/main/fixture.ts] U[] C[0] | same
leading-redirection.touch.other | `2>out/fixture.log touch docs/fixture.md` | T[out/fixture.log, docs/fixture.md] U[] C[0] | T[out/fixture.log, docs/fixture.md] U[] C[0] | same
leading-redirection.mkdir.governed | `2>out/fixture.log mkdir -p src/main/fixture.ts` | T[out/fixture.log, src/main/fixture.ts] U[] C[0] | T[out/fixture.log, src/main/fixture.ts] U[] C[0] | same
leading-redirection.mkdir.other | `2>out/fixture.log mkdir -p docs/fixture.md` | T[out/fixture.log, docs/fixture.md] U[] C[0] | T[out/fixture.log, docs/fixture.md] U[] C[0] | same
leading-redirection.rm.governed | `2>out/fixture.log rm -f src/main/fixture.ts` | T[out/fixture.log, src/main/fixture.ts] U[] C[0] | T[out/fixture.log, src/main/fixture.ts] U[] C[0] | same
leading-redirection.rm.other | `2>out/fixture.log rm -f docs/fixture.md` | T[out/fixture.log, docs/fixture.md] U[] C[0] | T[out/fixture.log, docs/fixture.md] U[] C[0] | same
leading-redirection.read-cat.governed | `2>out/fixture.log cat src/main/fixture.ts` | T[out/fixture.log] U[] C[0] | T[out/fixture.log] U[] C[0] | same
leading-redirection.read-cat.other | `2>out/fixture.log cat docs/fixture.md` | T[out/fixture.log] U[] C[0] | T[out/fixture.log] U[] C[0] | same
leading-redirection.read-grep.governed | `2>out/fixture.log grep -n fixture src/main/fixture.ts` | T[out/fixture.log] U[] C[0] | T[out/fixture.log] U[] C[0] | same
leading-redirection.read-grep.other | `2>out/fixture.log grep -n fixture docs/fixture.md` | T[out/fixture.log] U[] C[0] | T[out/fixture.log] U[] C[0] | same
leading-redirection.read-ls.governed | `2>out/fixture.log ls src/main/fixture.ts` | T[out/fixture.log] U[] C[0] | T[out/fixture.log] U[] C[0] | same
leading-redirection.read-ls.other | `2>out/fixture.log ls docs/fixture.md` | T[out/fixture.log] U[] C[0] | T[out/fixture.log] U[] C[0] | same
leading-redirection.read-sed.governed | `2>out/fixture.log sed s/fixture-a/fixture-b/ src/main/fixture.ts` | T[out/fixture.log] U[] C[0] | T[out/fixture.log] U[] C[0] | same
leading-redirection.read-sed.other | `2>out/fixture.log sed s/fixture-a/fixture-b/ docs/fixture.md` | T[out/fixture.log] U[] C[0] | T[out/fixture.log] U[] C[0] | same
leading-redirection.read-test.governed | `2>out/fixture.log test -f src/main/fixture.ts` | T[out/fixture.log] U[] C[0] | T[out/fixture.log] U[] C[0] | same
leading-redirection.read-test.other | `2>out/fixture.log test -f docs/fixture.md` | T[out/fixture.log] U[] C[0] | T[out/fixture.log] U[] C[0] | same
leading-redirection.read-echo.governed | `2>out/fixture.log echo src/main/fixture.ts` | T[out/fixture.log] U[] C[0] | T[out/fixture.log] U[] C[0] | same
leading-redirection.read-echo.other | `2>out/fixture.log echo docs/fixture.md` | T[out/fixture.log] U[] C[0] | T[out/fixture.log] U[] C[0] | same
leading-redirection.read-revision.governed | `2>out/fixture.log git rev-parse HEAD` | T[out/fixture.log] U[] C[0] | T[out/fixture.log] U[] C[0] | same
leading-redirection.read-revision.other | `2>out/fixture.log git rev-parse HEAD` | T[out/fixture.log] U[] C[0] | T[out/fixture.log] U[] C[0] | same
leading-redirection.read-date.governed | `2>out/fixture.log date` | T[out/fixture.log] U[] C[0] | T[out/fixture.log] U[] C[0] | same
leading-redirection.read-date.other | `2>out/fixture.log date` | T[out/fixture.log] U[] C[0] | T[out/fixture.log] U[] C[0] | same
pipe-target.write-redirection.governed | `echo fixture | echo fixture > src/main/fixture.ts` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
pipe-target.write-redirection.other | `echo fixture | echo fixture > docs/fixture.md` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
pipe-target.append-redirection.governed | `echo fixture | echo fixture >> src/main/fixture.ts` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
pipe-target.append-redirection.other | `echo fixture | echo fixture >> docs/fixture.md` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
pipe-target.cp.governed | `echo fixture | cp fixture-in.txt src/main/fixture.ts` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
pipe-target.cp.other | `echo fixture | cp fixture-in.txt docs/fixture.md` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
pipe-target.mv.governed | `echo fixture | mv src/main/fixture.ts fixture-out.txt` | T[src/main/fixture.ts, fixture-out.txt] U[] C[0] | T[src/main/fixture.ts, fixture-out.txt] U[] C[0] | same
pipe-target.mv.other | `echo fixture | mv docs/fixture.md fixture-out.txt` | T[docs/fixture.md, fixture-out.txt] U[] C[0] | T[docs/fixture.md, fixture-out.txt] U[] C[0] | same
pipe-target.tee.governed | `echo fixture | tee -a src/main/fixture.ts` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
pipe-target.tee.other | `echo fixture | tee -a docs/fixture.md` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
pipe-target.sed.governed | `echo fixture | sed -i s/fixture-a/fixture-b/ src/main/fixture.ts` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
pipe-target.sed.other | `echo fixture | sed -i s/fixture-a/fixture-b/ docs/fixture.md` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
pipe-target.touch.governed | `echo fixture | touch src/main/fixture.ts` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
pipe-target.touch.other | `echo fixture | touch docs/fixture.md` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
pipe-target.mkdir.governed | `echo fixture | mkdir -p src/main/fixture.ts` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
pipe-target.mkdir.other | `echo fixture | mkdir -p docs/fixture.md` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
pipe-target.rm.governed | `echo fixture | rm -f src/main/fixture.ts` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
pipe-target.rm.other | `echo fixture | rm -f docs/fixture.md` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
pipe-target.read-cat.governed | `echo fixture | cat src/main/fixture.ts` | T[] U[] C[0] | T[] U[] C[0] | same
pipe-target.read-cat.other | `echo fixture | cat docs/fixture.md` | T[] U[] C[0] | T[] U[] C[0] | same
pipe-target.read-grep.governed | `echo fixture | grep -n fixture src/main/fixture.ts` | T[] U[] C[0] | T[] U[] C[0] | same
pipe-target.read-grep.other | `echo fixture | grep -n fixture docs/fixture.md` | T[] U[] C[0] | T[] U[] C[0] | same
pipe-target.read-ls.governed | `echo fixture | ls src/main/fixture.ts` | T[] U[] C[0] | T[] U[] C[0] | same
pipe-target.read-ls.other | `echo fixture | ls docs/fixture.md` | T[] U[] C[0] | T[] U[] C[0] | same
pipe-target.read-sed.governed | `echo fixture | sed s/fixture-a/fixture-b/ src/main/fixture.ts` | T[] U[] C[0] | T[] U[] C[0] | same
pipe-target.read-sed.other | `echo fixture | sed s/fixture-a/fixture-b/ docs/fixture.md` | T[] U[] C[0] | T[] U[] C[0] | same
pipe-target.read-test.governed | `echo fixture | test -f src/main/fixture.ts` | T[] U[] C[0] | T[] U[] C[0] | same
pipe-target.read-test.other | `echo fixture | test -f docs/fixture.md` | T[] U[] C[0] | T[] U[] C[0] | same
pipe-target.read-echo.governed | `echo fixture | echo src/main/fixture.ts` | T[] U[] C[0] | T[] U[] C[0] | same
pipe-target.read-echo.other | `echo fixture | echo docs/fixture.md` | T[] U[] C[0] | T[] U[] C[0] | same
pipe-target.read-revision.governed | `echo fixture | git rev-parse HEAD` | T[] U[] C[0] | T[] U[] C[0] | same
pipe-target.read-revision.other | `echo fixture | git rev-parse HEAD` | T[] U[] C[0] | T[] U[] C[0] | same
pipe-target.read-date.governed | `echo fixture | date` | T[] U[] C[0] | T[] U[] C[0] | same
pipe-target.read-date.other | `echo fixture | date` | T[] U[] C[0] | T[] U[] C[0] | same
pipe-source.write-redirection.governed | `echo fixture > src/main/fixture.ts | cat` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
pipe-source.write-redirection.other | `echo fixture > docs/fixture.md | cat` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
pipe-source.append-redirection.governed | `echo fixture >> src/main/fixture.ts | cat` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
pipe-source.append-redirection.other | `echo fixture >> docs/fixture.md | cat` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
pipe-source.cp.governed | `cp fixture-in.txt src/main/fixture.ts | cat` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
pipe-source.cp.other | `cp fixture-in.txt docs/fixture.md | cat` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
pipe-source.mv.governed | `mv src/main/fixture.ts fixture-out.txt | cat` | T[src/main/fixture.ts, fixture-out.txt] U[] C[0] | T[src/main/fixture.ts, fixture-out.txt] U[] C[0] | same
pipe-source.mv.other | `mv docs/fixture.md fixture-out.txt | cat` | T[docs/fixture.md, fixture-out.txt] U[] C[0] | T[docs/fixture.md, fixture-out.txt] U[] C[0] | same
pipe-source.tee.governed | `tee -a src/main/fixture.ts | cat` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
pipe-source.tee.other | `tee -a docs/fixture.md | cat` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
pipe-source.sed.governed | `sed -i s/fixture-a/fixture-b/ src/main/fixture.ts | cat` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
pipe-source.sed.other | `sed -i s/fixture-a/fixture-b/ docs/fixture.md | cat` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
pipe-source.touch.governed | `touch src/main/fixture.ts | cat` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
pipe-source.touch.other | `touch docs/fixture.md | cat` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
pipe-source.mkdir.governed | `mkdir -p src/main/fixture.ts | cat` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
pipe-source.mkdir.other | `mkdir -p docs/fixture.md | cat` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
pipe-source.rm.governed | `rm -f src/main/fixture.ts | cat` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
pipe-source.rm.other | `rm -f docs/fixture.md | cat` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
pipe-source.read-cat.governed | `cat src/main/fixture.ts | cat` | T[] U[] C[0] | T[] U[] C[0] | same
pipe-source.read-cat.other | `cat docs/fixture.md | cat` | T[] U[] C[0] | T[] U[] C[0] | same
pipe-source.read-grep.governed | `grep -n fixture src/main/fixture.ts | cat` | T[] U[] C[0] | T[] U[] C[0] | same
pipe-source.read-grep.other | `grep -n fixture docs/fixture.md | cat` | T[] U[] C[0] | T[] U[] C[0] | same
pipe-source.read-ls.governed | `ls src/main/fixture.ts | cat` | T[] U[] C[0] | T[] U[] C[0] | same
pipe-source.read-ls.other | `ls docs/fixture.md | cat` | T[] U[] C[0] | T[] U[] C[0] | same
pipe-source.read-sed.governed | `sed s/fixture-a/fixture-b/ src/main/fixture.ts | cat` | T[] U[] C[0] | T[] U[] C[0] | same
pipe-source.read-sed.other | `sed s/fixture-a/fixture-b/ docs/fixture.md | cat` | T[] U[] C[0] | T[] U[] C[0] | same
pipe-source.read-test.governed | `test -f src/main/fixture.ts | cat` | T[] U[] C[0] | T[] U[] C[0] | same
pipe-source.read-test.other | `test -f docs/fixture.md | cat` | T[] U[] C[0] | T[] U[] C[0] | same
pipe-source.read-echo.governed | `echo src/main/fixture.ts | cat` | T[] U[] C[0] | T[] U[] C[0] | same
pipe-source.read-echo.other | `echo docs/fixture.md | cat` | T[] U[] C[0] | T[] U[] C[0] | same
pipe-source.read-revision.governed | `git rev-parse HEAD | cat` | T[] U[] C[0] | T[] U[] C[0] | same
pipe-source.read-revision.other | `git rev-parse HEAD | cat` | T[] U[] C[0] | T[] U[] C[0] | same
pipe-source.read-date.governed | `date | cat` | T[] U[] C[0] | T[] U[] C[0] | same
pipe-source.read-date.other | `date | cat` | T[] U[] C[0] | T[] U[] C[0] | same
and-list.write-redirection.governed | `true && echo fixture > src/main/fixture.ts` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
and-list.write-redirection.other | `true && echo fixture > docs/fixture.md` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
and-list.append-redirection.governed | `true && echo fixture >> src/main/fixture.ts` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
and-list.append-redirection.other | `true && echo fixture >> docs/fixture.md` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
and-list.cp.governed | `true && cp fixture-in.txt src/main/fixture.ts` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
and-list.cp.other | `true && cp fixture-in.txt docs/fixture.md` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
and-list.mv.governed | `true && mv src/main/fixture.ts fixture-out.txt` | T[src/main/fixture.ts, fixture-out.txt] U[] C[0] | T[src/main/fixture.ts, fixture-out.txt] U[] C[0] | same
and-list.mv.other | `true && mv docs/fixture.md fixture-out.txt` | T[docs/fixture.md, fixture-out.txt] U[] C[0] | T[docs/fixture.md, fixture-out.txt] U[] C[0] | same
and-list.tee.governed | `true && tee -a src/main/fixture.ts` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
and-list.tee.other | `true && tee -a docs/fixture.md` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
and-list.sed.governed | `true && sed -i s/fixture-a/fixture-b/ src/main/fixture.ts` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
and-list.sed.other | `true && sed -i s/fixture-a/fixture-b/ docs/fixture.md` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
and-list.touch.governed | `true && touch src/main/fixture.ts` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
and-list.touch.other | `true && touch docs/fixture.md` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
and-list.mkdir.governed | `true && mkdir -p src/main/fixture.ts` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
and-list.mkdir.other | `true && mkdir -p docs/fixture.md` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
and-list.rm.governed | `true && rm -f src/main/fixture.ts` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
and-list.rm.other | `true && rm -f docs/fixture.md` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
and-list.read-cat.governed | `true && cat src/main/fixture.ts` | T[] U[] C[0] | T[] U[] C[0] | same
and-list.read-cat.other | `true && cat docs/fixture.md` | T[] U[] C[0] | T[] U[] C[0] | same
and-list.read-grep.governed | `true && grep -n fixture src/main/fixture.ts` | T[] U[] C[0] | T[] U[] C[0] | same
and-list.read-grep.other | `true && grep -n fixture docs/fixture.md` | T[] U[] C[0] | T[] U[] C[0] | same
and-list.read-ls.governed | `true && ls src/main/fixture.ts` | T[] U[] C[0] | T[] U[] C[0] | same
and-list.read-ls.other | `true && ls docs/fixture.md` | T[] U[] C[0] | T[] U[] C[0] | same
and-list.read-sed.governed | `true && sed s/fixture-a/fixture-b/ src/main/fixture.ts` | T[] U[] C[0] | T[] U[] C[0] | same
and-list.read-sed.other | `true && sed s/fixture-a/fixture-b/ docs/fixture.md` | T[] U[] C[0] | T[] U[] C[0] | same
and-list.read-test.governed | `true && test -f src/main/fixture.ts` | T[] U[] C[0] | T[] U[] C[0] | same
and-list.read-test.other | `true && test -f docs/fixture.md` | T[] U[] C[0] | T[] U[] C[0] | same
and-list.read-echo.governed | `true && echo src/main/fixture.ts` | T[] U[] C[0] | T[] U[] C[0] | same
and-list.read-echo.other | `true && echo docs/fixture.md` | T[] U[] C[0] | T[] U[] C[0] | same
and-list.read-revision.governed | `true && git rev-parse HEAD` | T[] U[] C[0] | T[] U[] C[0] | same
and-list.read-revision.other | `true && git rev-parse HEAD` | T[] U[] C[0] | T[] U[] C[0] | same
and-list.read-date.governed | `true && date` | T[] U[] C[0] | T[] U[] C[0] | same
and-list.read-date.other | `true && date` | T[] U[] C[0] | T[] U[] C[0] | same
next-line.write-redirection.governed | `true<LF>echo fixture > src/main/fixture.ts` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
next-line.write-redirection.other | `true<LF>echo fixture > docs/fixture.md` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
next-line.append-redirection.governed | `true<LF>echo fixture >> src/main/fixture.ts` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
next-line.append-redirection.other | `true<LF>echo fixture >> docs/fixture.md` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
next-line.cp.governed | `true<LF>cp fixture-in.txt src/main/fixture.ts` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
next-line.cp.other | `true<LF>cp fixture-in.txt docs/fixture.md` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
next-line.mv.governed | `true<LF>mv src/main/fixture.ts fixture-out.txt` | T[src/main/fixture.ts, fixture-out.txt] U[] C[0] | T[src/main/fixture.ts, fixture-out.txt] U[] C[0] | same
next-line.mv.other | `true<LF>mv docs/fixture.md fixture-out.txt` | T[docs/fixture.md, fixture-out.txt] U[] C[0] | T[docs/fixture.md, fixture-out.txt] U[] C[0] | same
next-line.tee.governed | `true<LF>tee -a src/main/fixture.ts` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
next-line.tee.other | `true<LF>tee -a docs/fixture.md` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
next-line.sed.governed | `true<LF>sed -i s/fixture-a/fixture-b/ src/main/fixture.ts` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
next-line.sed.other | `true<LF>sed -i s/fixture-a/fixture-b/ docs/fixture.md` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
next-line.touch.governed | `true<LF>touch src/main/fixture.ts` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
next-line.touch.other | `true<LF>touch docs/fixture.md` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
next-line.mkdir.governed | `true<LF>mkdir -p src/main/fixture.ts` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
next-line.mkdir.other | `true<LF>mkdir -p docs/fixture.md` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
next-line.rm.governed | `true<LF>rm -f src/main/fixture.ts` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
next-line.rm.other | `true<LF>rm -f docs/fixture.md` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
next-line.read-cat.governed | `true<LF>cat src/main/fixture.ts` | T[] U[] C[0] | T[] U[] C[0] | same
next-line.read-cat.other | `true<LF>cat docs/fixture.md` | T[] U[] C[0] | T[] U[] C[0] | same
next-line.read-grep.governed | `true<LF>grep -n fixture src/main/fixture.ts` | T[] U[] C[0] | T[] U[] C[0] | same
next-line.read-grep.other | `true<LF>grep -n fixture docs/fixture.md` | T[] U[] C[0] | T[] U[] C[0] | same
next-line.read-ls.governed | `true<LF>ls src/main/fixture.ts` | T[] U[] C[0] | T[] U[] C[0] | same
next-line.read-ls.other | `true<LF>ls docs/fixture.md` | T[] U[] C[0] | T[] U[] C[0] | same
next-line.read-sed.governed | `true<LF>sed s/fixture-a/fixture-b/ src/main/fixture.ts` | T[] U[] C[0] | T[] U[] C[0] | same
next-line.read-sed.other | `true<LF>sed s/fixture-a/fixture-b/ docs/fixture.md` | T[] U[] C[0] | T[] U[] C[0] | same
next-line.read-test.governed | `true<LF>test -f src/main/fixture.ts` | T[] U[] C[0] | T[] U[] C[0] | same
next-line.read-test.other | `true<LF>test -f docs/fixture.md` | T[] U[] C[0] | T[] U[] C[0] | same
next-line.read-echo.governed | `true<LF>echo src/main/fixture.ts` | T[] U[] C[0] | T[] U[] C[0] | same
next-line.read-echo.other | `true<LF>echo docs/fixture.md` | T[] U[] C[0] | T[] U[] C[0] | same
next-line.read-revision.governed | `true<LF>git rev-parse HEAD` | T[] U[] C[0] | T[] U[] C[0] | same
next-line.read-revision.other | `true<LF>git rev-parse HEAD` | T[] U[] C[0] | T[] U[] C[0] | same
next-line.read-date.governed | `true<LF>date` | T[] U[] C[0] | T[] U[] C[0] | same
next-line.read-date.other | `true<LF>date` | T[] U[] C[0] | T[] U[] C[0] | same
background.write-redirection.governed | `echo fixture > src/main/fixture.ts &` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
background.write-redirection.other | `echo fixture > docs/fixture.md &` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
background.append-redirection.governed | `echo fixture >> src/main/fixture.ts &` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
background.append-redirection.other | `echo fixture >> docs/fixture.md &` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
background.cp.governed | `cp fixture-in.txt src/main/fixture.ts &` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
background.cp.other | `cp fixture-in.txt docs/fixture.md &` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
background.mv.governed | `mv src/main/fixture.ts fixture-out.txt &` | T[src/main/fixture.ts, fixture-out.txt] U[] C[0] | T[src/main/fixture.ts, fixture-out.txt] U[] C[0] | same
background.mv.other | `mv docs/fixture.md fixture-out.txt &` | T[docs/fixture.md, fixture-out.txt] U[] C[0] | T[docs/fixture.md, fixture-out.txt] U[] C[0] | same
background.tee.governed | `tee -a src/main/fixture.ts &` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
background.tee.other | `tee -a docs/fixture.md &` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
background.sed.governed | `sed -i s/fixture-a/fixture-b/ src/main/fixture.ts &` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
background.sed.other | `sed -i s/fixture-a/fixture-b/ docs/fixture.md &` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
background.touch.governed | `touch src/main/fixture.ts &` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
background.touch.other | `touch docs/fixture.md &` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
background.mkdir.governed | `mkdir -p src/main/fixture.ts &` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
background.mkdir.other | `mkdir -p docs/fixture.md &` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
background.rm.governed | `rm -f src/main/fixture.ts &` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
background.rm.other | `rm -f docs/fixture.md &` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
background.read-cat.governed | `cat src/main/fixture.ts &` | T[] U[] C[0] | T[] U[] C[0] | same
background.read-cat.other | `cat docs/fixture.md &` | T[] U[] C[0] | T[] U[] C[0] | same
background.read-grep.governed | `grep -n fixture src/main/fixture.ts &` | T[] U[] C[0] | T[] U[] C[0] | same
background.read-grep.other | `grep -n fixture docs/fixture.md &` | T[] U[] C[0] | T[] U[] C[0] | same
background.read-ls.governed | `ls src/main/fixture.ts &` | T[] U[] C[0] | T[] U[] C[0] | same
background.read-ls.other | `ls docs/fixture.md &` | T[] U[] C[0] | T[] U[] C[0] | same
background.read-sed.governed | `sed s/fixture-a/fixture-b/ src/main/fixture.ts &` | T[] U[] C[0] | T[] U[] C[0] | same
background.read-sed.other | `sed s/fixture-a/fixture-b/ docs/fixture.md &` | T[] U[] C[0] | T[] U[] C[0] | same
background.read-test.governed | `test -f src/main/fixture.ts &` | T[] U[] C[0] | T[] U[] C[0] | same
background.read-test.other | `test -f docs/fixture.md &` | T[] U[] C[0] | T[] U[] C[0] | same
background.read-echo.governed | `echo src/main/fixture.ts &` | T[] U[] C[0] | T[] U[] C[0] | same
background.read-echo.other | `echo docs/fixture.md &` | T[] U[] C[0] | T[] U[] C[0] | same
background.read-revision.governed | `git rev-parse HEAD &` | T[] U[] C[0] | T[] U[] C[0] | same
background.read-revision.other | `git rev-parse HEAD &` | T[] U[] C[0] | T[] U[] C[0] | same
background.read-date.governed | `date &` | T[] U[] C[0] | T[] U[] C[0] | same
background.read-date.other | `date &` | T[] U[] C[0] | T[] U[] C[0] | same
subshell.write-redirection.governed | `(echo fixture > src/main/fixture.ts)` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
subshell.write-redirection.other | `(echo fixture > docs/fixture.md)` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
subshell.append-redirection.governed | `(echo fixture >> src/main/fixture.ts)` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
subshell.append-redirection.other | `(echo fixture >> docs/fixture.md)` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
subshell.cp.governed | `(cp fixture-in.txt src/main/fixture.ts)` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
subshell.cp.other | `(cp fixture-in.txt docs/fixture.md)` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
subshell.mv.governed | `(mv src/main/fixture.ts fixture-out.txt)` | T[src/main/fixture.ts, fixture-out.txt] U[] C[0] | T[src/main/fixture.ts, fixture-out.txt] U[] C[0] | same
subshell.mv.other | `(mv docs/fixture.md fixture-out.txt)` | T[docs/fixture.md, fixture-out.txt] U[] C[0] | T[docs/fixture.md, fixture-out.txt] U[] C[0] | same
subshell.tee.governed | `(tee -a src/main/fixture.ts)` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
subshell.tee.other | `(tee -a docs/fixture.md)` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
subshell.sed.governed | `(sed -i s/fixture-a/fixture-b/ src/main/fixture.ts)` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
subshell.sed.other | `(sed -i s/fixture-a/fixture-b/ docs/fixture.md)` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
subshell.touch.governed | `(touch src/main/fixture.ts)` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
subshell.touch.other | `(touch docs/fixture.md)` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
subshell.mkdir.governed | `(mkdir -p src/main/fixture.ts)` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
subshell.mkdir.other | `(mkdir -p docs/fixture.md)` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
subshell.rm.governed | `(rm -f src/main/fixture.ts)` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
subshell.rm.other | `(rm -f docs/fixture.md)` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
subshell.read-cat.governed | `(cat src/main/fixture.ts)` | T[] U[] C[0] | T[] U[] C[0] | same
subshell.read-cat.other | `(cat docs/fixture.md)` | T[] U[] C[0] | T[] U[] C[0] | same
subshell.read-grep.governed | `(grep -n fixture src/main/fixture.ts)` | T[] U[] C[0] | T[] U[] C[0] | same
subshell.read-grep.other | `(grep -n fixture docs/fixture.md)` | T[] U[] C[0] | T[] U[] C[0] | same
subshell.read-ls.governed | `(ls src/main/fixture.ts)` | T[] U[] C[0] | T[] U[] C[0] | same
subshell.read-ls.other | `(ls docs/fixture.md)` | T[] U[] C[0] | T[] U[] C[0] | same
subshell.read-sed.governed | `(sed s/fixture-a/fixture-b/ src/main/fixture.ts)` | T[] U[] C[0] | T[] U[] C[0] | same
subshell.read-sed.other | `(sed s/fixture-a/fixture-b/ docs/fixture.md)` | T[] U[] C[0] | T[] U[] C[0] | same
subshell.read-test.governed | `(test -f src/main/fixture.ts)` | T[] U[] C[0] | T[] U[] C[0] | same
subshell.read-test.other | `(test -f docs/fixture.md)` | T[] U[] C[0] | T[] U[] C[0] | same
subshell.read-echo.governed | `(echo src/main/fixture.ts)` | T[] U[] C[0] | T[] U[] C[0] | same
subshell.read-echo.other | `(echo docs/fixture.md)` | T[] U[] C[0] | T[] U[] C[0] | same
subshell.read-revision.governed | `(git rev-parse HEAD)` | T[] U[] C[0] | T[] U[] C[0] | same
subshell.read-revision.other | `(git rev-parse HEAD)` | T[] U[] C[0] | T[] U[] C[0] | same
subshell.read-date.governed | `(date)` | T[] U[] C[0] | T[] U[] C[0] | same
subshell.read-date.other | `(date)` | T[] U[] C[0] | T[] U[] C[0] | same
group.write-redirection.governed | `{ echo fixture > src/main/fixture.ts; }` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
group.write-redirection.other | `{ echo fixture > docs/fixture.md; }` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
group.append-redirection.governed | `{ echo fixture >> src/main/fixture.ts; }` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
group.append-redirection.other | `{ echo fixture >> docs/fixture.md; }` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
group.cp.governed | `{ cp fixture-in.txt src/main/fixture.ts; }` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
group.cp.other | `{ cp fixture-in.txt docs/fixture.md; }` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
group.mv.governed | `{ mv src/main/fixture.ts fixture-out.txt; }` | T[src/main/fixture.ts, fixture-out.txt] U[] C[0] | T[src/main/fixture.ts, fixture-out.txt] U[] C[0] | same
group.mv.other | `{ mv docs/fixture.md fixture-out.txt; }` | T[docs/fixture.md, fixture-out.txt] U[] C[0] | T[docs/fixture.md, fixture-out.txt] U[] C[0] | same
group.tee.governed | `{ tee -a src/main/fixture.ts; }` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
group.tee.other | `{ tee -a docs/fixture.md; }` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
group.sed.governed | `{ sed -i s/fixture-a/fixture-b/ src/main/fixture.ts; }` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
group.sed.other | `{ sed -i s/fixture-a/fixture-b/ docs/fixture.md; }` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
group.touch.governed | `{ touch src/main/fixture.ts; }` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
group.touch.other | `{ touch docs/fixture.md; }` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
group.mkdir.governed | `{ mkdir -p src/main/fixture.ts; }` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
group.mkdir.other | `{ mkdir -p docs/fixture.md; }` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
group.rm.governed | `{ rm -f src/main/fixture.ts; }` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
group.rm.other | `{ rm -f docs/fixture.md; }` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
group.read-cat.governed | `{ cat src/main/fixture.ts; }` | T[] U[] C[0] | T[] U[] C[0] | same
group.read-cat.other | `{ cat docs/fixture.md; }` | T[] U[] C[0] | T[] U[] C[0] | same
group.read-grep.governed | `{ grep -n fixture src/main/fixture.ts; }` | T[] U[] C[0] | T[] U[] C[0] | same
group.read-grep.other | `{ grep -n fixture docs/fixture.md; }` | T[] U[] C[0] | T[] U[] C[0] | same
group.read-ls.governed | `{ ls src/main/fixture.ts; }` | T[] U[] C[0] | T[] U[] C[0] | same
group.read-ls.other | `{ ls docs/fixture.md; }` | T[] U[] C[0] | T[] U[] C[0] | same
group.read-sed.governed | `{ sed s/fixture-a/fixture-b/ src/main/fixture.ts; }` | T[] U[] C[0] | T[] U[] C[0] | same
group.read-sed.other | `{ sed s/fixture-a/fixture-b/ docs/fixture.md; }` | T[] U[] C[0] | T[] U[] C[0] | same
group.read-test.governed | `{ test -f src/main/fixture.ts; }` | T[] U[] C[0] | T[] U[] C[0] | same
group.read-test.other | `{ test -f docs/fixture.md; }` | T[] U[] C[0] | T[] U[] C[0] | same
group.read-echo.governed | `{ echo src/main/fixture.ts; }` | T[] U[] C[0] | T[] U[] C[0] | same
group.read-echo.other | `{ echo docs/fixture.md; }` | T[] U[] C[0] | T[] U[] C[0] | same
group.read-revision.governed | `{ git rev-parse HEAD; }` | T[] U[] C[0] | T[] U[] C[0] | same
group.read-revision.other | `{ git rev-parse HEAD; }` | T[] U[] C[0] | T[] U[] C[0] | same
group.read-date.governed | `{ date; }` | T[] U[] C[0] | T[] U[] C[0] | same
group.read-date.other | `{ date; }` | T[] U[] C[0] | T[] U[] C[0] | same
function-body.write-redirection.governed | `fixture_fn() { echo fixture > src/main/fixture.ts; }` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
function-body.write-redirection.other | `fixture_fn() { echo fixture > docs/fixture.md; }` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
function-body.append-redirection.governed | `fixture_fn() { echo fixture >> src/main/fixture.ts; }` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
function-body.append-redirection.other | `fixture_fn() { echo fixture >> docs/fixture.md; }` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
function-body.cp.governed | `fixture_fn() { cp fixture-in.txt src/main/fixture.ts; }` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
function-body.cp.other | `fixture_fn() { cp fixture-in.txt docs/fixture.md; }` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
function-body.mv.governed | `fixture_fn() { mv src/main/fixture.ts fixture-out.txt; }` | T[src/main/fixture.ts, fixture-out.txt] U[] C[0] | T[src/main/fixture.ts, fixture-out.txt] U[] C[0] | same
function-body.mv.other | `fixture_fn() { mv docs/fixture.md fixture-out.txt; }` | T[docs/fixture.md, fixture-out.txt] U[] C[0] | T[docs/fixture.md, fixture-out.txt] U[] C[0] | same
function-body.tee.governed | `fixture_fn() { tee -a src/main/fixture.ts; }` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
function-body.tee.other | `fixture_fn() { tee -a docs/fixture.md; }` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
function-body.sed.governed | `fixture_fn() { sed -i s/fixture-a/fixture-b/ src/main/fixture.ts; }` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
function-body.sed.other | `fixture_fn() { sed -i s/fixture-a/fixture-b/ docs/fixture.md; }` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
function-body.touch.governed | `fixture_fn() { touch src/main/fixture.ts; }` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
function-body.touch.other | `fixture_fn() { touch docs/fixture.md; }` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
function-body.mkdir.governed | `fixture_fn() { mkdir -p src/main/fixture.ts; }` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
function-body.mkdir.other | `fixture_fn() { mkdir -p docs/fixture.md; }` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
function-body.rm.governed | `fixture_fn() { rm -f src/main/fixture.ts; }` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
function-body.rm.other | `fixture_fn() { rm -f docs/fixture.md; }` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
function-body.read-cat.governed | `fixture_fn() { cat src/main/fixture.ts; }` | T[] U[] C[0] | T[] U[] C[0] | same
function-body.read-cat.other | `fixture_fn() { cat docs/fixture.md; }` | T[] U[] C[0] | T[] U[] C[0] | same
function-body.read-grep.governed | `fixture_fn() { grep -n fixture src/main/fixture.ts; }` | T[] U[] C[0] | T[] U[] C[0] | same
function-body.read-grep.other | `fixture_fn() { grep -n fixture docs/fixture.md; }` | T[] U[] C[0] | T[] U[] C[0] | same
function-body.read-ls.governed | `fixture_fn() { ls src/main/fixture.ts; }` | T[] U[] C[0] | T[] U[] C[0] | same
function-body.read-ls.other | `fixture_fn() { ls docs/fixture.md; }` | T[] U[] C[0] | T[] U[] C[0] | same
function-body.read-sed.governed | `fixture_fn() { sed s/fixture-a/fixture-b/ src/main/fixture.ts; }` | T[] U[] C[0] | T[] U[] C[0] | same
function-body.read-sed.other | `fixture_fn() { sed s/fixture-a/fixture-b/ docs/fixture.md; }` | T[] U[] C[0] | T[] U[] C[0] | same
function-body.read-test.governed | `fixture_fn() { test -f src/main/fixture.ts; }` | T[] U[] C[0] | T[] U[] C[0] | same
function-body.read-test.other | `fixture_fn() { test -f docs/fixture.md; }` | T[] U[] C[0] | T[] U[] C[0] | same
function-body.read-echo.governed | `fixture_fn() { echo src/main/fixture.ts; }` | T[] U[] C[0] | T[] U[] C[0] | same
function-body.read-echo.other | `fixture_fn() { echo docs/fixture.md; }` | T[] U[] C[0] | T[] U[] C[0] | same
function-body.read-revision.governed | `fixture_fn() { git rev-parse HEAD; }` | T[] U[] C[0] | T[] U[] C[0] | same
function-body.read-revision.other | `fixture_fn() { git rev-parse HEAD; }` | T[] U[] C[0] | T[] U[] C[0] | same
function-body.read-date.governed | `fixture_fn() { date; }` | T[] U[] C[0] | T[] U[] C[0] | same
function-body.read-date.other | `fixture_fn() { date; }` | T[] U[] C[0] | T[] U[] C[0] | same
case-arm.write-redirection.governed | `case fixture in fixture) echo fixture > src/main/fixture.ts ;; esac` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
case-arm.write-redirection.other | `case fixture in fixture) echo fixture > docs/fixture.md ;; esac` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
case-arm.append-redirection.governed | `case fixture in fixture) echo fixture >> src/main/fixture.ts ;; esac` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
case-arm.append-redirection.other | `case fixture in fixture) echo fixture >> docs/fixture.md ;; esac` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
case-arm.cp.governed | `case fixture in fixture) cp fixture-in.txt src/main/fixture.ts ;; esac` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
case-arm.cp.other | `case fixture in fixture) cp fixture-in.txt docs/fixture.md ;; esac` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
case-arm.mv.governed | `case fixture in fixture) mv src/main/fixture.ts fixture-out.txt ;; esac` | T[src/main/fixture.ts, fixture-out.txt] U[] C[0] | T[src/main/fixture.ts, fixture-out.txt] U[] C[0] | same
case-arm.mv.other | `case fixture in fixture) mv docs/fixture.md fixture-out.txt ;; esac` | T[docs/fixture.md, fixture-out.txt] U[] C[0] | T[docs/fixture.md, fixture-out.txt] U[] C[0] | same
case-arm.tee.governed | `case fixture in fixture) tee -a src/main/fixture.ts ;; esac` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
case-arm.tee.other | `case fixture in fixture) tee -a docs/fixture.md ;; esac` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
case-arm.sed.governed | `case fixture in fixture) sed -i s/fixture-a/fixture-b/ src/main/fixture.ts ;; esac` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
case-arm.sed.other | `case fixture in fixture) sed -i s/fixture-a/fixture-b/ docs/fixture.md ;; esac` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
case-arm.touch.governed | `case fixture in fixture) touch src/main/fixture.ts ;; esac` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
case-arm.touch.other | `case fixture in fixture) touch docs/fixture.md ;; esac` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
case-arm.mkdir.governed | `case fixture in fixture) mkdir -p src/main/fixture.ts ;; esac` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
case-arm.mkdir.other | `case fixture in fixture) mkdir -p docs/fixture.md ;; esac` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
case-arm.rm.governed | `case fixture in fixture) rm -f src/main/fixture.ts ;; esac` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
case-arm.rm.other | `case fixture in fixture) rm -f docs/fixture.md ;; esac` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
case-arm.read-cat.governed | `case fixture in fixture) cat src/main/fixture.ts ;; esac` | T[] U[] C[0] | T[] U[] C[0] | same
case-arm.read-cat.other | `case fixture in fixture) cat docs/fixture.md ;; esac` | T[] U[] C[0] | T[] U[] C[0] | same
case-arm.read-grep.governed | `case fixture in fixture) grep -n fixture src/main/fixture.ts ;; esac` | T[] U[] C[0] | T[] U[] C[0] | same
case-arm.read-grep.other | `case fixture in fixture) grep -n fixture docs/fixture.md ;; esac` | T[] U[] C[0] | T[] U[] C[0] | same
case-arm.read-ls.governed | `case fixture in fixture) ls src/main/fixture.ts ;; esac` | T[] U[] C[0] | T[] U[] C[0] | same
case-arm.read-ls.other | `case fixture in fixture) ls docs/fixture.md ;; esac` | T[] U[] C[0] | T[] U[] C[0] | same
case-arm.read-sed.governed | `case fixture in fixture) sed s/fixture-a/fixture-b/ src/main/fixture.ts ;; esac` | T[] U[] C[0] | T[] U[] C[0] | same
case-arm.read-sed.other | `case fixture in fixture) sed s/fixture-a/fixture-b/ docs/fixture.md ;; esac` | T[] U[] C[0] | T[] U[] C[0] | same
case-arm.read-test.governed | `case fixture in fixture) test -f src/main/fixture.ts ;; esac` | T[] U[] C[0] | T[] U[] C[0] | same
case-arm.read-test.other | `case fixture in fixture) test -f docs/fixture.md ;; esac` | T[] U[] C[0] | T[] U[] C[0] | same
case-arm.read-echo.governed | `case fixture in fixture) echo src/main/fixture.ts ;; esac` | T[] U[] C[0] | T[] U[] C[0] | same
case-arm.read-echo.other | `case fixture in fixture) echo docs/fixture.md ;; esac` | T[] U[] C[0] | T[] U[] C[0] | same
case-arm.read-revision.governed | `case fixture in fixture) git rev-parse HEAD ;; esac` | T[] U[] C[0] | T[] U[] C[0] | same
case-arm.read-revision.other | `case fixture in fixture) git rev-parse HEAD ;; esac` | T[] U[] C[0] | T[] U[] C[0] | same
case-arm.read-date.governed | `case fixture in fixture) date ;; esac` | T[] U[] C[0] | T[] U[] C[0] | same
case-arm.read-date.other | `case fixture in fixture) date ;; esac` | T[] U[] C[0] | T[] U[] C[0] | same
unquoted-assignment.write-redirection.governed | `FIXTURE=$(echo fixture > src/main/fixture.ts)` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
unquoted-assignment.write-redirection.other | `FIXTURE=$(echo fixture > docs/fixture.md)` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
unquoted-assignment.append-redirection.governed | `FIXTURE=$(echo fixture >> src/main/fixture.ts)` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
unquoted-assignment.append-redirection.other | `FIXTURE=$(echo fixture >> docs/fixture.md)` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
unquoted-assignment.cp.governed | `FIXTURE=$(cp fixture-in.txt src/main/fixture.ts)` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
unquoted-assignment.cp.other | `FIXTURE=$(cp fixture-in.txt docs/fixture.md)` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
unquoted-assignment.mv.governed | `FIXTURE=$(mv src/main/fixture.ts fixture-out.txt)` | T[src/main/fixture.ts, fixture-out.txt] U[] C[0] | T[src/main/fixture.ts, fixture-out.txt] U[] C[0] | same
unquoted-assignment.mv.other | `FIXTURE=$(mv docs/fixture.md fixture-out.txt)` | T[docs/fixture.md, fixture-out.txt] U[] C[0] | T[docs/fixture.md, fixture-out.txt] U[] C[0] | same
unquoted-assignment.tee.governed | `FIXTURE=$(tee -a src/main/fixture.ts)` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
unquoted-assignment.tee.other | `FIXTURE=$(tee -a docs/fixture.md)` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
unquoted-assignment.sed.governed | `FIXTURE=$(sed -i s/fixture-a/fixture-b/ src/main/fixture.ts)` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
unquoted-assignment.sed.other | `FIXTURE=$(sed -i s/fixture-a/fixture-b/ docs/fixture.md)` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
unquoted-assignment.touch.governed | `FIXTURE=$(touch src/main/fixture.ts)` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
unquoted-assignment.touch.other | `FIXTURE=$(touch docs/fixture.md)` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
unquoted-assignment.mkdir.governed | `FIXTURE=$(mkdir -p src/main/fixture.ts)` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
unquoted-assignment.mkdir.other | `FIXTURE=$(mkdir -p docs/fixture.md)` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
unquoted-assignment.rm.governed | `FIXTURE=$(rm -f src/main/fixture.ts)` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
unquoted-assignment.rm.other | `FIXTURE=$(rm -f docs/fixture.md)` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
unquoted-assignment.read-cat.governed | `FIXTURE=$(cat src/main/fixture.ts)` | T[] U[] C[0] | T[] U[] C[0] | same
unquoted-assignment.read-cat.other | `FIXTURE=$(cat docs/fixture.md)` | T[] U[] C[0] | T[] U[] C[0] | same
unquoted-assignment.read-grep.governed | `FIXTURE=$(grep -n fixture src/main/fixture.ts)` | T[] U[] C[0] | T[] U[] C[0] | same
unquoted-assignment.read-grep.other | `FIXTURE=$(grep -n fixture docs/fixture.md)` | T[] U[] C[0] | T[] U[] C[0] | same
unquoted-assignment.read-ls.governed | `FIXTURE=$(ls src/main/fixture.ts)` | T[] U[] C[0] | T[] U[] C[0] | same
unquoted-assignment.read-ls.other | `FIXTURE=$(ls docs/fixture.md)` | T[] U[] C[0] | T[] U[] C[0] | same
unquoted-assignment.read-sed.governed | `FIXTURE=$(sed s/fixture-a/fixture-b/ src/main/fixture.ts)` | T[] U[] C[0] | T[] U[] C[0] | same
unquoted-assignment.read-sed.other | `FIXTURE=$(sed s/fixture-a/fixture-b/ docs/fixture.md)` | T[] U[] C[0] | T[] U[] C[0] | same
unquoted-assignment.read-test.governed | `FIXTURE=$(test -f src/main/fixture.ts)` | T[] U[] C[0] | T[] U[] C[0] | same
unquoted-assignment.read-test.other | `FIXTURE=$(test -f docs/fixture.md)` | T[] U[] C[0] | T[] U[] C[0] | same
unquoted-assignment.read-echo.governed | `FIXTURE=$(echo src/main/fixture.ts)` | T[] U[] C[0] | T[] U[] C[0] | same
unquoted-assignment.read-echo.other | `FIXTURE=$(echo docs/fixture.md)` | T[] U[] C[0] | T[] U[] C[0] | same
unquoted-assignment.read-revision.governed | `FIXTURE=$(git rev-parse HEAD)` | T[] U[] C[0] | T[] U[] C[0] | same
unquoted-assignment.read-revision.other | `FIXTURE=$(git rev-parse HEAD)` | T[] U[] C[0] | T[] U[] C[0] | same
unquoted-assignment.read-date.governed | `FIXTURE=$(date)` | T[] U[] C[0] | T[] U[] C[0] | same
unquoted-assignment.read-date.other | `FIXTURE=$(date)` | T[] U[] C[0] | T[] U[] C[0] | same
unquoted-argument.write-redirection.governed | `echo $(echo fixture > src/main/fixture.ts)` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
unquoted-argument.write-redirection.other | `echo $(echo fixture > docs/fixture.md)` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
unquoted-argument.append-redirection.governed | `echo $(echo fixture >> src/main/fixture.ts)` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
unquoted-argument.append-redirection.other | `echo $(echo fixture >> docs/fixture.md)` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
unquoted-argument.cp.governed | `echo $(cp fixture-in.txt src/main/fixture.ts)` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
unquoted-argument.cp.other | `echo $(cp fixture-in.txt docs/fixture.md)` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
unquoted-argument.mv.governed | `echo $(mv src/main/fixture.ts fixture-out.txt)` | T[src/main/fixture.ts, fixture-out.txt] U[] C[0] | T[src/main/fixture.ts, fixture-out.txt] U[] C[0] | same
unquoted-argument.mv.other | `echo $(mv docs/fixture.md fixture-out.txt)` | T[docs/fixture.md, fixture-out.txt] U[] C[0] | T[docs/fixture.md, fixture-out.txt] U[] C[0] | same
unquoted-argument.tee.governed | `echo $(tee -a src/main/fixture.ts)` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
unquoted-argument.tee.other | `echo $(tee -a docs/fixture.md)` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
unquoted-argument.sed.governed | `echo $(sed -i s/fixture-a/fixture-b/ src/main/fixture.ts)` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
unquoted-argument.sed.other | `echo $(sed -i s/fixture-a/fixture-b/ docs/fixture.md)` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
unquoted-argument.touch.governed | `echo $(touch src/main/fixture.ts)` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
unquoted-argument.touch.other | `echo $(touch docs/fixture.md)` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
unquoted-argument.mkdir.governed | `echo $(mkdir -p src/main/fixture.ts)` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
unquoted-argument.mkdir.other | `echo $(mkdir -p docs/fixture.md)` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
unquoted-argument.rm.governed | `echo $(rm -f src/main/fixture.ts)` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
unquoted-argument.rm.other | `echo $(rm -f docs/fixture.md)` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
unquoted-argument.read-cat.governed | `echo $(cat src/main/fixture.ts)` | T[] U[] C[0] | T[] U[] C[0] | same
unquoted-argument.read-cat.other | `echo $(cat docs/fixture.md)` | T[] U[] C[0] | T[] U[] C[0] | same
unquoted-argument.read-grep.governed | `echo $(grep -n fixture src/main/fixture.ts)` | T[] U[] C[0] | T[] U[] C[0] | same
unquoted-argument.read-grep.other | `echo $(grep -n fixture docs/fixture.md)` | T[] U[] C[0] | T[] U[] C[0] | same
unquoted-argument.read-ls.governed | `echo $(ls src/main/fixture.ts)` | T[] U[] C[0] | T[] U[] C[0] | same
unquoted-argument.read-ls.other | `echo $(ls docs/fixture.md)` | T[] U[] C[0] | T[] U[] C[0] | same
unquoted-argument.read-sed.governed | `echo $(sed s/fixture-a/fixture-b/ src/main/fixture.ts)` | T[] U[] C[0] | T[] U[] C[0] | same
unquoted-argument.read-sed.other | `echo $(sed s/fixture-a/fixture-b/ docs/fixture.md)` | T[] U[] C[0] | T[] U[] C[0] | same
unquoted-argument.read-test.governed | `echo $(test -f src/main/fixture.ts)` | T[] U[] C[0] | T[] U[] C[0] | same
unquoted-argument.read-test.other | `echo $(test -f docs/fixture.md)` | T[] U[] C[0] | T[] U[] C[0] | same
unquoted-argument.read-echo.governed | `echo $(echo src/main/fixture.ts)` | T[] U[] C[0] | T[] U[] C[0] | same
unquoted-argument.read-echo.other | `echo $(echo docs/fixture.md)` | T[] U[] C[0] | T[] U[] C[0] | same
unquoted-argument.read-revision.governed | `echo $(git rev-parse HEAD)` | T[] U[] C[0] | T[] U[] C[0] | same
unquoted-argument.read-revision.other | `echo $(git rev-parse HEAD)` | T[] U[] C[0] | T[] U[] C[0] | same
unquoted-argument.read-date.governed | `echo $(date)` | T[] U[] C[0] | T[] U[] C[0] | same
unquoted-argument.read-date.other | `echo $(date)` | T[] U[] C[0] | T[] U[] C[0] | same
process-input.write-redirection.governed | `cat <(echo fixture > src/main/fixture.ts)` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
process-input.write-redirection.other | `cat <(echo fixture > docs/fixture.md)` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
process-input.append-redirection.governed | `cat <(echo fixture >> src/main/fixture.ts)` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
process-input.append-redirection.other | `cat <(echo fixture >> docs/fixture.md)` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
process-input.cp.governed | `cat <(cp fixture-in.txt src/main/fixture.ts)` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
process-input.cp.other | `cat <(cp fixture-in.txt docs/fixture.md)` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
process-input.mv.governed | `cat <(mv src/main/fixture.ts fixture-out.txt)` | T[src/main/fixture.ts, fixture-out.txt] U[] C[0] | T[src/main/fixture.ts, fixture-out.txt] U[] C[0] | same
process-input.mv.other | `cat <(mv docs/fixture.md fixture-out.txt)` | T[docs/fixture.md, fixture-out.txt] U[] C[0] | T[docs/fixture.md, fixture-out.txt] U[] C[0] | same
process-input.tee.governed | `cat <(tee -a src/main/fixture.ts)` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
process-input.tee.other | `cat <(tee -a docs/fixture.md)` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
process-input.sed.governed | `cat <(sed -i s/fixture-a/fixture-b/ src/main/fixture.ts)` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
process-input.sed.other | `cat <(sed -i s/fixture-a/fixture-b/ docs/fixture.md)` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
process-input.touch.governed | `cat <(touch src/main/fixture.ts)` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
process-input.touch.other | `cat <(touch docs/fixture.md)` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
process-input.mkdir.governed | `cat <(mkdir -p src/main/fixture.ts)` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
process-input.mkdir.other | `cat <(mkdir -p docs/fixture.md)` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
process-input.rm.governed | `cat <(rm -f src/main/fixture.ts)` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
process-input.rm.other | `cat <(rm -f docs/fixture.md)` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
process-input.read-cat.governed | `cat <(cat src/main/fixture.ts)` | T[] U[] C[0] | T[] U[] C[0] | same
process-input.read-cat.other | `cat <(cat docs/fixture.md)` | T[] U[] C[0] | T[] U[] C[0] | same
process-input.read-grep.governed | `cat <(grep -n fixture src/main/fixture.ts)` | T[] U[] C[0] | T[] U[] C[0] | same
process-input.read-grep.other | `cat <(grep -n fixture docs/fixture.md)` | T[] U[] C[0] | T[] U[] C[0] | same
process-input.read-ls.governed | `cat <(ls src/main/fixture.ts)` | T[] U[] C[0] | T[] U[] C[0] | same
process-input.read-ls.other | `cat <(ls docs/fixture.md)` | T[] U[] C[0] | T[] U[] C[0] | same
process-input.read-sed.governed | `cat <(sed s/fixture-a/fixture-b/ src/main/fixture.ts)` | T[] U[] C[0] | T[] U[] C[0] | same
process-input.read-sed.other | `cat <(sed s/fixture-a/fixture-b/ docs/fixture.md)` | T[] U[] C[0] | T[] U[] C[0] | same
process-input.read-test.governed | `cat <(test -f src/main/fixture.ts)` | T[] U[] C[0] | T[] U[] C[0] | same
process-input.read-test.other | `cat <(test -f docs/fixture.md)` | T[] U[] C[0] | T[] U[] C[0] | same
process-input.read-echo.governed | `cat <(echo src/main/fixture.ts)` | T[] U[] C[0] | T[] U[] C[0] | same
process-input.read-echo.other | `cat <(echo docs/fixture.md)` | T[] U[] C[0] | T[] U[] C[0] | same
process-input.read-revision.governed | `cat <(git rev-parse HEAD)` | T[] U[] C[0] | T[] U[] C[0] | same
process-input.read-revision.other | `cat <(git rev-parse HEAD)` | T[] U[] C[0] | T[] U[] C[0] | same
process-input.read-date.governed | `cat <(date)` | T[] U[] C[0] | T[] U[] C[0] | same
process-input.read-date.other | `cat <(date)` | T[] U[] C[0] | T[] U[] C[0] | same
process-output.write-redirection.governed | `cat >(echo fixture > src/main/fixture.ts)` | T[src/main/fixture.ts] U[redirection/substitution] C[0] | T[src/main/fixture.ts] U[redirection/substitution] C[0] | same
process-output.write-redirection.other | `cat >(echo fixture > docs/fixture.md)` | T[docs/fixture.md] U[redirection/substitution] C[0] | T[docs/fixture.md] U[redirection/substitution] C[0] | same
process-output.append-redirection.governed | `cat >(echo fixture >> src/main/fixture.ts)` | T[src/main/fixture.ts] U[redirection/substitution] C[0] | T[src/main/fixture.ts] U[redirection/substitution] C[0] | same
process-output.append-redirection.other | `cat >(echo fixture >> docs/fixture.md)` | T[docs/fixture.md] U[redirection/substitution] C[0] | T[docs/fixture.md] U[redirection/substitution] C[0] | same
process-output.cp.governed | `cat >(cp fixture-in.txt src/main/fixture.ts)` | T[src/main/fixture.ts] U[redirection/substitution] C[0] | T[src/main/fixture.ts] U[redirection/substitution] C[0] | same
process-output.cp.other | `cat >(cp fixture-in.txt docs/fixture.md)` | T[docs/fixture.md] U[redirection/substitution] C[0] | T[docs/fixture.md] U[redirection/substitution] C[0] | same
process-output.mv.governed | `cat >(mv src/main/fixture.ts fixture-out.txt)` | T[src/main/fixture.ts, fixture-out.txt] U[redirection/substitution] C[0] | T[src/main/fixture.ts, fixture-out.txt] U[redirection/substitution] C[0] | same
process-output.mv.other | `cat >(mv docs/fixture.md fixture-out.txt)` | T[docs/fixture.md, fixture-out.txt] U[redirection/substitution] C[0] | T[docs/fixture.md, fixture-out.txt] U[redirection/substitution] C[0] | same
process-output.tee.governed | `cat >(tee -a src/main/fixture.ts)` | T[src/main/fixture.ts] U[redirection/substitution] C[0] | T[src/main/fixture.ts] U[redirection/substitution] C[0] | same
process-output.tee.other | `cat >(tee -a docs/fixture.md)` | T[docs/fixture.md] U[redirection/substitution] C[0] | T[docs/fixture.md] U[redirection/substitution] C[0] | same
process-output.sed.governed | `cat >(sed -i s/fixture-a/fixture-b/ src/main/fixture.ts)` | T[src/main/fixture.ts] U[redirection/substitution] C[0] | T[src/main/fixture.ts] U[redirection/substitution] C[0] | same
process-output.sed.other | `cat >(sed -i s/fixture-a/fixture-b/ docs/fixture.md)` | T[docs/fixture.md] U[redirection/substitution] C[0] | T[docs/fixture.md] U[redirection/substitution] C[0] | same
process-output.touch.governed | `cat >(touch src/main/fixture.ts)` | T[src/main/fixture.ts] U[redirection/substitution] C[0] | T[src/main/fixture.ts] U[redirection/substitution] C[0] | same
process-output.touch.other | `cat >(touch docs/fixture.md)` | T[docs/fixture.md] U[redirection/substitution] C[0] | T[docs/fixture.md] U[redirection/substitution] C[0] | same
process-output.mkdir.governed | `cat >(mkdir -p src/main/fixture.ts)` | T[src/main/fixture.ts] U[redirection/substitution] C[0] | T[src/main/fixture.ts] U[redirection/substitution] C[0] | same
process-output.mkdir.other | `cat >(mkdir -p docs/fixture.md)` | T[docs/fixture.md] U[redirection/substitution] C[0] | T[docs/fixture.md] U[redirection/substitution] C[0] | same
process-output.rm.governed | `cat >(rm -f src/main/fixture.ts)` | T[src/main/fixture.ts] U[redirection/substitution] C[0] | T[src/main/fixture.ts] U[redirection/substitution] C[0] | same
process-output.rm.other | `cat >(rm -f docs/fixture.md)` | T[docs/fixture.md] U[redirection/substitution] C[0] | T[docs/fixture.md] U[redirection/substitution] C[0] | same
process-output.read-cat.governed | `cat >(cat src/main/fixture.ts)` | T[] U[redirection/substitution] C[0] | T[] U[redirection/substitution] C[0] | same
process-output.read-cat.other | `cat >(cat docs/fixture.md)` | T[] U[redirection/substitution] C[0] | T[] U[redirection/substitution] C[0] | same
process-output.read-grep.governed | `cat >(grep -n fixture src/main/fixture.ts)` | T[] U[redirection/substitution] C[0] | T[] U[redirection/substitution] C[0] | same
process-output.read-grep.other | `cat >(grep -n fixture docs/fixture.md)` | T[] U[redirection/substitution] C[0] | T[] U[redirection/substitution] C[0] | same
process-output.read-ls.governed | `cat >(ls src/main/fixture.ts)` | T[] U[redirection/substitution] C[0] | T[] U[redirection/substitution] C[0] | same
process-output.read-ls.other | `cat >(ls docs/fixture.md)` | T[] U[redirection/substitution] C[0] | T[] U[redirection/substitution] C[0] | same
process-output.read-sed.governed | `cat >(sed s/fixture-a/fixture-b/ src/main/fixture.ts)` | T[] U[redirection/substitution] C[0] | T[] U[redirection/substitution] C[0] | same
process-output.read-sed.other | `cat >(sed s/fixture-a/fixture-b/ docs/fixture.md)` | T[] U[redirection/substitution] C[0] | T[] U[redirection/substitution] C[0] | same
process-output.read-test.governed | `cat >(test -f src/main/fixture.ts)` | T[] U[redirection/substitution] C[0] | T[] U[redirection/substitution] C[0] | same
process-output.read-test.other | `cat >(test -f docs/fixture.md)` | T[] U[redirection/substitution] C[0] | T[] U[redirection/substitution] C[0] | same
process-output.read-echo.governed | `cat >(echo src/main/fixture.ts)` | T[] U[redirection/substitution] C[0] | T[] U[redirection/substitution] C[0] | same
process-output.read-echo.other | `cat >(echo docs/fixture.md)` | T[] U[redirection/substitution] C[0] | T[] U[redirection/substitution] C[0] | same
process-output.read-revision.governed | `cat >(git rev-parse HEAD)` | T[] U[redirection/substitution] C[0] | T[] U[redirection/substitution] C[0] | same
process-output.read-revision.other | `cat >(git rev-parse HEAD)` | T[] U[redirection/substitution] C[0] | T[] U[redirection/substitution] C[0] | same
process-output.read-date.governed | `cat >(date)` | T[] U[redirection/substitution] C[0] | T[] U[redirection/substitution] C[0] | same
process-output.read-date.other | `cat >(date)` | T[] U[redirection/substitution] C[0] | T[] U[redirection/substitution] C[0] | same
unquoted-nested.write-redirection.governed | `echo $(echo $(echo fixture > src/main/fixture.ts))` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
unquoted-nested.write-redirection.other | `echo $(echo $(echo fixture > docs/fixture.md))` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
unquoted-nested.append-redirection.governed | `echo $(echo $(echo fixture >> src/main/fixture.ts))` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
unquoted-nested.append-redirection.other | `echo $(echo $(echo fixture >> docs/fixture.md))` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
unquoted-nested.cp.governed | `echo $(echo $(cp fixture-in.txt src/main/fixture.ts))` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
unquoted-nested.cp.other | `echo $(echo $(cp fixture-in.txt docs/fixture.md))` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
unquoted-nested.mv.governed | `echo $(echo $(mv src/main/fixture.ts fixture-out.txt))` | T[src/main/fixture.ts, fixture-out.txt] U[] C[0] | T[src/main/fixture.ts, fixture-out.txt] U[] C[0] | same
unquoted-nested.mv.other | `echo $(echo $(mv docs/fixture.md fixture-out.txt))` | T[docs/fixture.md, fixture-out.txt] U[] C[0] | T[docs/fixture.md, fixture-out.txt] U[] C[0] | same
unquoted-nested.tee.governed | `echo $(echo $(tee -a src/main/fixture.ts))` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
unquoted-nested.tee.other | `echo $(echo $(tee -a docs/fixture.md))` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
unquoted-nested.sed.governed | `echo $(echo $(sed -i s/fixture-a/fixture-b/ src/main/fixture.ts))` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
unquoted-nested.sed.other | `echo $(echo $(sed -i s/fixture-a/fixture-b/ docs/fixture.md))` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
unquoted-nested.touch.governed | `echo $(echo $(touch src/main/fixture.ts))` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
unquoted-nested.touch.other | `echo $(echo $(touch docs/fixture.md))` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
unquoted-nested.mkdir.governed | `echo $(echo $(mkdir -p src/main/fixture.ts))` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
unquoted-nested.mkdir.other | `echo $(echo $(mkdir -p docs/fixture.md))` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
unquoted-nested.rm.governed | `echo $(echo $(rm -f src/main/fixture.ts))` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
unquoted-nested.rm.other | `echo $(echo $(rm -f docs/fixture.md))` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
unquoted-nested.read-cat.governed | `echo $(echo $(cat src/main/fixture.ts))` | T[] U[] C[0] | T[] U[] C[0] | same
unquoted-nested.read-cat.other | `echo $(echo $(cat docs/fixture.md))` | T[] U[] C[0] | T[] U[] C[0] | same
unquoted-nested.read-grep.governed | `echo $(echo $(grep -n fixture src/main/fixture.ts))` | T[] U[] C[0] | T[] U[] C[0] | same
unquoted-nested.read-grep.other | `echo $(echo $(grep -n fixture docs/fixture.md))` | T[] U[] C[0] | T[] U[] C[0] | same
unquoted-nested.read-ls.governed | `echo $(echo $(ls src/main/fixture.ts))` | T[] U[] C[0] | T[] U[] C[0] | same
unquoted-nested.read-ls.other | `echo $(echo $(ls docs/fixture.md))` | T[] U[] C[0] | T[] U[] C[0] | same
unquoted-nested.read-sed.governed | `echo $(echo $(sed s/fixture-a/fixture-b/ src/main/fixture.ts))` | T[] U[] C[0] | T[] U[] C[0] | same
unquoted-nested.read-sed.other | `echo $(echo $(sed s/fixture-a/fixture-b/ docs/fixture.md))` | T[] U[] C[0] | T[] U[] C[0] | same
unquoted-nested.read-test.governed | `echo $(echo $(test -f src/main/fixture.ts))` | T[] U[] C[0] | T[] U[] C[0] | same
unquoted-nested.read-test.other | `echo $(echo $(test -f docs/fixture.md))` | T[] U[] C[0] | T[] U[] C[0] | same
unquoted-nested.read-echo.governed | `echo $(echo $(echo src/main/fixture.ts))` | T[] U[] C[0] | T[] U[] C[0] | same
unquoted-nested.read-echo.other | `echo $(echo $(echo docs/fixture.md))` | T[] U[] C[0] | T[] U[] C[0] | same
unquoted-nested.read-revision.governed | `echo $(echo $(git rev-parse HEAD))` | T[] U[] C[0] | T[] U[] C[0] | same
unquoted-nested.read-revision.other | `echo $(echo $(git rev-parse HEAD))` | T[] U[] C[0] | T[] U[] C[0] | same
unquoted-nested.read-date.governed | `echo $(echo $(date))` | T[] U[] C[0] | T[] U[] C[0] | same
unquoted-nested.read-date.other | `echo $(echo $(date))` | T[] U[] C[0] | T[] U[] C[0] | same
unquoted-redirection-operand.write-redirection.governed | `echo fixture > $(echo fixture > src/main/fixture.ts)` | T[src/main/fixture.ts] U[redirection/substitution] C[0] | T[src/main/fixture.ts] U[redirection/substitution] C[0] | same
unquoted-redirection-operand.write-redirection.other | `echo fixture > $(echo fixture > docs/fixture.md)` | T[docs/fixture.md] U[redirection/substitution] C[0] | T[docs/fixture.md] U[redirection/substitution] C[0] | same
unquoted-redirection-operand.append-redirection.governed | `echo fixture > $(echo fixture >> src/main/fixture.ts)` | T[src/main/fixture.ts] U[redirection/substitution] C[0] | T[src/main/fixture.ts] U[redirection/substitution] C[0] | same
unquoted-redirection-operand.append-redirection.other | `echo fixture > $(echo fixture >> docs/fixture.md)` | T[docs/fixture.md] U[redirection/substitution] C[0] | T[docs/fixture.md] U[redirection/substitution] C[0] | same
unquoted-redirection-operand.cp.governed | `echo fixture > $(cp fixture-in.txt src/main/fixture.ts)` | T[src/main/fixture.ts] U[redirection/substitution] C[0] | T[src/main/fixture.ts] U[redirection/substitution] C[0] | same
unquoted-redirection-operand.cp.other | `echo fixture > $(cp fixture-in.txt docs/fixture.md)` | T[docs/fixture.md] U[redirection/substitution] C[0] | T[docs/fixture.md] U[redirection/substitution] C[0] | same
unquoted-redirection-operand.mv.governed | `echo fixture > $(mv src/main/fixture.ts fixture-out.txt)` | T[src/main/fixture.ts, fixture-out.txt] U[redirection/substitution] C[0] | T[src/main/fixture.ts, fixture-out.txt] U[redirection/substitution] C[0] | same
unquoted-redirection-operand.mv.other | `echo fixture > $(mv docs/fixture.md fixture-out.txt)` | T[docs/fixture.md, fixture-out.txt] U[redirection/substitution] C[0] | T[docs/fixture.md, fixture-out.txt] U[redirection/substitution] C[0] | same
unquoted-redirection-operand.tee.governed | `echo fixture > $(tee -a src/main/fixture.ts)` | T[src/main/fixture.ts] U[redirection/substitution] C[0] | T[src/main/fixture.ts] U[redirection/substitution] C[0] | same
unquoted-redirection-operand.tee.other | `echo fixture > $(tee -a docs/fixture.md)` | T[docs/fixture.md] U[redirection/substitution] C[0] | T[docs/fixture.md] U[redirection/substitution] C[0] | same
unquoted-redirection-operand.sed.governed | `echo fixture > $(sed -i s/fixture-a/fixture-b/ src/main/fixture.ts)` | T[src/main/fixture.ts] U[redirection/substitution] C[0] | T[src/main/fixture.ts] U[redirection/substitution] C[0] | same
unquoted-redirection-operand.sed.other | `echo fixture > $(sed -i s/fixture-a/fixture-b/ docs/fixture.md)` | T[docs/fixture.md] U[redirection/substitution] C[0] | T[docs/fixture.md] U[redirection/substitution] C[0] | same
unquoted-redirection-operand.touch.governed | `echo fixture > $(touch src/main/fixture.ts)` | T[src/main/fixture.ts] U[redirection/substitution] C[0] | T[src/main/fixture.ts] U[redirection/substitution] C[0] | same
unquoted-redirection-operand.touch.other | `echo fixture > $(touch docs/fixture.md)` | T[docs/fixture.md] U[redirection/substitution] C[0] | T[docs/fixture.md] U[redirection/substitution] C[0] | same
unquoted-redirection-operand.mkdir.governed | `echo fixture > $(mkdir -p src/main/fixture.ts)` | T[src/main/fixture.ts] U[redirection/substitution] C[0] | T[src/main/fixture.ts] U[redirection/substitution] C[0] | same
unquoted-redirection-operand.mkdir.other | `echo fixture > $(mkdir -p docs/fixture.md)` | T[docs/fixture.md] U[redirection/substitution] C[0] | T[docs/fixture.md] U[redirection/substitution] C[0] | same
unquoted-redirection-operand.rm.governed | `echo fixture > $(rm -f src/main/fixture.ts)` | T[src/main/fixture.ts] U[redirection/substitution] C[0] | T[src/main/fixture.ts] U[redirection/substitution] C[0] | same
unquoted-redirection-operand.rm.other | `echo fixture > $(rm -f docs/fixture.md)` | T[docs/fixture.md] U[redirection/substitution] C[0] | T[docs/fixture.md] U[redirection/substitution] C[0] | same
unquoted-redirection-operand.read-cat.governed | `echo fixture > $(cat src/main/fixture.ts)` | T[] U[redirection/substitution] C[0] | T[] U[redirection/substitution] C[0] | same
unquoted-redirection-operand.read-cat.other | `echo fixture > $(cat docs/fixture.md)` | T[] U[redirection/substitution] C[0] | T[] U[redirection/substitution] C[0] | same
unquoted-redirection-operand.read-grep.governed | `echo fixture > $(grep -n fixture src/main/fixture.ts)` | T[] U[redirection/substitution] C[0] | T[] U[redirection/substitution] C[0] | same
unquoted-redirection-operand.read-grep.other | `echo fixture > $(grep -n fixture docs/fixture.md)` | T[] U[redirection/substitution] C[0] | T[] U[redirection/substitution] C[0] | same
unquoted-redirection-operand.read-ls.governed | `echo fixture > $(ls src/main/fixture.ts)` | T[] U[redirection/substitution] C[0] | T[] U[redirection/substitution] C[0] | same
unquoted-redirection-operand.read-ls.other | `echo fixture > $(ls docs/fixture.md)` | T[] U[redirection/substitution] C[0] | T[] U[redirection/substitution] C[0] | same
unquoted-redirection-operand.read-sed.governed | `echo fixture > $(sed s/fixture-a/fixture-b/ src/main/fixture.ts)` | T[] U[redirection/substitution] C[0] | T[] U[redirection/substitution] C[0] | same
unquoted-redirection-operand.read-sed.other | `echo fixture > $(sed s/fixture-a/fixture-b/ docs/fixture.md)` | T[] U[redirection/substitution] C[0] | T[] U[redirection/substitution] C[0] | same
unquoted-redirection-operand.read-test.governed | `echo fixture > $(test -f src/main/fixture.ts)` | T[] U[redirection/substitution] C[0] | T[] U[redirection/substitution] C[0] | same
unquoted-redirection-operand.read-test.other | `echo fixture > $(test -f docs/fixture.md)` | T[] U[redirection/substitution] C[0] | T[] U[redirection/substitution] C[0] | same
unquoted-redirection-operand.read-echo.governed | `echo fixture > $(echo src/main/fixture.ts)` | T[] U[redirection/substitution] C[0] | T[] U[redirection/substitution] C[0] | same
unquoted-redirection-operand.read-echo.other | `echo fixture > $(echo docs/fixture.md)` | T[] U[redirection/substitution] C[0] | T[] U[redirection/substitution] C[0] | same
unquoted-redirection-operand.read-revision.governed | `echo fixture > $(git rev-parse HEAD)` | T[] U[redirection/substitution] C[0] | T[] U[redirection/substitution] C[0] | same
unquoted-redirection-operand.read-revision.other | `echo fixture > $(git rev-parse HEAD)` | T[] U[redirection/substitution] C[0] | T[] U[redirection/substitution] C[0] | same
unquoted-redirection-operand.read-date.governed | `echo fixture > $(date)` | T[] U[redirection/substitution] C[0] | T[] U[redirection/substitution] C[0] | same
unquoted-redirection-operand.read-date.other | `echo fixture > $(date)` | T[] U[redirection/substitution] C[0] | T[] U[redirection/substitution] C[0] | same
backtick-argument.write-redirection.governed | `echo `echo fixture > src/main/fixture.ts`` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
backtick-argument.write-redirection.other | `echo `echo fixture > docs/fixture.md`` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
backtick-argument.append-redirection.governed | `echo `echo fixture >> src/main/fixture.ts`` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
backtick-argument.append-redirection.other | `echo `echo fixture >> docs/fixture.md`` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
backtick-argument.cp.governed | `echo `cp fixture-in.txt src/main/fixture.ts`` | T[] U[at least one cp] C[0] | T[] U[cp/substitution, cp/substitution] C[0] | same
backtick-argument.cp.other | `echo `cp fixture-in.txt docs/fixture.md`` | T[] U[at least one cp] C[0] | T[] U[cp/substitution, cp/substitution] C[0] | same
backtick-argument.mv.governed | `echo `mv src/main/fixture.ts fixture-out.txt`` | T[] U[at least one mv] C[0] | T[] U[mv/substitution, mv/substitution, mv/substitution] C[0] | same
backtick-argument.mv.other | `echo `mv docs/fixture.md fixture-out.txt`` | T[] U[at least one mv] C[0] | T[] U[mv/substitution, mv/substitution, mv/substitution] C[0] | same
backtick-argument.tee.governed | `echo `tee -a src/main/fixture.ts`` | T[] U[at least one tee] C[0] | T[] U[tee/substitution, tee/substitution] C[0] | same
backtick-argument.tee.other | `echo `tee -a docs/fixture.md`` | T[] U[at least one tee] C[0] | T[] U[tee/substitution, tee/substitution] C[0] | same
backtick-argument.sed.governed | `echo `sed -i s/fixture-a/fixture-b/ src/main/fixture.ts`` | T[] U[at least one sed] C[0] | T[] U[sed/substitution, sed/substitution] C[0] | same
backtick-argument.sed.other | `echo `sed -i s/fixture-a/fixture-b/ docs/fixture.md`` | T[] U[at least one sed] C[0] | T[] U[sed/substitution, sed/substitution] C[0] | same
backtick-argument.touch.governed | `echo `touch src/main/fixture.ts`` | T[] U[at least one touch] C[0] | T[] U[touch/substitution, touch/substitution] C[0] | same
backtick-argument.touch.other | `echo `touch docs/fixture.md`` | T[] U[at least one touch] C[0] | T[] U[touch/substitution, touch/substitution] C[0] | same
backtick-argument.mkdir.governed | `echo `mkdir -p src/main/fixture.ts`` | T[] U[at least one mkdir] C[0] | T[] U[mkdir/substitution, mkdir/substitution] C[0] | same
backtick-argument.mkdir.other | `echo `mkdir -p docs/fixture.md`` | T[] U[at least one mkdir] C[0] | T[] U[mkdir/substitution, mkdir/substitution] C[0] | same
backtick-argument.rm.governed | `echo `rm -f src/main/fixture.ts`` | T[] U[at least one rm] C[0] | T[] U[rm/substitution, rm/substitution] C[0] | same
backtick-argument.rm.other | `echo `rm -f docs/fixture.md`` | T[] U[at least one rm] C[0] | T[] U[rm/substitution, rm/substitution] C[0] | same
backtick-argument.read-cat.governed | `echo `cat src/main/fixture.ts`` | T[] U[] C[0] | T[] U[] C[0] | same
backtick-argument.read-cat.other | `echo `cat docs/fixture.md`` | T[] U[] C[0] | T[] U[] C[0] | same
backtick-argument.read-grep.governed | `echo `grep -n fixture src/main/fixture.ts`` | T[] U[] C[0] | T[] U[] C[0] | same
backtick-argument.read-grep.other | `echo `grep -n fixture docs/fixture.md`` | T[] U[] C[0] | T[] U[] C[0] | same
backtick-argument.read-ls.governed | `echo `ls src/main/fixture.ts`` | T[] U[] C[0] | T[] U[] C[0] | same
backtick-argument.read-ls.other | `echo `ls docs/fixture.md`` | T[] U[] C[0] | T[] U[] C[0] | same
backtick-argument.read-sed.governed | `echo `sed s/fixture-a/fixture-b/ src/main/fixture.ts`` | T[] U[] C[0] | T[] U[] C[0] | same
backtick-argument.read-sed.other | `echo `sed s/fixture-a/fixture-b/ docs/fixture.md`` | T[] U[] C[0] | T[] U[] C[0] | same
backtick-argument.read-test.governed | `echo `test -f src/main/fixture.ts`` | T[] U[] C[0] | T[] U[] C[0] | same
backtick-argument.read-test.other | `echo `test -f docs/fixture.md`` | T[] U[] C[0] | T[] U[] C[0] | same
backtick-argument.read-echo.governed | `echo `echo src/main/fixture.ts`` | T[] U[] C[0] | T[] U[] C[0] | same
backtick-argument.read-echo.other | `echo `echo docs/fixture.md`` | T[] U[] C[0] | T[] U[] C[0] | same
backtick-argument.read-revision.governed | `echo `git rev-parse HEAD`` | T[] U[] C[0] | T[] U[] C[0] | same
backtick-argument.read-revision.other | `echo `git rev-parse HEAD`` | T[] U[] C[0] | T[] U[] C[0] | same
backtick-argument.read-date.governed | `echo `date`` | T[] U[] C[0] | T[] U[] C[0] | same
backtick-argument.read-date.other | `echo `date`` | T[] U[] C[0] | T[] U[] C[0] | same
backtick-assignment.write-redirection.governed | `FIXTURE=`echo fixture > src/main/fixture.ts`` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
backtick-assignment.write-redirection.other | `FIXTURE=`echo fixture > docs/fixture.md`` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
backtick-assignment.append-redirection.governed | `FIXTURE=`echo fixture >> src/main/fixture.ts`` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
backtick-assignment.append-redirection.other | `FIXTURE=`echo fixture >> docs/fixture.md`` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
backtick-assignment.cp.governed | `FIXTURE=`cp fixture-in.txt src/main/fixture.ts`` | T[] U[at least one cp] C[0] | T[] U[cp/substitution, cp/substitution] C[0] | same
backtick-assignment.cp.other | `FIXTURE=`cp fixture-in.txt docs/fixture.md`` | T[] U[at least one cp] C[0] | T[] U[cp/substitution, cp/substitution] C[0] | same
backtick-assignment.mv.governed | `FIXTURE=`mv src/main/fixture.ts fixture-out.txt`` | T[] U[at least one mv] C[0] | T[] U[mv/substitution, mv/substitution, mv/substitution] C[0] | same
backtick-assignment.mv.other | `FIXTURE=`mv docs/fixture.md fixture-out.txt`` | T[] U[at least one mv] C[0] | T[] U[mv/substitution, mv/substitution, mv/substitution] C[0] | same
backtick-assignment.tee.governed | `FIXTURE=`tee -a src/main/fixture.ts`` | T[] U[at least one tee] C[0] | T[] U[tee/substitution, tee/substitution] C[0] | same
backtick-assignment.tee.other | `FIXTURE=`tee -a docs/fixture.md`` | T[] U[at least one tee] C[0] | T[] U[tee/substitution, tee/substitution] C[0] | same
backtick-assignment.sed.governed | `FIXTURE=`sed -i s/fixture-a/fixture-b/ src/main/fixture.ts`` | T[] U[at least one sed] C[0] | T[] U[sed/substitution, sed/substitution] C[0] | same
backtick-assignment.sed.other | `FIXTURE=`sed -i s/fixture-a/fixture-b/ docs/fixture.md`` | T[] U[at least one sed] C[0] | T[] U[sed/substitution, sed/substitution] C[0] | same
backtick-assignment.touch.governed | `FIXTURE=`touch src/main/fixture.ts`` | T[] U[at least one touch] C[0] | T[] U[touch/substitution, touch/substitution] C[0] | same
backtick-assignment.touch.other | `FIXTURE=`touch docs/fixture.md`` | T[] U[at least one touch] C[0] | T[] U[touch/substitution, touch/substitution] C[0] | same
backtick-assignment.mkdir.governed | `FIXTURE=`mkdir -p src/main/fixture.ts`` | T[] U[at least one mkdir] C[0] | T[] U[mkdir/substitution, mkdir/substitution] C[0] | same
backtick-assignment.mkdir.other | `FIXTURE=`mkdir -p docs/fixture.md`` | T[] U[at least one mkdir] C[0] | T[] U[mkdir/substitution, mkdir/substitution] C[0] | same
backtick-assignment.rm.governed | `FIXTURE=`rm -f src/main/fixture.ts`` | T[] U[at least one rm] C[0] | T[] U[rm/substitution, rm/substitution] C[0] | same
backtick-assignment.rm.other | `FIXTURE=`rm -f docs/fixture.md`` | T[] U[at least one rm] C[0] | T[] U[rm/substitution, rm/substitution] C[0] | same
backtick-assignment.read-cat.governed | `FIXTURE=`cat src/main/fixture.ts`` | T[] U[] C[0] | T[] U[] C[0] | same
backtick-assignment.read-cat.other | `FIXTURE=`cat docs/fixture.md`` | T[] U[] C[0] | T[] U[] C[0] | same
backtick-assignment.read-grep.governed | `FIXTURE=`grep -n fixture src/main/fixture.ts`` | T[] U[] C[0] | T[] U[] C[0] | same
backtick-assignment.read-grep.other | `FIXTURE=`grep -n fixture docs/fixture.md`` | T[] U[] C[0] | T[] U[] C[0] | same
backtick-assignment.read-ls.governed | `FIXTURE=`ls src/main/fixture.ts`` | T[] U[] C[0] | T[] U[] C[0] | same
backtick-assignment.read-ls.other | `FIXTURE=`ls docs/fixture.md`` | T[] U[] C[0] | T[] U[] C[0] | same
backtick-assignment.read-sed.governed | `FIXTURE=`sed s/fixture-a/fixture-b/ src/main/fixture.ts`` | T[] U[] C[0] | T[] U[] C[0] | same
backtick-assignment.read-sed.other | `FIXTURE=`sed s/fixture-a/fixture-b/ docs/fixture.md`` | T[] U[] C[0] | T[] U[] C[0] | same
backtick-assignment.read-test.governed | `FIXTURE=`test -f src/main/fixture.ts`` | T[] U[] C[0] | T[] U[] C[0] | same
backtick-assignment.read-test.other | `FIXTURE=`test -f docs/fixture.md`` | T[] U[] C[0] | T[] U[] C[0] | same
backtick-assignment.read-echo.governed | `FIXTURE=`echo src/main/fixture.ts`` | T[] U[] C[0] | T[] U[] C[0] | same
backtick-assignment.read-echo.other | `FIXTURE=`echo docs/fixture.md`` | T[] U[] C[0] | T[] U[] C[0] | same
backtick-assignment.read-revision.governed | `FIXTURE=`git rev-parse HEAD`` | T[] U[] C[0] | T[] U[] C[0] | same
backtick-assignment.read-revision.other | `FIXTURE=`git rev-parse HEAD`` | T[] U[] C[0] | T[] U[] C[0] | same
backtick-assignment.read-date.governed | `FIXTURE=`date`` | T[] U[] C[0] | T[] U[] C[0] | same
backtick-assignment.read-date.other | `FIXTURE=`date`` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-assignment.write-redirection.governed | `FIXTURE="$(echo fixture > src/main/fixture.ts)"` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
quoted-assignment.write-redirection.other | `FIXTURE="$(echo fixture > docs/fixture.md)"` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
quoted-assignment.append-redirection.governed | `FIXTURE="$(echo fixture >> src/main/fixture.ts)"` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
quoted-assignment.append-redirection.other | `FIXTURE="$(echo fixture >> docs/fixture.md)"` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
quoted-assignment.cp.governed | `FIXTURE="$(cp fixture-in.txt src/main/fixture.ts)"` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
quoted-assignment.cp.other | `FIXTURE="$(cp fixture-in.txt docs/fixture.md)"` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
quoted-assignment.mv.governed | `FIXTURE="$(mv src/main/fixture.ts fixture-out.txt)"` | T[src/main/fixture.ts, fixture-out.txt] U[] C[0] | T[src/main/fixture.ts, fixture-out.txt] U[] C[0] | same
quoted-assignment.mv.other | `FIXTURE="$(mv docs/fixture.md fixture-out.txt)"` | T[docs/fixture.md, fixture-out.txt] U[] C[0] | T[docs/fixture.md, fixture-out.txt] U[] C[0] | same
quoted-assignment.tee.governed | `FIXTURE="$(tee -a src/main/fixture.ts)"` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
quoted-assignment.tee.other | `FIXTURE="$(tee -a docs/fixture.md)"` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
quoted-assignment.sed.governed | `FIXTURE="$(sed -i s/fixture-a/fixture-b/ src/main/fixture.ts)"` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
quoted-assignment.sed.other | `FIXTURE="$(sed -i s/fixture-a/fixture-b/ docs/fixture.md)"` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
quoted-assignment.touch.governed | `FIXTURE="$(touch src/main/fixture.ts)"` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
quoted-assignment.touch.other | `FIXTURE="$(touch docs/fixture.md)"` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
quoted-assignment.mkdir.governed | `FIXTURE="$(mkdir -p src/main/fixture.ts)"` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
quoted-assignment.mkdir.other | `FIXTURE="$(mkdir -p docs/fixture.md)"` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
quoted-assignment.rm.governed | `FIXTURE="$(rm -f src/main/fixture.ts)"` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
quoted-assignment.rm.other | `FIXTURE="$(rm -f docs/fixture.md)"` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
quoted-assignment.read-cat.governed | `FIXTURE="$(cat src/main/fixture.ts)"` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-assignment.read-cat.other | `FIXTURE="$(cat docs/fixture.md)"` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-assignment.read-grep.governed | `FIXTURE="$(grep -n fixture src/main/fixture.ts)"` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-assignment.read-grep.other | `FIXTURE="$(grep -n fixture docs/fixture.md)"` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-assignment.read-ls.governed | `FIXTURE="$(ls src/main/fixture.ts)"` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-assignment.read-ls.other | `FIXTURE="$(ls docs/fixture.md)"` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-assignment.read-sed.governed | `FIXTURE="$(sed s/fixture-a/fixture-b/ src/main/fixture.ts)"` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-assignment.read-sed.other | `FIXTURE="$(sed s/fixture-a/fixture-b/ docs/fixture.md)"` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-assignment.read-test.governed | `FIXTURE="$(test -f src/main/fixture.ts)"` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-assignment.read-test.other | `FIXTURE="$(test -f docs/fixture.md)"` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-assignment.read-echo.governed | `FIXTURE="$(echo src/main/fixture.ts)"` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-assignment.read-echo.other | `FIXTURE="$(echo docs/fixture.md)"` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-assignment.read-revision.governed | `FIXTURE="$(git rev-parse HEAD)"` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-assignment.read-revision.other | `FIXTURE="$(git rev-parse HEAD)"` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-assignment.read-date.governed | `FIXTURE="$(date)"` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-assignment.read-date.other | `FIXTURE="$(date)"` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-argument.write-redirection.governed | `echo "fixture $(echo fixture > src/main/fixture.ts) text"` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
quoted-argument.write-redirection.other | `echo "fixture $(echo fixture > docs/fixture.md) text"` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
quoted-argument.append-redirection.governed | `echo "fixture $(echo fixture >> src/main/fixture.ts) text"` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
quoted-argument.append-redirection.other | `echo "fixture $(echo fixture >> docs/fixture.md) text"` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
quoted-argument.cp.governed | `echo "fixture $(cp fixture-in.txt src/main/fixture.ts) text"` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
quoted-argument.cp.other | `echo "fixture $(cp fixture-in.txt docs/fixture.md) text"` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
quoted-argument.mv.governed | `echo "fixture $(mv src/main/fixture.ts fixture-out.txt) text"` | T[src/main/fixture.ts, fixture-out.txt] U[] C[0] | T[src/main/fixture.ts, fixture-out.txt] U[] C[0] | same
quoted-argument.mv.other | `echo "fixture $(mv docs/fixture.md fixture-out.txt) text"` | T[docs/fixture.md, fixture-out.txt] U[] C[0] | T[docs/fixture.md, fixture-out.txt] U[] C[0] | same
quoted-argument.tee.governed | `echo "fixture $(tee -a src/main/fixture.ts) text"` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
quoted-argument.tee.other | `echo "fixture $(tee -a docs/fixture.md) text"` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
quoted-argument.sed.governed | `echo "fixture $(sed -i s/fixture-a/fixture-b/ src/main/fixture.ts) text"` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
quoted-argument.sed.other | `echo "fixture $(sed -i s/fixture-a/fixture-b/ docs/fixture.md) text"` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
quoted-argument.touch.governed | `echo "fixture $(touch src/main/fixture.ts) text"` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
quoted-argument.touch.other | `echo "fixture $(touch docs/fixture.md) text"` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
quoted-argument.mkdir.governed | `echo "fixture $(mkdir -p src/main/fixture.ts) text"` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
quoted-argument.mkdir.other | `echo "fixture $(mkdir -p docs/fixture.md) text"` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
quoted-argument.rm.governed | `echo "fixture $(rm -f src/main/fixture.ts) text"` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
quoted-argument.rm.other | `echo "fixture $(rm -f docs/fixture.md) text"` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
quoted-argument.read-cat.governed | `echo "fixture $(cat src/main/fixture.ts) text"` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-argument.read-cat.other | `echo "fixture $(cat docs/fixture.md) text"` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-argument.read-grep.governed | `echo "fixture $(grep -n fixture src/main/fixture.ts) text"` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-argument.read-grep.other | `echo "fixture $(grep -n fixture docs/fixture.md) text"` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-argument.read-ls.governed | `echo "fixture $(ls src/main/fixture.ts) text"` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-argument.read-ls.other | `echo "fixture $(ls docs/fixture.md) text"` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-argument.read-sed.governed | `echo "fixture $(sed s/fixture-a/fixture-b/ src/main/fixture.ts) text"` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-argument.read-sed.other | `echo "fixture $(sed s/fixture-a/fixture-b/ docs/fixture.md) text"` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-argument.read-test.governed | `echo "fixture $(test -f src/main/fixture.ts) text"` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-argument.read-test.other | `echo "fixture $(test -f docs/fixture.md) text"` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-argument.read-echo.governed | `echo "fixture $(echo src/main/fixture.ts) text"` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-argument.read-echo.other | `echo "fixture $(echo docs/fixture.md) text"` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-argument.read-revision.governed | `echo "fixture $(git rev-parse HEAD) text"` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-argument.read-revision.other | `echo "fixture $(git rev-parse HEAD) text"` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-argument.read-date.governed | `echo "fixture $(date) text"` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-argument.read-date.other | `echo "fixture $(date) text"` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-argument-before-list.write-redirection.governed | `echo "$(echo fixture > src/main/fixture.ts)" && true` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
quoted-argument-before-list.write-redirection.other | `echo "$(echo fixture > docs/fixture.md)" && true` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
quoted-argument-before-list.append-redirection.governed | `echo "$(echo fixture >> src/main/fixture.ts)" && true` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
quoted-argument-before-list.append-redirection.other | `echo "$(echo fixture >> docs/fixture.md)" && true` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
quoted-argument-before-list.cp.governed | `echo "$(cp fixture-in.txt src/main/fixture.ts)" && true` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
quoted-argument-before-list.cp.other | `echo "$(cp fixture-in.txt docs/fixture.md)" && true` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
quoted-argument-before-list.mv.governed | `echo "$(mv src/main/fixture.ts fixture-out.txt)" && true` | T[src/main/fixture.ts, fixture-out.txt] U[] C[0] | T[src/main/fixture.ts, fixture-out.txt] U[] C[0] | same
quoted-argument-before-list.mv.other | `echo "$(mv docs/fixture.md fixture-out.txt)" && true` | T[docs/fixture.md, fixture-out.txt] U[] C[0] | T[docs/fixture.md, fixture-out.txt] U[] C[0] | same
quoted-argument-before-list.tee.governed | `echo "$(tee -a src/main/fixture.ts)" && true` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
quoted-argument-before-list.tee.other | `echo "$(tee -a docs/fixture.md)" && true` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
quoted-argument-before-list.sed.governed | `echo "$(sed -i s/fixture-a/fixture-b/ src/main/fixture.ts)" && true` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
quoted-argument-before-list.sed.other | `echo "$(sed -i s/fixture-a/fixture-b/ docs/fixture.md)" && true` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
quoted-argument-before-list.touch.governed | `echo "$(touch src/main/fixture.ts)" && true` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
quoted-argument-before-list.touch.other | `echo "$(touch docs/fixture.md)" && true` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
quoted-argument-before-list.mkdir.governed | `echo "$(mkdir -p src/main/fixture.ts)" && true` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
quoted-argument-before-list.mkdir.other | `echo "$(mkdir -p docs/fixture.md)" && true` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
quoted-argument-before-list.rm.governed | `echo "$(rm -f src/main/fixture.ts)" && true` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
quoted-argument-before-list.rm.other | `echo "$(rm -f docs/fixture.md)" && true` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
quoted-argument-before-list.read-cat.governed | `echo "$(cat src/main/fixture.ts)" && true` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-argument-before-list.read-cat.other | `echo "$(cat docs/fixture.md)" && true` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-argument-before-list.read-grep.governed | `echo "$(grep -n fixture src/main/fixture.ts)" && true` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-argument-before-list.read-grep.other | `echo "$(grep -n fixture docs/fixture.md)" && true` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-argument-before-list.read-ls.governed | `echo "$(ls src/main/fixture.ts)" && true` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-argument-before-list.read-ls.other | `echo "$(ls docs/fixture.md)" && true` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-argument-before-list.read-sed.governed | `echo "$(sed s/fixture-a/fixture-b/ src/main/fixture.ts)" && true` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-argument-before-list.read-sed.other | `echo "$(sed s/fixture-a/fixture-b/ docs/fixture.md)" && true` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-argument-before-list.read-test.governed | `echo "$(test -f src/main/fixture.ts)" && true` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-argument-before-list.read-test.other | `echo "$(test -f docs/fixture.md)" && true` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-argument-before-list.read-echo.governed | `echo "$(echo src/main/fixture.ts)" && true` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-argument-before-list.read-echo.other | `echo "$(echo docs/fixture.md)" && true` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-argument-before-list.read-revision.governed | `echo "$(git rev-parse HEAD)" && true` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-argument-before-list.read-revision.other | `echo "$(git rev-parse HEAD)" && true` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-argument-before-list.read-date.governed | `echo "$(date)" && true` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-argument-before-list.read-date.other | `echo "$(date)" && true` | T[] U[] C[0] | T[] U[] C[0] | same
here-string.write-redirection.governed | `cat <<< "$(echo fixture > src/main/fixture.ts)"` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
here-string.write-redirection.other | `cat <<< "$(echo fixture > docs/fixture.md)"` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
here-string.append-redirection.governed | `cat <<< "$(echo fixture >> src/main/fixture.ts)"` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
here-string.append-redirection.other | `cat <<< "$(echo fixture >> docs/fixture.md)"` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
here-string.cp.governed | `cat <<< "$(cp fixture-in.txt src/main/fixture.ts)"` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
here-string.cp.other | `cat <<< "$(cp fixture-in.txt docs/fixture.md)"` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
here-string.mv.governed | `cat <<< "$(mv src/main/fixture.ts fixture-out.txt)"` | T[src/main/fixture.ts, fixture-out.txt] U[] C[0] | T[src/main/fixture.ts, fixture-out.txt] U[] C[0] | same
here-string.mv.other | `cat <<< "$(mv docs/fixture.md fixture-out.txt)"` | T[docs/fixture.md, fixture-out.txt] U[] C[0] | T[docs/fixture.md, fixture-out.txt] U[] C[0] | same
here-string.tee.governed | `cat <<< "$(tee -a src/main/fixture.ts)"` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
here-string.tee.other | `cat <<< "$(tee -a docs/fixture.md)"` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
here-string.sed.governed | `cat <<< "$(sed -i s/fixture-a/fixture-b/ src/main/fixture.ts)"` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
here-string.sed.other | `cat <<< "$(sed -i s/fixture-a/fixture-b/ docs/fixture.md)"` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
here-string.touch.governed | `cat <<< "$(touch src/main/fixture.ts)"` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
here-string.touch.other | `cat <<< "$(touch docs/fixture.md)"` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
here-string.mkdir.governed | `cat <<< "$(mkdir -p src/main/fixture.ts)"` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
here-string.mkdir.other | `cat <<< "$(mkdir -p docs/fixture.md)"` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
here-string.rm.governed | `cat <<< "$(rm -f src/main/fixture.ts)"` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
here-string.rm.other | `cat <<< "$(rm -f docs/fixture.md)"` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
here-string.read-cat.governed | `cat <<< "$(cat src/main/fixture.ts)"` | T[] U[] C[0] | T[] U[] C[0] | same
here-string.read-cat.other | `cat <<< "$(cat docs/fixture.md)"` | T[] U[] C[0] | T[] U[] C[0] | same
here-string.read-grep.governed | `cat <<< "$(grep -n fixture src/main/fixture.ts)"` | T[] U[] C[0] | T[] U[] C[0] | same
here-string.read-grep.other | `cat <<< "$(grep -n fixture docs/fixture.md)"` | T[] U[] C[0] | T[] U[] C[0] | same
here-string.read-ls.governed | `cat <<< "$(ls src/main/fixture.ts)"` | T[] U[] C[0] | T[] U[] C[0] | same
here-string.read-ls.other | `cat <<< "$(ls docs/fixture.md)"` | T[] U[] C[0] | T[] U[] C[0] | same
here-string.read-sed.governed | `cat <<< "$(sed s/fixture-a/fixture-b/ src/main/fixture.ts)"` | T[] U[] C[0] | T[] U[] C[0] | same
here-string.read-sed.other | `cat <<< "$(sed s/fixture-a/fixture-b/ docs/fixture.md)"` | T[] U[] C[0] | T[] U[] C[0] | same
here-string.read-test.governed | `cat <<< "$(test -f src/main/fixture.ts)"` | T[] U[] C[0] | T[] U[] C[0] | same
here-string.read-test.other | `cat <<< "$(test -f docs/fixture.md)"` | T[] U[] C[0] | T[] U[] C[0] | same
here-string.read-echo.governed | `cat <<< "$(echo src/main/fixture.ts)"` | T[] U[] C[0] | T[] U[] C[0] | same
here-string.read-echo.other | `cat <<< "$(echo docs/fixture.md)"` | T[] U[] C[0] | T[] U[] C[0] | same
here-string.read-revision.governed | `cat <<< "$(git rev-parse HEAD)"` | T[] U[] C[0] | T[] U[] C[0] | same
here-string.read-revision.other | `cat <<< "$(git rev-parse HEAD)"` | T[] U[] C[0] | T[] U[] C[0] | same
here-string.read-date.governed | `cat <<< "$(date)"` | T[] U[] C[0] | T[] U[] C[0] | same
here-string.read-date.other | `cat <<< "$(date)"` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-if-condition.write-redirection.governed | `if [ -n "$(echo fixture > src/main/fixture.ts)" ]; then true; fi` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
quoted-if-condition.write-redirection.other | `if [ -n "$(echo fixture > docs/fixture.md)" ]; then true; fi` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
quoted-if-condition.append-redirection.governed | `if [ -n "$(echo fixture >> src/main/fixture.ts)" ]; then true; fi` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
quoted-if-condition.append-redirection.other | `if [ -n "$(echo fixture >> docs/fixture.md)" ]; then true; fi` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
quoted-if-condition.cp.governed | `if [ -n "$(cp fixture-in.txt src/main/fixture.ts)" ]; then true; fi` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
quoted-if-condition.cp.other | `if [ -n "$(cp fixture-in.txt docs/fixture.md)" ]; then true; fi` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
quoted-if-condition.mv.governed | `if [ -n "$(mv src/main/fixture.ts fixture-out.txt)" ]; then true; fi` | T[src/main/fixture.ts, fixture-out.txt] U[] C[0] | T[src/main/fixture.ts, fixture-out.txt] U[] C[0] | same
quoted-if-condition.mv.other | `if [ -n "$(mv docs/fixture.md fixture-out.txt)" ]; then true; fi` | T[docs/fixture.md, fixture-out.txt] U[] C[0] | T[docs/fixture.md, fixture-out.txt] U[] C[0] | same
quoted-if-condition.tee.governed | `if [ -n "$(tee -a src/main/fixture.ts)" ]; then true; fi` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
quoted-if-condition.tee.other | `if [ -n "$(tee -a docs/fixture.md)" ]; then true; fi` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
quoted-if-condition.sed.governed | `if [ -n "$(sed -i s/fixture-a/fixture-b/ src/main/fixture.ts)" ]; then true; fi` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
quoted-if-condition.sed.other | `if [ -n "$(sed -i s/fixture-a/fixture-b/ docs/fixture.md)" ]; then true; fi` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
quoted-if-condition.touch.governed | `if [ -n "$(touch src/main/fixture.ts)" ]; then true; fi` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
quoted-if-condition.touch.other | `if [ -n "$(touch docs/fixture.md)" ]; then true; fi` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
quoted-if-condition.mkdir.governed | `if [ -n "$(mkdir -p src/main/fixture.ts)" ]; then true; fi` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
quoted-if-condition.mkdir.other | `if [ -n "$(mkdir -p docs/fixture.md)" ]; then true; fi` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
quoted-if-condition.rm.governed | `if [ -n "$(rm -f src/main/fixture.ts)" ]; then true; fi` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
quoted-if-condition.rm.other | `if [ -n "$(rm -f docs/fixture.md)" ]; then true; fi` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
quoted-if-condition.read-cat.governed | `if [ -n "$(cat src/main/fixture.ts)" ]; then true; fi` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-if-condition.read-cat.other | `if [ -n "$(cat docs/fixture.md)" ]; then true; fi` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-if-condition.read-grep.governed | `if [ -n "$(grep -n fixture src/main/fixture.ts)" ]; then true; fi` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-if-condition.read-grep.other | `if [ -n "$(grep -n fixture docs/fixture.md)" ]; then true; fi` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-if-condition.read-ls.governed | `if [ -n "$(ls src/main/fixture.ts)" ]; then true; fi` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-if-condition.read-ls.other | `if [ -n "$(ls docs/fixture.md)" ]; then true; fi` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-if-condition.read-sed.governed | `if [ -n "$(sed s/fixture-a/fixture-b/ src/main/fixture.ts)" ]; then true; fi` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-if-condition.read-sed.other | `if [ -n "$(sed s/fixture-a/fixture-b/ docs/fixture.md)" ]; then true; fi` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-if-condition.read-test.governed | `if [ -n "$(test -f src/main/fixture.ts)" ]; then true; fi` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-if-condition.read-test.other | `if [ -n "$(test -f docs/fixture.md)" ]; then true; fi` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-if-condition.read-echo.governed | `if [ -n "$(echo src/main/fixture.ts)" ]; then true; fi` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-if-condition.read-echo.other | `if [ -n "$(echo docs/fixture.md)" ]; then true; fi` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-if-condition.read-revision.governed | `if [ -n "$(git rev-parse HEAD)" ]; then true; fi` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-if-condition.read-revision.other | `if [ -n "$(git rev-parse HEAD)" ]; then true; fi` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-if-condition.read-date.governed | `if [ -n "$(date)" ]; then true; fi` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-if-condition.read-date.other | `if [ -n "$(date)" ]; then true; fi` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-after-then.write-redirection.governed | `if true; then FIXTURE="$(echo fixture > src/main/fixture.ts)"; fi` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
quoted-after-then.write-redirection.other | `if true; then FIXTURE="$(echo fixture > docs/fixture.md)"; fi` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
quoted-after-then.append-redirection.governed | `if true; then FIXTURE="$(echo fixture >> src/main/fixture.ts)"; fi` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
quoted-after-then.append-redirection.other | `if true; then FIXTURE="$(echo fixture >> docs/fixture.md)"; fi` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
quoted-after-then.cp.governed | `if true; then FIXTURE="$(cp fixture-in.txt src/main/fixture.ts)"; fi` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
quoted-after-then.cp.other | `if true; then FIXTURE="$(cp fixture-in.txt docs/fixture.md)"; fi` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
quoted-after-then.mv.governed | `if true; then FIXTURE="$(mv src/main/fixture.ts fixture-out.txt)"; fi` | T[src/main/fixture.ts, fixture-out.txt] U[] C[0] | T[src/main/fixture.ts, fixture-out.txt] U[] C[0] | same
quoted-after-then.mv.other | `if true; then FIXTURE="$(mv docs/fixture.md fixture-out.txt)"; fi` | T[docs/fixture.md, fixture-out.txt] U[] C[0] | T[docs/fixture.md, fixture-out.txt] U[] C[0] | same
quoted-after-then.tee.governed | `if true; then FIXTURE="$(tee -a src/main/fixture.ts)"; fi` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
quoted-after-then.tee.other | `if true; then FIXTURE="$(tee -a docs/fixture.md)"; fi` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
quoted-after-then.sed.governed | `if true; then FIXTURE="$(sed -i s/fixture-a/fixture-b/ src/main/fixture.ts)"; fi` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
quoted-after-then.sed.other | `if true; then FIXTURE="$(sed -i s/fixture-a/fixture-b/ docs/fixture.md)"; fi` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
quoted-after-then.touch.governed | `if true; then FIXTURE="$(touch src/main/fixture.ts)"; fi` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
quoted-after-then.touch.other | `if true; then FIXTURE="$(touch docs/fixture.md)"; fi` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
quoted-after-then.mkdir.governed | `if true; then FIXTURE="$(mkdir -p src/main/fixture.ts)"; fi` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
quoted-after-then.mkdir.other | `if true; then FIXTURE="$(mkdir -p docs/fixture.md)"; fi` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
quoted-after-then.rm.governed | `if true; then FIXTURE="$(rm -f src/main/fixture.ts)"; fi` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
quoted-after-then.rm.other | `if true; then FIXTURE="$(rm -f docs/fixture.md)"; fi` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
quoted-after-then.read-cat.governed | `if true; then FIXTURE="$(cat src/main/fixture.ts)"; fi` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-after-then.read-cat.other | `if true; then FIXTURE="$(cat docs/fixture.md)"; fi` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-after-then.read-grep.governed | `if true; then FIXTURE="$(grep -n fixture src/main/fixture.ts)"; fi` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-after-then.read-grep.other | `if true; then FIXTURE="$(grep -n fixture docs/fixture.md)"; fi` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-after-then.read-ls.governed | `if true; then FIXTURE="$(ls src/main/fixture.ts)"; fi` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-after-then.read-ls.other | `if true; then FIXTURE="$(ls docs/fixture.md)"; fi` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-after-then.read-sed.governed | `if true; then FIXTURE="$(sed s/fixture-a/fixture-b/ src/main/fixture.ts)"; fi` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-after-then.read-sed.other | `if true; then FIXTURE="$(sed s/fixture-a/fixture-b/ docs/fixture.md)"; fi` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-after-then.read-test.governed | `if true; then FIXTURE="$(test -f src/main/fixture.ts)"; fi` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-after-then.read-test.other | `if true; then FIXTURE="$(test -f docs/fixture.md)"; fi` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-after-then.read-echo.governed | `if true; then FIXTURE="$(echo src/main/fixture.ts)"; fi` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-after-then.read-echo.other | `if true; then FIXTURE="$(echo docs/fixture.md)"; fi` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-after-then.read-revision.governed | `if true; then FIXTURE="$(git rev-parse HEAD)"; fi` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-after-then.read-revision.other | `if true; then FIXTURE="$(git rev-parse HEAD)"; fi` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-after-then.read-date.governed | `if true; then FIXTURE="$(date)"; fi` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-after-then.read-date.other | `if true; then FIXTURE="$(date)"; fi` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-backtick-argument.write-redirection.governed | `echo "`echo fixture > src/main/fixture.ts`"` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
quoted-backtick-argument.write-redirection.other | `echo "`echo fixture > docs/fixture.md`"` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
quoted-backtick-argument.append-redirection.governed | `echo "`echo fixture >> src/main/fixture.ts`"` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
quoted-backtick-argument.append-redirection.other | `echo "`echo fixture >> docs/fixture.md`"` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
quoted-backtick-argument.cp.governed | `echo "`cp fixture-in.txt src/main/fixture.ts`"` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
quoted-backtick-argument.cp.other | `echo "`cp fixture-in.txt docs/fixture.md`"` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
quoted-backtick-argument.mv.governed | `echo "`mv src/main/fixture.ts fixture-out.txt`"` | T[src/main/fixture.ts, fixture-out.txt] U[] C[0] | T[src/main/fixture.ts, fixture-out.txt] U[] C[0] | same
quoted-backtick-argument.mv.other | `echo "`mv docs/fixture.md fixture-out.txt`"` | T[docs/fixture.md, fixture-out.txt] U[] C[0] | T[docs/fixture.md, fixture-out.txt] U[] C[0] | same
quoted-backtick-argument.tee.governed | `echo "`tee -a src/main/fixture.ts`"` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
quoted-backtick-argument.tee.other | `echo "`tee -a docs/fixture.md`"` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
quoted-backtick-argument.sed.governed | `echo "`sed -i s/fixture-a/fixture-b/ src/main/fixture.ts`"` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
quoted-backtick-argument.sed.other | `echo "`sed -i s/fixture-a/fixture-b/ docs/fixture.md`"` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
quoted-backtick-argument.touch.governed | `echo "`touch src/main/fixture.ts`"` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
quoted-backtick-argument.touch.other | `echo "`touch docs/fixture.md`"` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
quoted-backtick-argument.mkdir.governed | `echo "`mkdir -p src/main/fixture.ts`"` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
quoted-backtick-argument.mkdir.other | `echo "`mkdir -p docs/fixture.md`"` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
quoted-backtick-argument.rm.governed | `echo "`rm -f src/main/fixture.ts`"` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
quoted-backtick-argument.rm.other | `echo "`rm -f docs/fixture.md`"` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
quoted-backtick-argument.read-cat.governed | `echo "`cat src/main/fixture.ts`"` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-backtick-argument.read-cat.other | `echo "`cat docs/fixture.md`"` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-backtick-argument.read-grep.governed | `echo "`grep -n fixture src/main/fixture.ts`"` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-backtick-argument.read-grep.other | `echo "`grep -n fixture docs/fixture.md`"` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-backtick-argument.read-ls.governed | `echo "`ls src/main/fixture.ts`"` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-backtick-argument.read-ls.other | `echo "`ls docs/fixture.md`"` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-backtick-argument.read-sed.governed | `echo "`sed s/fixture-a/fixture-b/ src/main/fixture.ts`"` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-backtick-argument.read-sed.other | `echo "`sed s/fixture-a/fixture-b/ docs/fixture.md`"` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-backtick-argument.read-test.governed | `echo "`test -f src/main/fixture.ts`"` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-backtick-argument.read-test.other | `echo "`test -f docs/fixture.md`"` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-backtick-argument.read-echo.governed | `echo "`echo src/main/fixture.ts`"` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-backtick-argument.read-echo.other | `echo "`echo docs/fixture.md`"` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-backtick-argument.read-revision.governed | `echo "`git rev-parse HEAD`"` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-backtick-argument.read-revision.other | `echo "`git rev-parse HEAD`"` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-backtick-argument.read-date.governed | `echo "`date`"` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-backtick-argument.read-date.other | `echo "`date`"` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-backtick-assignment.write-redirection.governed | `FIXTURE="`echo fixture > src/main/fixture.ts`"` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
quoted-backtick-assignment.write-redirection.other | `FIXTURE="`echo fixture > docs/fixture.md`"` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
quoted-backtick-assignment.append-redirection.governed | `FIXTURE="`echo fixture >> src/main/fixture.ts`"` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
quoted-backtick-assignment.append-redirection.other | `FIXTURE="`echo fixture >> docs/fixture.md`"` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
quoted-backtick-assignment.cp.governed | `FIXTURE="`cp fixture-in.txt src/main/fixture.ts`"` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
quoted-backtick-assignment.cp.other | `FIXTURE="`cp fixture-in.txt docs/fixture.md`"` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
quoted-backtick-assignment.mv.governed | `FIXTURE="`mv src/main/fixture.ts fixture-out.txt`"` | T[src/main/fixture.ts, fixture-out.txt] U[] C[0] | T[src/main/fixture.ts, fixture-out.txt] U[] C[0] | same
quoted-backtick-assignment.mv.other | `FIXTURE="`mv docs/fixture.md fixture-out.txt`"` | T[docs/fixture.md, fixture-out.txt] U[] C[0] | T[docs/fixture.md, fixture-out.txt] U[] C[0] | same
quoted-backtick-assignment.tee.governed | `FIXTURE="`tee -a src/main/fixture.ts`"` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
quoted-backtick-assignment.tee.other | `FIXTURE="`tee -a docs/fixture.md`"` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
quoted-backtick-assignment.sed.governed | `FIXTURE="`sed -i s/fixture-a/fixture-b/ src/main/fixture.ts`"` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
quoted-backtick-assignment.sed.other | `FIXTURE="`sed -i s/fixture-a/fixture-b/ docs/fixture.md`"` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
quoted-backtick-assignment.touch.governed | `FIXTURE="`touch src/main/fixture.ts`"` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
quoted-backtick-assignment.touch.other | `FIXTURE="`touch docs/fixture.md`"` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
quoted-backtick-assignment.mkdir.governed | `FIXTURE="`mkdir -p src/main/fixture.ts`"` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
quoted-backtick-assignment.mkdir.other | `FIXTURE="`mkdir -p docs/fixture.md`"` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
quoted-backtick-assignment.rm.governed | `FIXTURE="`rm -f src/main/fixture.ts`"` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
quoted-backtick-assignment.rm.other | `FIXTURE="`rm -f docs/fixture.md`"` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
quoted-backtick-assignment.read-cat.governed | `FIXTURE="`cat src/main/fixture.ts`"` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-backtick-assignment.read-cat.other | `FIXTURE="`cat docs/fixture.md`"` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-backtick-assignment.read-grep.governed | `FIXTURE="`grep -n fixture src/main/fixture.ts`"` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-backtick-assignment.read-grep.other | `FIXTURE="`grep -n fixture docs/fixture.md`"` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-backtick-assignment.read-ls.governed | `FIXTURE="`ls src/main/fixture.ts`"` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-backtick-assignment.read-ls.other | `FIXTURE="`ls docs/fixture.md`"` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-backtick-assignment.read-sed.governed | `FIXTURE="`sed s/fixture-a/fixture-b/ src/main/fixture.ts`"` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-backtick-assignment.read-sed.other | `FIXTURE="`sed s/fixture-a/fixture-b/ docs/fixture.md`"` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-backtick-assignment.read-test.governed | `FIXTURE="`test -f src/main/fixture.ts`"` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-backtick-assignment.read-test.other | `FIXTURE="`test -f docs/fixture.md`"` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-backtick-assignment.read-echo.governed | `FIXTURE="`echo src/main/fixture.ts`"` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-backtick-assignment.read-echo.other | `FIXTURE="`echo docs/fixture.md`"` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-backtick-assignment.read-revision.governed | `FIXTURE="`git rev-parse HEAD`"` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-backtick-assignment.read-revision.other | `FIXTURE="`git rev-parse HEAD`"` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-backtick-assignment.read-date.governed | `FIXTURE="`date`"` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-backtick-assignment.read-date.other | `FIXTURE="`date`"` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-redirection-operand.write-redirection.governed | `echo fixture > "$(echo fixture > src/main/fixture.ts)"` | T[src/main/fixture.ts] U[redirection/substitution] C[0] | T[src/main/fixture.ts] U[redirection/substitution] C[0] | same
quoted-redirection-operand.write-redirection.other | `echo fixture > "$(echo fixture > docs/fixture.md)"` | T[docs/fixture.md] U[redirection/substitution] C[0] | T[docs/fixture.md] U[redirection/substitution] C[0] | same
quoted-redirection-operand.append-redirection.governed | `echo fixture > "$(echo fixture >> src/main/fixture.ts)"` | T[src/main/fixture.ts] U[redirection/substitution] C[0] | T[src/main/fixture.ts] U[redirection/substitution] C[0] | same
quoted-redirection-operand.append-redirection.other | `echo fixture > "$(echo fixture >> docs/fixture.md)"` | T[docs/fixture.md] U[redirection/substitution] C[0] | T[docs/fixture.md] U[redirection/substitution] C[0] | same
quoted-redirection-operand.cp.governed | `echo fixture > "$(cp fixture-in.txt src/main/fixture.ts)"` | T[src/main/fixture.ts] U[redirection/substitution] C[0] | T[src/main/fixture.ts] U[redirection/substitution] C[0] | same
quoted-redirection-operand.cp.other | `echo fixture > "$(cp fixture-in.txt docs/fixture.md)"` | T[docs/fixture.md] U[redirection/substitution] C[0] | T[docs/fixture.md] U[redirection/substitution] C[0] | same
quoted-redirection-operand.mv.governed | `echo fixture > "$(mv src/main/fixture.ts fixture-out.txt)"` | T[src/main/fixture.ts, fixture-out.txt] U[redirection/substitution] C[0] | T[src/main/fixture.ts, fixture-out.txt] U[redirection/substitution] C[0] | same
quoted-redirection-operand.mv.other | `echo fixture > "$(mv docs/fixture.md fixture-out.txt)"` | T[docs/fixture.md, fixture-out.txt] U[redirection/substitution] C[0] | T[docs/fixture.md, fixture-out.txt] U[redirection/substitution] C[0] | same
quoted-redirection-operand.tee.governed | `echo fixture > "$(tee -a src/main/fixture.ts)"` | T[src/main/fixture.ts] U[redirection/substitution] C[0] | T[src/main/fixture.ts] U[redirection/substitution] C[0] | same
quoted-redirection-operand.tee.other | `echo fixture > "$(tee -a docs/fixture.md)"` | T[docs/fixture.md] U[redirection/substitution] C[0] | T[docs/fixture.md] U[redirection/substitution] C[0] | same
quoted-redirection-operand.sed.governed | `echo fixture > "$(sed -i s/fixture-a/fixture-b/ src/main/fixture.ts)"` | T[src/main/fixture.ts] U[redirection/substitution] C[0] | T[src/main/fixture.ts] U[redirection/substitution] C[0] | same
quoted-redirection-operand.sed.other | `echo fixture > "$(sed -i s/fixture-a/fixture-b/ docs/fixture.md)"` | T[docs/fixture.md] U[redirection/substitution] C[0] | T[docs/fixture.md] U[redirection/substitution] C[0] | same
quoted-redirection-operand.touch.governed | `echo fixture > "$(touch src/main/fixture.ts)"` | T[src/main/fixture.ts] U[redirection/substitution] C[0] | T[src/main/fixture.ts] U[redirection/substitution] C[0] | same
quoted-redirection-operand.touch.other | `echo fixture > "$(touch docs/fixture.md)"` | T[docs/fixture.md] U[redirection/substitution] C[0] | T[docs/fixture.md] U[redirection/substitution] C[0] | same
quoted-redirection-operand.mkdir.governed | `echo fixture > "$(mkdir -p src/main/fixture.ts)"` | T[src/main/fixture.ts] U[redirection/substitution] C[0] | T[src/main/fixture.ts] U[redirection/substitution] C[0] | same
quoted-redirection-operand.mkdir.other | `echo fixture > "$(mkdir -p docs/fixture.md)"` | T[docs/fixture.md] U[redirection/substitution] C[0] | T[docs/fixture.md] U[redirection/substitution] C[0] | same
quoted-redirection-operand.rm.governed | `echo fixture > "$(rm -f src/main/fixture.ts)"` | T[src/main/fixture.ts] U[redirection/substitution] C[0] | T[src/main/fixture.ts] U[redirection/substitution] C[0] | same
quoted-redirection-operand.rm.other | `echo fixture > "$(rm -f docs/fixture.md)"` | T[docs/fixture.md] U[redirection/substitution] C[0] | T[docs/fixture.md] U[redirection/substitution] C[0] | same
quoted-redirection-operand.read-cat.governed | `echo fixture > "$(cat src/main/fixture.ts)"` | T[] U[redirection/substitution] C[0] | T[] U[redirection/substitution] C[0] | same
quoted-redirection-operand.read-cat.other | `echo fixture > "$(cat docs/fixture.md)"` | T[] U[redirection/substitution] C[0] | T[] U[redirection/substitution] C[0] | same
quoted-redirection-operand.read-grep.governed | `echo fixture > "$(grep -n fixture src/main/fixture.ts)"` | T[] U[redirection/substitution] C[0] | T[] U[redirection/substitution] C[0] | same
quoted-redirection-operand.read-grep.other | `echo fixture > "$(grep -n fixture docs/fixture.md)"` | T[] U[redirection/substitution] C[0] | T[] U[redirection/substitution] C[0] | same
quoted-redirection-operand.read-ls.governed | `echo fixture > "$(ls src/main/fixture.ts)"` | T[] U[redirection/substitution] C[0] | T[] U[redirection/substitution] C[0] | same
quoted-redirection-operand.read-ls.other | `echo fixture > "$(ls docs/fixture.md)"` | T[] U[redirection/substitution] C[0] | T[] U[redirection/substitution] C[0] | same
quoted-redirection-operand.read-sed.governed | `echo fixture > "$(sed s/fixture-a/fixture-b/ src/main/fixture.ts)"` | T[] U[redirection/substitution] C[0] | T[] U[redirection/substitution] C[0] | same
quoted-redirection-operand.read-sed.other | `echo fixture > "$(sed s/fixture-a/fixture-b/ docs/fixture.md)"` | T[] U[redirection/substitution] C[0] | T[] U[redirection/substitution] C[0] | same
quoted-redirection-operand.read-test.governed | `echo fixture > "$(test -f src/main/fixture.ts)"` | T[] U[redirection/substitution] C[0] | T[] U[redirection/substitution] C[0] | same
quoted-redirection-operand.read-test.other | `echo fixture > "$(test -f docs/fixture.md)"` | T[] U[redirection/substitution] C[0] | T[] U[redirection/substitution] C[0] | same
quoted-redirection-operand.read-echo.governed | `echo fixture > "$(echo src/main/fixture.ts)"` | T[] U[redirection/substitution] C[0] | T[] U[redirection/substitution] C[0] | same
quoted-redirection-operand.read-echo.other | `echo fixture > "$(echo docs/fixture.md)"` | T[] U[redirection/substitution] C[0] | T[] U[redirection/substitution] C[0] | same
quoted-redirection-operand.read-revision.governed | `echo fixture > "$(git rev-parse HEAD)"` | T[] U[redirection/substitution] C[0] | T[] U[redirection/substitution] C[0] | same
quoted-redirection-operand.read-revision.other | `echo fixture > "$(git rev-parse HEAD)"` | T[] U[redirection/substitution] C[0] | T[] U[redirection/substitution] C[0] | same
quoted-redirection-operand.read-date.governed | `echo fixture > "$(date)"` | T[] U[redirection/substitution] C[0] | T[] U[redirection/substitution] C[0] | same
quoted-redirection-operand.read-date.other | `echo fixture > "$(date)"` | T[] U[redirection/substitution] C[0] | T[] U[redirection/substitution] C[0] | same
descriptor-join.write-redirection.governed | `echo fixture >&$(echo fixture > src/main/fixture.ts)` | T[src/main/fixture.ts] U[redirection/substitution] C[0] | T[src/main/fixture.ts] U[redirection/substitution] C[0] | same
descriptor-join.write-redirection.other | `echo fixture >&$(echo fixture > docs/fixture.md)` | T[docs/fixture.md] U[redirection/substitution] C[0] | T[docs/fixture.md] U[redirection/substitution] C[0] | same
descriptor-join.append-redirection.governed | `echo fixture >&$(echo fixture >> src/main/fixture.ts)` | T[src/main/fixture.ts] U[redirection/substitution] C[0] | T[src/main/fixture.ts] U[redirection/substitution] C[0] | same
descriptor-join.append-redirection.other | `echo fixture >&$(echo fixture >> docs/fixture.md)` | T[docs/fixture.md] U[redirection/substitution] C[0] | T[docs/fixture.md] U[redirection/substitution] C[0] | same
descriptor-join.cp.governed | `echo fixture >&$(cp fixture-in.txt src/main/fixture.ts)` | T[src/main/fixture.ts] U[redirection/substitution] C[0] | T[src/main/fixture.ts] U[redirection/substitution] C[0] | same
descriptor-join.cp.other | `echo fixture >&$(cp fixture-in.txt docs/fixture.md)` | T[docs/fixture.md] U[redirection/substitution] C[0] | T[docs/fixture.md] U[redirection/substitution] C[0] | same
descriptor-join.mv.governed | `echo fixture >&$(mv src/main/fixture.ts fixture-out.txt)` | T[src/main/fixture.ts, fixture-out.txt] U[redirection/substitution] C[0] | T[src/main/fixture.ts, fixture-out.txt] U[redirection/substitution] C[0] | same
descriptor-join.mv.other | `echo fixture >&$(mv docs/fixture.md fixture-out.txt)` | T[docs/fixture.md, fixture-out.txt] U[redirection/substitution] C[0] | T[docs/fixture.md, fixture-out.txt] U[redirection/substitution] C[0] | same
descriptor-join.tee.governed | `echo fixture >&$(tee -a src/main/fixture.ts)` | T[src/main/fixture.ts] U[redirection/substitution] C[0] | T[src/main/fixture.ts] U[redirection/substitution] C[0] | same
descriptor-join.tee.other | `echo fixture >&$(tee -a docs/fixture.md)` | T[docs/fixture.md] U[redirection/substitution] C[0] | T[docs/fixture.md] U[redirection/substitution] C[0] | same
descriptor-join.sed.governed | `echo fixture >&$(sed -i s/fixture-a/fixture-b/ src/main/fixture.ts)` | T[src/main/fixture.ts] U[redirection/substitution] C[0] | T[src/main/fixture.ts] U[redirection/substitution] C[0] | same
descriptor-join.sed.other | `echo fixture >&$(sed -i s/fixture-a/fixture-b/ docs/fixture.md)` | T[docs/fixture.md] U[redirection/substitution] C[0] | T[docs/fixture.md] U[redirection/substitution] C[0] | same
descriptor-join.touch.governed | `echo fixture >&$(touch src/main/fixture.ts)` | T[src/main/fixture.ts] U[redirection/substitution] C[0] | T[src/main/fixture.ts] U[redirection/substitution] C[0] | same
descriptor-join.touch.other | `echo fixture >&$(touch docs/fixture.md)` | T[docs/fixture.md] U[redirection/substitution] C[0] | T[docs/fixture.md] U[redirection/substitution] C[0] | same
descriptor-join.mkdir.governed | `echo fixture >&$(mkdir -p src/main/fixture.ts)` | T[src/main/fixture.ts] U[redirection/substitution] C[0] | T[src/main/fixture.ts] U[redirection/substitution] C[0] | same
descriptor-join.mkdir.other | `echo fixture >&$(mkdir -p docs/fixture.md)` | T[docs/fixture.md] U[redirection/substitution] C[0] | T[docs/fixture.md] U[redirection/substitution] C[0] | same
descriptor-join.rm.governed | `echo fixture >&$(rm -f src/main/fixture.ts)` | T[src/main/fixture.ts] U[redirection/substitution] C[0] | T[src/main/fixture.ts] U[redirection/substitution] C[0] | same
descriptor-join.rm.other | `echo fixture >&$(rm -f docs/fixture.md)` | T[docs/fixture.md] U[redirection/substitution] C[0] | T[docs/fixture.md] U[redirection/substitution] C[0] | same
descriptor-join.read-cat.governed | `echo fixture >&$(cat src/main/fixture.ts)` | T[] U[redirection/substitution] C[0] | T[] U[redirection/substitution] C[0] | same
descriptor-join.read-cat.other | `echo fixture >&$(cat docs/fixture.md)` | T[] U[redirection/substitution] C[0] | T[] U[redirection/substitution] C[0] | same
descriptor-join.read-grep.governed | `echo fixture >&$(grep -n fixture src/main/fixture.ts)` | T[] U[redirection/substitution] C[0] | T[] U[redirection/substitution] C[0] | same
descriptor-join.read-grep.other | `echo fixture >&$(grep -n fixture docs/fixture.md)` | T[] U[redirection/substitution] C[0] | T[] U[redirection/substitution] C[0] | same
descriptor-join.read-ls.governed | `echo fixture >&$(ls src/main/fixture.ts)` | T[] U[redirection/substitution] C[0] | T[] U[redirection/substitution] C[0] | same
descriptor-join.read-ls.other | `echo fixture >&$(ls docs/fixture.md)` | T[] U[redirection/substitution] C[0] | T[] U[redirection/substitution] C[0] | same
descriptor-join.read-sed.governed | `echo fixture >&$(sed s/fixture-a/fixture-b/ src/main/fixture.ts)` | T[] U[redirection/substitution] C[0] | T[] U[redirection/substitution] C[0] | same
descriptor-join.read-sed.other | `echo fixture >&$(sed s/fixture-a/fixture-b/ docs/fixture.md)` | T[] U[redirection/substitution] C[0] | T[] U[redirection/substitution] C[0] | same
descriptor-join.read-test.governed | `echo fixture >&$(test -f src/main/fixture.ts)` | T[] U[redirection/substitution] C[0] | T[] U[redirection/substitution] C[0] | same
descriptor-join.read-test.other | `echo fixture >&$(test -f docs/fixture.md)` | T[] U[redirection/substitution] C[0] | T[] U[redirection/substitution] C[0] | same
descriptor-join.read-echo.governed | `echo fixture >&$(echo src/main/fixture.ts)` | T[] U[redirection/substitution] C[0] | T[] U[redirection/substitution] C[0] | same
descriptor-join.read-echo.other | `echo fixture >&$(echo docs/fixture.md)` | T[] U[redirection/substitution] C[0] | T[] U[redirection/substitution] C[0] | same
descriptor-join.read-revision.governed | `echo fixture >&$(git rev-parse HEAD)` | T[] U[redirection/substitution] C[0] | T[] U[redirection/substitution] C[0] | same
descriptor-join.read-revision.other | `echo fixture >&$(git rev-parse HEAD)` | T[] U[redirection/substitution] C[0] | T[] U[redirection/substitution] C[0] | same
descriptor-join.read-date.governed | `echo fixture >&$(date)` | T[] U[redirection/substitution] C[0] | T[] U[redirection/substitution] C[0] | same
descriptor-join.read-date.other | `echo fixture >&$(date)` | T[] U[redirection/substitution] C[0] | T[] U[redirection/substitution] C[0] | same
quoted-rm-operand.write-redirection.governed | `rm "fixture-$(echo fixture > src/main/fixture.ts)"` | T[src/main/fixture.ts] U[rm/substitution, rm/substitution] C[0] | T[src/main/fixture.ts] U[rm/substitution, rm/substitution] C[0] | same
quoted-rm-operand.write-redirection.other | `rm "fixture-$(echo fixture > docs/fixture.md)"` | T[docs/fixture.md] U[rm/substitution, rm/substitution] C[0] | T[docs/fixture.md] U[rm/substitution, rm/substitution] C[0] | same
quoted-rm-operand.append-redirection.governed | `rm "fixture-$(echo fixture >> src/main/fixture.ts)"` | T[src/main/fixture.ts] U[rm/substitution, rm/substitution] C[0] | T[src/main/fixture.ts] U[rm/substitution, rm/substitution] C[0] | same
quoted-rm-operand.append-redirection.other | `rm "fixture-$(echo fixture >> docs/fixture.md)"` | T[docs/fixture.md] U[rm/substitution, rm/substitution] C[0] | T[docs/fixture.md] U[rm/substitution, rm/substitution] C[0] | same
quoted-rm-operand.cp.governed | `rm "fixture-$(cp fixture-in.txt src/main/fixture.ts)"` | T[src/main/fixture.ts] U[rm/substitution, rm/substitution] C[0] | T[src/main/fixture.ts] U[rm/substitution, rm/substitution] C[0] | same
quoted-rm-operand.cp.other | `rm "fixture-$(cp fixture-in.txt docs/fixture.md)"` | T[docs/fixture.md] U[rm/substitution, rm/substitution] C[0] | T[docs/fixture.md] U[rm/substitution, rm/substitution] C[0] | same
quoted-rm-operand.mv.governed | `rm "fixture-$(mv src/main/fixture.ts fixture-out.txt)"` | T[src/main/fixture.ts, fixture-out.txt] U[rm/substitution, rm/substitution] C[0] | T[src/main/fixture.ts, fixture-out.txt] U[rm/substitution, rm/substitution] C[0] | same
quoted-rm-operand.mv.other | `rm "fixture-$(mv docs/fixture.md fixture-out.txt)"` | T[docs/fixture.md, fixture-out.txt] U[rm/substitution, rm/substitution] C[0] | T[docs/fixture.md, fixture-out.txt] U[rm/substitution, rm/substitution] C[0] | same
quoted-rm-operand.tee.governed | `rm "fixture-$(tee -a src/main/fixture.ts)"` | T[src/main/fixture.ts] U[rm/substitution, rm/substitution] C[0] | T[src/main/fixture.ts] U[rm/substitution, rm/substitution] C[0] | same
quoted-rm-operand.tee.other | `rm "fixture-$(tee -a docs/fixture.md)"` | T[docs/fixture.md] U[rm/substitution, rm/substitution] C[0] | T[docs/fixture.md] U[rm/substitution, rm/substitution] C[0] | same
quoted-rm-operand.sed.governed | `rm "fixture-$(sed -i s/fixture-a/fixture-b/ src/main/fixture.ts)"` | T[src/main/fixture.ts] U[rm/substitution, rm/substitution] C[0] | T[src/main/fixture.ts] U[rm/substitution, rm/substitution] C[0] | same
quoted-rm-operand.sed.other | `rm "fixture-$(sed -i s/fixture-a/fixture-b/ docs/fixture.md)"` | T[docs/fixture.md] U[rm/substitution, rm/substitution] C[0] | T[docs/fixture.md] U[rm/substitution, rm/substitution] C[0] | same
quoted-rm-operand.touch.governed | `rm "fixture-$(touch src/main/fixture.ts)"` | T[src/main/fixture.ts] U[rm/substitution, rm/substitution] C[0] | T[src/main/fixture.ts] U[rm/substitution, rm/substitution] C[0] | same
quoted-rm-operand.touch.other | `rm "fixture-$(touch docs/fixture.md)"` | T[docs/fixture.md] U[rm/substitution, rm/substitution] C[0] | T[docs/fixture.md] U[rm/substitution, rm/substitution] C[0] | same
quoted-rm-operand.mkdir.governed | `rm "fixture-$(mkdir -p src/main/fixture.ts)"` | T[src/main/fixture.ts] U[rm/substitution, rm/substitution] C[0] | T[src/main/fixture.ts] U[rm/substitution, rm/substitution] C[0] | same
quoted-rm-operand.mkdir.other | `rm "fixture-$(mkdir -p docs/fixture.md)"` | T[docs/fixture.md] U[rm/substitution, rm/substitution] C[0] | T[docs/fixture.md] U[rm/substitution, rm/substitution] C[0] | same
quoted-rm-operand.rm.governed | `rm "fixture-$(rm -f src/main/fixture.ts)"` | T[src/main/fixture.ts] U[rm/substitution, rm/substitution] C[0] | T[src/main/fixture.ts] U[rm/substitution, rm/substitution] C[0] | same
quoted-rm-operand.rm.other | `rm "fixture-$(rm -f docs/fixture.md)"` | T[docs/fixture.md] U[rm/substitution, rm/substitution] C[0] | T[docs/fixture.md] U[rm/substitution, rm/substitution] C[0] | same
quoted-rm-operand.read-cat.governed | `rm "fixture-$(cat src/main/fixture.ts)"` | T[] U[rm/substitution, rm/substitution] C[0] | T[] U[rm/substitution, rm/substitution] C[0] | same
quoted-rm-operand.read-cat.other | `rm "fixture-$(cat docs/fixture.md)"` | T[] U[rm/substitution, rm/substitution] C[0] | T[] U[rm/substitution, rm/substitution] C[0] | same
quoted-rm-operand.read-grep.governed | `rm "fixture-$(grep -n fixture src/main/fixture.ts)"` | T[] U[rm/substitution, rm/substitution] C[0] | T[] U[rm/substitution, rm/substitution] C[0] | same
quoted-rm-operand.read-grep.other | `rm "fixture-$(grep -n fixture docs/fixture.md)"` | T[] U[rm/substitution, rm/substitution] C[0] | T[] U[rm/substitution, rm/substitution] C[0] | same
quoted-rm-operand.read-ls.governed | `rm "fixture-$(ls src/main/fixture.ts)"` | T[] U[rm/substitution, rm/substitution] C[0] | T[] U[rm/substitution, rm/substitution] C[0] | same
quoted-rm-operand.read-ls.other | `rm "fixture-$(ls docs/fixture.md)"` | T[] U[rm/substitution, rm/substitution] C[0] | T[] U[rm/substitution, rm/substitution] C[0] | same
quoted-rm-operand.read-sed.governed | `rm "fixture-$(sed s/fixture-a/fixture-b/ src/main/fixture.ts)"` | T[] U[rm/substitution, rm/substitution] C[0] | T[] U[rm/substitution, rm/substitution] C[0] | same
quoted-rm-operand.read-sed.other | `rm "fixture-$(sed s/fixture-a/fixture-b/ docs/fixture.md)"` | T[] U[rm/substitution, rm/substitution] C[0] | T[] U[rm/substitution, rm/substitution] C[0] | same
quoted-rm-operand.read-test.governed | `rm "fixture-$(test -f src/main/fixture.ts)"` | T[] U[rm/substitution, rm/substitution] C[0] | T[] U[rm/substitution, rm/substitution] C[0] | same
quoted-rm-operand.read-test.other | `rm "fixture-$(test -f docs/fixture.md)"` | T[] U[rm/substitution, rm/substitution] C[0] | T[] U[rm/substitution, rm/substitution] C[0] | same
quoted-rm-operand.read-echo.governed | `rm "fixture-$(echo src/main/fixture.ts)"` | T[] U[rm/substitution, rm/substitution] C[0] | T[] U[rm/substitution, rm/substitution] C[0] | same
quoted-rm-operand.read-echo.other | `rm "fixture-$(echo docs/fixture.md)"` | T[] U[rm/substitution, rm/substitution] C[0] | T[] U[rm/substitution, rm/substitution] C[0] | same
quoted-rm-operand.read-revision.governed | `rm "fixture-$(git rev-parse HEAD)"` | T[] U[rm/substitution, rm/substitution] C[0] | T[] U[rm/substitution, rm/substitution] C[0] | same
quoted-rm-operand.read-revision.other | `rm "fixture-$(git rev-parse HEAD)"` | T[] U[rm/substitution, rm/substitution] C[0] | T[] U[rm/substitution, rm/substitution] C[0] | same
quoted-rm-operand.read-date.governed | `rm "fixture-$(date)"` | T[] U[rm/substitution, rm/substitution] C[0] | T[] U[rm/substitution, rm/substitution] C[0] | same
quoted-rm-operand.read-date.other | `rm "fixture-$(date)"` | T[] U[rm/substitution, rm/substitution] C[0] | T[] U[rm/substitution, rm/substitution] C[0] | same
quoted-beside-redirection.write-redirection.governed | `echo "$(echo fixture > src/main/fixture.ts)" > out/fixture.log` | T[src/main/fixture.ts] U[redirection/substitution] C[0] | T[src/main/fixture.ts] U[redirection/substitution] C[0] | same
quoted-beside-redirection.write-redirection.other | `echo "$(echo fixture > docs/fixture.md)" > out/fixture.log` | T[docs/fixture.md] U[redirection/substitution] C[0] | T[docs/fixture.md] U[redirection/substitution] C[0] | same
quoted-beside-redirection.append-redirection.governed | `echo "$(echo fixture >> src/main/fixture.ts)" > out/fixture.log` | T[src/main/fixture.ts] U[redirection/substitution] C[0] | T[src/main/fixture.ts] U[redirection/substitution] C[0] | same
quoted-beside-redirection.append-redirection.other | `echo "$(echo fixture >> docs/fixture.md)" > out/fixture.log` | T[docs/fixture.md] U[redirection/substitution] C[0] | T[docs/fixture.md] U[redirection/substitution] C[0] | same
quoted-beside-redirection.cp.governed | `echo "$(cp fixture-in.txt src/main/fixture.ts)" > out/fixture.log` | T[src/main/fixture.ts] U[redirection/substitution] C[0] | T[src/main/fixture.ts] U[redirection/substitution] C[0] | same
quoted-beside-redirection.cp.other | `echo "$(cp fixture-in.txt docs/fixture.md)" > out/fixture.log` | T[docs/fixture.md] U[redirection/substitution] C[0] | T[docs/fixture.md] U[redirection/substitution] C[0] | same
quoted-beside-redirection.mv.governed | `echo "$(mv src/main/fixture.ts fixture-out.txt)" > out/fixture.log` | T[src/main/fixture.ts, fixture-out.txt] U[redirection/substitution] C[0] | T[src/main/fixture.ts, fixture-out.txt] U[redirection/substitution] C[0] | same
quoted-beside-redirection.mv.other | `echo "$(mv docs/fixture.md fixture-out.txt)" > out/fixture.log` | T[docs/fixture.md, fixture-out.txt] U[redirection/substitution] C[0] | T[docs/fixture.md, fixture-out.txt] U[redirection/substitution] C[0] | same
quoted-beside-redirection.tee.governed | `echo "$(tee -a src/main/fixture.ts)" > out/fixture.log` | T[src/main/fixture.ts] U[redirection/substitution] C[0] | T[src/main/fixture.ts] U[redirection/substitution] C[0] | same
quoted-beside-redirection.tee.other | `echo "$(tee -a docs/fixture.md)" > out/fixture.log` | T[docs/fixture.md] U[redirection/substitution] C[0] | T[docs/fixture.md] U[redirection/substitution] C[0] | same
quoted-beside-redirection.sed.governed | `echo "$(sed -i s/fixture-a/fixture-b/ src/main/fixture.ts)" > out/fixture.log` | T[src/main/fixture.ts] U[redirection/substitution] C[0] | T[src/main/fixture.ts] U[redirection/substitution] C[0] | same
quoted-beside-redirection.sed.other | `echo "$(sed -i s/fixture-a/fixture-b/ docs/fixture.md)" > out/fixture.log` | T[docs/fixture.md] U[redirection/substitution] C[0] | T[docs/fixture.md] U[redirection/substitution] C[0] | same
quoted-beside-redirection.touch.governed | `echo "$(touch src/main/fixture.ts)" > out/fixture.log` | T[src/main/fixture.ts] U[redirection/substitution] C[0] | T[src/main/fixture.ts] U[redirection/substitution] C[0] | same
quoted-beside-redirection.touch.other | `echo "$(touch docs/fixture.md)" > out/fixture.log` | T[docs/fixture.md] U[redirection/substitution] C[0] | T[docs/fixture.md] U[redirection/substitution] C[0] | same
quoted-beside-redirection.mkdir.governed | `echo "$(mkdir -p src/main/fixture.ts)" > out/fixture.log` | T[src/main/fixture.ts] U[redirection/substitution] C[0] | T[src/main/fixture.ts] U[redirection/substitution] C[0] | same
quoted-beside-redirection.mkdir.other | `echo "$(mkdir -p docs/fixture.md)" > out/fixture.log` | T[docs/fixture.md] U[redirection/substitution] C[0] | T[docs/fixture.md] U[redirection/substitution] C[0] | same
quoted-beside-redirection.rm.governed | `echo "$(rm -f src/main/fixture.ts)" > out/fixture.log` | T[src/main/fixture.ts] U[redirection/substitution] C[0] | T[src/main/fixture.ts] U[redirection/substitution] C[0] | same
quoted-beside-redirection.rm.other | `echo "$(rm -f docs/fixture.md)" > out/fixture.log` | T[docs/fixture.md] U[redirection/substitution] C[0] | T[docs/fixture.md] U[redirection/substitution] C[0] | same
quoted-beside-redirection.read-cat.governed | `echo "$(cat src/main/fixture.ts)" > out/fixture.log` | T[] U[redirection/substitution] C[0] | T[] U[redirection/substitution] C[0] | same
quoted-beside-redirection.read-cat.other | `echo "$(cat docs/fixture.md)" > out/fixture.log` | T[] U[redirection/substitution] C[0] | T[] U[redirection/substitution] C[0] | same
quoted-beside-redirection.read-grep.governed | `echo "$(grep -n fixture src/main/fixture.ts)" > out/fixture.log` | T[] U[redirection/substitution] C[0] | T[] U[redirection/substitution] C[0] | same
quoted-beside-redirection.read-grep.other | `echo "$(grep -n fixture docs/fixture.md)" > out/fixture.log` | T[] U[redirection/substitution] C[0] | T[] U[redirection/substitution] C[0] | same
quoted-beside-redirection.read-ls.governed | `echo "$(ls src/main/fixture.ts)" > out/fixture.log` | T[] U[redirection/substitution] C[0] | T[] U[redirection/substitution] C[0] | same
quoted-beside-redirection.read-ls.other | `echo "$(ls docs/fixture.md)" > out/fixture.log` | T[] U[redirection/substitution] C[0] | T[] U[redirection/substitution] C[0] | same
quoted-beside-redirection.read-sed.governed | `echo "$(sed s/fixture-a/fixture-b/ src/main/fixture.ts)" > out/fixture.log` | T[] U[redirection/substitution] C[0] | T[] U[redirection/substitution] C[0] | same
quoted-beside-redirection.read-sed.other | `echo "$(sed s/fixture-a/fixture-b/ docs/fixture.md)" > out/fixture.log` | T[] U[redirection/substitution] C[0] | T[] U[redirection/substitution] C[0] | same
quoted-beside-redirection.read-test.governed | `echo "$(test -f src/main/fixture.ts)" > out/fixture.log` | T[] U[redirection/substitution] C[0] | T[] U[redirection/substitution] C[0] | same
quoted-beside-redirection.read-test.other | `echo "$(test -f docs/fixture.md)" > out/fixture.log` | T[] U[redirection/substitution] C[0] | T[] U[redirection/substitution] C[0] | same
quoted-beside-redirection.read-echo.governed | `echo "$(echo src/main/fixture.ts)" > out/fixture.log` | T[] U[redirection/substitution] C[0] | T[] U[redirection/substitution] C[0] | same
quoted-beside-redirection.read-echo.other | `echo "$(echo docs/fixture.md)" > out/fixture.log` | T[] U[redirection/substitution] C[0] | T[] U[redirection/substitution] C[0] | same
quoted-beside-redirection.read-revision.governed | `echo "$(git rev-parse HEAD)" > out/fixture.log` | T[] U[redirection/substitution] C[0] | T[] U[redirection/substitution] C[0] | same
quoted-beside-redirection.read-revision.other | `echo "$(git rev-parse HEAD)" > out/fixture.log` | T[] U[redirection/substitution] C[0] | T[] U[redirection/substitution] C[0] | same
quoted-beside-redirection.read-date.governed | `echo "$(date)" > out/fixture.log` | T[] U[redirection/substitution] C[0] | T[] U[redirection/substitution] C[0] | same
quoted-beside-redirection.read-date.other | `echo "$(date)" > out/fixture.log` | T[] U[redirection/substitution] C[0] | T[] U[redirection/substitution] C[0] | same
nested-quoted.write-redirection.governed | `echo "$(echo "$(echo fixture > src/main/fixture.ts)")"` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
nested-quoted.write-redirection.other | `echo "$(echo "$(echo fixture > docs/fixture.md)")"` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
nested-quoted.append-redirection.governed | `echo "$(echo "$(echo fixture >> src/main/fixture.ts)")"` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
nested-quoted.append-redirection.other | `echo "$(echo "$(echo fixture >> docs/fixture.md)")"` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
nested-quoted.cp.governed | `echo "$(echo "$(cp fixture-in.txt src/main/fixture.ts)")"` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
nested-quoted.cp.other | `echo "$(echo "$(cp fixture-in.txt docs/fixture.md)")"` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
nested-quoted.mv.governed | `echo "$(echo "$(mv src/main/fixture.ts fixture-out.txt)")"` | T[src/main/fixture.ts, fixture-out.txt] U[] C[0] | T[src/main/fixture.ts, fixture-out.txt] U[] C[0] | same
nested-quoted.mv.other | `echo "$(echo "$(mv docs/fixture.md fixture-out.txt)")"` | T[docs/fixture.md, fixture-out.txt] U[] C[0] | T[docs/fixture.md, fixture-out.txt] U[] C[0] | same
nested-quoted.tee.governed | `echo "$(echo "$(tee -a src/main/fixture.ts)")"` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
nested-quoted.tee.other | `echo "$(echo "$(tee -a docs/fixture.md)")"` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
nested-quoted.sed.governed | `echo "$(echo "$(sed -i s/fixture-a/fixture-b/ src/main/fixture.ts)")"` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
nested-quoted.sed.other | `echo "$(echo "$(sed -i s/fixture-a/fixture-b/ docs/fixture.md)")"` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
nested-quoted.touch.governed | `echo "$(echo "$(touch src/main/fixture.ts)")"` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
nested-quoted.touch.other | `echo "$(echo "$(touch docs/fixture.md)")"` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
nested-quoted.mkdir.governed | `echo "$(echo "$(mkdir -p src/main/fixture.ts)")"` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
nested-quoted.mkdir.other | `echo "$(echo "$(mkdir -p docs/fixture.md)")"` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
nested-quoted.rm.governed | `echo "$(echo "$(rm -f src/main/fixture.ts)")"` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
nested-quoted.rm.other | `echo "$(echo "$(rm -f docs/fixture.md)")"` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
nested-quoted.read-cat.governed | `echo "$(echo "$(cat src/main/fixture.ts)")"` | T[] U[] C[0] | T[] U[] C[0] | same
nested-quoted.read-cat.other | `echo "$(echo "$(cat docs/fixture.md)")"` | T[] U[] C[0] | T[] U[] C[0] | same
nested-quoted.read-grep.governed | `echo "$(echo "$(grep -n fixture src/main/fixture.ts)")"` | T[] U[] C[0] | T[] U[] C[0] | same
nested-quoted.read-grep.other | `echo "$(echo "$(grep -n fixture docs/fixture.md)")"` | T[] U[] C[0] | T[] U[] C[0] | same
nested-quoted.read-ls.governed | `echo "$(echo "$(ls src/main/fixture.ts)")"` | T[] U[] C[0] | T[] U[] C[0] | same
nested-quoted.read-ls.other | `echo "$(echo "$(ls docs/fixture.md)")"` | T[] U[] C[0] | T[] U[] C[0] | same
nested-quoted.read-sed.governed | `echo "$(echo "$(sed s/fixture-a/fixture-b/ src/main/fixture.ts)")"` | T[] U[] C[0] | T[] U[] C[0] | same
nested-quoted.read-sed.other | `echo "$(echo "$(sed s/fixture-a/fixture-b/ docs/fixture.md)")"` | T[] U[] C[0] | T[] U[] C[0] | same
nested-quoted.read-test.governed | `echo "$(echo "$(test -f src/main/fixture.ts)")"` | T[] U[] C[0] | T[] U[] C[0] | same
nested-quoted.read-test.other | `echo "$(echo "$(test -f docs/fixture.md)")"` | T[] U[] C[0] | T[] U[] C[0] | same
nested-quoted.read-echo.governed | `echo "$(echo "$(echo src/main/fixture.ts)")"` | T[] U[] C[0] | T[] U[] C[0] | same
nested-quoted.read-echo.other | `echo "$(echo "$(echo docs/fixture.md)")"` | T[] U[] C[0] | T[] U[] C[0] | same
nested-quoted.read-revision.governed | `echo "$(echo "$(git rev-parse HEAD)")"` | T[] U[] C[0] | T[] U[] C[0] | same
nested-quoted.read-revision.other | `echo "$(echo "$(git rev-parse HEAD)")"` | T[] U[] C[0] | T[] U[] C[0] | same
nested-quoted.read-date.governed | `echo "$(echo "$(date)")"` | T[] U[] C[0] | T[] U[] C[0] | same
nested-quoted.read-date.other | `echo "$(echo "$(date)")"` | T[] U[] C[0] | T[] U[] C[0] | same
nested-in-unquoted.write-redirection.governed | `FIXTURE=$(echo "$(echo fixture > src/main/fixture.ts)")` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
nested-in-unquoted.write-redirection.other | `FIXTURE=$(echo "$(echo fixture > docs/fixture.md)")` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
nested-in-unquoted.append-redirection.governed | `FIXTURE=$(echo "$(echo fixture >> src/main/fixture.ts)")` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
nested-in-unquoted.append-redirection.other | `FIXTURE=$(echo "$(echo fixture >> docs/fixture.md)")` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
nested-in-unquoted.cp.governed | `FIXTURE=$(echo "$(cp fixture-in.txt src/main/fixture.ts)")` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
nested-in-unquoted.cp.other | `FIXTURE=$(echo "$(cp fixture-in.txt docs/fixture.md)")` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
nested-in-unquoted.mv.governed | `FIXTURE=$(echo "$(mv src/main/fixture.ts fixture-out.txt)")` | T[src/main/fixture.ts, fixture-out.txt] U[] C[0] | T[src/main/fixture.ts, fixture-out.txt] U[] C[0] | same
nested-in-unquoted.mv.other | `FIXTURE=$(echo "$(mv docs/fixture.md fixture-out.txt)")` | T[docs/fixture.md, fixture-out.txt] U[] C[0] | T[docs/fixture.md, fixture-out.txt] U[] C[0] | same
nested-in-unquoted.tee.governed | `FIXTURE=$(echo "$(tee -a src/main/fixture.ts)")` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
nested-in-unquoted.tee.other | `FIXTURE=$(echo "$(tee -a docs/fixture.md)")` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
nested-in-unquoted.sed.governed | `FIXTURE=$(echo "$(sed -i s/fixture-a/fixture-b/ src/main/fixture.ts)")` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
nested-in-unquoted.sed.other | `FIXTURE=$(echo "$(sed -i s/fixture-a/fixture-b/ docs/fixture.md)")` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
nested-in-unquoted.touch.governed | `FIXTURE=$(echo "$(touch src/main/fixture.ts)")` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
nested-in-unquoted.touch.other | `FIXTURE=$(echo "$(touch docs/fixture.md)")` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
nested-in-unquoted.mkdir.governed | `FIXTURE=$(echo "$(mkdir -p src/main/fixture.ts)")` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
nested-in-unquoted.mkdir.other | `FIXTURE=$(echo "$(mkdir -p docs/fixture.md)")` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
nested-in-unquoted.rm.governed | `FIXTURE=$(echo "$(rm -f src/main/fixture.ts)")` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
nested-in-unquoted.rm.other | `FIXTURE=$(echo "$(rm -f docs/fixture.md)")` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
nested-in-unquoted.read-cat.governed | `FIXTURE=$(echo "$(cat src/main/fixture.ts)")` | T[] U[] C[0] | T[] U[] C[0] | same
nested-in-unquoted.read-cat.other | `FIXTURE=$(echo "$(cat docs/fixture.md)")` | T[] U[] C[0] | T[] U[] C[0] | same
nested-in-unquoted.read-grep.governed | `FIXTURE=$(echo "$(grep -n fixture src/main/fixture.ts)")` | T[] U[] C[0] | T[] U[] C[0] | same
nested-in-unquoted.read-grep.other | `FIXTURE=$(echo "$(grep -n fixture docs/fixture.md)")` | T[] U[] C[0] | T[] U[] C[0] | same
nested-in-unquoted.read-ls.governed | `FIXTURE=$(echo "$(ls src/main/fixture.ts)")` | T[] U[] C[0] | T[] U[] C[0] | same
nested-in-unquoted.read-ls.other | `FIXTURE=$(echo "$(ls docs/fixture.md)")` | T[] U[] C[0] | T[] U[] C[0] | same
nested-in-unquoted.read-sed.governed | `FIXTURE=$(echo "$(sed s/fixture-a/fixture-b/ src/main/fixture.ts)")` | T[] U[] C[0] | T[] U[] C[0] | same
nested-in-unquoted.read-sed.other | `FIXTURE=$(echo "$(sed s/fixture-a/fixture-b/ docs/fixture.md)")` | T[] U[] C[0] | T[] U[] C[0] | same
nested-in-unquoted.read-test.governed | `FIXTURE=$(echo "$(test -f src/main/fixture.ts)")` | T[] U[] C[0] | T[] U[] C[0] | same
nested-in-unquoted.read-test.other | `FIXTURE=$(echo "$(test -f docs/fixture.md)")` | T[] U[] C[0] | T[] U[] C[0] | same
nested-in-unquoted.read-echo.governed | `FIXTURE=$(echo "$(echo src/main/fixture.ts)")` | T[] U[] C[0] | T[] U[] C[0] | same
nested-in-unquoted.read-echo.other | `FIXTURE=$(echo "$(echo docs/fixture.md)")` | T[] U[] C[0] | T[] U[] C[0] | same
nested-in-unquoted.read-revision.governed | `FIXTURE=$(echo "$(git rev-parse HEAD)")` | T[] U[] C[0] | T[] U[] C[0] | same
nested-in-unquoted.read-revision.other | `FIXTURE=$(echo "$(git rev-parse HEAD)")` | T[] U[] C[0] | T[] U[] C[0] | same
nested-in-unquoted.read-date.governed | `FIXTURE=$(echo "$(date)")` | T[] U[] C[0] | T[] U[] C[0] | same
nested-in-unquoted.read-date.other | `FIXTURE=$(echo "$(date)")` | T[] U[] C[0] | T[] U[] C[0] | same
nested-backtick-in-quoted.write-redirection.governed | `echo "$(echo `echo fixture > src/main/fixture.ts`)"` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
nested-backtick-in-quoted.write-redirection.other | `echo "$(echo `echo fixture > docs/fixture.md`)"` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
nested-backtick-in-quoted.append-redirection.governed | `echo "$(echo `echo fixture >> src/main/fixture.ts`)"` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
nested-backtick-in-quoted.append-redirection.other | `echo "$(echo `echo fixture >> docs/fixture.md`)"` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
nested-backtick-in-quoted.cp.governed | `echo "$(echo `cp fixture-in.txt src/main/fixture.ts`)"` | T[] U[at least one cp] C[0] | T[] U[cp/substitution, cp/substitution] C[0] | same
nested-backtick-in-quoted.cp.other | `echo "$(echo `cp fixture-in.txt docs/fixture.md`)"` | T[] U[at least one cp] C[0] | T[] U[cp/substitution, cp/substitution] C[0] | same
nested-backtick-in-quoted.mv.governed | `echo "$(echo `mv src/main/fixture.ts fixture-out.txt`)"` | T[] U[at least one mv] C[0] | T[] U[mv/substitution, mv/substitution, mv/substitution] C[0] | same
nested-backtick-in-quoted.mv.other | `echo "$(echo `mv docs/fixture.md fixture-out.txt`)"` | T[] U[at least one mv] C[0] | T[] U[mv/substitution, mv/substitution, mv/substitution] C[0] | same
nested-backtick-in-quoted.tee.governed | `echo "$(echo `tee -a src/main/fixture.ts`)"` | T[] U[at least one tee] C[0] | T[] U[tee/substitution, tee/substitution] C[0] | same
nested-backtick-in-quoted.tee.other | `echo "$(echo `tee -a docs/fixture.md`)"` | T[] U[at least one tee] C[0] | T[] U[tee/substitution, tee/substitution] C[0] | same
nested-backtick-in-quoted.sed.governed | `echo "$(echo `sed -i s/fixture-a/fixture-b/ src/main/fixture.ts`)"` | T[] U[at least one sed] C[0] | T[] U[sed/substitution, sed/substitution] C[0] | same
nested-backtick-in-quoted.sed.other | `echo "$(echo `sed -i s/fixture-a/fixture-b/ docs/fixture.md`)"` | T[] U[at least one sed] C[0] | T[] U[sed/substitution, sed/substitution] C[0] | same
nested-backtick-in-quoted.touch.governed | `echo "$(echo `touch src/main/fixture.ts`)"` | T[] U[at least one touch] C[0] | T[] U[touch/substitution, touch/substitution] C[0] | same
nested-backtick-in-quoted.touch.other | `echo "$(echo `touch docs/fixture.md`)"` | T[] U[at least one touch] C[0] | T[] U[touch/substitution, touch/substitution] C[0] | same
nested-backtick-in-quoted.mkdir.governed | `echo "$(echo `mkdir -p src/main/fixture.ts`)"` | T[] U[at least one mkdir] C[0] | T[] U[mkdir/substitution, mkdir/substitution] C[0] | same
nested-backtick-in-quoted.mkdir.other | `echo "$(echo `mkdir -p docs/fixture.md`)"` | T[] U[at least one mkdir] C[0] | T[] U[mkdir/substitution, mkdir/substitution] C[0] | same
nested-backtick-in-quoted.rm.governed | `echo "$(echo `rm -f src/main/fixture.ts`)"` | T[] U[at least one rm] C[0] | T[] U[rm/substitution, rm/substitution] C[0] | same
nested-backtick-in-quoted.rm.other | `echo "$(echo `rm -f docs/fixture.md`)"` | T[] U[at least one rm] C[0] | T[] U[rm/substitution, rm/substitution] C[0] | same
nested-backtick-in-quoted.read-cat.governed | `echo "$(echo `cat src/main/fixture.ts`)"` | T[] U[] C[0] | T[] U[] C[0] | same
nested-backtick-in-quoted.read-cat.other | `echo "$(echo `cat docs/fixture.md`)"` | T[] U[] C[0] | T[] U[] C[0] | same
nested-backtick-in-quoted.read-grep.governed | `echo "$(echo `grep -n fixture src/main/fixture.ts`)"` | T[] U[] C[0] | T[] U[] C[0] | same
nested-backtick-in-quoted.read-grep.other | `echo "$(echo `grep -n fixture docs/fixture.md`)"` | T[] U[] C[0] | T[] U[] C[0] | same
nested-backtick-in-quoted.read-ls.governed | `echo "$(echo `ls src/main/fixture.ts`)"` | T[] U[] C[0] | T[] U[] C[0] | same
nested-backtick-in-quoted.read-ls.other | `echo "$(echo `ls docs/fixture.md`)"` | T[] U[] C[0] | T[] U[] C[0] | same
nested-backtick-in-quoted.read-sed.governed | `echo "$(echo `sed s/fixture-a/fixture-b/ src/main/fixture.ts`)"` | T[] U[] C[0] | T[] U[] C[0] | same
nested-backtick-in-quoted.read-sed.other | `echo "$(echo `sed s/fixture-a/fixture-b/ docs/fixture.md`)"` | T[] U[] C[0] | T[] U[] C[0] | same
nested-backtick-in-quoted.read-test.governed | `echo "$(echo `test -f src/main/fixture.ts`)"` | T[] U[] C[0] | T[] U[] C[0] | same
nested-backtick-in-quoted.read-test.other | `echo "$(echo `test -f docs/fixture.md`)"` | T[] U[] C[0] | T[] U[] C[0] | same
nested-backtick-in-quoted.read-echo.governed | `echo "$(echo `echo src/main/fixture.ts`)"` | T[] U[] C[0] | T[] U[] C[0] | same
nested-backtick-in-quoted.read-echo.other | `echo "$(echo `echo docs/fixture.md`)"` | T[] U[] C[0] | T[] U[] C[0] | same
nested-backtick-in-quoted.read-revision.governed | `echo "$(echo `git rev-parse HEAD`)"` | T[] U[] C[0] | T[] U[] C[0] | same
nested-backtick-in-quoted.read-revision.other | `echo "$(echo `git rev-parse HEAD`)"` | T[] U[] C[0] | T[] U[] C[0] | same
nested-backtick-in-quoted.read-date.governed | `echo "$(echo `date`)"` | T[] U[] C[0] | T[] U[] C[0] | same
nested-backtick-in-quoted.read-date.other | `echo "$(echo `date`)"` | T[] U[] C[0] | T[] U[] C[0] | same
nested-escaped-backtick.write-redirection.governed | `echo "`echo \`echo fixture > src/main/fixture.ts\``"` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
nested-escaped-backtick.write-redirection.other | `echo "`echo \`echo fixture > docs/fixture.md\``"` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
nested-escaped-backtick.append-redirection.governed | `echo "`echo \`echo fixture >> src/main/fixture.ts\``"` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
nested-escaped-backtick.append-redirection.other | `echo "`echo \`echo fixture >> docs/fixture.md\``"` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
nested-escaped-backtick.cp.governed | `echo "`echo \`cp fixture-in.txt src/main/fixture.ts\``"` | T[] U[at least one cp] C[0] | T[] U[cp/substitution, cp/substitution] C[0] | same
nested-escaped-backtick.cp.other | `echo "`echo \`cp fixture-in.txt docs/fixture.md\``"` | T[] U[at least one cp] C[0] | T[] U[cp/substitution, cp/substitution] C[0] | same
nested-escaped-backtick.mv.governed | `echo "`echo \`mv src/main/fixture.ts fixture-out.txt\``"` | T[] U[at least one mv] C[0] | T[] U[mv/substitution, mv/substitution, mv/substitution] C[0] | same
nested-escaped-backtick.mv.other | `echo "`echo \`mv docs/fixture.md fixture-out.txt\``"` | T[] U[at least one mv] C[0] | T[] U[mv/substitution, mv/substitution, mv/substitution] C[0] | same
nested-escaped-backtick.tee.governed | `echo "`echo \`tee -a src/main/fixture.ts\``"` | T[] U[at least one tee] C[0] | T[] U[tee/substitution, tee/substitution] C[0] | same
nested-escaped-backtick.tee.other | `echo "`echo \`tee -a docs/fixture.md\``"` | T[] U[at least one tee] C[0] | T[] U[tee/substitution, tee/substitution] C[0] | same
nested-escaped-backtick.sed.governed | `echo "`echo \`sed -i s/fixture-a/fixture-b/ src/main/fixture.ts\``"` | T[] U[at least one sed] C[0] | T[] U[sed/substitution, sed/substitution] C[0] | same
nested-escaped-backtick.sed.other | `echo "`echo \`sed -i s/fixture-a/fixture-b/ docs/fixture.md\``"` | T[] U[at least one sed] C[0] | T[] U[sed/substitution, sed/substitution] C[0] | same
nested-escaped-backtick.touch.governed | `echo "`echo \`touch src/main/fixture.ts\``"` | T[] U[at least one touch] C[0] | T[] U[touch/substitution, touch/substitution] C[0] | same
nested-escaped-backtick.touch.other | `echo "`echo \`touch docs/fixture.md\``"` | T[] U[at least one touch] C[0] | T[] U[touch/substitution, touch/substitution] C[0] | same
nested-escaped-backtick.mkdir.governed | `echo "`echo \`mkdir -p src/main/fixture.ts\``"` | T[] U[at least one mkdir] C[0] | T[] U[mkdir/substitution, mkdir/substitution] C[0] | same
nested-escaped-backtick.mkdir.other | `echo "`echo \`mkdir -p docs/fixture.md\``"` | T[] U[at least one mkdir] C[0] | T[] U[mkdir/substitution, mkdir/substitution] C[0] | same
nested-escaped-backtick.rm.governed | `echo "`echo \`rm -f src/main/fixture.ts\``"` | T[] U[at least one rm] C[0] | T[] U[rm/substitution, rm/substitution] C[0] | same
nested-escaped-backtick.rm.other | `echo "`echo \`rm -f docs/fixture.md\``"` | T[] U[at least one rm] C[0] | T[] U[rm/substitution, rm/substitution] C[0] | same
nested-escaped-backtick.read-cat.governed | `echo "`echo \`cat src/main/fixture.ts\``"` | T[] U[] C[0] | T[] U[] C[0] | same
nested-escaped-backtick.read-cat.other | `echo "`echo \`cat docs/fixture.md\``"` | T[] U[] C[0] | T[] U[] C[0] | same
nested-escaped-backtick.read-grep.governed | `echo "`echo \`grep -n fixture src/main/fixture.ts\``"` | T[] U[] C[0] | T[] U[] C[0] | same
nested-escaped-backtick.read-grep.other | `echo "`echo \`grep -n fixture docs/fixture.md\``"` | T[] U[] C[0] | T[] U[] C[0] | same
nested-escaped-backtick.read-ls.governed | `echo "`echo \`ls src/main/fixture.ts\``"` | T[] U[] C[0] | T[] U[] C[0] | same
nested-escaped-backtick.read-ls.other | `echo "`echo \`ls docs/fixture.md\``"` | T[] U[] C[0] | T[] U[] C[0] | same
nested-escaped-backtick.read-sed.governed | `echo "`echo \`sed s/fixture-a/fixture-b/ src/main/fixture.ts\``"` | T[] U[] C[0] | T[] U[] C[0] | same
nested-escaped-backtick.read-sed.other | `echo "`echo \`sed s/fixture-a/fixture-b/ docs/fixture.md\``"` | T[] U[] C[0] | T[] U[] C[0] | same
nested-escaped-backtick.read-test.governed | `echo "`echo \`test -f src/main/fixture.ts\``"` | T[] U[] C[0] | T[] U[] C[0] | same
nested-escaped-backtick.read-test.other | `echo "`echo \`test -f docs/fixture.md\``"` | T[] U[] C[0] | T[] U[] C[0] | same
nested-escaped-backtick.read-echo.governed | `echo "`echo \`echo src/main/fixture.ts\``"` | T[] U[] C[0] | T[] U[] C[0] | same
nested-escaped-backtick.read-echo.other | `echo "`echo \`echo docs/fixture.md\``"` | T[] U[] C[0] | T[] U[] C[0] | same
nested-escaped-backtick.read-revision.governed | `echo "`echo \`git rev-parse HEAD\``"` | T[] U[] C[0] | T[] U[] C[0] | same
nested-escaped-backtick.read-revision.other | `echo "`echo \`git rev-parse HEAD\``"` | T[] U[] C[0] | T[] U[] C[0] | same
nested-escaped-backtick.read-date.governed | `echo "`echo \`date\``"` | T[] U[] C[0] | T[] U[] C[0] | same
nested-escaped-backtick.read-date.other | `echo "`echo \`date\``"` | T[] U[] C[0] | T[] U[] C[0] | same
body-pipe.write-redirection.governed | `echo "$(echo fixture | echo fixture > src/main/fixture.ts)"` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
body-pipe.write-redirection.other | `echo "$(echo fixture | echo fixture > docs/fixture.md)"` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
body-pipe.append-redirection.governed | `echo "$(echo fixture | echo fixture >> src/main/fixture.ts)"` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
body-pipe.append-redirection.other | `echo "$(echo fixture | echo fixture >> docs/fixture.md)"` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
body-pipe.cp.governed | `echo "$(echo fixture | cp fixture-in.txt src/main/fixture.ts)"` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
body-pipe.cp.other | `echo "$(echo fixture | cp fixture-in.txt docs/fixture.md)"` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
body-pipe.mv.governed | `echo "$(echo fixture | mv src/main/fixture.ts fixture-out.txt)"` | T[src/main/fixture.ts, fixture-out.txt] U[] C[0] | T[src/main/fixture.ts, fixture-out.txt] U[] C[0] | same
body-pipe.mv.other | `echo "$(echo fixture | mv docs/fixture.md fixture-out.txt)"` | T[docs/fixture.md, fixture-out.txt] U[] C[0] | T[docs/fixture.md, fixture-out.txt] U[] C[0] | same
body-pipe.tee.governed | `echo "$(echo fixture | tee -a src/main/fixture.ts)"` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
body-pipe.tee.other | `echo "$(echo fixture | tee -a docs/fixture.md)"` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
body-pipe.sed.governed | `echo "$(echo fixture | sed -i s/fixture-a/fixture-b/ src/main/fixture.ts)"` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
body-pipe.sed.other | `echo "$(echo fixture | sed -i s/fixture-a/fixture-b/ docs/fixture.md)"` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
body-pipe.touch.governed | `echo "$(echo fixture | touch src/main/fixture.ts)"` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
body-pipe.touch.other | `echo "$(echo fixture | touch docs/fixture.md)"` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
body-pipe.mkdir.governed | `echo "$(echo fixture | mkdir -p src/main/fixture.ts)"` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
body-pipe.mkdir.other | `echo "$(echo fixture | mkdir -p docs/fixture.md)"` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
body-pipe.rm.governed | `echo "$(echo fixture | rm -f src/main/fixture.ts)"` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
body-pipe.rm.other | `echo "$(echo fixture | rm -f docs/fixture.md)"` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
body-pipe.read-cat.governed | `echo "$(echo fixture | cat src/main/fixture.ts)"` | T[] U[] C[0] | T[] U[] C[0] | same
body-pipe.read-cat.other | `echo "$(echo fixture | cat docs/fixture.md)"` | T[] U[] C[0] | T[] U[] C[0] | same
body-pipe.read-grep.governed | `echo "$(echo fixture | grep -n fixture src/main/fixture.ts)"` | T[] U[] C[0] | T[] U[] C[0] | same
body-pipe.read-grep.other | `echo "$(echo fixture | grep -n fixture docs/fixture.md)"` | T[] U[] C[0] | T[] U[] C[0] | same
body-pipe.read-ls.governed | `echo "$(echo fixture | ls src/main/fixture.ts)"` | T[] U[] C[0] | T[] U[] C[0] | same
body-pipe.read-ls.other | `echo "$(echo fixture | ls docs/fixture.md)"` | T[] U[] C[0] | T[] U[] C[0] | same
body-pipe.read-sed.governed | `echo "$(echo fixture | sed s/fixture-a/fixture-b/ src/main/fixture.ts)"` | T[] U[] C[0] | T[] U[] C[0] | same
body-pipe.read-sed.other | `echo "$(echo fixture | sed s/fixture-a/fixture-b/ docs/fixture.md)"` | T[] U[] C[0] | T[] U[] C[0] | same
body-pipe.read-test.governed | `echo "$(echo fixture | test -f src/main/fixture.ts)"` | T[] U[] C[0] | T[] U[] C[0] | same
body-pipe.read-test.other | `echo "$(echo fixture | test -f docs/fixture.md)"` | T[] U[] C[0] | T[] U[] C[0] | same
body-pipe.read-echo.governed | `echo "$(echo fixture | echo src/main/fixture.ts)"` | T[] U[] C[0] | T[] U[] C[0] | same
body-pipe.read-echo.other | `echo "$(echo fixture | echo docs/fixture.md)"` | T[] U[] C[0] | T[] U[] C[0] | same
body-pipe.read-revision.governed | `echo "$(echo fixture | git rev-parse HEAD)"` | T[] U[] C[0] | T[] U[] C[0] | same
body-pipe.read-revision.other | `echo "$(echo fixture | git rev-parse HEAD)"` | T[] U[] C[0] | T[] U[] C[0] | same
body-pipe.read-date.governed | `echo "$(echo fixture | date)"` | T[] U[] C[0] | T[] U[] C[0] | same
body-pipe.read-date.other | `echo "$(echo fixture | date)"` | T[] U[] C[0] | T[] U[] C[0] | same
body-list.write-redirection.governed | `echo "$(true && echo fixture > src/main/fixture.ts)"` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
body-list.write-redirection.other | `echo "$(true && echo fixture > docs/fixture.md)"` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
body-list.append-redirection.governed | `echo "$(true && echo fixture >> src/main/fixture.ts)"` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
body-list.append-redirection.other | `echo "$(true && echo fixture >> docs/fixture.md)"` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
body-list.cp.governed | `echo "$(true && cp fixture-in.txt src/main/fixture.ts)"` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
body-list.cp.other | `echo "$(true && cp fixture-in.txt docs/fixture.md)"` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
body-list.mv.governed | `echo "$(true && mv src/main/fixture.ts fixture-out.txt)"` | T[src/main/fixture.ts, fixture-out.txt] U[] C[0] | T[src/main/fixture.ts, fixture-out.txt] U[] C[0] | same
body-list.mv.other | `echo "$(true && mv docs/fixture.md fixture-out.txt)"` | T[docs/fixture.md, fixture-out.txt] U[] C[0] | T[docs/fixture.md, fixture-out.txt] U[] C[0] | same
body-list.tee.governed | `echo "$(true && tee -a src/main/fixture.ts)"` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
body-list.tee.other | `echo "$(true && tee -a docs/fixture.md)"` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
body-list.sed.governed | `echo "$(true && sed -i s/fixture-a/fixture-b/ src/main/fixture.ts)"` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
body-list.sed.other | `echo "$(true && sed -i s/fixture-a/fixture-b/ docs/fixture.md)"` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
body-list.touch.governed | `echo "$(true && touch src/main/fixture.ts)"` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
body-list.touch.other | `echo "$(true && touch docs/fixture.md)"` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
body-list.mkdir.governed | `echo "$(true && mkdir -p src/main/fixture.ts)"` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
body-list.mkdir.other | `echo "$(true && mkdir -p docs/fixture.md)"` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
body-list.rm.governed | `echo "$(true && rm -f src/main/fixture.ts)"` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
body-list.rm.other | `echo "$(true && rm -f docs/fixture.md)"` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
body-list.read-cat.governed | `echo "$(true && cat src/main/fixture.ts)"` | T[] U[] C[0] | T[] U[] C[0] | same
body-list.read-cat.other | `echo "$(true && cat docs/fixture.md)"` | T[] U[] C[0] | T[] U[] C[0] | same
body-list.read-grep.governed | `echo "$(true && grep -n fixture src/main/fixture.ts)"` | T[] U[] C[0] | T[] U[] C[0] | same
body-list.read-grep.other | `echo "$(true && grep -n fixture docs/fixture.md)"` | T[] U[] C[0] | T[] U[] C[0] | same
body-list.read-ls.governed | `echo "$(true && ls src/main/fixture.ts)"` | T[] U[] C[0] | T[] U[] C[0] | same
body-list.read-ls.other | `echo "$(true && ls docs/fixture.md)"` | T[] U[] C[0] | T[] U[] C[0] | same
body-list.read-sed.governed | `echo "$(true && sed s/fixture-a/fixture-b/ src/main/fixture.ts)"` | T[] U[] C[0] | T[] U[] C[0] | same
body-list.read-sed.other | `echo "$(true && sed s/fixture-a/fixture-b/ docs/fixture.md)"` | T[] U[] C[0] | T[] U[] C[0] | same
body-list.read-test.governed | `echo "$(true && test -f src/main/fixture.ts)"` | T[] U[] C[0] | T[] U[] C[0] | same
body-list.read-test.other | `echo "$(true && test -f docs/fixture.md)"` | T[] U[] C[0] | T[] U[] C[0] | same
body-list.read-echo.governed | `echo "$(true && echo src/main/fixture.ts)"` | T[] U[] C[0] | T[] U[] C[0] | same
body-list.read-echo.other | `echo "$(true && echo docs/fixture.md)"` | T[] U[] C[0] | T[] U[] C[0] | same
body-list.read-revision.governed | `echo "$(true && git rev-parse HEAD)"` | T[] U[] C[0] | T[] U[] C[0] | same
body-list.read-revision.other | `echo "$(true && git rev-parse HEAD)"` | T[] U[] C[0] | T[] U[] C[0] | same
body-list.read-date.governed | `echo "$(true && date)"` | T[] U[] C[0] | T[] U[] C[0] | same
body-list.read-date.other | `echo "$(true && date)"` | T[] U[] C[0] | T[] U[] C[0] | same
body-subshell.write-redirection.governed | `echo "$( (echo fixture > src/main/fixture.ts) )"` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
body-subshell.write-redirection.other | `echo "$( (echo fixture > docs/fixture.md) )"` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
body-subshell.append-redirection.governed | `echo "$( (echo fixture >> src/main/fixture.ts) )"` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
body-subshell.append-redirection.other | `echo "$( (echo fixture >> docs/fixture.md) )"` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
body-subshell.cp.governed | `echo "$( (cp fixture-in.txt src/main/fixture.ts) )"` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
body-subshell.cp.other | `echo "$( (cp fixture-in.txt docs/fixture.md) )"` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
body-subshell.mv.governed | `echo "$( (mv src/main/fixture.ts fixture-out.txt) )"` | T[src/main/fixture.ts, fixture-out.txt] U[] C[0] | T[src/main/fixture.ts, fixture-out.txt] U[] C[0] | same
body-subshell.mv.other | `echo "$( (mv docs/fixture.md fixture-out.txt) )"` | T[docs/fixture.md, fixture-out.txt] U[] C[0] | T[docs/fixture.md, fixture-out.txt] U[] C[0] | same
body-subshell.tee.governed | `echo "$( (tee -a src/main/fixture.ts) )"` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
body-subshell.tee.other | `echo "$( (tee -a docs/fixture.md) )"` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
body-subshell.sed.governed | `echo "$( (sed -i s/fixture-a/fixture-b/ src/main/fixture.ts) )"` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
body-subshell.sed.other | `echo "$( (sed -i s/fixture-a/fixture-b/ docs/fixture.md) )"` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
body-subshell.touch.governed | `echo "$( (touch src/main/fixture.ts) )"` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
body-subshell.touch.other | `echo "$( (touch docs/fixture.md) )"` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
body-subshell.mkdir.governed | `echo "$( (mkdir -p src/main/fixture.ts) )"` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
body-subshell.mkdir.other | `echo "$( (mkdir -p docs/fixture.md) )"` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
body-subshell.rm.governed | `echo "$( (rm -f src/main/fixture.ts) )"` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
body-subshell.rm.other | `echo "$( (rm -f docs/fixture.md) )"` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
body-subshell.read-cat.governed | `echo "$( (cat src/main/fixture.ts) )"` | T[] U[] C[0] | T[] U[] C[0] | same
body-subshell.read-cat.other | `echo "$( (cat docs/fixture.md) )"` | T[] U[] C[0] | T[] U[] C[0] | same
body-subshell.read-grep.governed | `echo "$( (grep -n fixture src/main/fixture.ts) )"` | T[] U[] C[0] | T[] U[] C[0] | same
body-subshell.read-grep.other | `echo "$( (grep -n fixture docs/fixture.md) )"` | T[] U[] C[0] | T[] U[] C[0] | same
body-subshell.read-ls.governed | `echo "$( (ls src/main/fixture.ts) )"` | T[] U[] C[0] | T[] U[] C[0] | same
body-subshell.read-ls.other | `echo "$( (ls docs/fixture.md) )"` | T[] U[] C[0] | T[] U[] C[0] | same
body-subshell.read-sed.governed | `echo "$( (sed s/fixture-a/fixture-b/ src/main/fixture.ts) )"` | T[] U[] C[0] | T[] U[] C[0] | same
body-subshell.read-sed.other | `echo "$( (sed s/fixture-a/fixture-b/ docs/fixture.md) )"` | T[] U[] C[0] | T[] U[] C[0] | same
body-subshell.read-test.governed | `echo "$( (test -f src/main/fixture.ts) )"` | T[] U[] C[0] | T[] U[] C[0] | same
body-subshell.read-test.other | `echo "$( (test -f docs/fixture.md) )"` | T[] U[] C[0] | T[] U[] C[0] | same
body-subshell.read-echo.governed | `echo "$( (echo src/main/fixture.ts) )"` | T[] U[] C[0] | T[] U[] C[0] | same
body-subshell.read-echo.other | `echo "$( (echo docs/fixture.md) )"` | T[] U[] C[0] | T[] U[] C[0] | same
body-subshell.read-revision.governed | `echo "$( (git rev-parse HEAD) )"` | T[] U[] C[0] | T[] U[] C[0] | same
body-subshell.read-revision.other | `echo "$( (git rev-parse HEAD) )"` | T[] U[] C[0] | T[] U[] C[0] | same
body-subshell.read-date.governed | `echo "$( (date) )"` | T[] U[] C[0] | T[] U[] C[0] | same
body-subshell.read-date.other | `echo "$( (date) )"` | T[] U[] C[0] | T[] U[] C[0] | same
body-group.write-redirection.governed | `echo "$({ echo fixture > src/main/fixture.ts; })"` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
body-group.write-redirection.other | `echo "$({ echo fixture > docs/fixture.md; })"` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
body-group.append-redirection.governed | `echo "$({ echo fixture >> src/main/fixture.ts; })"` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
body-group.append-redirection.other | `echo "$({ echo fixture >> docs/fixture.md; })"` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
body-group.cp.governed | `echo "$({ cp fixture-in.txt src/main/fixture.ts; })"` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
body-group.cp.other | `echo "$({ cp fixture-in.txt docs/fixture.md; })"` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
body-group.mv.governed | `echo "$({ mv src/main/fixture.ts fixture-out.txt; })"` | T[src/main/fixture.ts, fixture-out.txt] U[] C[0] | T[src/main/fixture.ts, fixture-out.txt] U[] C[0] | same
body-group.mv.other | `echo "$({ mv docs/fixture.md fixture-out.txt; })"` | T[docs/fixture.md, fixture-out.txt] U[] C[0] | T[docs/fixture.md, fixture-out.txt] U[] C[0] | same
body-group.tee.governed | `echo "$({ tee -a src/main/fixture.ts; })"` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
body-group.tee.other | `echo "$({ tee -a docs/fixture.md; })"` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
body-group.sed.governed | `echo "$({ sed -i s/fixture-a/fixture-b/ src/main/fixture.ts; })"` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
body-group.sed.other | `echo "$({ sed -i s/fixture-a/fixture-b/ docs/fixture.md; })"` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
body-group.touch.governed | `echo "$({ touch src/main/fixture.ts; })"` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
body-group.touch.other | `echo "$({ touch docs/fixture.md; })"` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
body-group.mkdir.governed | `echo "$({ mkdir -p src/main/fixture.ts; })"` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
body-group.mkdir.other | `echo "$({ mkdir -p docs/fixture.md; })"` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
body-group.rm.governed | `echo "$({ rm -f src/main/fixture.ts; })"` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
body-group.rm.other | `echo "$({ rm -f docs/fixture.md; })"` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
body-group.read-cat.governed | `echo "$({ cat src/main/fixture.ts; })"` | T[] U[] C[0] | T[] U[] C[0] | same
body-group.read-cat.other | `echo "$({ cat docs/fixture.md; })"` | T[] U[] C[0] | T[] U[] C[0] | same
body-group.read-grep.governed | `echo "$({ grep -n fixture src/main/fixture.ts; })"` | T[] U[] C[0] | T[] U[] C[0] | same
body-group.read-grep.other | `echo "$({ grep -n fixture docs/fixture.md; })"` | T[] U[] C[0] | T[] U[] C[0] | same
body-group.read-ls.governed | `echo "$({ ls src/main/fixture.ts; })"` | T[] U[] C[0] | T[] U[] C[0] | same
body-group.read-ls.other | `echo "$({ ls docs/fixture.md; })"` | T[] U[] C[0] | T[] U[] C[0] | same
body-group.read-sed.governed | `echo "$({ sed s/fixture-a/fixture-b/ src/main/fixture.ts; })"` | T[] U[] C[0] | T[] U[] C[0] | same
body-group.read-sed.other | `echo "$({ sed s/fixture-a/fixture-b/ docs/fixture.md; })"` | T[] U[] C[0] | T[] U[] C[0] | same
body-group.read-test.governed | `echo "$({ test -f src/main/fixture.ts; })"` | T[] U[] C[0] | T[] U[] C[0] | same
body-group.read-test.other | `echo "$({ test -f docs/fixture.md; })"` | T[] U[] C[0] | T[] U[] C[0] | same
body-group.read-echo.governed | `echo "$({ echo src/main/fixture.ts; })"` | T[] U[] C[0] | T[] U[] C[0] | same
body-group.read-echo.other | `echo "$({ echo docs/fixture.md; })"` | T[] U[] C[0] | T[] U[] C[0] | same
body-group.read-revision.governed | `echo "$({ git rev-parse HEAD; })"` | T[] U[] C[0] | T[] U[] C[0] | same
body-group.read-revision.other | `echo "$({ git rev-parse HEAD; })"` | T[] U[] C[0] | T[] U[] C[0] | same
body-group.read-date.governed | `echo "$({ date; })"` | T[] U[] C[0] | T[] U[] C[0] | same
body-group.read-date.other | `echo "$({ date; })"` | T[] U[] C[0] | T[] U[] C[0] | same
body-after-apostrophe.write-redirection.governed | `FIXTURE="$(echo "fixture's"; echo fixture > src/main/fixture.ts)"` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
body-after-apostrophe.write-redirection.other | `FIXTURE="$(echo "fixture's"; echo fixture > docs/fixture.md)"` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
body-after-apostrophe.append-redirection.governed | `FIXTURE="$(echo "fixture's"; echo fixture >> src/main/fixture.ts)"` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
body-after-apostrophe.append-redirection.other | `FIXTURE="$(echo "fixture's"; echo fixture >> docs/fixture.md)"` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
body-after-apostrophe.cp.governed | `FIXTURE="$(echo "fixture's"; cp fixture-in.txt src/main/fixture.ts)"` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
body-after-apostrophe.cp.other | `FIXTURE="$(echo "fixture's"; cp fixture-in.txt docs/fixture.md)"` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
body-after-apostrophe.mv.governed | `FIXTURE="$(echo "fixture's"; mv src/main/fixture.ts fixture-out.txt)"` | T[src/main/fixture.ts, fixture-out.txt] U[] C[0] | T[src/main/fixture.ts, fixture-out.txt] U[] C[0] | same
body-after-apostrophe.mv.other | `FIXTURE="$(echo "fixture's"; mv docs/fixture.md fixture-out.txt)"` | T[docs/fixture.md, fixture-out.txt] U[] C[0] | T[docs/fixture.md, fixture-out.txt] U[] C[0] | same
body-after-apostrophe.tee.governed | `FIXTURE="$(echo "fixture's"; tee -a src/main/fixture.ts)"` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
body-after-apostrophe.tee.other | `FIXTURE="$(echo "fixture's"; tee -a docs/fixture.md)"` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
body-after-apostrophe.sed.governed | `FIXTURE="$(echo "fixture's"; sed -i s/fixture-a/fixture-b/ src/main/fixture.ts)"` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
body-after-apostrophe.sed.other | `FIXTURE="$(echo "fixture's"; sed -i s/fixture-a/fixture-b/ docs/fixture.md)"` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
body-after-apostrophe.touch.governed | `FIXTURE="$(echo "fixture's"; touch src/main/fixture.ts)"` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
body-after-apostrophe.touch.other | `FIXTURE="$(echo "fixture's"; touch docs/fixture.md)"` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
body-after-apostrophe.mkdir.governed | `FIXTURE="$(echo "fixture's"; mkdir -p src/main/fixture.ts)"` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
body-after-apostrophe.mkdir.other | `FIXTURE="$(echo "fixture's"; mkdir -p docs/fixture.md)"` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
body-after-apostrophe.rm.governed | `FIXTURE="$(echo "fixture's"; rm -f src/main/fixture.ts)"` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
body-after-apostrophe.rm.other | `FIXTURE="$(echo "fixture's"; rm -f docs/fixture.md)"` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
body-after-apostrophe.read-cat.governed | `FIXTURE="$(echo "fixture's"; cat src/main/fixture.ts)"` | T[] U[] C[0] | T[] U[] C[0] | same
body-after-apostrophe.read-cat.other | `FIXTURE="$(echo "fixture's"; cat docs/fixture.md)"` | T[] U[] C[0] | T[] U[] C[0] | same
body-after-apostrophe.read-grep.governed | `FIXTURE="$(echo "fixture's"; grep -n fixture src/main/fixture.ts)"` | T[] U[] C[0] | T[] U[] C[0] | same
body-after-apostrophe.read-grep.other | `FIXTURE="$(echo "fixture's"; grep -n fixture docs/fixture.md)"` | T[] U[] C[0] | T[] U[] C[0] | same
body-after-apostrophe.read-ls.governed | `FIXTURE="$(echo "fixture's"; ls src/main/fixture.ts)"` | T[] U[] C[0] | T[] U[] C[0] | same
body-after-apostrophe.read-ls.other | `FIXTURE="$(echo "fixture's"; ls docs/fixture.md)"` | T[] U[] C[0] | T[] U[] C[0] | same
body-after-apostrophe.read-sed.governed | `FIXTURE="$(echo "fixture's"; sed s/fixture-a/fixture-b/ src/main/fixture.ts)"` | T[] U[] C[0] | T[] U[] C[0] | same
body-after-apostrophe.read-sed.other | `FIXTURE="$(echo "fixture's"; sed s/fixture-a/fixture-b/ docs/fixture.md)"` | T[] U[] C[0] | T[] U[] C[0] | same
body-after-apostrophe.read-test.governed | `FIXTURE="$(echo "fixture's"; test -f src/main/fixture.ts)"` | T[] U[] C[0] | T[] U[] C[0] | same
body-after-apostrophe.read-test.other | `FIXTURE="$(echo "fixture's"; test -f docs/fixture.md)"` | T[] U[] C[0] | T[] U[] C[0] | same
body-after-apostrophe.read-echo.governed | `FIXTURE="$(echo "fixture's"; echo src/main/fixture.ts)"` | T[] U[] C[0] | T[] U[] C[0] | same
body-after-apostrophe.read-echo.other | `FIXTURE="$(echo "fixture's"; echo docs/fixture.md)"` | T[] U[] C[0] | T[] U[] C[0] | same
body-after-apostrophe.read-revision.governed | `FIXTURE="$(echo "fixture's"; git rev-parse HEAD)"` | T[] U[] C[0] | T[] U[] C[0] | same
body-after-apostrophe.read-revision.other | `FIXTURE="$(echo "fixture's"; git rev-parse HEAD)"` | T[] U[] C[0] | T[] U[] C[0] | same
body-after-apostrophe.read-date.governed | `FIXTURE="$(echo "fixture's"; date)"` | T[] U[] C[0] | T[] U[] C[0] | same
body-after-apostrophe.read-date.other | `FIXTURE="$(echo "fixture's"; date)"` | T[] U[] C[0] | T[] U[] C[0] | same
after-body-with-apostrophe.write-redirection.governed | `FIXTURE="$(echo "fixture's")"; echo fixture > src/main/fixture.ts` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
after-body-with-apostrophe.write-redirection.other | `FIXTURE="$(echo "fixture's")"; echo fixture > docs/fixture.md` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
after-body-with-apostrophe.append-redirection.governed | `FIXTURE="$(echo "fixture's")"; echo fixture >> src/main/fixture.ts` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
after-body-with-apostrophe.append-redirection.other | `FIXTURE="$(echo "fixture's")"; echo fixture >> docs/fixture.md` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
after-body-with-apostrophe.cp.governed | `FIXTURE="$(echo "fixture's")"; cp fixture-in.txt src/main/fixture.ts` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
after-body-with-apostrophe.cp.other | `FIXTURE="$(echo "fixture's")"; cp fixture-in.txt docs/fixture.md` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
after-body-with-apostrophe.mv.governed | `FIXTURE="$(echo "fixture's")"; mv src/main/fixture.ts fixture-out.txt` | T[src/main/fixture.ts, fixture-out.txt] U[] C[0] | T[src/main/fixture.ts, fixture-out.txt] U[] C[0] | same
after-body-with-apostrophe.mv.other | `FIXTURE="$(echo "fixture's")"; mv docs/fixture.md fixture-out.txt` | T[docs/fixture.md, fixture-out.txt] U[] C[0] | T[docs/fixture.md, fixture-out.txt] U[] C[0] | same
after-body-with-apostrophe.tee.governed | `FIXTURE="$(echo "fixture's")"; tee -a src/main/fixture.ts` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
after-body-with-apostrophe.tee.other | `FIXTURE="$(echo "fixture's")"; tee -a docs/fixture.md` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
after-body-with-apostrophe.sed.governed | `FIXTURE="$(echo "fixture's")"; sed -i s/fixture-a/fixture-b/ src/main/fixture.ts` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
after-body-with-apostrophe.sed.other | `FIXTURE="$(echo "fixture's")"; sed -i s/fixture-a/fixture-b/ docs/fixture.md` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
after-body-with-apostrophe.touch.governed | `FIXTURE="$(echo "fixture's")"; touch src/main/fixture.ts` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
after-body-with-apostrophe.touch.other | `FIXTURE="$(echo "fixture's")"; touch docs/fixture.md` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
after-body-with-apostrophe.mkdir.governed | `FIXTURE="$(echo "fixture's")"; mkdir -p src/main/fixture.ts` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
after-body-with-apostrophe.mkdir.other | `FIXTURE="$(echo "fixture's")"; mkdir -p docs/fixture.md` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
after-body-with-apostrophe.rm.governed | `FIXTURE="$(echo "fixture's")"; rm -f src/main/fixture.ts` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
after-body-with-apostrophe.rm.other | `FIXTURE="$(echo "fixture's")"; rm -f docs/fixture.md` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
after-body-with-apostrophe.read-cat.governed | `FIXTURE="$(echo "fixture's")"; cat src/main/fixture.ts` | T[] U[] C[0] | T[] U[] C[0] | same
after-body-with-apostrophe.read-cat.other | `FIXTURE="$(echo "fixture's")"; cat docs/fixture.md` | T[] U[] C[0] | T[] U[] C[0] | same
after-body-with-apostrophe.read-grep.governed | `FIXTURE="$(echo "fixture's")"; grep -n fixture src/main/fixture.ts` | T[] U[] C[0] | T[] U[] C[0] | same
after-body-with-apostrophe.read-grep.other | `FIXTURE="$(echo "fixture's")"; grep -n fixture docs/fixture.md` | T[] U[] C[0] | T[] U[] C[0] | same
after-body-with-apostrophe.read-ls.governed | `FIXTURE="$(echo "fixture's")"; ls src/main/fixture.ts` | T[] U[] C[0] | T[] U[] C[0] | same
after-body-with-apostrophe.read-ls.other | `FIXTURE="$(echo "fixture's")"; ls docs/fixture.md` | T[] U[] C[0] | T[] U[] C[0] | same
after-body-with-apostrophe.read-sed.governed | `FIXTURE="$(echo "fixture's")"; sed s/fixture-a/fixture-b/ src/main/fixture.ts` | T[] U[] C[0] | T[] U[] C[0] | same
after-body-with-apostrophe.read-sed.other | `FIXTURE="$(echo "fixture's")"; sed s/fixture-a/fixture-b/ docs/fixture.md` | T[] U[] C[0] | T[] U[] C[0] | same
after-body-with-apostrophe.read-test.governed | `FIXTURE="$(echo "fixture's")"; test -f src/main/fixture.ts` | T[] U[] C[0] | T[] U[] C[0] | same
after-body-with-apostrophe.read-test.other | `FIXTURE="$(echo "fixture's")"; test -f docs/fixture.md` | T[] U[] C[0] | T[] U[] C[0] | same
after-body-with-apostrophe.read-echo.governed | `FIXTURE="$(echo "fixture's")"; echo src/main/fixture.ts` | T[] U[] C[0] | T[] U[] C[0] | same
after-body-with-apostrophe.read-echo.other | `FIXTURE="$(echo "fixture's")"; echo docs/fixture.md` | T[] U[] C[0] | T[] U[] C[0] | same
after-body-with-apostrophe.read-revision.governed | `FIXTURE="$(echo "fixture's")"; git rev-parse HEAD` | T[] U[] C[0] | T[] U[] C[0] | same
after-body-with-apostrophe.read-revision.other | `FIXTURE="$(echo "fixture's")"; git rev-parse HEAD` | T[] U[] C[0] | T[] U[] C[0] | same
after-body-with-apostrophe.read-date.governed | `FIXTURE="$(echo "fixture's")"; date` | T[] U[] C[0] | T[] U[] C[0] | same
after-body-with-apostrophe.read-date.other | `FIXTURE="$(echo "fixture's")"; date` | T[] U[] C[0] | T[] U[] C[0] | same
body-case-arm.write-redirection.governed | `FIXTURE="$(case fixture in fixture) echo fixture > src/main/fixture.ts ;; esac)"` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
body-case-arm.write-redirection.other | `FIXTURE="$(case fixture in fixture) echo fixture > docs/fixture.md ;; esac)"` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
body-case-arm.append-redirection.governed | `FIXTURE="$(case fixture in fixture) echo fixture >> src/main/fixture.ts ;; esac)"` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
body-case-arm.append-redirection.other | `FIXTURE="$(case fixture in fixture) echo fixture >> docs/fixture.md ;; esac)"` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
body-case-arm.cp.governed | `FIXTURE="$(case fixture in fixture) cp fixture-in.txt src/main/fixture.ts ;; esac)"` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
body-case-arm.cp.other | `FIXTURE="$(case fixture in fixture) cp fixture-in.txt docs/fixture.md ;; esac)"` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
body-case-arm.mv.governed | `FIXTURE="$(case fixture in fixture) mv src/main/fixture.ts fixture-out.txt ;; esac)"` | T[src/main/fixture.ts, fixture-out.txt] U[] C[0] | T[src/main/fixture.ts, fixture-out.txt] U[] C[0] | same
body-case-arm.mv.other | `FIXTURE="$(case fixture in fixture) mv docs/fixture.md fixture-out.txt ;; esac)"` | T[docs/fixture.md, fixture-out.txt] U[] C[0] | T[docs/fixture.md, fixture-out.txt] U[] C[0] | same
body-case-arm.tee.governed | `FIXTURE="$(case fixture in fixture) tee -a src/main/fixture.ts ;; esac)"` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
body-case-arm.tee.other | `FIXTURE="$(case fixture in fixture) tee -a docs/fixture.md ;; esac)"` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
body-case-arm.sed.governed | `FIXTURE="$(case fixture in fixture) sed -i s/fixture-a/fixture-b/ src/main/fixture.ts ;; esac)"` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
body-case-arm.sed.other | `FIXTURE="$(case fixture in fixture) sed -i s/fixture-a/fixture-b/ docs/fixture.md ;; esac)"` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
body-case-arm.touch.governed | `FIXTURE="$(case fixture in fixture) touch src/main/fixture.ts ;; esac)"` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
body-case-arm.touch.other | `FIXTURE="$(case fixture in fixture) touch docs/fixture.md ;; esac)"` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
body-case-arm.mkdir.governed | `FIXTURE="$(case fixture in fixture) mkdir -p src/main/fixture.ts ;; esac)"` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
body-case-arm.mkdir.other | `FIXTURE="$(case fixture in fixture) mkdir -p docs/fixture.md ;; esac)"` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
body-case-arm.rm.governed | `FIXTURE="$(case fixture in fixture) rm -f src/main/fixture.ts ;; esac)"` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
body-case-arm.rm.other | `FIXTURE="$(case fixture in fixture) rm -f docs/fixture.md ;; esac)"` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
body-case-arm.read-cat.governed | `FIXTURE="$(case fixture in fixture) cat src/main/fixture.ts ;; esac)"` | T[] U[] C[0] | T[] U[] C[0] | same
body-case-arm.read-cat.other | `FIXTURE="$(case fixture in fixture) cat docs/fixture.md ;; esac)"` | T[] U[] C[0] | T[] U[] C[0] | same
body-case-arm.read-grep.governed | `FIXTURE="$(case fixture in fixture) grep -n fixture src/main/fixture.ts ;; esac)"` | T[] U[] C[0] | T[] U[] C[0] | same
body-case-arm.read-grep.other | `FIXTURE="$(case fixture in fixture) grep -n fixture docs/fixture.md ;; esac)"` | T[] U[] C[0] | T[] U[] C[0] | same
body-case-arm.read-ls.governed | `FIXTURE="$(case fixture in fixture) ls src/main/fixture.ts ;; esac)"` | T[] U[] C[0] | T[] U[] C[0] | same
body-case-arm.read-ls.other | `FIXTURE="$(case fixture in fixture) ls docs/fixture.md ;; esac)"` | T[] U[] C[0] | T[] U[] C[0] | same
body-case-arm.read-sed.governed | `FIXTURE="$(case fixture in fixture) sed s/fixture-a/fixture-b/ src/main/fixture.ts ;; esac)"` | T[] U[] C[0] | T[] U[] C[0] | same
body-case-arm.read-sed.other | `FIXTURE="$(case fixture in fixture) sed s/fixture-a/fixture-b/ docs/fixture.md ;; esac)"` | T[] U[] C[0] | T[] U[] C[0] | same
body-case-arm.read-test.governed | `FIXTURE="$(case fixture in fixture) test -f src/main/fixture.ts ;; esac)"` | T[] U[] C[0] | T[] U[] C[0] | same
body-case-arm.read-test.other | `FIXTURE="$(case fixture in fixture) test -f docs/fixture.md ;; esac)"` | T[] U[] C[0] | T[] U[] C[0] | same
body-case-arm.read-echo.governed | `FIXTURE="$(case fixture in fixture) echo src/main/fixture.ts ;; esac)"` | T[] U[] C[0] | T[] U[] C[0] | same
body-case-arm.read-echo.other | `FIXTURE="$(case fixture in fixture) echo docs/fixture.md ;; esac)"` | T[] U[] C[0] | T[] U[] C[0] | same
body-case-arm.read-revision.governed | `FIXTURE="$(case fixture in fixture) git rev-parse HEAD ;; esac)"` | T[] U[] C[0] | T[] U[] C[0] | same
body-case-arm.read-revision.other | `FIXTURE="$(case fixture in fixture) git rev-parse HEAD ;; esac)"` | T[] U[] C[0] | T[] U[] C[0] | same
body-case-arm.read-date.governed | `FIXTURE="$(case fixture in fixture) date ;; esac)"` | T[] U[] C[0] | T[] U[] C[0] | same
body-case-arm.read-date.other | `FIXTURE="$(case fixture in fixture) date ;; esac)"` | T[] U[] C[0] | T[] U[] C[0] | same
body-after-comment.write-redirection.governed | `FIXTURE="$(true # fixture )<LF>echo fixture > src/main/fixture.ts)"` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
body-after-comment.write-redirection.other | `FIXTURE="$(true # fixture )<LF>echo fixture > docs/fixture.md)"` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
body-after-comment.append-redirection.governed | `FIXTURE="$(true # fixture )<LF>echo fixture >> src/main/fixture.ts)"` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
body-after-comment.append-redirection.other | `FIXTURE="$(true # fixture )<LF>echo fixture >> docs/fixture.md)"` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
body-after-comment.cp.governed | `FIXTURE="$(true # fixture )<LF>cp fixture-in.txt src/main/fixture.ts)"` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
body-after-comment.cp.other | `FIXTURE="$(true # fixture )<LF>cp fixture-in.txt docs/fixture.md)"` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
body-after-comment.mv.governed | `FIXTURE="$(true # fixture )<LF>mv src/main/fixture.ts fixture-out.txt)"` | T[src/main/fixture.ts, fixture-out.txt] U[] C[0] | T[src/main/fixture.ts, fixture-out.txt] U[] C[0] | same
body-after-comment.mv.other | `FIXTURE="$(true # fixture )<LF>mv docs/fixture.md fixture-out.txt)"` | T[docs/fixture.md, fixture-out.txt] U[] C[0] | T[docs/fixture.md, fixture-out.txt] U[] C[0] | same
body-after-comment.tee.governed | `FIXTURE="$(true # fixture )<LF>tee -a src/main/fixture.ts)"` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
body-after-comment.tee.other | `FIXTURE="$(true # fixture )<LF>tee -a docs/fixture.md)"` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
body-after-comment.sed.governed | `FIXTURE="$(true # fixture )<LF>sed -i s/fixture-a/fixture-b/ src/main/fixture.ts)"` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
body-after-comment.sed.other | `FIXTURE="$(true # fixture )<LF>sed -i s/fixture-a/fixture-b/ docs/fixture.md)"` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
body-after-comment.touch.governed | `FIXTURE="$(true # fixture )<LF>touch src/main/fixture.ts)"` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
body-after-comment.touch.other | `FIXTURE="$(true # fixture )<LF>touch docs/fixture.md)"` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
body-after-comment.mkdir.governed | `FIXTURE="$(true # fixture )<LF>mkdir -p src/main/fixture.ts)"` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
body-after-comment.mkdir.other | `FIXTURE="$(true # fixture )<LF>mkdir -p docs/fixture.md)"` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
body-after-comment.rm.governed | `FIXTURE="$(true # fixture )<LF>rm -f src/main/fixture.ts)"` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
body-after-comment.rm.other | `FIXTURE="$(true # fixture )<LF>rm -f docs/fixture.md)"` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
body-after-comment.read-cat.governed | `FIXTURE="$(true # fixture )<LF>cat src/main/fixture.ts)"` | T[] U[] C[0] | T[] U[] C[0] | same
body-after-comment.read-cat.other | `FIXTURE="$(true # fixture )<LF>cat docs/fixture.md)"` | T[] U[] C[0] | T[] U[] C[0] | same
body-after-comment.read-grep.governed | `FIXTURE="$(true # fixture )<LF>grep -n fixture src/main/fixture.ts)"` | T[] U[] C[0] | T[] U[] C[0] | same
body-after-comment.read-grep.other | `FIXTURE="$(true # fixture )<LF>grep -n fixture docs/fixture.md)"` | T[] U[] C[0] | T[] U[] C[0] | same
body-after-comment.read-ls.governed | `FIXTURE="$(true # fixture )<LF>ls src/main/fixture.ts)"` | T[] U[] C[0] | T[] U[] C[0] | same
body-after-comment.read-ls.other | `FIXTURE="$(true # fixture )<LF>ls docs/fixture.md)"` | T[] U[] C[0] | T[] U[] C[0] | same
body-after-comment.read-sed.governed | `FIXTURE="$(true # fixture )<LF>sed s/fixture-a/fixture-b/ src/main/fixture.ts)"` | T[] U[] C[0] | T[] U[] C[0] | same
body-after-comment.read-sed.other | `FIXTURE="$(true # fixture )<LF>sed s/fixture-a/fixture-b/ docs/fixture.md)"` | T[] U[] C[0] | T[] U[] C[0] | same
body-after-comment.read-test.governed | `FIXTURE="$(true # fixture )<LF>test -f src/main/fixture.ts)"` | T[] U[] C[0] | T[] U[] C[0] | same
body-after-comment.read-test.other | `FIXTURE="$(true # fixture )<LF>test -f docs/fixture.md)"` | T[] U[] C[0] | T[] U[] C[0] | same
body-after-comment.read-echo.governed | `FIXTURE="$(true # fixture )<LF>echo src/main/fixture.ts)"` | T[] U[] C[0] | T[] U[] C[0] | same
body-after-comment.read-echo.other | `FIXTURE="$(true # fixture )<LF>echo docs/fixture.md)"` | T[] U[] C[0] | T[] U[] C[0] | same
body-after-comment.read-revision.governed | `FIXTURE="$(true # fixture )<LF>git rev-parse HEAD)"` | T[] U[] C[0] | T[] U[] C[0] | same
body-after-comment.read-revision.other | `FIXTURE="$(true # fixture )<LF>git rev-parse HEAD)"` | T[] U[] C[0] | T[] U[] C[0] | same
body-after-comment.read-date.governed | `FIXTURE="$(true # fixture )<LF>date)"` | T[] U[] C[0] | T[] U[] C[0] | same
body-after-comment.read-date.other | `FIXTURE="$(true # fixture )<LF>date)"` | T[] U[] C[0] | T[] U[] C[0] | same
body-after-expansion.write-redirection.governed | `FIXTURE="$(echo ${FIXTURE//)/}; echo fixture > src/main/fixture.ts)"` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
body-after-expansion.write-redirection.other | `FIXTURE="$(echo ${FIXTURE//)/}; echo fixture > docs/fixture.md)"` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
body-after-expansion.append-redirection.governed | `FIXTURE="$(echo ${FIXTURE//)/}; echo fixture >> src/main/fixture.ts)"` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
body-after-expansion.append-redirection.other | `FIXTURE="$(echo ${FIXTURE//)/}; echo fixture >> docs/fixture.md)"` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
body-after-expansion.cp.governed | `FIXTURE="$(echo ${FIXTURE//)/}; cp fixture-in.txt src/main/fixture.ts)"` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
body-after-expansion.cp.other | `FIXTURE="$(echo ${FIXTURE//)/}; cp fixture-in.txt docs/fixture.md)"` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
body-after-expansion.mv.governed | `FIXTURE="$(echo ${FIXTURE//)/}; mv src/main/fixture.ts fixture-out.txt)"` | T[src/main/fixture.ts, fixture-out.txt] U[] C[0] | T[src/main/fixture.ts, fixture-out.txt] U[] C[0] | same
body-after-expansion.mv.other | `FIXTURE="$(echo ${FIXTURE//)/}; mv docs/fixture.md fixture-out.txt)"` | T[docs/fixture.md, fixture-out.txt] U[] C[0] | T[docs/fixture.md, fixture-out.txt] U[] C[0] | same
body-after-expansion.tee.governed | `FIXTURE="$(echo ${FIXTURE//)/}; tee -a src/main/fixture.ts)"` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
body-after-expansion.tee.other | `FIXTURE="$(echo ${FIXTURE//)/}; tee -a docs/fixture.md)"` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
body-after-expansion.sed.governed | `FIXTURE="$(echo ${FIXTURE//)/}; sed -i s/fixture-a/fixture-b/ src/main/fixture.ts)"` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
body-after-expansion.sed.other | `FIXTURE="$(echo ${FIXTURE//)/}; sed -i s/fixture-a/fixture-b/ docs/fixture.md)"` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
body-after-expansion.touch.governed | `FIXTURE="$(echo ${FIXTURE//)/}; touch src/main/fixture.ts)"` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
body-after-expansion.touch.other | `FIXTURE="$(echo ${FIXTURE//)/}; touch docs/fixture.md)"` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
body-after-expansion.mkdir.governed | `FIXTURE="$(echo ${FIXTURE//)/}; mkdir -p src/main/fixture.ts)"` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
body-after-expansion.mkdir.other | `FIXTURE="$(echo ${FIXTURE//)/}; mkdir -p docs/fixture.md)"` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
body-after-expansion.rm.governed | `FIXTURE="$(echo ${FIXTURE//)/}; rm -f src/main/fixture.ts)"` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
body-after-expansion.rm.other | `FIXTURE="$(echo ${FIXTURE//)/}; rm -f docs/fixture.md)"` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
body-after-expansion.read-cat.governed | `FIXTURE="$(echo ${FIXTURE//)/}; cat src/main/fixture.ts)"` | T[] U[] C[0] | T[] U[] C[0] | same
body-after-expansion.read-cat.other | `FIXTURE="$(echo ${FIXTURE//)/}; cat docs/fixture.md)"` | T[] U[] C[0] | T[] U[] C[0] | same
body-after-expansion.read-grep.governed | `FIXTURE="$(echo ${FIXTURE//)/}; grep -n fixture src/main/fixture.ts)"` | T[] U[] C[0] | T[] U[] C[0] | same
body-after-expansion.read-grep.other | `FIXTURE="$(echo ${FIXTURE//)/}; grep -n fixture docs/fixture.md)"` | T[] U[] C[0] | T[] U[] C[0] | same
body-after-expansion.read-ls.governed | `FIXTURE="$(echo ${FIXTURE//)/}; ls src/main/fixture.ts)"` | T[] U[] C[0] | T[] U[] C[0] | same
body-after-expansion.read-ls.other | `FIXTURE="$(echo ${FIXTURE//)/}; ls docs/fixture.md)"` | T[] U[] C[0] | T[] U[] C[0] | same
body-after-expansion.read-sed.governed | `FIXTURE="$(echo ${FIXTURE//)/}; sed s/fixture-a/fixture-b/ src/main/fixture.ts)"` | T[] U[] C[0] | T[] U[] C[0] | same
body-after-expansion.read-sed.other | `FIXTURE="$(echo ${FIXTURE//)/}; sed s/fixture-a/fixture-b/ docs/fixture.md)"` | T[] U[] C[0] | T[] U[] C[0] | same
body-after-expansion.read-test.governed | `FIXTURE="$(echo ${FIXTURE//)/}; test -f src/main/fixture.ts)"` | T[] U[] C[0] | T[] U[] C[0] | same
body-after-expansion.read-test.other | `FIXTURE="$(echo ${FIXTURE//)/}; test -f docs/fixture.md)"` | T[] U[] C[0] | T[] U[] C[0] | same
body-after-expansion.read-echo.governed | `FIXTURE="$(echo ${FIXTURE//)/}; echo src/main/fixture.ts)"` | T[] U[] C[0] | T[] U[] C[0] | same
body-after-expansion.read-echo.other | `FIXTURE="$(echo ${FIXTURE//)/}; echo docs/fixture.md)"` | T[] U[] C[0] | T[] U[] C[0] | same
body-after-expansion.read-revision.governed | `FIXTURE="$(echo ${FIXTURE//)/}; git rev-parse HEAD)"` | T[] U[] C[0] | T[] U[] C[0] | same
body-after-expansion.read-revision.other | `FIXTURE="$(echo ${FIXTURE//)/}; git rev-parse HEAD)"` | T[] U[] C[0] | T[] U[] C[0] | same
body-after-expansion.read-date.governed | `FIXTURE="$(echo ${FIXTURE//)/}; date)"` | T[] U[] C[0] | T[] U[] C[0] | same
body-after-expansion.read-date.other | `FIXTURE="$(echo ${FIXTURE//)/}; date)"` | T[] U[] C[0] | T[] U[] C[0] | same
body-after-heredoc.write-redirection.governed | `FIXTURE="$(cat <<'FIXTURE'<LF>fixture )<LF>FIXTURE<LF>echo fixture > src/main/fixture.ts)"` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
body-after-heredoc.write-redirection.other | `FIXTURE="$(cat <<'FIXTURE'<LF>fixture )<LF>FIXTURE<LF>echo fixture > docs/fixture.md)"` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
body-after-heredoc.append-redirection.governed | `FIXTURE="$(cat <<'FIXTURE'<LF>fixture )<LF>FIXTURE<LF>echo fixture >> src/main/fixture.ts)"` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
body-after-heredoc.append-redirection.other | `FIXTURE="$(cat <<'FIXTURE'<LF>fixture )<LF>FIXTURE<LF>echo fixture >> docs/fixture.md)"` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
body-after-heredoc.cp.governed | `FIXTURE="$(cat <<'FIXTURE'<LF>fixture )<LF>FIXTURE<LF>cp fixture-in.txt src/main/fixture.ts)"` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
body-after-heredoc.cp.other | `FIXTURE="$(cat <<'FIXTURE'<LF>fixture )<LF>FIXTURE<LF>cp fixture-in.txt docs/fixture.md)"` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
body-after-heredoc.mv.governed | `FIXTURE="$(cat <<'FIXTURE'<LF>fixture )<LF>FIXTURE<LF>mv src/main/fixture.ts fixture-out.txt)"` | T[src/main/fixture.ts, fixture-out.txt] U[] C[0] | T[src/main/fixture.ts, fixture-out.txt] U[] C[0] | same
body-after-heredoc.mv.other | `FIXTURE="$(cat <<'FIXTURE'<LF>fixture )<LF>FIXTURE<LF>mv docs/fixture.md fixture-out.txt)"` | T[docs/fixture.md, fixture-out.txt] U[] C[0] | T[docs/fixture.md, fixture-out.txt] U[] C[0] | same
body-after-heredoc.tee.governed | `FIXTURE="$(cat <<'FIXTURE'<LF>fixture )<LF>FIXTURE<LF>tee -a src/main/fixture.ts)"` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
body-after-heredoc.tee.other | `FIXTURE="$(cat <<'FIXTURE'<LF>fixture )<LF>FIXTURE<LF>tee -a docs/fixture.md)"` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
body-after-heredoc.sed.governed | `FIXTURE="$(cat <<'FIXTURE'<LF>fixture )<LF>FIXTURE<LF>sed -i s/fixture-a/fixture-b/ src/main/fixture.ts)"` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
body-after-heredoc.sed.other | `FIXTURE="$(cat <<'FIXTURE'<LF>fixture )<LF>FIXTURE<LF>sed -i s/fixture-a/fixture-b/ docs/fixture.md)"` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
body-after-heredoc.touch.governed | `FIXTURE="$(cat <<'FIXTURE'<LF>fixture )<LF>FIXTURE<LF>touch src/main/fixture.ts)"` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
body-after-heredoc.touch.other | `FIXTURE="$(cat <<'FIXTURE'<LF>fixture )<LF>FIXTURE<LF>touch docs/fixture.md)"` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
body-after-heredoc.mkdir.governed | `FIXTURE="$(cat <<'FIXTURE'<LF>fixture )<LF>FIXTURE<LF>mkdir -p src/main/fixture.ts)"` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
body-after-heredoc.mkdir.other | `FIXTURE="$(cat <<'FIXTURE'<LF>fixture )<LF>FIXTURE<LF>mkdir -p docs/fixture.md)"` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
body-after-heredoc.rm.governed | `FIXTURE="$(cat <<'FIXTURE'<LF>fixture )<LF>FIXTURE<LF>rm -f src/main/fixture.ts)"` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
body-after-heredoc.rm.other | `FIXTURE="$(cat <<'FIXTURE'<LF>fixture )<LF>FIXTURE<LF>rm -f docs/fixture.md)"` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
body-after-heredoc.read-cat.governed | `FIXTURE="$(cat <<'FIXTURE'<LF>fixture )<LF>FIXTURE<LF>cat src/main/fixture.ts)"` | T[] U[] C[0] | T[] U[] C[0] | same
body-after-heredoc.read-cat.other | `FIXTURE="$(cat <<'FIXTURE'<LF>fixture )<LF>FIXTURE<LF>cat docs/fixture.md)"` | T[] U[] C[0] | T[] U[] C[0] | same
body-after-heredoc.read-grep.governed | `FIXTURE="$(cat <<'FIXTURE'<LF>fixture )<LF>FIXTURE<LF>grep -n fixture src/main/fixture.ts)"` | T[] U[] C[0] | T[] U[] C[0] | same
body-after-heredoc.read-grep.other | `FIXTURE="$(cat <<'FIXTURE'<LF>fixture )<LF>FIXTURE<LF>grep -n fixture docs/fixture.md)"` | T[] U[] C[0] | T[] U[] C[0] | same
body-after-heredoc.read-ls.governed | `FIXTURE="$(cat <<'FIXTURE'<LF>fixture )<LF>FIXTURE<LF>ls src/main/fixture.ts)"` | T[] U[] C[0] | T[] U[] C[0] | same
body-after-heredoc.read-ls.other | `FIXTURE="$(cat <<'FIXTURE'<LF>fixture )<LF>FIXTURE<LF>ls docs/fixture.md)"` | T[] U[] C[0] | T[] U[] C[0] | same
body-after-heredoc.read-sed.governed | `FIXTURE="$(cat <<'FIXTURE'<LF>fixture )<LF>FIXTURE<LF>sed s/fixture-a/fixture-b/ src/main/fixture.ts)"` | T[] U[] C[0] | T[] U[] C[0] | same
body-after-heredoc.read-sed.other | `FIXTURE="$(cat <<'FIXTURE'<LF>fixture )<LF>FIXTURE<LF>sed s/fixture-a/fixture-b/ docs/fixture.md)"` | T[] U[] C[0] | T[] U[] C[0] | same
body-after-heredoc.read-test.governed | `FIXTURE="$(cat <<'FIXTURE'<LF>fixture )<LF>FIXTURE<LF>test -f src/main/fixture.ts)"` | T[] U[] C[0] | T[] U[] C[0] | same
body-after-heredoc.read-test.other | `FIXTURE="$(cat <<'FIXTURE'<LF>fixture )<LF>FIXTURE<LF>test -f docs/fixture.md)"` | T[] U[] C[0] | T[] U[] C[0] | same
body-after-heredoc.read-echo.governed | `FIXTURE="$(cat <<'FIXTURE'<LF>fixture )<LF>FIXTURE<LF>echo src/main/fixture.ts)"` | T[] U[] C[0] | T[] U[] C[0] | same
body-after-heredoc.read-echo.other | `FIXTURE="$(cat <<'FIXTURE'<LF>fixture )<LF>FIXTURE<LF>echo docs/fixture.md)"` | T[] U[] C[0] | T[] U[] C[0] | same
body-after-heredoc.read-revision.governed | `FIXTURE="$(cat <<'FIXTURE'<LF>fixture )<LF>FIXTURE<LF>git rev-parse HEAD)"` | T[] U[] C[0] | T[] U[] C[0] | same
body-after-heredoc.read-revision.other | `FIXTURE="$(cat <<'FIXTURE'<LF>fixture )<LF>FIXTURE<LF>git rev-parse HEAD)"` | T[] U[] C[0] | T[] U[] C[0] | same
body-after-heredoc.read-date.governed | `FIXTURE="$(cat <<'FIXTURE'<LF>fixture )<LF>FIXTURE<LF>date)"` | T[] U[] C[0] | T[] U[] C[0] | same
body-after-heredoc.read-date.other | `FIXTURE="$(cat <<'FIXTURE'<LF>fixture )<LF>FIXTURE<LF>date)"` | T[] U[] C[0] | T[] U[] C[0] | same
heredoc-substitution.write-redirection.governed | `cat <<FIXTURE<LF>fixture $(echo fixture > src/main/fixture.ts) text<LF>FIXTURE` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
heredoc-substitution.write-redirection.other | `cat <<FIXTURE<LF>fixture $(echo fixture > docs/fixture.md) text<LF>FIXTURE` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
heredoc-substitution.append-redirection.governed | `cat <<FIXTURE<LF>fixture $(echo fixture >> src/main/fixture.ts) text<LF>FIXTURE` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
heredoc-substitution.append-redirection.other | `cat <<FIXTURE<LF>fixture $(echo fixture >> docs/fixture.md) text<LF>FIXTURE` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
heredoc-substitution.cp.governed | `cat <<FIXTURE<LF>fixture $(cp fixture-in.txt src/main/fixture.ts) text<LF>FIXTURE` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
heredoc-substitution.cp.other | `cat <<FIXTURE<LF>fixture $(cp fixture-in.txt docs/fixture.md) text<LF>FIXTURE` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
heredoc-substitution.mv.governed | `cat <<FIXTURE<LF>fixture $(mv src/main/fixture.ts fixture-out.txt) text<LF>FIXTURE` | T[src/main/fixture.ts, fixture-out.txt] U[] C[0] | T[src/main/fixture.ts, fixture-out.txt] U[] C[0] | same
heredoc-substitution.mv.other | `cat <<FIXTURE<LF>fixture $(mv docs/fixture.md fixture-out.txt) text<LF>FIXTURE` | T[docs/fixture.md, fixture-out.txt] U[] C[0] | T[docs/fixture.md, fixture-out.txt] U[] C[0] | same
heredoc-substitution.tee.governed | `cat <<FIXTURE<LF>fixture $(tee -a src/main/fixture.ts) text<LF>FIXTURE` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
heredoc-substitution.tee.other | `cat <<FIXTURE<LF>fixture $(tee -a docs/fixture.md) text<LF>FIXTURE` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
heredoc-substitution.sed.governed | `cat <<FIXTURE<LF>fixture $(sed -i s/fixture-a/fixture-b/ src/main/fixture.ts) text<LF>FIXTURE` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
heredoc-substitution.sed.other | `cat <<FIXTURE<LF>fixture $(sed -i s/fixture-a/fixture-b/ docs/fixture.md) text<LF>FIXTURE` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
heredoc-substitution.touch.governed | `cat <<FIXTURE<LF>fixture $(touch src/main/fixture.ts) text<LF>FIXTURE` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
heredoc-substitution.touch.other | `cat <<FIXTURE<LF>fixture $(touch docs/fixture.md) text<LF>FIXTURE` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
heredoc-substitution.mkdir.governed | `cat <<FIXTURE<LF>fixture $(mkdir -p src/main/fixture.ts) text<LF>FIXTURE` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
heredoc-substitution.mkdir.other | `cat <<FIXTURE<LF>fixture $(mkdir -p docs/fixture.md) text<LF>FIXTURE` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
heredoc-substitution.rm.governed | `cat <<FIXTURE<LF>fixture $(rm -f src/main/fixture.ts) text<LF>FIXTURE` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
heredoc-substitution.rm.other | `cat <<FIXTURE<LF>fixture $(rm -f docs/fixture.md) text<LF>FIXTURE` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
heredoc-substitution.read-cat.governed | `cat <<FIXTURE<LF>fixture $(cat src/main/fixture.ts) text<LF>FIXTURE` | T[] U[] C[0] | T[] U[] C[0] | same
heredoc-substitution.read-cat.other | `cat <<FIXTURE<LF>fixture $(cat docs/fixture.md) text<LF>FIXTURE` | T[] U[] C[0] | T[] U[] C[0] | same
heredoc-substitution.read-grep.governed | `cat <<FIXTURE<LF>fixture $(grep -n fixture src/main/fixture.ts) text<LF>FIXTURE` | T[] U[] C[0] | T[] U[] C[0] | same
heredoc-substitution.read-grep.other | `cat <<FIXTURE<LF>fixture $(grep -n fixture docs/fixture.md) text<LF>FIXTURE` | T[] U[] C[0] | T[] U[] C[0] | same
heredoc-substitution.read-ls.governed | `cat <<FIXTURE<LF>fixture $(ls src/main/fixture.ts) text<LF>FIXTURE` | T[] U[] C[0] | T[] U[] C[0] | same
heredoc-substitution.read-ls.other | `cat <<FIXTURE<LF>fixture $(ls docs/fixture.md) text<LF>FIXTURE` | T[] U[] C[0] | T[] U[] C[0] | same
heredoc-substitution.read-sed.governed | `cat <<FIXTURE<LF>fixture $(sed s/fixture-a/fixture-b/ src/main/fixture.ts) text<LF>FIXTURE` | T[] U[] C[0] | T[] U[] C[0] | same
heredoc-substitution.read-sed.other | `cat <<FIXTURE<LF>fixture $(sed s/fixture-a/fixture-b/ docs/fixture.md) text<LF>FIXTURE` | T[] U[] C[0] | T[] U[] C[0] | same
heredoc-substitution.read-test.governed | `cat <<FIXTURE<LF>fixture $(test -f src/main/fixture.ts) text<LF>FIXTURE` | T[] U[] C[0] | T[] U[] C[0] | same
heredoc-substitution.read-test.other | `cat <<FIXTURE<LF>fixture $(test -f docs/fixture.md) text<LF>FIXTURE` | T[] U[] C[0] | T[] U[] C[0] | same
heredoc-substitution.read-echo.governed | `cat <<FIXTURE<LF>fixture $(echo src/main/fixture.ts) text<LF>FIXTURE` | T[] U[] C[0] | T[] U[] C[0] | same
heredoc-substitution.read-echo.other | `cat <<FIXTURE<LF>fixture $(echo docs/fixture.md) text<LF>FIXTURE` | T[] U[] C[0] | T[] U[] C[0] | same
heredoc-substitution.read-revision.governed | `cat <<FIXTURE<LF>fixture $(git rev-parse HEAD) text<LF>FIXTURE` | T[] U[] C[0] | T[] U[] C[0] | same
heredoc-substitution.read-revision.other | `cat <<FIXTURE<LF>fixture $(git rev-parse HEAD) text<LF>FIXTURE` | T[] U[] C[0] | T[] U[] C[0] | same
heredoc-substitution.read-date.governed | `cat <<FIXTURE<LF>fixture $(date) text<LF>FIXTURE` | T[] U[] C[0] | T[] U[] C[0] | same
heredoc-substitution.read-date.other | `cat <<FIXTURE<LF>fixture $(date) text<LF>FIXTURE` | T[] U[] C[0] | T[] U[] C[0] | same
heredoc-backtick.write-redirection.governed | `cat <<FIXTURE<LF>`echo fixture > src/main/fixture.ts`<LF>FIXTURE` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
heredoc-backtick.write-redirection.other | `cat <<FIXTURE<LF>`echo fixture > docs/fixture.md`<LF>FIXTURE` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
heredoc-backtick.append-redirection.governed | `cat <<FIXTURE<LF>`echo fixture >> src/main/fixture.ts`<LF>FIXTURE` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
heredoc-backtick.append-redirection.other | `cat <<FIXTURE<LF>`echo fixture >> docs/fixture.md`<LF>FIXTURE` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
heredoc-backtick.cp.governed | `cat <<FIXTURE<LF>`cp fixture-in.txt src/main/fixture.ts`<LF>FIXTURE` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
heredoc-backtick.cp.other | `cat <<FIXTURE<LF>`cp fixture-in.txt docs/fixture.md`<LF>FIXTURE` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
heredoc-backtick.mv.governed | `cat <<FIXTURE<LF>`mv src/main/fixture.ts fixture-out.txt`<LF>FIXTURE` | T[src/main/fixture.ts, fixture-out.txt] U[] C[0] | T[src/main/fixture.ts, fixture-out.txt] U[] C[0] | same
heredoc-backtick.mv.other | `cat <<FIXTURE<LF>`mv docs/fixture.md fixture-out.txt`<LF>FIXTURE` | T[docs/fixture.md, fixture-out.txt] U[] C[0] | T[docs/fixture.md, fixture-out.txt] U[] C[0] | same
heredoc-backtick.tee.governed | `cat <<FIXTURE<LF>`tee -a src/main/fixture.ts`<LF>FIXTURE` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
heredoc-backtick.tee.other | `cat <<FIXTURE<LF>`tee -a docs/fixture.md`<LF>FIXTURE` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
heredoc-backtick.sed.governed | `cat <<FIXTURE<LF>`sed -i s/fixture-a/fixture-b/ src/main/fixture.ts`<LF>FIXTURE` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
heredoc-backtick.sed.other | `cat <<FIXTURE<LF>`sed -i s/fixture-a/fixture-b/ docs/fixture.md`<LF>FIXTURE` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
heredoc-backtick.touch.governed | `cat <<FIXTURE<LF>`touch src/main/fixture.ts`<LF>FIXTURE` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
heredoc-backtick.touch.other | `cat <<FIXTURE<LF>`touch docs/fixture.md`<LF>FIXTURE` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
heredoc-backtick.mkdir.governed | `cat <<FIXTURE<LF>`mkdir -p src/main/fixture.ts`<LF>FIXTURE` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
heredoc-backtick.mkdir.other | `cat <<FIXTURE<LF>`mkdir -p docs/fixture.md`<LF>FIXTURE` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
heredoc-backtick.rm.governed | `cat <<FIXTURE<LF>`rm -f src/main/fixture.ts`<LF>FIXTURE` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
heredoc-backtick.rm.other | `cat <<FIXTURE<LF>`rm -f docs/fixture.md`<LF>FIXTURE` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
heredoc-backtick.read-cat.governed | `cat <<FIXTURE<LF>`cat src/main/fixture.ts`<LF>FIXTURE` | T[] U[] C[0] | T[] U[] C[0] | same
heredoc-backtick.read-cat.other | `cat <<FIXTURE<LF>`cat docs/fixture.md`<LF>FIXTURE` | T[] U[] C[0] | T[] U[] C[0] | same
heredoc-backtick.read-grep.governed | `cat <<FIXTURE<LF>`grep -n fixture src/main/fixture.ts`<LF>FIXTURE` | T[] U[] C[0] | T[] U[] C[0] | same
heredoc-backtick.read-grep.other | `cat <<FIXTURE<LF>`grep -n fixture docs/fixture.md`<LF>FIXTURE` | T[] U[] C[0] | T[] U[] C[0] | same
heredoc-backtick.read-ls.governed | `cat <<FIXTURE<LF>`ls src/main/fixture.ts`<LF>FIXTURE` | T[] U[] C[0] | T[] U[] C[0] | same
heredoc-backtick.read-ls.other | `cat <<FIXTURE<LF>`ls docs/fixture.md`<LF>FIXTURE` | T[] U[] C[0] | T[] U[] C[0] | same
heredoc-backtick.read-sed.governed | `cat <<FIXTURE<LF>`sed s/fixture-a/fixture-b/ src/main/fixture.ts`<LF>FIXTURE` | T[] U[] C[0] | T[] U[] C[0] | same
heredoc-backtick.read-sed.other | `cat <<FIXTURE<LF>`sed s/fixture-a/fixture-b/ docs/fixture.md`<LF>FIXTURE` | T[] U[] C[0] | T[] U[] C[0] | same
heredoc-backtick.read-test.governed | `cat <<FIXTURE<LF>`test -f src/main/fixture.ts`<LF>FIXTURE` | T[] U[] C[0] | T[] U[] C[0] | same
heredoc-backtick.read-test.other | `cat <<FIXTURE<LF>`test -f docs/fixture.md`<LF>FIXTURE` | T[] U[] C[0] | T[] U[] C[0] | same
heredoc-backtick.read-echo.governed | `cat <<FIXTURE<LF>`echo src/main/fixture.ts`<LF>FIXTURE` | T[] U[] C[0] | T[] U[] C[0] | same
heredoc-backtick.read-echo.other | `cat <<FIXTURE<LF>`echo docs/fixture.md`<LF>FIXTURE` | T[] U[] C[0] | T[] U[] C[0] | same
heredoc-backtick.read-revision.governed | `cat <<FIXTURE<LF>`git rev-parse HEAD`<LF>FIXTURE` | T[] U[] C[0] | T[] U[] C[0] | same
heredoc-backtick.read-revision.other | `cat <<FIXTURE<LF>`git rev-parse HEAD`<LF>FIXTURE` | T[] U[] C[0] | T[] U[] C[0] | same
heredoc-backtick.read-date.governed | `cat <<FIXTURE<LF>`date`<LF>FIXTURE` | T[] U[] C[0] | T[] U[] C[0] | same
heredoc-backtick.read-date.other | `cat <<FIXTURE<LF>`date`<LF>FIXTURE` | T[] U[] C[0] | T[] U[] C[0] | same
cd-in-quoted-body.write-redirection.governed | `FIXTURE="$(cd fixture-folder && echo fixture > src/main/fixture.ts)"` | T[] U[redirection/relative-after-cd] C[0] | T[] U[redirection/relative-after-cd] C[0] | same
cd-in-quoted-body.write-redirection.other | `FIXTURE="$(cd fixture-folder && echo fixture > docs/fixture.md)"` | T[] U[redirection/relative-after-cd] C[0] | T[] U[redirection/relative-after-cd] C[0] | same
cd-in-quoted-body.append-redirection.governed | `FIXTURE="$(cd fixture-folder && echo fixture >> src/main/fixture.ts)"` | T[] U[redirection/relative-after-cd] C[0] | T[] U[redirection/relative-after-cd] C[0] | same
cd-in-quoted-body.append-redirection.other | `FIXTURE="$(cd fixture-folder && echo fixture >> docs/fixture.md)"` | T[] U[redirection/relative-after-cd] C[0] | T[] U[redirection/relative-after-cd] C[0] | same
cd-in-quoted-body.cp.governed | `FIXTURE="$(cd fixture-folder && cp fixture-in.txt src/main/fixture.ts)"` | T[] U[cp/relative-after-cd] C[0] | T[] U[cp/relative-after-cd] C[0] | same
cd-in-quoted-body.cp.other | `FIXTURE="$(cd fixture-folder && cp fixture-in.txt docs/fixture.md)"` | T[] U[cp/relative-after-cd] C[0] | T[] U[cp/relative-after-cd] C[0] | same
cd-in-quoted-body.mv.governed | `FIXTURE="$(cd fixture-folder && mv src/main/fixture.ts fixture-out.txt)"` | T[] U[mv/relative-after-cd, mv/relative-after-cd] C[0] | T[] U[mv/relative-after-cd, mv/relative-after-cd] C[0] | same
cd-in-quoted-body.mv.other | `FIXTURE="$(cd fixture-folder && mv docs/fixture.md fixture-out.txt)"` | T[] U[mv/relative-after-cd, mv/relative-after-cd] C[0] | T[] U[mv/relative-after-cd, mv/relative-after-cd] C[0] | same
cd-in-quoted-body.tee.governed | `FIXTURE="$(cd fixture-folder && tee -a src/main/fixture.ts)"` | T[] U[tee/relative-after-cd] C[0] | T[] U[tee/relative-after-cd] C[0] | same
cd-in-quoted-body.tee.other | `FIXTURE="$(cd fixture-folder && tee -a docs/fixture.md)"` | T[] U[tee/relative-after-cd] C[0] | T[] U[tee/relative-after-cd] C[0] | same
cd-in-quoted-body.sed.governed | `FIXTURE="$(cd fixture-folder && sed -i s/fixture-a/fixture-b/ src/main/fixture.ts)"` | T[] U[sed/relative-after-cd] C[0] | T[] U[sed/relative-after-cd] C[0] | same
cd-in-quoted-body.sed.other | `FIXTURE="$(cd fixture-folder && sed -i s/fixture-a/fixture-b/ docs/fixture.md)"` | T[] U[sed/relative-after-cd] C[0] | T[] U[sed/relative-after-cd] C[0] | same
cd-in-quoted-body.touch.governed | `FIXTURE="$(cd fixture-folder && touch src/main/fixture.ts)"` | T[] U[touch/relative-after-cd] C[0] | T[] U[touch/relative-after-cd] C[0] | same
cd-in-quoted-body.touch.other | `FIXTURE="$(cd fixture-folder && touch docs/fixture.md)"` | T[] U[touch/relative-after-cd] C[0] | T[] U[touch/relative-after-cd] C[0] | same
cd-in-quoted-body.mkdir.governed | `FIXTURE="$(cd fixture-folder && mkdir -p src/main/fixture.ts)"` | T[] U[mkdir/relative-after-cd] C[0] | T[] U[mkdir/relative-after-cd] C[0] | same
cd-in-quoted-body.mkdir.other | `FIXTURE="$(cd fixture-folder && mkdir -p docs/fixture.md)"` | T[] U[mkdir/relative-after-cd] C[0] | T[] U[mkdir/relative-after-cd] C[0] | same
cd-in-quoted-body.rm.governed | `FIXTURE="$(cd fixture-folder && rm -f src/main/fixture.ts)"` | T[] U[rm/relative-after-cd] C[0] | T[] U[rm/relative-after-cd] C[0] | same
cd-in-quoted-body.rm.other | `FIXTURE="$(cd fixture-folder && rm -f docs/fixture.md)"` | T[] U[rm/relative-after-cd] C[0] | T[] U[rm/relative-after-cd] C[0] | same
cd-in-quoted-body.read-cat.governed | `FIXTURE="$(cd fixture-folder && cat src/main/fixture.ts)"` | T[] U[] C[0] | T[] U[] C[0] | same
cd-in-quoted-body.read-cat.other | `FIXTURE="$(cd fixture-folder && cat docs/fixture.md)"` | T[] U[] C[0] | T[] U[] C[0] | same
cd-in-quoted-body.read-grep.governed | `FIXTURE="$(cd fixture-folder && grep -n fixture src/main/fixture.ts)"` | T[] U[] C[0] | T[] U[] C[0] | same
cd-in-quoted-body.read-grep.other | `FIXTURE="$(cd fixture-folder && grep -n fixture docs/fixture.md)"` | T[] U[] C[0] | T[] U[] C[0] | same
cd-in-quoted-body.read-ls.governed | `FIXTURE="$(cd fixture-folder && ls src/main/fixture.ts)"` | T[] U[] C[0] | T[] U[] C[0] | same
cd-in-quoted-body.read-ls.other | `FIXTURE="$(cd fixture-folder && ls docs/fixture.md)"` | T[] U[] C[0] | T[] U[] C[0] | same
cd-in-quoted-body.read-sed.governed | `FIXTURE="$(cd fixture-folder && sed s/fixture-a/fixture-b/ src/main/fixture.ts)"` | T[] U[] C[0] | T[] U[] C[0] | same
cd-in-quoted-body.read-sed.other | `FIXTURE="$(cd fixture-folder && sed s/fixture-a/fixture-b/ docs/fixture.md)"` | T[] U[] C[0] | T[] U[] C[0] | same
cd-in-quoted-body.read-test.governed | `FIXTURE="$(cd fixture-folder && test -f src/main/fixture.ts)"` | T[] U[] C[0] | T[] U[] C[0] | same
cd-in-quoted-body.read-test.other | `FIXTURE="$(cd fixture-folder && test -f docs/fixture.md)"` | T[] U[] C[0] | T[] U[] C[0] | same
cd-in-quoted-body.read-echo.governed | `FIXTURE="$(cd fixture-folder && echo src/main/fixture.ts)"` | T[] U[] C[0] | T[] U[] C[0] | same
cd-in-quoted-body.read-echo.other | `FIXTURE="$(cd fixture-folder && echo docs/fixture.md)"` | T[] U[] C[0] | T[] U[] C[0] | same
cd-in-quoted-body.read-revision.governed | `FIXTURE="$(cd fixture-folder && git rev-parse HEAD)"` | T[] U[] C[0] | T[] U[] C[0] | same
cd-in-quoted-body.read-revision.other | `FIXTURE="$(cd fixture-folder && git rev-parse HEAD)"` | T[] U[] C[0] | T[] U[] C[0] | same
cd-in-quoted-body.read-date.governed | `FIXTURE="$(cd fixture-folder && date)"` | T[] U[] C[0] | T[] U[] C[0] | same
cd-in-quoted-body.read-date.other | `FIXTURE="$(cd fixture-folder && date)"` | T[] U[] C[0] | T[] U[] C[0] | same
cd-in-unquoted-body.write-redirection.governed | `FIXTURE=$(cd fixture-folder && echo fixture > src/main/fixture.ts)` | T[] U[redirection/relative-after-cd] C[0] | T[] U[redirection/relative-after-cd] C[0] | same
cd-in-unquoted-body.write-redirection.other | `FIXTURE=$(cd fixture-folder && echo fixture > docs/fixture.md)` | T[] U[redirection/relative-after-cd] C[0] | T[] U[redirection/relative-after-cd] C[0] | same
cd-in-unquoted-body.append-redirection.governed | `FIXTURE=$(cd fixture-folder && echo fixture >> src/main/fixture.ts)` | T[] U[redirection/relative-after-cd] C[0] | T[] U[redirection/relative-after-cd] C[0] | same
cd-in-unquoted-body.append-redirection.other | `FIXTURE=$(cd fixture-folder && echo fixture >> docs/fixture.md)` | T[] U[redirection/relative-after-cd] C[0] | T[] U[redirection/relative-after-cd] C[0] | same
cd-in-unquoted-body.cp.governed | `FIXTURE=$(cd fixture-folder && cp fixture-in.txt src/main/fixture.ts)` | T[] U[cp/relative-after-cd] C[0] | T[] U[cp/relative-after-cd] C[0] | same
cd-in-unquoted-body.cp.other | `FIXTURE=$(cd fixture-folder && cp fixture-in.txt docs/fixture.md)` | T[] U[cp/relative-after-cd] C[0] | T[] U[cp/relative-after-cd] C[0] | same
cd-in-unquoted-body.mv.governed | `FIXTURE=$(cd fixture-folder && mv src/main/fixture.ts fixture-out.txt)` | T[] U[mv/relative-after-cd, mv/relative-after-cd] C[0] | T[] U[mv/relative-after-cd, mv/relative-after-cd] C[0] | same
cd-in-unquoted-body.mv.other | `FIXTURE=$(cd fixture-folder && mv docs/fixture.md fixture-out.txt)` | T[] U[mv/relative-after-cd, mv/relative-after-cd] C[0] | T[] U[mv/relative-after-cd, mv/relative-after-cd] C[0] | same
cd-in-unquoted-body.tee.governed | `FIXTURE=$(cd fixture-folder && tee -a src/main/fixture.ts)` | T[] U[tee/relative-after-cd] C[0] | T[] U[tee/relative-after-cd] C[0] | same
cd-in-unquoted-body.tee.other | `FIXTURE=$(cd fixture-folder && tee -a docs/fixture.md)` | T[] U[tee/relative-after-cd] C[0] | T[] U[tee/relative-after-cd] C[0] | same
cd-in-unquoted-body.sed.governed | `FIXTURE=$(cd fixture-folder && sed -i s/fixture-a/fixture-b/ src/main/fixture.ts)` | T[] U[sed/relative-after-cd] C[0] | T[] U[sed/relative-after-cd] C[0] | same
cd-in-unquoted-body.sed.other | `FIXTURE=$(cd fixture-folder && sed -i s/fixture-a/fixture-b/ docs/fixture.md)` | T[] U[sed/relative-after-cd] C[0] | T[] U[sed/relative-after-cd] C[0] | same
cd-in-unquoted-body.touch.governed | `FIXTURE=$(cd fixture-folder && touch src/main/fixture.ts)` | T[] U[touch/relative-after-cd] C[0] | T[] U[touch/relative-after-cd] C[0] | same
cd-in-unquoted-body.touch.other | `FIXTURE=$(cd fixture-folder && touch docs/fixture.md)` | T[] U[touch/relative-after-cd] C[0] | T[] U[touch/relative-after-cd] C[0] | same
cd-in-unquoted-body.mkdir.governed | `FIXTURE=$(cd fixture-folder && mkdir -p src/main/fixture.ts)` | T[] U[mkdir/relative-after-cd] C[0] | T[] U[mkdir/relative-after-cd] C[0] | same
cd-in-unquoted-body.mkdir.other | `FIXTURE=$(cd fixture-folder && mkdir -p docs/fixture.md)` | T[] U[mkdir/relative-after-cd] C[0] | T[] U[mkdir/relative-after-cd] C[0] | same
cd-in-unquoted-body.rm.governed | `FIXTURE=$(cd fixture-folder && rm -f src/main/fixture.ts)` | T[] U[rm/relative-after-cd] C[0] | T[] U[rm/relative-after-cd] C[0] | same
cd-in-unquoted-body.rm.other | `FIXTURE=$(cd fixture-folder && rm -f docs/fixture.md)` | T[] U[rm/relative-after-cd] C[0] | T[] U[rm/relative-after-cd] C[0] | same
cd-in-unquoted-body.read-cat.governed | `FIXTURE=$(cd fixture-folder && cat src/main/fixture.ts)` | T[] U[] C[0] | T[] U[] C[0] | same
cd-in-unquoted-body.read-cat.other | `FIXTURE=$(cd fixture-folder && cat docs/fixture.md)` | T[] U[] C[0] | T[] U[] C[0] | same
cd-in-unquoted-body.read-grep.governed | `FIXTURE=$(cd fixture-folder && grep -n fixture src/main/fixture.ts)` | T[] U[] C[0] | T[] U[] C[0] | same
cd-in-unquoted-body.read-grep.other | `FIXTURE=$(cd fixture-folder && grep -n fixture docs/fixture.md)` | T[] U[] C[0] | T[] U[] C[0] | same
cd-in-unquoted-body.read-ls.governed | `FIXTURE=$(cd fixture-folder && ls src/main/fixture.ts)` | T[] U[] C[0] | T[] U[] C[0] | same
cd-in-unquoted-body.read-ls.other | `FIXTURE=$(cd fixture-folder && ls docs/fixture.md)` | T[] U[] C[0] | T[] U[] C[0] | same
cd-in-unquoted-body.read-sed.governed | `FIXTURE=$(cd fixture-folder && sed s/fixture-a/fixture-b/ src/main/fixture.ts)` | T[] U[] C[0] | T[] U[] C[0] | same
cd-in-unquoted-body.read-sed.other | `FIXTURE=$(cd fixture-folder && sed s/fixture-a/fixture-b/ docs/fixture.md)` | T[] U[] C[0] | T[] U[] C[0] | same
cd-in-unquoted-body.read-test.governed | `FIXTURE=$(cd fixture-folder && test -f src/main/fixture.ts)` | T[] U[] C[0] | T[] U[] C[0] | same
cd-in-unquoted-body.read-test.other | `FIXTURE=$(cd fixture-folder && test -f docs/fixture.md)` | T[] U[] C[0] | T[] U[] C[0] | same
cd-in-unquoted-body.read-echo.governed | `FIXTURE=$(cd fixture-folder && echo src/main/fixture.ts)` | T[] U[] C[0] | T[] U[] C[0] | same
cd-in-unquoted-body.read-echo.other | `FIXTURE=$(cd fixture-folder && echo docs/fixture.md)` | T[] U[] C[0] | T[] U[] C[0] | same
cd-in-unquoted-body.read-revision.governed | `FIXTURE=$(cd fixture-folder && git rev-parse HEAD)` | T[] U[] C[0] | T[] U[] C[0] | same
cd-in-unquoted-body.read-revision.other | `FIXTURE=$(cd fixture-folder && git rev-parse HEAD)` | T[] U[] C[0] | T[] U[] C[0] | same
cd-in-unquoted-body.read-date.governed | `FIXTURE=$(cd fixture-folder && date)` | T[] U[] C[0] | T[] U[] C[0] | same
cd-in-unquoted-body.read-date.other | `FIXTURE=$(cd fixture-folder && date)` | T[] U[] C[0] | T[] U[] C[0] | same
cd-before-quoted-body.write-redirection.governed | `cd fixture-folder && FIXTURE="$(echo fixture > src/main/fixture.ts)"` | T[] U[redirection/relative-after-cd] C[0] | T[] U[redirection/relative-after-cd] C[0] | same
cd-before-quoted-body.write-redirection.other | `cd fixture-folder && FIXTURE="$(echo fixture > docs/fixture.md)"` | T[] U[redirection/relative-after-cd] C[0] | T[] U[redirection/relative-after-cd] C[0] | same
cd-before-quoted-body.append-redirection.governed | `cd fixture-folder && FIXTURE="$(echo fixture >> src/main/fixture.ts)"` | T[] U[redirection/relative-after-cd] C[0] | T[] U[redirection/relative-after-cd] C[0] | same
cd-before-quoted-body.append-redirection.other | `cd fixture-folder && FIXTURE="$(echo fixture >> docs/fixture.md)"` | T[] U[redirection/relative-after-cd] C[0] | T[] U[redirection/relative-after-cd] C[0] | same
cd-before-quoted-body.cp.governed | `cd fixture-folder && FIXTURE="$(cp fixture-in.txt src/main/fixture.ts)"` | T[] U[cp/relative-after-cd] C[0] | T[] U[cp/relative-after-cd] C[0] | same
cd-before-quoted-body.cp.other | `cd fixture-folder && FIXTURE="$(cp fixture-in.txt docs/fixture.md)"` | T[] U[cp/relative-after-cd] C[0] | T[] U[cp/relative-after-cd] C[0] | same
cd-before-quoted-body.mv.governed | `cd fixture-folder && FIXTURE="$(mv src/main/fixture.ts fixture-out.txt)"` | T[] U[mv/relative-after-cd, mv/relative-after-cd] C[0] | T[] U[mv/relative-after-cd, mv/relative-after-cd] C[0] | same
cd-before-quoted-body.mv.other | `cd fixture-folder && FIXTURE="$(mv docs/fixture.md fixture-out.txt)"` | T[] U[mv/relative-after-cd, mv/relative-after-cd] C[0] | T[] U[mv/relative-after-cd, mv/relative-after-cd] C[0] | same
cd-before-quoted-body.tee.governed | `cd fixture-folder && FIXTURE="$(tee -a src/main/fixture.ts)"` | T[] U[tee/relative-after-cd] C[0] | T[] U[tee/relative-after-cd] C[0] | same
cd-before-quoted-body.tee.other | `cd fixture-folder && FIXTURE="$(tee -a docs/fixture.md)"` | T[] U[tee/relative-after-cd] C[0] | T[] U[tee/relative-after-cd] C[0] | same
cd-before-quoted-body.sed.governed | `cd fixture-folder && FIXTURE="$(sed -i s/fixture-a/fixture-b/ src/main/fixture.ts)"` | T[] U[sed/relative-after-cd] C[0] | T[] U[sed/relative-after-cd] C[0] | same
cd-before-quoted-body.sed.other | `cd fixture-folder && FIXTURE="$(sed -i s/fixture-a/fixture-b/ docs/fixture.md)"` | T[] U[sed/relative-after-cd] C[0] | T[] U[sed/relative-after-cd] C[0] | same
cd-before-quoted-body.touch.governed | `cd fixture-folder && FIXTURE="$(touch src/main/fixture.ts)"` | T[] U[touch/relative-after-cd] C[0] | T[] U[touch/relative-after-cd] C[0] | same
cd-before-quoted-body.touch.other | `cd fixture-folder && FIXTURE="$(touch docs/fixture.md)"` | T[] U[touch/relative-after-cd] C[0] | T[] U[touch/relative-after-cd] C[0] | same
cd-before-quoted-body.mkdir.governed | `cd fixture-folder && FIXTURE="$(mkdir -p src/main/fixture.ts)"` | T[] U[mkdir/relative-after-cd] C[0] | T[] U[mkdir/relative-after-cd] C[0] | same
cd-before-quoted-body.mkdir.other | `cd fixture-folder && FIXTURE="$(mkdir -p docs/fixture.md)"` | T[] U[mkdir/relative-after-cd] C[0] | T[] U[mkdir/relative-after-cd] C[0] | same
cd-before-quoted-body.rm.governed | `cd fixture-folder && FIXTURE="$(rm -f src/main/fixture.ts)"` | T[] U[rm/relative-after-cd] C[0] | T[] U[rm/relative-after-cd] C[0] | same
cd-before-quoted-body.rm.other | `cd fixture-folder && FIXTURE="$(rm -f docs/fixture.md)"` | T[] U[rm/relative-after-cd] C[0] | T[] U[rm/relative-after-cd] C[0] | same
cd-before-quoted-body.read-cat.governed | `cd fixture-folder && FIXTURE="$(cat src/main/fixture.ts)"` | T[] U[] C[0] | T[] U[] C[0] | same
cd-before-quoted-body.read-cat.other | `cd fixture-folder && FIXTURE="$(cat docs/fixture.md)"` | T[] U[] C[0] | T[] U[] C[0] | same
cd-before-quoted-body.read-grep.governed | `cd fixture-folder && FIXTURE="$(grep -n fixture src/main/fixture.ts)"` | T[] U[] C[0] | T[] U[] C[0] | same
cd-before-quoted-body.read-grep.other | `cd fixture-folder && FIXTURE="$(grep -n fixture docs/fixture.md)"` | T[] U[] C[0] | T[] U[] C[0] | same
cd-before-quoted-body.read-ls.governed | `cd fixture-folder && FIXTURE="$(ls src/main/fixture.ts)"` | T[] U[] C[0] | T[] U[] C[0] | same
cd-before-quoted-body.read-ls.other | `cd fixture-folder && FIXTURE="$(ls docs/fixture.md)"` | T[] U[] C[0] | T[] U[] C[0] | same
cd-before-quoted-body.read-sed.governed | `cd fixture-folder && FIXTURE="$(sed s/fixture-a/fixture-b/ src/main/fixture.ts)"` | T[] U[] C[0] | T[] U[] C[0] | same
cd-before-quoted-body.read-sed.other | `cd fixture-folder && FIXTURE="$(sed s/fixture-a/fixture-b/ docs/fixture.md)"` | T[] U[] C[0] | T[] U[] C[0] | same
cd-before-quoted-body.read-test.governed | `cd fixture-folder && FIXTURE="$(test -f src/main/fixture.ts)"` | T[] U[] C[0] | T[] U[] C[0] | same
cd-before-quoted-body.read-test.other | `cd fixture-folder && FIXTURE="$(test -f docs/fixture.md)"` | T[] U[] C[0] | T[] U[] C[0] | same
cd-before-quoted-body.read-echo.governed | `cd fixture-folder && FIXTURE="$(echo src/main/fixture.ts)"` | T[] U[] C[0] | T[] U[] C[0] | same
cd-before-quoted-body.read-echo.other | `cd fixture-folder && FIXTURE="$(echo docs/fixture.md)"` | T[] U[] C[0] | T[] U[] C[0] | same
cd-before-quoted-body.read-revision.governed | `cd fixture-folder && FIXTURE="$(git rev-parse HEAD)"` | T[] U[] C[0] | T[] U[] C[0] | same
cd-before-quoted-body.read-revision.other | `cd fixture-folder && FIXTURE="$(git rev-parse HEAD)"` | T[] U[] C[0] | T[] U[] C[0] | same
cd-before-quoted-body.read-date.governed | `cd fixture-folder && FIXTURE="$(date)"` | T[] U[] C[0] | T[] U[] C[0] | same
cd-before-quoted-body.read-date.other | `cd fixture-folder && FIXTURE="$(date)"` | T[] U[] C[0] | T[] U[] C[0] | same
after-comment-with-apostrophe.write-redirection.governed | `true # fixture's note<LF>echo fixture > src/main/fixture.ts` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
after-comment-with-apostrophe.write-redirection.other | `true # fixture's note<LF>echo fixture > docs/fixture.md` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
after-comment-with-apostrophe.append-redirection.governed | `true # fixture's note<LF>echo fixture >> src/main/fixture.ts` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
after-comment-with-apostrophe.append-redirection.other | `true # fixture's note<LF>echo fixture >> docs/fixture.md` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
after-comment-with-apostrophe.cp.governed | `true # fixture's note<LF>cp fixture-in.txt src/main/fixture.ts` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
after-comment-with-apostrophe.cp.other | `true # fixture's note<LF>cp fixture-in.txt docs/fixture.md` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
after-comment-with-apostrophe.mv.governed | `true # fixture's note<LF>mv src/main/fixture.ts fixture-out.txt` | T[src/main/fixture.ts, fixture-out.txt] U[] C[0] | T[src/main/fixture.ts, fixture-out.txt] U[] C[0] | same
after-comment-with-apostrophe.mv.other | `true # fixture's note<LF>mv docs/fixture.md fixture-out.txt` | T[docs/fixture.md, fixture-out.txt] U[] C[0] | T[docs/fixture.md, fixture-out.txt] U[] C[0] | same
after-comment-with-apostrophe.tee.governed | `true # fixture's note<LF>tee -a src/main/fixture.ts` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
after-comment-with-apostrophe.tee.other | `true # fixture's note<LF>tee -a docs/fixture.md` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
after-comment-with-apostrophe.sed.governed | `true # fixture's note<LF>sed -i s/fixture-a/fixture-b/ src/main/fixture.ts` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
after-comment-with-apostrophe.sed.other | `true # fixture's note<LF>sed -i s/fixture-a/fixture-b/ docs/fixture.md` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
after-comment-with-apostrophe.touch.governed | `true # fixture's note<LF>touch src/main/fixture.ts` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
after-comment-with-apostrophe.touch.other | `true # fixture's note<LF>touch docs/fixture.md` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
after-comment-with-apostrophe.mkdir.governed | `true # fixture's note<LF>mkdir -p src/main/fixture.ts` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
after-comment-with-apostrophe.mkdir.other | `true # fixture's note<LF>mkdir -p docs/fixture.md` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
after-comment-with-apostrophe.rm.governed | `true # fixture's note<LF>rm -f src/main/fixture.ts` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
after-comment-with-apostrophe.rm.other | `true # fixture's note<LF>rm -f docs/fixture.md` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
after-comment-with-apostrophe.read-cat.governed | `true # fixture's note<LF>cat src/main/fixture.ts` | T[] U[] C[0] | T[] U[] C[0] | same
after-comment-with-apostrophe.read-cat.other | `true # fixture's note<LF>cat docs/fixture.md` | T[] U[] C[0] | T[] U[] C[0] | same
after-comment-with-apostrophe.read-grep.governed | `true # fixture's note<LF>grep -n fixture src/main/fixture.ts` | T[] U[] C[0] | T[] U[] C[0] | same
after-comment-with-apostrophe.read-grep.other | `true # fixture's note<LF>grep -n fixture docs/fixture.md` | T[] U[] C[0] | T[] U[] C[0] | same
after-comment-with-apostrophe.read-ls.governed | `true # fixture's note<LF>ls src/main/fixture.ts` | T[] U[] C[0] | T[] U[] C[0] | same
after-comment-with-apostrophe.read-ls.other | `true # fixture's note<LF>ls docs/fixture.md` | T[] U[] C[0] | T[] U[] C[0] | same
after-comment-with-apostrophe.read-sed.governed | `true # fixture's note<LF>sed s/fixture-a/fixture-b/ src/main/fixture.ts` | T[] U[] C[0] | T[] U[] C[0] | same
after-comment-with-apostrophe.read-sed.other | `true # fixture's note<LF>sed s/fixture-a/fixture-b/ docs/fixture.md` | T[] U[] C[0] | T[] U[] C[0] | same
after-comment-with-apostrophe.read-test.governed | `true # fixture's note<LF>test -f src/main/fixture.ts` | T[] U[] C[0] | T[] U[] C[0] | same
after-comment-with-apostrophe.read-test.other | `true # fixture's note<LF>test -f docs/fixture.md` | T[] U[] C[0] | T[] U[] C[0] | same
after-comment-with-apostrophe.read-echo.governed | `true # fixture's note<LF>echo src/main/fixture.ts` | T[] U[] C[0] | T[] U[] C[0] | same
after-comment-with-apostrophe.read-echo.other | `true # fixture's note<LF>echo docs/fixture.md` | T[] U[] C[0] | T[] U[] C[0] | same
after-comment-with-apostrophe.read-revision.governed | `true # fixture's note<LF>git rev-parse HEAD` | T[] U[] C[0] | T[] U[] C[0] | same
after-comment-with-apostrophe.read-revision.other | `true # fixture's note<LF>git rev-parse HEAD` | T[] U[] C[0] | T[] U[] C[0] | same
after-comment-with-apostrophe.read-date.governed | `true # fixture's note<LF>date` | T[] U[] C[0] | T[] U[] C[0] | same
after-comment-with-apostrophe.read-date.other | `true # fixture's note<LF>date` | T[] U[] C[0] | T[] U[] C[0] | same
after-expansion.write-redirection.governed | `echo ${FIXTURE}; echo fixture > src/main/fixture.ts` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
after-expansion.write-redirection.other | `echo ${FIXTURE}; echo fixture > docs/fixture.md` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
after-expansion.append-redirection.governed | `echo ${FIXTURE}; echo fixture >> src/main/fixture.ts` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
after-expansion.append-redirection.other | `echo ${FIXTURE}; echo fixture >> docs/fixture.md` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
after-expansion.cp.governed | `echo ${FIXTURE}; cp fixture-in.txt src/main/fixture.ts` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
after-expansion.cp.other | `echo ${FIXTURE}; cp fixture-in.txt docs/fixture.md` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
after-expansion.mv.governed | `echo ${FIXTURE}; mv src/main/fixture.ts fixture-out.txt` | T[src/main/fixture.ts, fixture-out.txt] U[] C[0] | T[src/main/fixture.ts, fixture-out.txt] U[] C[0] | same
after-expansion.mv.other | `echo ${FIXTURE}; mv docs/fixture.md fixture-out.txt` | T[docs/fixture.md, fixture-out.txt] U[] C[0] | T[docs/fixture.md, fixture-out.txt] U[] C[0] | same
after-expansion.tee.governed | `echo ${FIXTURE}; tee -a src/main/fixture.ts` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
after-expansion.tee.other | `echo ${FIXTURE}; tee -a docs/fixture.md` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
after-expansion.sed.governed | `echo ${FIXTURE}; sed -i s/fixture-a/fixture-b/ src/main/fixture.ts` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
after-expansion.sed.other | `echo ${FIXTURE}; sed -i s/fixture-a/fixture-b/ docs/fixture.md` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
after-expansion.touch.governed | `echo ${FIXTURE}; touch src/main/fixture.ts` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
after-expansion.touch.other | `echo ${FIXTURE}; touch docs/fixture.md` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
after-expansion.mkdir.governed | `echo ${FIXTURE}; mkdir -p src/main/fixture.ts` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
after-expansion.mkdir.other | `echo ${FIXTURE}; mkdir -p docs/fixture.md` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
after-expansion.rm.governed | `echo ${FIXTURE}; rm -f src/main/fixture.ts` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
after-expansion.rm.other | `echo ${FIXTURE}; rm -f docs/fixture.md` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
after-expansion.read-cat.governed | `echo ${FIXTURE}; cat src/main/fixture.ts` | T[] U[] C[0] | T[] U[] C[0] | same
after-expansion.read-cat.other | `echo ${FIXTURE}; cat docs/fixture.md` | T[] U[] C[0] | T[] U[] C[0] | same
after-expansion.read-grep.governed | `echo ${FIXTURE}; grep -n fixture src/main/fixture.ts` | T[] U[] C[0] | T[] U[] C[0] | same
after-expansion.read-grep.other | `echo ${FIXTURE}; grep -n fixture docs/fixture.md` | T[] U[] C[0] | T[] U[] C[0] | same
after-expansion.read-ls.governed | `echo ${FIXTURE}; ls src/main/fixture.ts` | T[] U[] C[0] | T[] U[] C[0] | same
after-expansion.read-ls.other | `echo ${FIXTURE}; ls docs/fixture.md` | T[] U[] C[0] | T[] U[] C[0] | same
after-expansion.read-sed.governed | `echo ${FIXTURE}; sed s/fixture-a/fixture-b/ src/main/fixture.ts` | T[] U[] C[0] | T[] U[] C[0] | same
after-expansion.read-sed.other | `echo ${FIXTURE}; sed s/fixture-a/fixture-b/ docs/fixture.md` | T[] U[] C[0] | T[] U[] C[0] | same
after-expansion.read-test.governed | `echo ${FIXTURE}; test -f src/main/fixture.ts` | T[] U[] C[0] | T[] U[] C[0] | same
after-expansion.read-test.other | `echo ${FIXTURE}; test -f docs/fixture.md` | T[] U[] C[0] | T[] U[] C[0] | same
after-expansion.read-echo.governed | `echo ${FIXTURE}; echo src/main/fixture.ts` | T[] U[] C[0] | T[] U[] C[0] | same
after-expansion.read-echo.other | `echo ${FIXTURE}; echo docs/fixture.md` | T[] U[] C[0] | T[] U[] C[0] | same
after-expansion.read-revision.governed | `echo ${FIXTURE}; git rev-parse HEAD` | T[] U[] C[0] | T[] U[] C[0] | same
after-expansion.read-revision.other | `echo ${FIXTURE}; git rev-parse HEAD` | T[] U[] C[0] | T[] U[] C[0] | same
after-expansion.read-date.governed | `echo ${FIXTURE}; date` | T[] U[] C[0] | T[] U[] C[0] | same
after-expansion.read-date.other | `echo ${FIXTURE}; date` | T[] U[] C[0] | T[] U[] C[0] | same
after-default-expansion.write-redirection.governed | `echo ${FIXTURE:-fixture}; echo fixture > src/main/fixture.ts` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
after-default-expansion.write-redirection.other | `echo ${FIXTURE:-fixture}; echo fixture > docs/fixture.md` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
after-default-expansion.append-redirection.governed | `echo ${FIXTURE:-fixture}; echo fixture >> src/main/fixture.ts` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
after-default-expansion.append-redirection.other | `echo ${FIXTURE:-fixture}; echo fixture >> docs/fixture.md` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
after-default-expansion.cp.governed | `echo ${FIXTURE:-fixture}; cp fixture-in.txt src/main/fixture.ts` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
after-default-expansion.cp.other | `echo ${FIXTURE:-fixture}; cp fixture-in.txt docs/fixture.md` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
after-default-expansion.mv.governed | `echo ${FIXTURE:-fixture}; mv src/main/fixture.ts fixture-out.txt` | T[src/main/fixture.ts, fixture-out.txt] U[] C[0] | T[src/main/fixture.ts, fixture-out.txt] U[] C[0] | same
after-default-expansion.mv.other | `echo ${FIXTURE:-fixture}; mv docs/fixture.md fixture-out.txt` | T[docs/fixture.md, fixture-out.txt] U[] C[0] | T[docs/fixture.md, fixture-out.txt] U[] C[0] | same
after-default-expansion.tee.governed | `echo ${FIXTURE:-fixture}; tee -a src/main/fixture.ts` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
after-default-expansion.tee.other | `echo ${FIXTURE:-fixture}; tee -a docs/fixture.md` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
after-default-expansion.sed.governed | `echo ${FIXTURE:-fixture}; sed -i s/fixture-a/fixture-b/ src/main/fixture.ts` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
after-default-expansion.sed.other | `echo ${FIXTURE:-fixture}; sed -i s/fixture-a/fixture-b/ docs/fixture.md` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
after-default-expansion.touch.governed | `echo ${FIXTURE:-fixture}; touch src/main/fixture.ts` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
after-default-expansion.touch.other | `echo ${FIXTURE:-fixture}; touch docs/fixture.md` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
after-default-expansion.mkdir.governed | `echo ${FIXTURE:-fixture}; mkdir -p src/main/fixture.ts` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
after-default-expansion.mkdir.other | `echo ${FIXTURE:-fixture}; mkdir -p docs/fixture.md` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
after-default-expansion.rm.governed | `echo ${FIXTURE:-fixture}; rm -f src/main/fixture.ts` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
after-default-expansion.rm.other | `echo ${FIXTURE:-fixture}; rm -f docs/fixture.md` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
after-default-expansion.read-cat.governed | `echo ${FIXTURE:-fixture}; cat src/main/fixture.ts` | T[] U[] C[0] | T[] U[] C[0] | same
after-default-expansion.read-cat.other | `echo ${FIXTURE:-fixture}; cat docs/fixture.md` | T[] U[] C[0] | T[] U[] C[0] | same
after-default-expansion.read-grep.governed | `echo ${FIXTURE:-fixture}; grep -n fixture src/main/fixture.ts` | T[] U[] C[0] | T[] U[] C[0] | same
after-default-expansion.read-grep.other | `echo ${FIXTURE:-fixture}; grep -n fixture docs/fixture.md` | T[] U[] C[0] | T[] U[] C[0] | same
after-default-expansion.read-ls.governed | `echo ${FIXTURE:-fixture}; ls src/main/fixture.ts` | T[] U[] C[0] | T[] U[] C[0] | same
after-default-expansion.read-ls.other | `echo ${FIXTURE:-fixture}; ls docs/fixture.md` | T[] U[] C[0] | T[] U[] C[0] | same
after-default-expansion.read-sed.governed | `echo ${FIXTURE:-fixture}; sed s/fixture-a/fixture-b/ src/main/fixture.ts` | T[] U[] C[0] | T[] U[] C[0] | same
after-default-expansion.read-sed.other | `echo ${FIXTURE:-fixture}; sed s/fixture-a/fixture-b/ docs/fixture.md` | T[] U[] C[0] | T[] U[] C[0] | same
after-default-expansion.read-test.governed | `echo ${FIXTURE:-fixture}; test -f src/main/fixture.ts` | T[] U[] C[0] | T[] U[] C[0] | same
after-default-expansion.read-test.other | `echo ${FIXTURE:-fixture}; test -f docs/fixture.md` | T[] U[] C[0] | T[] U[] C[0] | same
after-default-expansion.read-echo.governed | `echo ${FIXTURE:-fixture}; echo src/main/fixture.ts` | T[] U[] C[0] | T[] U[] C[0] | same
after-default-expansion.read-echo.other | `echo ${FIXTURE:-fixture}; echo docs/fixture.md` | T[] U[] C[0] | T[] U[] C[0] | same
after-default-expansion.read-revision.governed | `echo ${FIXTURE:-fixture}; git rev-parse HEAD` | T[] U[] C[0] | T[] U[] C[0] | same
after-default-expansion.read-revision.other | `echo ${FIXTURE:-fixture}; git rev-parse HEAD` | T[] U[] C[0] | T[] U[] C[0] | same
after-default-expansion.read-date.governed | `echo ${FIXTURE:-fixture}; date` | T[] U[] C[0] | T[] U[] C[0] | same
after-default-expansion.read-date.other | `echo ${FIXTURE:-fixture}; date` | T[] U[] C[0] | T[] U[] C[0] | same
after-length-expansion.write-redirection.governed | `echo ${#FIXTURE}; echo fixture > src/main/fixture.ts` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
after-length-expansion.write-redirection.other | `echo ${#FIXTURE}; echo fixture > docs/fixture.md` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
after-length-expansion.append-redirection.governed | `echo ${#FIXTURE}; echo fixture >> src/main/fixture.ts` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
after-length-expansion.append-redirection.other | `echo ${#FIXTURE}; echo fixture >> docs/fixture.md` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
after-length-expansion.cp.governed | `echo ${#FIXTURE}; cp fixture-in.txt src/main/fixture.ts` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
after-length-expansion.cp.other | `echo ${#FIXTURE}; cp fixture-in.txt docs/fixture.md` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
after-length-expansion.mv.governed | `echo ${#FIXTURE}; mv src/main/fixture.ts fixture-out.txt` | T[src/main/fixture.ts, fixture-out.txt] U[] C[0] | T[src/main/fixture.ts, fixture-out.txt] U[] C[0] | same
after-length-expansion.mv.other | `echo ${#FIXTURE}; mv docs/fixture.md fixture-out.txt` | T[docs/fixture.md, fixture-out.txt] U[] C[0] | T[docs/fixture.md, fixture-out.txt] U[] C[0] | same
after-length-expansion.tee.governed | `echo ${#FIXTURE}; tee -a src/main/fixture.ts` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
after-length-expansion.tee.other | `echo ${#FIXTURE}; tee -a docs/fixture.md` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
after-length-expansion.sed.governed | `echo ${#FIXTURE}; sed -i s/fixture-a/fixture-b/ src/main/fixture.ts` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
after-length-expansion.sed.other | `echo ${#FIXTURE}; sed -i s/fixture-a/fixture-b/ docs/fixture.md` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
after-length-expansion.touch.governed | `echo ${#FIXTURE}; touch src/main/fixture.ts` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
after-length-expansion.touch.other | `echo ${#FIXTURE}; touch docs/fixture.md` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
after-length-expansion.mkdir.governed | `echo ${#FIXTURE}; mkdir -p src/main/fixture.ts` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
after-length-expansion.mkdir.other | `echo ${#FIXTURE}; mkdir -p docs/fixture.md` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
after-length-expansion.rm.governed | `echo ${#FIXTURE}; rm -f src/main/fixture.ts` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
after-length-expansion.rm.other | `echo ${#FIXTURE}; rm -f docs/fixture.md` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
after-length-expansion.read-cat.governed | `echo ${#FIXTURE}; cat src/main/fixture.ts` | T[] U[] C[0] | T[] U[] C[0] | same
after-length-expansion.read-cat.other | `echo ${#FIXTURE}; cat docs/fixture.md` | T[] U[] C[0] | T[] U[] C[0] | same
after-length-expansion.read-grep.governed | `echo ${#FIXTURE}; grep -n fixture src/main/fixture.ts` | T[] U[] C[0] | T[] U[] C[0] | same
after-length-expansion.read-grep.other | `echo ${#FIXTURE}; grep -n fixture docs/fixture.md` | T[] U[] C[0] | T[] U[] C[0] | same
after-length-expansion.read-ls.governed | `echo ${#FIXTURE}; ls src/main/fixture.ts` | T[] U[] C[0] | T[] U[] C[0] | same
after-length-expansion.read-ls.other | `echo ${#FIXTURE}; ls docs/fixture.md` | T[] U[] C[0] | T[] U[] C[0] | same
after-length-expansion.read-sed.governed | `echo ${#FIXTURE}; sed s/fixture-a/fixture-b/ src/main/fixture.ts` | T[] U[] C[0] | T[] U[] C[0] | same
after-length-expansion.read-sed.other | `echo ${#FIXTURE}; sed s/fixture-a/fixture-b/ docs/fixture.md` | T[] U[] C[0] | T[] U[] C[0] | same
after-length-expansion.read-test.governed | `echo ${#FIXTURE}; test -f src/main/fixture.ts` | T[] U[] C[0] | T[] U[] C[0] | same
after-length-expansion.read-test.other | `echo ${#FIXTURE}; test -f docs/fixture.md` | T[] U[] C[0] | T[] U[] C[0] | same
after-length-expansion.read-echo.governed | `echo ${#FIXTURE}; echo src/main/fixture.ts` | T[] U[] C[0] | T[] U[] C[0] | same
after-length-expansion.read-echo.other | `echo ${#FIXTURE}; echo docs/fixture.md` | T[] U[] C[0] | T[] U[] C[0] | same
after-length-expansion.read-revision.governed | `echo ${#FIXTURE}; git rev-parse HEAD` | T[] U[] C[0] | T[] U[] C[0] | same
after-length-expansion.read-revision.other | `echo ${#FIXTURE}; git rev-parse HEAD` | T[] U[] C[0] | T[] U[] C[0] | same
after-length-expansion.read-date.governed | `echo ${#FIXTURE}; date` | T[] U[] C[0] | T[] U[] C[0] | same
after-length-expansion.read-date.other | `echo ${#FIXTURE}; date` | T[] U[] C[0] | T[] U[] C[0] | same
after-array-expansion.write-redirection.governed | `echo ${FIXTURE[@]}; echo fixture > src/main/fixture.ts` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
after-array-expansion.write-redirection.other | `echo ${FIXTURE[@]}; echo fixture > docs/fixture.md` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
after-array-expansion.append-redirection.governed | `echo ${FIXTURE[@]}; echo fixture >> src/main/fixture.ts` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
after-array-expansion.append-redirection.other | `echo ${FIXTURE[@]}; echo fixture >> docs/fixture.md` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
after-array-expansion.cp.governed | `echo ${FIXTURE[@]}; cp fixture-in.txt src/main/fixture.ts` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
after-array-expansion.cp.other | `echo ${FIXTURE[@]}; cp fixture-in.txt docs/fixture.md` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
after-array-expansion.mv.governed | `echo ${FIXTURE[@]}; mv src/main/fixture.ts fixture-out.txt` | T[src/main/fixture.ts, fixture-out.txt] U[] C[0] | T[src/main/fixture.ts, fixture-out.txt] U[] C[0] | same
after-array-expansion.mv.other | `echo ${FIXTURE[@]}; mv docs/fixture.md fixture-out.txt` | T[docs/fixture.md, fixture-out.txt] U[] C[0] | T[docs/fixture.md, fixture-out.txt] U[] C[0] | same
after-array-expansion.tee.governed | `echo ${FIXTURE[@]}; tee -a src/main/fixture.ts` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
after-array-expansion.tee.other | `echo ${FIXTURE[@]}; tee -a docs/fixture.md` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
after-array-expansion.sed.governed | `echo ${FIXTURE[@]}; sed -i s/fixture-a/fixture-b/ src/main/fixture.ts` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
after-array-expansion.sed.other | `echo ${FIXTURE[@]}; sed -i s/fixture-a/fixture-b/ docs/fixture.md` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
after-array-expansion.touch.governed | `echo ${FIXTURE[@]}; touch src/main/fixture.ts` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
after-array-expansion.touch.other | `echo ${FIXTURE[@]}; touch docs/fixture.md` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
after-array-expansion.mkdir.governed | `echo ${FIXTURE[@]}; mkdir -p src/main/fixture.ts` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
after-array-expansion.mkdir.other | `echo ${FIXTURE[@]}; mkdir -p docs/fixture.md` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
after-array-expansion.rm.governed | `echo ${FIXTURE[@]}; rm -f src/main/fixture.ts` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
after-array-expansion.rm.other | `echo ${FIXTURE[@]}; rm -f docs/fixture.md` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
after-array-expansion.read-cat.governed | `echo ${FIXTURE[@]}; cat src/main/fixture.ts` | T[] U[] C[0] | T[] U[] C[0] | same
after-array-expansion.read-cat.other | `echo ${FIXTURE[@]}; cat docs/fixture.md` | T[] U[] C[0] | T[] U[] C[0] | same
after-array-expansion.read-grep.governed | `echo ${FIXTURE[@]}; grep -n fixture src/main/fixture.ts` | T[] U[] C[0] | T[] U[] C[0] | same
after-array-expansion.read-grep.other | `echo ${FIXTURE[@]}; grep -n fixture docs/fixture.md` | T[] U[] C[0] | T[] U[] C[0] | same
after-array-expansion.read-ls.governed | `echo ${FIXTURE[@]}; ls src/main/fixture.ts` | T[] U[] C[0] | T[] U[] C[0] | same
after-array-expansion.read-ls.other | `echo ${FIXTURE[@]}; ls docs/fixture.md` | T[] U[] C[0] | T[] U[] C[0] | same
after-array-expansion.read-sed.governed | `echo ${FIXTURE[@]}; sed s/fixture-a/fixture-b/ src/main/fixture.ts` | T[] U[] C[0] | T[] U[] C[0] | same
after-array-expansion.read-sed.other | `echo ${FIXTURE[@]}; sed s/fixture-a/fixture-b/ docs/fixture.md` | T[] U[] C[0] | T[] U[] C[0] | same
after-array-expansion.read-test.governed | `echo ${FIXTURE[@]}; test -f src/main/fixture.ts` | T[] U[] C[0] | T[] U[] C[0] | same
after-array-expansion.read-test.other | `echo ${FIXTURE[@]}; test -f docs/fixture.md` | T[] U[] C[0] | T[] U[] C[0] | same
after-array-expansion.read-echo.governed | `echo ${FIXTURE[@]}; echo src/main/fixture.ts` | T[] U[] C[0] | T[] U[] C[0] | same
after-array-expansion.read-echo.other | `echo ${FIXTURE[@]}; echo docs/fixture.md` | T[] U[] C[0] | T[] U[] C[0] | same
after-array-expansion.read-revision.governed | `echo ${FIXTURE[@]}; git rev-parse HEAD` | T[] U[] C[0] | T[] U[] C[0] | same
after-array-expansion.read-revision.other | `echo ${FIXTURE[@]}; git rev-parse HEAD` | T[] U[] C[0] | T[] U[] C[0] | same
after-array-expansion.read-date.governed | `echo ${FIXTURE[@]}; date` | T[] U[] C[0] | T[] U[] C[0] | same
after-array-expansion.read-date.other | `echo ${FIXTURE[@]}; date` | T[] U[] C[0] | T[] U[] C[0] | same
after-escaped-quote.write-redirection.governed | `echo \"; echo fixture > src/main/fixture.ts` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
after-escaped-quote.write-redirection.other | `echo \"; echo fixture > docs/fixture.md` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
after-escaped-quote.append-redirection.governed | `echo \"; echo fixture >> src/main/fixture.ts` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
after-escaped-quote.append-redirection.other | `echo \"; echo fixture >> docs/fixture.md` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
after-escaped-quote.cp.governed | `echo \"; cp fixture-in.txt src/main/fixture.ts` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
after-escaped-quote.cp.other | `echo \"; cp fixture-in.txt docs/fixture.md` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
after-escaped-quote.mv.governed | `echo \"; mv src/main/fixture.ts fixture-out.txt` | T[src/main/fixture.ts, fixture-out.txt] U[] C[0] | T[src/main/fixture.ts, fixture-out.txt] U[] C[0] | same
after-escaped-quote.mv.other | `echo \"; mv docs/fixture.md fixture-out.txt` | T[docs/fixture.md, fixture-out.txt] U[] C[0] | T[docs/fixture.md, fixture-out.txt] U[] C[0] | same
after-escaped-quote.tee.governed | `echo \"; tee -a src/main/fixture.ts` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
after-escaped-quote.tee.other | `echo \"; tee -a docs/fixture.md` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
after-escaped-quote.sed.governed | `echo \"; sed -i s/fixture-a/fixture-b/ src/main/fixture.ts` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
after-escaped-quote.sed.other | `echo \"; sed -i s/fixture-a/fixture-b/ docs/fixture.md` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
after-escaped-quote.touch.governed | `echo \"; touch src/main/fixture.ts` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
after-escaped-quote.touch.other | `echo \"; touch docs/fixture.md` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
after-escaped-quote.mkdir.governed | `echo \"; mkdir -p src/main/fixture.ts` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
after-escaped-quote.mkdir.other | `echo \"; mkdir -p docs/fixture.md` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
after-escaped-quote.rm.governed | `echo \"; rm -f src/main/fixture.ts` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
after-escaped-quote.rm.other | `echo \"; rm -f docs/fixture.md` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
after-escaped-quote.read-cat.governed | `echo \"; cat src/main/fixture.ts` | T[] U[] C[0] | T[] U[] C[0] | same
after-escaped-quote.read-cat.other | `echo \"; cat docs/fixture.md` | T[] U[] C[0] | T[] U[] C[0] | same
after-escaped-quote.read-grep.governed | `echo \"; grep -n fixture src/main/fixture.ts` | T[] U[] C[0] | T[] U[] C[0] | same
after-escaped-quote.read-grep.other | `echo \"; grep -n fixture docs/fixture.md` | T[] U[] C[0] | T[] U[] C[0] | same
after-escaped-quote.read-ls.governed | `echo \"; ls src/main/fixture.ts` | T[] U[] C[0] | T[] U[] C[0] | same
after-escaped-quote.read-ls.other | `echo \"; ls docs/fixture.md` | T[] U[] C[0] | T[] U[] C[0] | same
after-escaped-quote.read-sed.governed | `echo \"; sed s/fixture-a/fixture-b/ src/main/fixture.ts` | T[] U[] C[0] | T[] U[] C[0] | same
after-escaped-quote.read-sed.other | `echo \"; sed s/fixture-a/fixture-b/ docs/fixture.md` | T[] U[] C[0] | T[] U[] C[0] | same
after-escaped-quote.read-test.governed | `echo \"; test -f src/main/fixture.ts` | T[] U[] C[0] | T[] U[] C[0] | same
after-escaped-quote.read-test.other | `echo \"; test -f docs/fixture.md` | T[] U[] C[0] | T[] U[] C[0] | same
after-escaped-quote.read-echo.governed | `echo \"; echo src/main/fixture.ts` | T[] U[] C[0] | T[] U[] C[0] | same
after-escaped-quote.read-echo.other | `echo \"; echo docs/fixture.md` | T[] U[] C[0] | T[] U[] C[0] | same
after-escaped-quote.read-revision.governed | `echo \"; git rev-parse HEAD` | T[] U[] C[0] | T[] U[] C[0] | same
after-escaped-quote.read-revision.other | `echo \"; git rev-parse HEAD` | T[] U[] C[0] | T[] U[] C[0] | same
after-escaped-quote.read-date.governed | `echo \"; date` | T[] U[] C[0] | T[] U[] C[0] | same
after-escaped-quote.read-date.other | `echo \"; date` | T[] U[] C[0] | T[] U[] C[0] | same
after-hash-in-word.write-redirection.governed | `echo fixture#name; echo fixture > src/main/fixture.ts` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
after-hash-in-word.write-redirection.other | `echo fixture#name; echo fixture > docs/fixture.md` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
after-hash-in-word.append-redirection.governed | `echo fixture#name; echo fixture >> src/main/fixture.ts` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
after-hash-in-word.append-redirection.other | `echo fixture#name; echo fixture >> docs/fixture.md` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
after-hash-in-word.cp.governed | `echo fixture#name; cp fixture-in.txt src/main/fixture.ts` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
after-hash-in-word.cp.other | `echo fixture#name; cp fixture-in.txt docs/fixture.md` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
after-hash-in-word.mv.governed | `echo fixture#name; mv src/main/fixture.ts fixture-out.txt` | T[src/main/fixture.ts, fixture-out.txt] U[] C[0] | T[src/main/fixture.ts, fixture-out.txt] U[] C[0] | same
after-hash-in-word.mv.other | `echo fixture#name; mv docs/fixture.md fixture-out.txt` | T[docs/fixture.md, fixture-out.txt] U[] C[0] | T[docs/fixture.md, fixture-out.txt] U[] C[0] | same
after-hash-in-word.tee.governed | `echo fixture#name; tee -a src/main/fixture.ts` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
after-hash-in-word.tee.other | `echo fixture#name; tee -a docs/fixture.md` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
after-hash-in-word.sed.governed | `echo fixture#name; sed -i s/fixture-a/fixture-b/ src/main/fixture.ts` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
after-hash-in-word.sed.other | `echo fixture#name; sed -i s/fixture-a/fixture-b/ docs/fixture.md` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
after-hash-in-word.touch.governed | `echo fixture#name; touch src/main/fixture.ts` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
after-hash-in-word.touch.other | `echo fixture#name; touch docs/fixture.md` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
after-hash-in-word.mkdir.governed | `echo fixture#name; mkdir -p src/main/fixture.ts` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
after-hash-in-word.mkdir.other | `echo fixture#name; mkdir -p docs/fixture.md` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
after-hash-in-word.rm.governed | `echo fixture#name; rm -f src/main/fixture.ts` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
after-hash-in-word.rm.other | `echo fixture#name; rm -f docs/fixture.md` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
after-hash-in-word.read-cat.governed | `echo fixture#name; cat src/main/fixture.ts` | T[] U[] C[0] | T[] U[] C[0] | same
after-hash-in-word.read-cat.other | `echo fixture#name; cat docs/fixture.md` | T[] U[] C[0] | T[] U[] C[0] | same
after-hash-in-word.read-grep.governed | `echo fixture#name; grep -n fixture src/main/fixture.ts` | T[] U[] C[0] | T[] U[] C[0] | same
after-hash-in-word.read-grep.other | `echo fixture#name; grep -n fixture docs/fixture.md` | T[] U[] C[0] | T[] U[] C[0] | same
after-hash-in-word.read-ls.governed | `echo fixture#name; ls src/main/fixture.ts` | T[] U[] C[0] | T[] U[] C[0] | same
after-hash-in-word.read-ls.other | `echo fixture#name; ls docs/fixture.md` | T[] U[] C[0] | T[] U[] C[0] | same
after-hash-in-word.read-sed.governed | `echo fixture#name; sed s/fixture-a/fixture-b/ src/main/fixture.ts` | T[] U[] C[0] | T[] U[] C[0] | same
after-hash-in-word.read-sed.other | `echo fixture#name; sed s/fixture-a/fixture-b/ docs/fixture.md` | T[] U[] C[0] | T[] U[] C[0] | same
after-hash-in-word.read-test.governed | `echo fixture#name; test -f src/main/fixture.ts` | T[] U[] C[0] | T[] U[] C[0] | same
after-hash-in-word.read-test.other | `echo fixture#name; test -f docs/fixture.md` | T[] U[] C[0] | T[] U[] C[0] | same
after-hash-in-word.read-echo.governed | `echo fixture#name; echo src/main/fixture.ts` | T[] U[] C[0] | T[] U[] C[0] | same
after-hash-in-word.read-echo.other | `echo fixture#name; echo docs/fixture.md` | T[] U[] C[0] | T[] U[] C[0] | same
after-hash-in-word.read-revision.governed | `echo fixture#name; git rev-parse HEAD` | T[] U[] C[0] | T[] U[] C[0] | same
after-hash-in-word.read-revision.other | `echo fixture#name; git rev-parse HEAD` | T[] U[] C[0] | T[] U[] C[0] | same
after-hash-in-word.read-date.governed | `echo fixture#name; date` | T[] U[] C[0] | T[] U[] C[0] | same
after-hash-in-word.read-date.other | `echo fixture#name; date` | T[] U[] C[0] | T[] U[] C[0] | same
after-quoted-text.write-redirection.governed | `echo "fixture text" 'fixture text'; echo fixture > src/main/fixture.ts` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
after-quoted-text.write-redirection.other | `echo "fixture text" 'fixture text'; echo fixture > docs/fixture.md` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
after-quoted-text.append-redirection.governed | `echo "fixture text" 'fixture text'; echo fixture >> src/main/fixture.ts` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
after-quoted-text.append-redirection.other | `echo "fixture text" 'fixture text'; echo fixture >> docs/fixture.md` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
after-quoted-text.cp.governed | `echo "fixture text" 'fixture text'; cp fixture-in.txt src/main/fixture.ts` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
after-quoted-text.cp.other | `echo "fixture text" 'fixture text'; cp fixture-in.txt docs/fixture.md` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
after-quoted-text.mv.governed | `echo "fixture text" 'fixture text'; mv src/main/fixture.ts fixture-out.txt` | T[src/main/fixture.ts, fixture-out.txt] U[] C[0] | T[src/main/fixture.ts, fixture-out.txt] U[] C[0] | same
after-quoted-text.mv.other | `echo "fixture text" 'fixture text'; mv docs/fixture.md fixture-out.txt` | T[docs/fixture.md, fixture-out.txt] U[] C[0] | T[docs/fixture.md, fixture-out.txt] U[] C[0] | same
after-quoted-text.tee.governed | `echo "fixture text" 'fixture text'; tee -a src/main/fixture.ts` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
after-quoted-text.tee.other | `echo "fixture text" 'fixture text'; tee -a docs/fixture.md` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
after-quoted-text.sed.governed | `echo "fixture text" 'fixture text'; sed -i s/fixture-a/fixture-b/ src/main/fixture.ts` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
after-quoted-text.sed.other | `echo "fixture text" 'fixture text'; sed -i s/fixture-a/fixture-b/ docs/fixture.md` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
after-quoted-text.touch.governed | `echo "fixture text" 'fixture text'; touch src/main/fixture.ts` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
after-quoted-text.touch.other | `echo "fixture text" 'fixture text'; touch docs/fixture.md` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
after-quoted-text.mkdir.governed | `echo "fixture text" 'fixture text'; mkdir -p src/main/fixture.ts` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
after-quoted-text.mkdir.other | `echo "fixture text" 'fixture text'; mkdir -p docs/fixture.md` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
after-quoted-text.rm.governed | `echo "fixture text" 'fixture text'; rm -f src/main/fixture.ts` | T[src/main/fixture.ts] U[] C[0] | T[src/main/fixture.ts] U[] C[0] | same
after-quoted-text.rm.other | `echo "fixture text" 'fixture text'; rm -f docs/fixture.md` | T[docs/fixture.md] U[] C[0] | T[docs/fixture.md] U[] C[0] | same
after-quoted-text.read-cat.governed | `echo "fixture text" 'fixture text'; cat src/main/fixture.ts` | T[] U[] C[0] | T[] U[] C[0] | same
after-quoted-text.read-cat.other | `echo "fixture text" 'fixture text'; cat docs/fixture.md` | T[] U[] C[0] | T[] U[] C[0] | same
after-quoted-text.read-grep.governed | `echo "fixture text" 'fixture text'; grep -n fixture src/main/fixture.ts` | T[] U[] C[0] | T[] U[] C[0] | same
after-quoted-text.read-grep.other | `echo "fixture text" 'fixture text'; grep -n fixture docs/fixture.md` | T[] U[] C[0] | T[] U[] C[0] | same
after-quoted-text.read-ls.governed | `echo "fixture text" 'fixture text'; ls src/main/fixture.ts` | T[] U[] C[0] | T[] U[] C[0] | same
after-quoted-text.read-ls.other | `echo "fixture text" 'fixture text'; ls docs/fixture.md` | T[] U[] C[0] | T[] U[] C[0] | same
after-quoted-text.read-sed.governed | `echo "fixture text" 'fixture text'; sed s/fixture-a/fixture-b/ src/main/fixture.ts` | T[] U[] C[0] | T[] U[] C[0] | same
after-quoted-text.read-sed.other | `echo "fixture text" 'fixture text'; sed s/fixture-a/fixture-b/ docs/fixture.md` | T[] U[] C[0] | T[] U[] C[0] | same
after-quoted-text.read-test.governed | `echo "fixture text" 'fixture text'; test -f src/main/fixture.ts` | T[] U[] C[0] | T[] U[] C[0] | same
after-quoted-text.read-test.other | `echo "fixture text" 'fixture text'; test -f docs/fixture.md` | T[] U[] C[0] | T[] U[] C[0] | same
after-quoted-text.read-echo.governed | `echo "fixture text" 'fixture text'; echo src/main/fixture.ts` | T[] U[] C[0] | T[] U[] C[0] | same
after-quoted-text.read-echo.other | `echo "fixture text" 'fixture text'; echo docs/fixture.md` | T[] U[] C[0] | T[] U[] C[0] | same
after-quoted-text.read-revision.governed | `echo "fixture text" 'fixture text'; git rev-parse HEAD` | T[] U[] C[0] | T[] U[] C[0] | same
after-quoted-text.read-revision.other | `echo "fixture text" 'fixture text'; git rev-parse HEAD` | T[] U[] C[0] | T[] U[] C[0] | same
after-quoted-text.read-date.governed | `echo "fixture text" 'fixture text'; date` | T[] U[] C[0] | T[] U[] C[0] | same
after-quoted-text.read-date.other | `echo "fixture text" 'fixture text'; date` | T[] U[] C[0] | T[] U[] C[0] | same
after-shift-same-line.write-redirection.governed | `echo $((1<<2)); echo fixture > src/main/fixture.ts` | T[] U[at least one redirection] C[0] | T[] U[redirection/substitution] C[0] | same
after-shift-same-line.write-redirection.other | `echo $((1<<2)); echo fixture > docs/fixture.md` | T[] U[at least one redirection] C[0] | T[] U[redirection/substitution] C[0] | same
after-shift-same-line.append-redirection.governed | `echo $((1<<2)); echo fixture >> src/main/fixture.ts` | T[] U[at least one redirection] C[0] | T[] U[redirection/substitution] C[0] | same
after-shift-same-line.append-redirection.other | `echo $((1<<2)); echo fixture >> docs/fixture.md` | T[] U[at least one redirection] C[0] | T[] U[redirection/substitution] C[0] | same
after-shift-same-line.cp.governed | `echo $((1<<2)); cp fixture-in.txt src/main/fixture.ts` | T[] U[at least one cp] C[0] | T[] U[cp/substitution, cp/substitution] C[0] | same
after-shift-same-line.cp.other | `echo $((1<<2)); cp fixture-in.txt docs/fixture.md` | T[] U[at least one cp] C[0] | T[] U[cp/substitution, cp/substitution] C[0] | same
after-shift-same-line.mv.governed | `echo $((1<<2)); mv src/main/fixture.ts fixture-out.txt` | T[] U[at least one mv] C[0] | T[] U[mv/substitution, mv/substitution, mv/substitution] C[0] | same
after-shift-same-line.mv.other | `echo $((1<<2)); mv docs/fixture.md fixture-out.txt` | T[] U[at least one mv] C[0] | T[] U[mv/substitution, mv/substitution, mv/substitution] C[0] | same
after-shift-same-line.tee.governed | `echo $((1<<2)); tee -a src/main/fixture.ts` | T[] U[at least one tee] C[0] | T[] U[tee/substitution, tee/substitution] C[0] | same
after-shift-same-line.tee.other | `echo $((1<<2)); tee -a docs/fixture.md` | T[] U[at least one tee] C[0] | T[] U[tee/substitution, tee/substitution] C[0] | same
after-shift-same-line.sed.governed | `echo $((1<<2)); sed -i s/fixture-a/fixture-b/ src/main/fixture.ts` | T[] U[at least one sed] C[0] | T[] U[sed/substitution, sed/substitution] C[0] | same
after-shift-same-line.sed.other | `echo $((1<<2)); sed -i s/fixture-a/fixture-b/ docs/fixture.md` | T[] U[at least one sed] C[0] | T[] U[sed/substitution, sed/substitution] C[0] | same
after-shift-same-line.touch.governed | `echo $((1<<2)); touch src/main/fixture.ts` | T[] U[at least one touch] C[0] | T[] U[touch/substitution, touch/substitution] C[0] | same
after-shift-same-line.touch.other | `echo $((1<<2)); touch docs/fixture.md` | T[] U[at least one touch] C[0] | T[] U[touch/substitution, touch/substitution] C[0] | same
after-shift-same-line.mkdir.governed | `echo $((1<<2)); mkdir -p src/main/fixture.ts` | T[] U[at least one mkdir] C[0] | T[] U[mkdir/substitution, mkdir/substitution] C[0] | same
after-shift-same-line.mkdir.other | `echo $((1<<2)); mkdir -p docs/fixture.md` | T[] U[at least one mkdir] C[0] | T[] U[mkdir/substitution, mkdir/substitution] C[0] | same
after-shift-same-line.rm.governed | `echo $((1<<2)); rm -f src/main/fixture.ts` | T[] U[at least one rm] C[0] | T[] U[rm/substitution, rm/substitution] C[0] | same
after-shift-same-line.rm.other | `echo $((1<<2)); rm -f docs/fixture.md` | T[] U[at least one rm] C[0] | T[] U[rm/substitution, rm/substitution] C[0] | same
after-shift-same-line.read-cat.governed | `echo $((1<<2)); cat src/main/fixture.ts` | T[] U[] C[0] | T[] U[] C[0] | same
after-shift-same-line.read-cat.other | `echo $((1<<2)); cat docs/fixture.md` | T[] U[] C[0] | T[] U[] C[0] | same
after-shift-same-line.read-grep.governed | `echo $((1<<2)); grep -n fixture src/main/fixture.ts` | T[] U[] C[0] | T[] U[] C[0] | same
after-shift-same-line.read-grep.other | `echo $((1<<2)); grep -n fixture docs/fixture.md` | T[] U[] C[0] | T[] U[] C[0] | same
after-shift-same-line.read-ls.governed | `echo $((1<<2)); ls src/main/fixture.ts` | T[] U[] C[0] | T[] U[] C[0] | same
after-shift-same-line.read-ls.other | `echo $((1<<2)); ls docs/fixture.md` | T[] U[] C[0] | T[] U[] C[0] | same
after-shift-same-line.read-sed.governed | `echo $((1<<2)); sed s/fixture-a/fixture-b/ src/main/fixture.ts` | T[] U[] C[0] | T[] U[] C[0] | same
after-shift-same-line.read-sed.other | `echo $((1<<2)); sed s/fixture-a/fixture-b/ docs/fixture.md` | T[] U[] C[0] | T[] U[] C[0] | same
after-shift-same-line.read-test.governed | `echo $((1<<2)); test -f src/main/fixture.ts` | T[] U[] C[0] | T[] U[] C[0] | same
after-shift-same-line.read-test.other | `echo $((1<<2)); test -f docs/fixture.md` | T[] U[] C[0] | T[] U[] C[0] | same
after-shift-same-line.read-echo.governed | `echo $((1<<2)); echo src/main/fixture.ts` | T[] U[] C[0] | T[] U[] C[0] | same
after-shift-same-line.read-echo.other | `echo $((1<<2)); echo docs/fixture.md` | T[] U[] C[0] | T[] U[] C[0] | same
after-shift-same-line.read-revision.governed | `echo $((1<<2)); git rev-parse HEAD` | T[] U[] C[0] | T[] U[] C[0] | same
after-shift-same-line.read-revision.other | `echo $((1<<2)); git rev-parse HEAD` | T[] U[] C[0] | T[] U[] C[0] | same
after-shift-same-line.read-date.governed | `echo $((1<<2)); date` | T[] U[] C[0] | T[] U[] C[0] | same
after-shift-same-line.read-date.other | `echo $((1<<2)); date` | T[] U[] C[0] | T[] U[] C[0] | same
after-shift-next-line.write-redirection.governed | `echo $((1<<2))<LF>echo fixture > src/main/fixture.ts` | T[] U[at least one redirection] C[0] | T[] U[redirection/substitution] C[0] | same
after-shift-next-line.write-redirection.other | `echo $((1<<2))<LF>echo fixture > docs/fixture.md` | T[] U[at least one redirection] C[0] | T[] U[redirection/substitution] C[0] | same
after-shift-next-line.append-redirection.governed | `echo $((1<<2))<LF>echo fixture >> src/main/fixture.ts` | T[] U[at least one redirection] C[0] | T[] U[redirection/substitution] C[0] | same
after-shift-next-line.append-redirection.other | `echo $((1<<2))<LF>echo fixture >> docs/fixture.md` | T[] U[at least one redirection] C[0] | T[] U[redirection/substitution] C[0] | same
after-shift-next-line.cp.governed | `echo $((1<<2))<LF>cp fixture-in.txt src/main/fixture.ts` | T[] U[at least one cp] C[0] | T[] U[cp/substitution] C[0] | same
after-shift-next-line.cp.other | `echo $((1<<2))<LF>cp fixture-in.txt docs/fixture.md` | T[] U[at least one cp] C[0] | T[] U[cp/substitution] C[0] | same
after-shift-next-line.mv.governed | `echo $((1<<2))<LF>mv src/main/fixture.ts fixture-out.txt` | T[] U[at least one mv] C[0] | T[] U[mv/substitution, mv/substitution] C[0] | same
after-shift-next-line.mv.other | `echo $((1<<2))<LF>mv docs/fixture.md fixture-out.txt` | T[] U[at least one mv] C[0] | T[] U[mv/substitution, mv/substitution] C[0] | same
after-shift-next-line.tee.governed | `echo $((1<<2))<LF>tee -a src/main/fixture.ts` | T[] U[at least one tee] C[0] | T[] U[tee/substitution] C[0] | same
after-shift-next-line.tee.other | `echo $((1<<2))<LF>tee -a docs/fixture.md` | T[] U[at least one tee] C[0] | T[] U[tee/substitution] C[0] | same
after-shift-next-line.sed.governed | `echo $((1<<2))<LF>sed -i s/fixture-a/fixture-b/ src/main/fixture.ts` | T[] U[at least one sed] C[0] | T[] U[sed/substitution] C[0] | same
after-shift-next-line.sed.other | `echo $((1<<2))<LF>sed -i s/fixture-a/fixture-b/ docs/fixture.md` | T[] U[at least one sed] C[0] | T[] U[sed/substitution] C[0] | same
after-shift-next-line.touch.governed | `echo $((1<<2))<LF>touch src/main/fixture.ts` | T[] U[at least one touch] C[0] | T[] U[touch/substitution] C[0] | same
after-shift-next-line.touch.other | `echo $((1<<2))<LF>touch docs/fixture.md` | T[] U[at least one touch] C[0] | T[] U[touch/substitution] C[0] | same
after-shift-next-line.mkdir.governed | `echo $((1<<2))<LF>mkdir -p src/main/fixture.ts` | T[] U[at least one mkdir] C[0] | T[] U[mkdir/substitution] C[0] | same
after-shift-next-line.mkdir.other | `echo $((1<<2))<LF>mkdir -p docs/fixture.md` | T[] U[at least one mkdir] C[0] | T[] U[mkdir/substitution] C[0] | same
after-shift-next-line.rm.governed | `echo $((1<<2))<LF>rm -f src/main/fixture.ts` | T[] U[at least one rm] C[0] | T[] U[rm/substitution] C[0] | same
after-shift-next-line.rm.other | `echo $((1<<2))<LF>rm -f docs/fixture.md` | T[] U[at least one rm] C[0] | T[] U[rm/substitution] C[0] | same
after-shift-next-line.read-cat.governed | `echo $((1<<2))<LF>cat src/main/fixture.ts` | T[] U[] C[0] | T[] U[] C[0] | same
after-shift-next-line.read-cat.other | `echo $((1<<2))<LF>cat docs/fixture.md` | T[] U[] C[0] | T[] U[] C[0] | same
after-shift-next-line.read-grep.governed | `echo $((1<<2))<LF>grep -n fixture src/main/fixture.ts` | T[] U[] C[0] | T[] U[] C[0] | same
after-shift-next-line.read-grep.other | `echo $((1<<2))<LF>grep -n fixture docs/fixture.md` | T[] U[] C[0] | T[] U[] C[0] | same
after-shift-next-line.read-ls.governed | `echo $((1<<2))<LF>ls src/main/fixture.ts` | T[] U[] C[0] | T[] U[] C[0] | same
after-shift-next-line.read-ls.other | `echo $((1<<2))<LF>ls docs/fixture.md` | T[] U[] C[0] | T[] U[] C[0] | same
after-shift-next-line.read-sed.governed | `echo $((1<<2))<LF>sed s/fixture-a/fixture-b/ src/main/fixture.ts` | T[] U[] C[0] | T[] U[] C[0] | same
after-shift-next-line.read-sed.other | `echo $((1<<2))<LF>sed s/fixture-a/fixture-b/ docs/fixture.md` | T[] U[] C[0] | T[] U[] C[0] | same
after-shift-next-line.read-test.governed | `echo $((1<<2))<LF>test -f src/main/fixture.ts` | T[] U[] C[0] | T[] U[] C[0] | same
after-shift-next-line.read-test.other | `echo $((1<<2))<LF>test -f docs/fixture.md` | T[] U[] C[0] | T[] U[] C[0] | same
after-shift-next-line.read-echo.governed | `echo $((1<<2))<LF>echo src/main/fixture.ts` | T[] U[] C[0] | T[] U[] C[0] | same
after-shift-next-line.read-echo.other | `echo $((1<<2))<LF>echo docs/fixture.md` | T[] U[] C[0] | T[] U[] C[0] | same
after-shift-next-line.read-revision.governed | `echo $((1<<2))<LF>git rev-parse HEAD` | T[] U[] C[0] | T[] U[] C[0] | same
after-shift-next-line.read-revision.other | `echo $((1<<2))<LF>git rev-parse HEAD` | T[] U[] C[0] | T[] U[] C[0] | same
after-shift-next-line.read-date.governed | `echo $((1<<2))<LF>date` | T[] U[] C[0] | T[] U[] C[0] | same
after-shift-next-line.read-date.other | `echo $((1<<2))<LF>date` | T[] U[] C[0] | T[] U[] C[0] | same
single-quoted.write-redirection.governed | `echo '$(echo fixture > src/main/fixture.ts)'` | T[] U[] C[0] | T[] U[] C[0] | same
single-quoted.write-redirection.other | `echo '$(echo fixture > docs/fixture.md)'` | T[] U[] C[0] | T[] U[] C[0] | same
single-quoted.append-redirection.governed | `echo '$(echo fixture >> src/main/fixture.ts)'` | T[] U[] C[0] | T[] U[] C[0] | same
single-quoted.append-redirection.other | `echo '$(echo fixture >> docs/fixture.md)'` | T[] U[] C[0] | T[] U[] C[0] | same
single-quoted.cp.governed | `echo '$(cp fixture-in.txt src/main/fixture.ts)'` | T[] U[] C[0] | T[] U[] C[0] | same
single-quoted.cp.other | `echo '$(cp fixture-in.txt docs/fixture.md)'` | T[] U[] C[0] | T[] U[] C[0] | same
single-quoted.mv.governed | `echo '$(mv src/main/fixture.ts fixture-out.txt)'` | T[] U[] C[0] | T[] U[] C[0] | same
single-quoted.mv.other | `echo '$(mv docs/fixture.md fixture-out.txt)'` | T[] U[] C[0] | T[] U[] C[0] | same
single-quoted.tee.governed | `echo '$(tee -a src/main/fixture.ts)'` | T[] U[] C[0] | T[] U[] C[0] | same
single-quoted.tee.other | `echo '$(tee -a docs/fixture.md)'` | T[] U[] C[0] | T[] U[] C[0] | same
single-quoted.sed.governed | `echo '$(sed -i s/fixture-a/fixture-b/ src/main/fixture.ts)'` | T[] U[] C[0] | T[] U[] C[0] | same
single-quoted.sed.other | `echo '$(sed -i s/fixture-a/fixture-b/ docs/fixture.md)'` | T[] U[] C[0] | T[] U[] C[0] | same
single-quoted.touch.governed | `echo '$(touch src/main/fixture.ts)'` | T[] U[] C[0] | T[] U[] C[0] | same
single-quoted.touch.other | `echo '$(touch docs/fixture.md)'` | T[] U[] C[0] | T[] U[] C[0] | same
single-quoted.mkdir.governed | `echo '$(mkdir -p src/main/fixture.ts)'` | T[] U[] C[0] | T[] U[] C[0] | same
single-quoted.mkdir.other | `echo '$(mkdir -p docs/fixture.md)'` | T[] U[] C[0] | T[] U[] C[0] | same
single-quoted.rm.governed | `echo '$(rm -f src/main/fixture.ts)'` | T[] U[] C[0] | T[] U[] C[0] | same
single-quoted.rm.other | `echo '$(rm -f docs/fixture.md)'` | T[] U[] C[0] | T[] U[] C[0] | same
single-quoted.read-cat.governed | `echo '$(cat src/main/fixture.ts)'` | T[] U[] C[0] | T[] U[] C[0] | same
single-quoted.read-cat.other | `echo '$(cat docs/fixture.md)'` | T[] U[] C[0] | T[] U[] C[0] | same
single-quoted.read-grep.governed | `echo '$(grep -n fixture src/main/fixture.ts)'` | T[] U[] C[0] | T[] U[] C[0] | same
single-quoted.read-grep.other | `echo '$(grep -n fixture docs/fixture.md)'` | T[] U[] C[0] | T[] U[] C[0] | same
single-quoted.read-ls.governed | `echo '$(ls src/main/fixture.ts)'` | T[] U[] C[0] | T[] U[] C[0] | same
single-quoted.read-ls.other | `echo '$(ls docs/fixture.md)'` | T[] U[] C[0] | T[] U[] C[0] | same
single-quoted.read-sed.governed | `echo '$(sed s/fixture-a/fixture-b/ src/main/fixture.ts)'` | T[] U[] C[0] | T[] U[] C[0] | same
single-quoted.read-sed.other | `echo '$(sed s/fixture-a/fixture-b/ docs/fixture.md)'` | T[] U[] C[0] | T[] U[] C[0] | same
single-quoted.read-test.governed | `echo '$(test -f src/main/fixture.ts)'` | T[] U[] C[0] | T[] U[] C[0] | same
single-quoted.read-test.other | `echo '$(test -f docs/fixture.md)'` | T[] U[] C[0] | T[] U[] C[0] | same
single-quoted.read-echo.governed | `echo '$(echo src/main/fixture.ts)'` | T[] U[] C[0] | T[] U[] C[0] | same
single-quoted.read-echo.other | `echo '$(echo docs/fixture.md)'` | T[] U[] C[0] | T[] U[] C[0] | same
single-quoted.read-revision.governed | `echo '$(git rev-parse HEAD)'` | T[] U[] C[0] | T[] U[] C[0] | same
single-quoted.read-revision.other | `echo '$(git rev-parse HEAD)'` | T[] U[] C[0] | T[] U[] C[0] | same
single-quoted.read-date.governed | `echo '$(date)'` | T[] U[] C[0] | T[] U[] C[0] | same
single-quoted.read-date.other | `echo '$(date)'` | T[] U[] C[0] | T[] U[] C[0] | same
escaped-dollar.write-redirection.governed | `echo "\$(echo fixture > src/main/fixture.ts)"` | T[] U[] C[0] | T[] U[] C[0] | same
escaped-dollar.write-redirection.other | `echo "\$(echo fixture > docs/fixture.md)"` | T[] U[] C[0] | T[] U[] C[0] | same
escaped-dollar.append-redirection.governed | `echo "\$(echo fixture >> src/main/fixture.ts)"` | T[] U[] C[0] | T[] U[] C[0] | same
escaped-dollar.append-redirection.other | `echo "\$(echo fixture >> docs/fixture.md)"` | T[] U[] C[0] | T[] U[] C[0] | same
escaped-dollar.cp.governed | `echo "\$(cp fixture-in.txt src/main/fixture.ts)"` | T[] U[] C[0] | T[] U[] C[0] | same
escaped-dollar.cp.other | `echo "\$(cp fixture-in.txt docs/fixture.md)"` | T[] U[] C[0] | T[] U[] C[0] | same
escaped-dollar.mv.governed | `echo "\$(mv src/main/fixture.ts fixture-out.txt)"` | T[] U[] C[0] | T[] U[] C[0] | same
escaped-dollar.mv.other | `echo "\$(mv docs/fixture.md fixture-out.txt)"` | T[] U[] C[0] | T[] U[] C[0] | same
escaped-dollar.tee.governed | `echo "\$(tee -a src/main/fixture.ts)"` | T[] U[] C[0] | T[] U[] C[0] | same
escaped-dollar.tee.other | `echo "\$(tee -a docs/fixture.md)"` | T[] U[] C[0] | T[] U[] C[0] | same
escaped-dollar.sed.governed | `echo "\$(sed -i s/fixture-a/fixture-b/ src/main/fixture.ts)"` | T[] U[] C[0] | T[] U[] C[0] | same
escaped-dollar.sed.other | `echo "\$(sed -i s/fixture-a/fixture-b/ docs/fixture.md)"` | T[] U[] C[0] | T[] U[] C[0] | same
escaped-dollar.touch.governed | `echo "\$(touch src/main/fixture.ts)"` | T[] U[] C[0] | T[] U[] C[0] | same
escaped-dollar.touch.other | `echo "\$(touch docs/fixture.md)"` | T[] U[] C[0] | T[] U[] C[0] | same
escaped-dollar.mkdir.governed | `echo "\$(mkdir -p src/main/fixture.ts)"` | T[] U[] C[0] | T[] U[] C[0] | same
escaped-dollar.mkdir.other | `echo "\$(mkdir -p docs/fixture.md)"` | T[] U[] C[0] | T[] U[] C[0] | same
escaped-dollar.rm.governed | `echo "\$(rm -f src/main/fixture.ts)"` | T[] U[] C[0] | T[] U[] C[0] | same
escaped-dollar.rm.other | `echo "\$(rm -f docs/fixture.md)"` | T[] U[] C[0] | T[] U[] C[0] | same
escaped-dollar.read-cat.governed | `echo "\$(cat src/main/fixture.ts)"` | T[] U[] C[0] | T[] U[] C[0] | same
escaped-dollar.read-cat.other | `echo "\$(cat docs/fixture.md)"` | T[] U[] C[0] | T[] U[] C[0] | same
escaped-dollar.read-grep.governed | `echo "\$(grep -n fixture src/main/fixture.ts)"` | T[] U[] C[0] | T[] U[] C[0] | same
escaped-dollar.read-grep.other | `echo "\$(grep -n fixture docs/fixture.md)"` | T[] U[] C[0] | T[] U[] C[0] | same
escaped-dollar.read-ls.governed | `echo "\$(ls src/main/fixture.ts)"` | T[] U[] C[0] | T[] U[] C[0] | same
escaped-dollar.read-ls.other | `echo "\$(ls docs/fixture.md)"` | T[] U[] C[0] | T[] U[] C[0] | same
escaped-dollar.read-sed.governed | `echo "\$(sed s/fixture-a/fixture-b/ src/main/fixture.ts)"` | T[] U[] C[0] | T[] U[] C[0] | same
escaped-dollar.read-sed.other | `echo "\$(sed s/fixture-a/fixture-b/ docs/fixture.md)"` | T[] U[] C[0] | T[] U[] C[0] | same
escaped-dollar.read-test.governed | `echo "\$(test -f src/main/fixture.ts)"` | T[] U[] C[0] | T[] U[] C[0] | same
escaped-dollar.read-test.other | `echo "\$(test -f docs/fixture.md)"` | T[] U[] C[0] | T[] U[] C[0] | same
escaped-dollar.read-echo.governed | `echo "\$(echo src/main/fixture.ts)"` | T[] U[] C[0] | T[] U[] C[0] | same
escaped-dollar.read-echo.other | `echo "\$(echo docs/fixture.md)"` | T[] U[] C[0] | T[] U[] C[0] | same
escaped-dollar.read-revision.governed | `echo "\$(git rev-parse HEAD)"` | T[] U[] C[0] | T[] U[] C[0] | same
escaped-dollar.read-revision.other | `echo "\$(git rev-parse HEAD)"` | T[] U[] C[0] | T[] U[] C[0] | same
escaped-dollar.read-date.governed | `echo "\$(date)"` | T[] U[] C[0] | T[] U[] C[0] | same
escaped-dollar.read-date.other | `echo "\$(date)"` | T[] U[] C[0] | T[] U[] C[0] | same
double-quoted-text.write-redirection.governed | `echo "echo fixture > src/main/fixture.ts"` | T[] U[] C[0] | T[] U[] C[0] | same
double-quoted-text.write-redirection.other | `echo "echo fixture > docs/fixture.md"` | T[] U[] C[0] | T[] U[] C[0] | same
double-quoted-text.append-redirection.governed | `echo "echo fixture >> src/main/fixture.ts"` | T[] U[] C[0] | T[] U[] C[0] | same
double-quoted-text.append-redirection.other | `echo "echo fixture >> docs/fixture.md"` | T[] U[] C[0] | T[] U[] C[0] | same
double-quoted-text.cp.governed | `echo "cp fixture-in.txt src/main/fixture.ts"` | T[] U[] C[0] | T[] U[] C[0] | same
double-quoted-text.cp.other | `echo "cp fixture-in.txt docs/fixture.md"` | T[] U[] C[0] | T[] U[] C[0] | same
double-quoted-text.mv.governed | `echo "mv src/main/fixture.ts fixture-out.txt"` | T[] U[] C[0] | T[] U[] C[0] | same
double-quoted-text.mv.other | `echo "mv docs/fixture.md fixture-out.txt"` | T[] U[] C[0] | T[] U[] C[0] | same
double-quoted-text.tee.governed | `echo "tee -a src/main/fixture.ts"` | T[] U[] C[0] | T[] U[] C[0] | same
double-quoted-text.tee.other | `echo "tee -a docs/fixture.md"` | T[] U[] C[0] | T[] U[] C[0] | same
double-quoted-text.sed.governed | `echo "sed -i s/fixture-a/fixture-b/ src/main/fixture.ts"` | T[] U[] C[0] | T[] U[] C[0] | same
double-quoted-text.sed.other | `echo "sed -i s/fixture-a/fixture-b/ docs/fixture.md"` | T[] U[] C[0] | T[] U[] C[0] | same
double-quoted-text.touch.governed | `echo "touch src/main/fixture.ts"` | T[] U[] C[0] | T[] U[] C[0] | same
double-quoted-text.touch.other | `echo "touch docs/fixture.md"` | T[] U[] C[0] | T[] U[] C[0] | same
double-quoted-text.mkdir.governed | `echo "mkdir -p src/main/fixture.ts"` | T[] U[] C[0] | T[] U[] C[0] | same
double-quoted-text.mkdir.other | `echo "mkdir -p docs/fixture.md"` | T[] U[] C[0] | T[] U[] C[0] | same
double-quoted-text.rm.governed | `echo "rm -f src/main/fixture.ts"` | T[] U[] C[0] | T[] U[] C[0] | same
double-quoted-text.rm.other | `echo "rm -f docs/fixture.md"` | T[] U[] C[0] | T[] U[] C[0] | same
double-quoted-text.read-cat.governed | `echo "cat src/main/fixture.ts"` | T[] U[] C[0] | T[] U[] C[0] | same
double-quoted-text.read-cat.other | `echo "cat docs/fixture.md"` | T[] U[] C[0] | T[] U[] C[0] | same
double-quoted-text.read-grep.governed | `echo "grep -n fixture src/main/fixture.ts"` | T[] U[] C[0] | T[] U[] C[0] | same
double-quoted-text.read-grep.other | `echo "grep -n fixture docs/fixture.md"` | T[] U[] C[0] | T[] U[] C[0] | same
double-quoted-text.read-ls.governed | `echo "ls src/main/fixture.ts"` | T[] U[] C[0] | T[] U[] C[0] | same
double-quoted-text.read-ls.other | `echo "ls docs/fixture.md"` | T[] U[] C[0] | T[] U[] C[0] | same
double-quoted-text.read-sed.governed | `echo "sed s/fixture-a/fixture-b/ src/main/fixture.ts"` | T[] U[] C[0] | T[] U[] C[0] | same
double-quoted-text.read-sed.other | `echo "sed s/fixture-a/fixture-b/ docs/fixture.md"` | T[] U[] C[0] | T[] U[] C[0] | same
double-quoted-text.read-test.governed | `echo "test -f src/main/fixture.ts"` | T[] U[] C[0] | T[] U[] C[0] | same
double-quoted-text.read-test.other | `echo "test -f docs/fixture.md"` | T[] U[] C[0] | T[] U[] C[0] | same
double-quoted-text.read-echo.governed | `echo "echo src/main/fixture.ts"` | T[] U[] C[0] | T[] U[] C[0] | same
double-quoted-text.read-echo.other | `echo "echo docs/fixture.md"` | T[] U[] C[0] | T[] U[] C[0] | same
double-quoted-text.read-revision.governed | `echo "git rev-parse HEAD"` | T[] U[] C[0] | T[] U[] C[0] | same
double-quoted-text.read-revision.other | `echo "git rev-parse HEAD"` | T[] U[] C[0] | T[] U[] C[0] | same
double-quoted-text.read-date.governed | `echo "date"` | T[] U[] C[0] | T[] U[] C[0] | same
double-quoted-text.read-date.other | `echo "date"` | T[] U[] C[0] | T[] U[] C[0] | same
comment-text.write-redirection.governed | `true # echo fixture > src/main/fixture.ts` | T[] U[] C[0] | T[] U[] C[0] | same
comment-text.write-redirection.other | `true # echo fixture > docs/fixture.md` | T[] U[] C[0] | T[] U[] C[0] | same
comment-text.append-redirection.governed | `true # echo fixture >> src/main/fixture.ts` | T[] U[] C[0] | T[] U[] C[0] | same
comment-text.append-redirection.other | `true # echo fixture >> docs/fixture.md` | T[] U[] C[0] | T[] U[] C[0] | same
comment-text.cp.governed | `true # cp fixture-in.txt src/main/fixture.ts` | T[] U[] C[0] | T[] U[] C[0] | same
comment-text.cp.other | `true # cp fixture-in.txt docs/fixture.md` | T[] U[] C[0] | T[] U[] C[0] | same
comment-text.mv.governed | `true # mv src/main/fixture.ts fixture-out.txt` | T[] U[] C[0] | T[] U[] C[0] | same
comment-text.mv.other | `true # mv docs/fixture.md fixture-out.txt` | T[] U[] C[0] | T[] U[] C[0] | same
comment-text.tee.governed | `true # tee -a src/main/fixture.ts` | T[] U[] C[0] | T[] U[] C[0] | same
comment-text.tee.other | `true # tee -a docs/fixture.md` | T[] U[] C[0] | T[] U[] C[0] | same
comment-text.sed.governed | `true # sed -i s/fixture-a/fixture-b/ src/main/fixture.ts` | T[] U[] C[0] | T[] U[] C[0] | same
comment-text.sed.other | `true # sed -i s/fixture-a/fixture-b/ docs/fixture.md` | T[] U[] C[0] | T[] U[] C[0] | same
comment-text.touch.governed | `true # touch src/main/fixture.ts` | T[] U[] C[0] | T[] U[] C[0] | same
comment-text.touch.other | `true # touch docs/fixture.md` | T[] U[] C[0] | T[] U[] C[0] | same
comment-text.mkdir.governed | `true # mkdir -p src/main/fixture.ts` | T[] U[] C[0] | T[] U[] C[0] | same
comment-text.mkdir.other | `true # mkdir -p docs/fixture.md` | T[] U[] C[0] | T[] U[] C[0] | same
comment-text.rm.governed | `true # rm -f src/main/fixture.ts` | T[] U[] C[0] | T[] U[] C[0] | same
comment-text.rm.other | `true # rm -f docs/fixture.md` | T[] U[] C[0] | T[] U[] C[0] | same
comment-text.read-cat.governed | `true # cat src/main/fixture.ts` | T[] U[] C[0] | T[] U[] C[0] | same
comment-text.read-cat.other | `true # cat docs/fixture.md` | T[] U[] C[0] | T[] U[] C[0] | same
comment-text.read-grep.governed | `true # grep -n fixture src/main/fixture.ts` | T[] U[] C[0] | T[] U[] C[0] | same
comment-text.read-grep.other | `true # grep -n fixture docs/fixture.md` | T[] U[] C[0] | T[] U[] C[0] | same
comment-text.read-ls.governed | `true # ls src/main/fixture.ts` | T[] U[] C[0] | T[] U[] C[0] | same
comment-text.read-ls.other | `true # ls docs/fixture.md` | T[] U[] C[0] | T[] U[] C[0] | same
comment-text.read-sed.governed | `true # sed s/fixture-a/fixture-b/ src/main/fixture.ts` | T[] U[] C[0] | T[] U[] C[0] | same
comment-text.read-sed.other | `true # sed s/fixture-a/fixture-b/ docs/fixture.md` | T[] U[] C[0] | T[] U[] C[0] | same
comment-text.read-test.governed | `true # test -f src/main/fixture.ts` | T[] U[] C[0] | T[] U[] C[0] | same
comment-text.read-test.other | `true # test -f docs/fixture.md` | T[] U[] C[0] | T[] U[] C[0] | same
comment-text.read-echo.governed | `true # echo src/main/fixture.ts` | T[] U[] C[0] | T[] U[] C[0] | same
comment-text.read-echo.other | `true # echo docs/fixture.md` | T[] U[] C[0] | T[] U[] C[0] | same
comment-text.read-revision.governed | `true # git rev-parse HEAD` | T[] U[] C[0] | T[] U[] C[0] | same
comment-text.read-revision.other | `true # git rev-parse HEAD` | T[] U[] C[0] | T[] U[] C[0] | same
comment-text.read-date.governed | `true # date` | T[] U[] C[0] | T[] U[] C[0] | same
comment-text.read-date.other | `true # date` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-heredoc-body.write-redirection.governed | `cat <<'FIXTURE'<LF>$(echo fixture > src/main/fixture.ts)<LF>FIXTURE` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-heredoc-body.write-redirection.other | `cat <<'FIXTURE'<LF>$(echo fixture > docs/fixture.md)<LF>FIXTURE` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-heredoc-body.append-redirection.governed | `cat <<'FIXTURE'<LF>$(echo fixture >> src/main/fixture.ts)<LF>FIXTURE` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-heredoc-body.append-redirection.other | `cat <<'FIXTURE'<LF>$(echo fixture >> docs/fixture.md)<LF>FIXTURE` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-heredoc-body.cp.governed | `cat <<'FIXTURE'<LF>$(cp fixture-in.txt src/main/fixture.ts)<LF>FIXTURE` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-heredoc-body.cp.other | `cat <<'FIXTURE'<LF>$(cp fixture-in.txt docs/fixture.md)<LF>FIXTURE` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-heredoc-body.mv.governed | `cat <<'FIXTURE'<LF>$(mv src/main/fixture.ts fixture-out.txt)<LF>FIXTURE` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-heredoc-body.mv.other | `cat <<'FIXTURE'<LF>$(mv docs/fixture.md fixture-out.txt)<LF>FIXTURE` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-heredoc-body.tee.governed | `cat <<'FIXTURE'<LF>$(tee -a src/main/fixture.ts)<LF>FIXTURE` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-heredoc-body.tee.other | `cat <<'FIXTURE'<LF>$(tee -a docs/fixture.md)<LF>FIXTURE` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-heredoc-body.sed.governed | `cat <<'FIXTURE'<LF>$(sed -i s/fixture-a/fixture-b/ src/main/fixture.ts)<LF>FIXTURE` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-heredoc-body.sed.other | `cat <<'FIXTURE'<LF>$(sed -i s/fixture-a/fixture-b/ docs/fixture.md)<LF>FIXTURE` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-heredoc-body.touch.governed | `cat <<'FIXTURE'<LF>$(touch src/main/fixture.ts)<LF>FIXTURE` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-heredoc-body.touch.other | `cat <<'FIXTURE'<LF>$(touch docs/fixture.md)<LF>FIXTURE` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-heredoc-body.mkdir.governed | `cat <<'FIXTURE'<LF>$(mkdir -p src/main/fixture.ts)<LF>FIXTURE` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-heredoc-body.mkdir.other | `cat <<'FIXTURE'<LF>$(mkdir -p docs/fixture.md)<LF>FIXTURE` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-heredoc-body.rm.governed | `cat <<'FIXTURE'<LF>$(rm -f src/main/fixture.ts)<LF>FIXTURE` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-heredoc-body.rm.other | `cat <<'FIXTURE'<LF>$(rm -f docs/fixture.md)<LF>FIXTURE` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-heredoc-body.read-cat.governed | `cat <<'FIXTURE'<LF>$(cat src/main/fixture.ts)<LF>FIXTURE` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-heredoc-body.read-cat.other | `cat <<'FIXTURE'<LF>$(cat docs/fixture.md)<LF>FIXTURE` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-heredoc-body.read-grep.governed | `cat <<'FIXTURE'<LF>$(grep -n fixture src/main/fixture.ts)<LF>FIXTURE` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-heredoc-body.read-grep.other | `cat <<'FIXTURE'<LF>$(grep -n fixture docs/fixture.md)<LF>FIXTURE` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-heredoc-body.read-ls.governed | `cat <<'FIXTURE'<LF>$(ls src/main/fixture.ts)<LF>FIXTURE` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-heredoc-body.read-ls.other | `cat <<'FIXTURE'<LF>$(ls docs/fixture.md)<LF>FIXTURE` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-heredoc-body.read-sed.governed | `cat <<'FIXTURE'<LF>$(sed s/fixture-a/fixture-b/ src/main/fixture.ts)<LF>FIXTURE` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-heredoc-body.read-sed.other | `cat <<'FIXTURE'<LF>$(sed s/fixture-a/fixture-b/ docs/fixture.md)<LF>FIXTURE` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-heredoc-body.read-test.governed | `cat <<'FIXTURE'<LF>$(test -f src/main/fixture.ts)<LF>FIXTURE` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-heredoc-body.read-test.other | `cat <<'FIXTURE'<LF>$(test -f docs/fixture.md)<LF>FIXTURE` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-heredoc-body.read-echo.governed | `cat <<'FIXTURE'<LF>$(echo src/main/fixture.ts)<LF>FIXTURE` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-heredoc-body.read-echo.other | `cat <<'FIXTURE'<LF>$(echo docs/fixture.md)<LF>FIXTURE` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-heredoc-body.read-revision.governed | `cat <<'FIXTURE'<LF>$(git rev-parse HEAD)<LF>FIXTURE` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-heredoc-body.read-revision.other | `cat <<'FIXTURE'<LF>$(git rev-parse HEAD)<LF>FIXTURE` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-heredoc-body.read-date.governed | `cat <<'FIXTURE'<LF>$(date)<LF>FIXTURE` | T[] U[] C[0] | T[] U[] C[0] | same
quoted-heredoc-body.read-date.other | `cat <<'FIXTURE'<LF>$(date)<LF>FIXTURE` | T[] U[] C[0] | T[] U[] C[0] | same
message-heredoc.write-redirection.governed | `git commit -m "$(cat <<'FIXTURE'<LF>echo fixture > src/main/fixture.ts<LF>FIXTURE<LF>)"` | T[] U[] C[0] | T[] U[] C[0] | same
message-heredoc.write-redirection.other | `git commit -m "$(cat <<'FIXTURE'<LF>echo fixture > docs/fixture.md<LF>FIXTURE<LF>)"` | T[] U[] C[0] | T[] U[] C[0] | same
message-heredoc.append-redirection.governed | `git commit -m "$(cat <<'FIXTURE'<LF>echo fixture >> src/main/fixture.ts<LF>FIXTURE<LF>)"` | T[] U[] C[0] | T[] U[] C[0] | same
message-heredoc.append-redirection.other | `git commit -m "$(cat <<'FIXTURE'<LF>echo fixture >> docs/fixture.md<LF>FIXTURE<LF>)"` | T[] U[] C[0] | T[] U[] C[0] | same
message-heredoc.cp.governed | `git commit -m "$(cat <<'FIXTURE'<LF>cp fixture-in.txt src/main/fixture.ts<LF>FIXTURE<LF>)"` | T[] U[] C[0] | T[] U[] C[0] | same
message-heredoc.cp.other | `git commit -m "$(cat <<'FIXTURE'<LF>cp fixture-in.txt docs/fixture.md<LF>FIXTURE<LF>)"` | T[] U[] C[0] | T[] U[] C[0] | same
message-heredoc.mv.governed | `git commit -m "$(cat <<'FIXTURE'<LF>mv src/main/fixture.ts fixture-out.txt<LF>FIXTURE<LF>)"` | T[] U[] C[0] | T[] U[] C[0] | same
message-heredoc.mv.other | `git commit -m "$(cat <<'FIXTURE'<LF>mv docs/fixture.md fixture-out.txt<LF>FIXTURE<LF>)"` | T[] U[] C[0] | T[] U[] C[0] | same
message-heredoc.tee.governed | `git commit -m "$(cat <<'FIXTURE'<LF>tee -a src/main/fixture.ts<LF>FIXTURE<LF>)"` | T[] U[] C[0] | T[] U[] C[0] | same
message-heredoc.tee.other | `git commit -m "$(cat <<'FIXTURE'<LF>tee -a docs/fixture.md<LF>FIXTURE<LF>)"` | T[] U[] C[0] | T[] U[] C[0] | same
message-heredoc.sed.governed | `git commit -m "$(cat <<'FIXTURE'<LF>sed -i s/fixture-a/fixture-b/ src/main/fixture.ts<LF>FIXTURE<LF>)"` | T[] U[] C[0] | T[] U[] C[0] | same
message-heredoc.sed.other | `git commit -m "$(cat <<'FIXTURE'<LF>sed -i s/fixture-a/fixture-b/ docs/fixture.md<LF>FIXTURE<LF>)"` | T[] U[] C[0] | T[] U[] C[0] | same
message-heredoc.touch.governed | `git commit -m "$(cat <<'FIXTURE'<LF>touch src/main/fixture.ts<LF>FIXTURE<LF>)"` | T[] U[] C[0] | T[] U[] C[0] | same
message-heredoc.touch.other | `git commit -m "$(cat <<'FIXTURE'<LF>touch docs/fixture.md<LF>FIXTURE<LF>)"` | T[] U[] C[0] | T[] U[] C[0] | same
message-heredoc.mkdir.governed | `git commit -m "$(cat <<'FIXTURE'<LF>mkdir -p src/main/fixture.ts<LF>FIXTURE<LF>)"` | T[] U[] C[0] | T[] U[] C[0] | same
message-heredoc.mkdir.other | `git commit -m "$(cat <<'FIXTURE'<LF>mkdir -p docs/fixture.md<LF>FIXTURE<LF>)"` | T[] U[] C[0] | T[] U[] C[0] | same
message-heredoc.rm.governed | `git commit -m "$(cat <<'FIXTURE'<LF>rm -f src/main/fixture.ts<LF>FIXTURE<LF>)"` | T[] U[] C[0] | T[] U[] C[0] | same
message-heredoc.rm.other | `git commit -m "$(cat <<'FIXTURE'<LF>rm -f docs/fixture.md<LF>FIXTURE<LF>)"` | T[] U[] C[0] | T[] U[] C[0] | same
message-heredoc.read-cat.governed | `git commit -m "$(cat <<'FIXTURE'<LF>cat src/main/fixture.ts<LF>FIXTURE<LF>)"` | T[] U[] C[0] | T[] U[] C[0] | same
message-heredoc.read-cat.other | `git commit -m "$(cat <<'FIXTURE'<LF>cat docs/fixture.md<LF>FIXTURE<LF>)"` | T[] U[] C[0] | T[] U[] C[0] | same
message-heredoc.read-grep.governed | `git commit -m "$(cat <<'FIXTURE'<LF>grep -n fixture src/main/fixture.ts<LF>FIXTURE<LF>)"` | T[] U[] C[0] | T[] U[] C[0] | same
message-heredoc.read-grep.other | `git commit -m "$(cat <<'FIXTURE'<LF>grep -n fixture docs/fixture.md<LF>FIXTURE<LF>)"` | T[] U[] C[0] | T[] U[] C[0] | same
message-heredoc.read-ls.governed | `git commit -m "$(cat <<'FIXTURE'<LF>ls src/main/fixture.ts<LF>FIXTURE<LF>)"` | T[] U[] C[0] | T[] U[] C[0] | same
message-heredoc.read-ls.other | `git commit -m "$(cat <<'FIXTURE'<LF>ls docs/fixture.md<LF>FIXTURE<LF>)"` | T[] U[] C[0] | T[] U[] C[0] | same
message-heredoc.read-sed.governed | `git commit -m "$(cat <<'FIXTURE'<LF>sed s/fixture-a/fixture-b/ src/main/fixture.ts<LF>FIXTURE<LF>)"` | T[] U[] C[0] | T[] U[] C[0] | same
message-heredoc.read-sed.other | `git commit -m "$(cat <<'FIXTURE'<LF>sed s/fixture-a/fixture-b/ docs/fixture.md<LF>FIXTURE<LF>)"` | T[] U[] C[0] | T[] U[] C[0] | same
message-heredoc.read-test.governed | `git commit -m "$(cat <<'FIXTURE'<LF>test -f src/main/fixture.ts<LF>FIXTURE<LF>)"` | T[] U[] C[0] | T[] U[] C[0] | same
message-heredoc.read-test.other | `git commit -m "$(cat <<'FIXTURE'<LF>test -f docs/fixture.md<LF>FIXTURE<LF>)"` | T[] U[] C[0] | T[] U[] C[0] | same
message-heredoc.read-echo.governed | `git commit -m "$(cat <<'FIXTURE'<LF>echo src/main/fixture.ts<LF>FIXTURE<LF>)"` | T[] U[] C[0] | T[] U[] C[0] | same
message-heredoc.read-echo.other | `git commit -m "$(cat <<'FIXTURE'<LF>echo docs/fixture.md<LF>FIXTURE<LF>)"` | T[] U[] C[0] | T[] U[] C[0] | same
message-heredoc.read-revision.governed | `git commit -m "$(cat <<'FIXTURE'<LF>git rev-parse HEAD<LF>FIXTURE<LF>)"` | T[] U[] C[0] | T[] U[] C[0] | same
message-heredoc.read-revision.other | `git commit -m "$(cat <<'FIXTURE'<LF>git rev-parse HEAD<LF>FIXTURE<LF>)"` | T[] U[] C[0] | T[] U[] C[0] | same
message-heredoc.read-date.governed | `git commit -m "$(cat <<'FIXTURE'<LF>date<LF>FIXTURE<LF>)"` | T[] U[] C[0] | T[] U[] C[0] | same
message-heredoc.read-date.other | `git commit -m "$(cat <<'FIXTURE'<LF>date<LF>FIXTURE<LF>)"` | T[] U[] C[0] | T[] U[] C[0] | same
```
