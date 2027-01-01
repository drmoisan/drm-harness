# Fail-before proof of finding F3 (P1-T1)

Timestamp: 2027-01-01T16-52
Command: `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.TaskTrial.Tests.ps1`
EXIT_CODE: 1
ExpectedExitCode: 1
Output Summary: 13 tests passed and 3 failed, before the production edit. The failed tests are `denies each command outside the accepted forms`, which stops at input (a) of F3, `declines each character outside the allowlist`, and `accepts the four forms with quoted text and a drive path`, which stops at the operand outside W on the same drive.

A test stops at its first failing case. `SCRATCH/issue-1337-c2cases.ps1` therefore evaluated every new case with the predicate of commit `ac1d32e80`, which holds the production file as it was before the edit. 191 of 305 cases gave the wrong result. After the edit, all 305 cases give the expected result.

The three cases with a space at an end of the quoted path of W were added during the edit. Their earlier result comes from the same committed predicate. The Pester run above did not have them yet.

`<W>` is the trial worktree, `<other>` is an absolute path outside it, and `<LF>` is a line break. "Guard" marks a case that already had the expected result.

## Single cases

| Group | Command | Expected | Before the edit | Status |
|---|---|---|---|---|
| F3 (a) | `` git -C <W> commit -m x\\<LF>git add b.ps1 `` | declined | accepted | fails |
| F3 (b) | `` poetry -C <W> run ruff check -o \<other>/x a.py `` | declined | accepted | fails |
| F3 (c), bare | `` poetry -C <W> run ruff check -o \" <other>/x \" a.py `` | declined | accepted | fails |
| F3 (c), in double quotes | `` poetry -C <W> run ruff check -o "\"" <other>/x "\"" a.py `` | declined | accepted | fails |
| operand or message | `` git -C <W> commit -m 'one<LF><LF>two' `` | declined | accepted | fails |
| operand or message | `` git -C <W> add '<other>/a.ps1' `` | declined | declined | guard |
| operand or message | `` git -C <W> add "x <other>/a" `` | declined | accepted | fails |
| operand or message | `` poetry -C <W> run ruff check -qo<other>/x a.py `` | declined | accepted | fails |
| operand or message | `` poetry -C <W> run ruff check -o../item/x a.py `` | declined | accepted | fails |
| operand or message | `` poetry -C <W> run ruff check @<other>/args `` | declined | accepted | fails |
| operand or message | `` poetry -C <W> run ruff check --config "cache-dir='<other>'" a.py `` | declined | accepted | fails |
| operand or message | `` git -C <W> commit -- -m <other>/a.ps1 `` | declined | accepted | fails |
| operand or message | `` poetry -C <W> run ruff check -o<other>/a=b a.py `` | declined | declined | guard |
| operand or message | `` poetry -C <W> run ruff check --exclude=..,b a.py `` | declined | declined | guard |
| operand or message | `` poetry -C <W> run ruff check -osub/x a.py `` | declined | accepted | fails |
| operand or message | `` git -C <W> commit "-m<U+200B>" <other>/a.ps1 `` | declined | accepted | fails |
| operand or message | `` git -C ' <W>' add a.ps1 `` | declined | declined | guard |
| operand or message | `` git -C '<W> ' add a.ps1 `` | declined | accepted | fails |
| operand or message | `` git -C <W> add '<W> ' `` | declined | accepted | fails |
| message | `` git -C <W> commit -m 'feat!: x' `` | accepted | accepted | guard |
| message | `` git -C <W> commit -m 'café → x/y' `` | accepted | accepted | guard |
| drive path | `` git -C C:/work/trial add a.ps1 `` | accepted | accepted | guard |
| drive path | `` git -C "C:/work/trial" add -- 'C:/work/trial/a b.ps1' `` | accepted | accepted | guard |
| drive path | `` git -C C:/work/trial commit -m 'x > y' `` | accepted | accepted | guard |
| drive path | `` sh C:/work/trial/.claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath 'tests/a b.Tests.ps1' `` | accepted | accepted | guard |
| drive path | `` env -u VIRTUAL_ENV sh C:/work/trial/.claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath 'tests/a b.Tests.ps1' `` | accepted | accepted | guard |
| drive path | `` poetry -C C:/work/trial run ruff check -oC:/work/trial/x.txt "C:/work/trial/a b.py" `` | accepted | accepted | guard |
| drive path | `` env -u VIRTUAL_ENV poetry -C C:/work/trial run ruff check -oC:/work/trial/x.txt "C:/work/trial/a b.py" `` | accepted | accepted | guard |
| drive path | `` poetry --directory C:/work/trial run black --check . `` | accepted | accepted | guard |
| drive path | `` env -u VIRTUAL_ENV poetry --directory C:/work/trial run black --check . `` | accepted | accepted | guard |
| drive path | `` npm --prefix C:/work/trial run lint -- 'src/a b.ts' `` | accepted | accepted | guard |
| drive path | `` env -u VIRTUAL_ENV npm --prefix C:/work/trial run lint -- 'src/a b.ts' `` | accepted | accepted | guard |
| drive path | `` git -C C:/work/trial add C:/work/other/a.ps1 `` | declined | declined | guard |
| drive path | `` git -C C:/work/trial add 'x C:/work/other/a.ps1' `` | declined | accepted | fails |
| drive path | `` poetry -C C:/work/trial run ruff check -oC:/work/other/x a.py `` | declined | declined | guard |
| drive path | `` git -C C:/work/other add a.ps1 `` | declined | declined | guard |

All four inputs of F3 were accepted before the edit.

## Character tables

Each character stands between `a` and `b` in an operand of `git add`.

| Place | Expected | Wrong before the edit | Guards |
|---|---|---|---|
| not quoted | declined | 0x00 to 0x09, 0x0B to 0x1F, 0x21, 0x23, 0x2A, 0x3F, 0x5B to 0x5E, 0x7E to 0x7F, final line feed | 0x0A, 0x22, 0x24, 0x26 to 0x29, 0x3B to 0x3C, 0x3E, 0x60, 0x7B to 0x7D |
| not quoted | accepted | none | 0x20, 0x25, 0x2B to 0x3A, 0x3D, 0x40 to 0x5A, 0x5F, 0x61 to 0x7A |
| inside ' | declined | 0x00 to 0x1F, 0x5C, 0x7F to 0x9F | 0x24, 0x60 |
| inside ' | accepted | none | 0x21, space |
| inside " | declined | 0x00 to 0x1F, 0x21, 0x5C, 0x7F to 0x9F | 0x24, 0x60 |
| inside " | accepted | none | space |
