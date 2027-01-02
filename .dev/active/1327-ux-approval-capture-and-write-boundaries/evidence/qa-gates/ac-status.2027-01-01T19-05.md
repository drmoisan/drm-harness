# Acceptance criteria status after remediation cycle 1 (issue #1327, [P2-T2])

Timestamp: 2027-01-01T19-05
Command: read of `artifacts/pester/pester-junit.xml` of the P1-T7 remediation gate run (commit 52834a996) for the cases of rows R-001 to R-026 and PF-001; checkbox count of `spec.md` and `user-story.md`
EXIT_CODE: 0
Output Summary: AC-35 of `spec.md` and the user-story criterion that begins "Claude `Write`, `Edit`, and `NotebookEdit`, Codex `apply_patch`" are checked again, with no text change. Both had been unchecked by the first review for findings F1 and F2. Every case that the two check-offs rest on passed in the P1-T7 run (0 failures in 1709 tests). `spec.md`: 86 criteria, 82 checked, 4 unchecked (AC-59 to AC-62, pending integration CI). `user-story.md`: 23 criteria, 22 checked, 1 unchecked (the last criterion, pending integration CI).

## Check-off 1: AC-35 (`spec.md`)

| Part of the criterion | Inventory rows | Passing cases in the P1-T7 run |
| --- | --- | --- |
| `>` and `>>` with a literal operand, attached form, governed path denied | R-001, R-002, R-004, R-023 | `returns the target of an attached redirection: <Form>` (7 rows, both copies); `keeps the operand of rm beside an attached redirection`; `AC-35 denies the attached > redirection on a production path` and `AC-35 denies the attached >> redirection on a production path` (Claude and Codex suites) |
| The same forms on an ungoverned path, a quoted or escaped `>`, and a descriptor duplication are not denied | R-003, R-005, R-006, R-007, R-024 | `keeps a descriptor prefix at the start of a word`; `returns no target for a > that is not an operator: <Form>` (5 rows); `AC-35 gives no output for the attached > redirection on a other path`; `AC-35 gives no output for a quoted argument that holds > on a production path` |
| A record without scan text fails closed | R-009 | `fails closed for a record without scan text` |
| A modelled write command behind a prefix word with options, governed path denied | R-010 to R-013, R-015, R-023 | `reads the command behind <Prefix>` (14 rows); `resolves an absolute operand behind a directory option`; `AC-35 denies rm behind env with the unset option on a production path`, `... behind sudo with the user option ...`, `... behind time with the portability option ...` (both suites) |
| The same forms on an ungoverned path and a read-only command are not denied | R-016, R-017, R-021, R-022, R-024, PF-001 | `limits a directory option to its own segment`; `keeps a redirection target beside an unmodelled prefix option`; `returns no record for <Form>` (10 rows); `AC-35 gives no output for cat behind env with the unset option on a production path`; `AC-35 gives no output for touch behind env with the unset option on a other path` |
| Existing rows of the criterion | rows of the first execution | every existing row of `AC-35 <Outcome> <Command> on a <PathKind> path` in both suites, unedited |

## Check-off 2: the user-story criterion on covered tools and a target that cannot be derived

| Part of the criterion | Inventory rows | Passing cases in the P1-T7 run |
| --- | --- | --- |
| Bash write commands with a visible target are covered | R-001 to R-004, R-010 to R-013, R-023, R-026 | the cases listed for AC-35; `AC-38 denies Bash with an attached redirection under the fixture store with no run` (both suites) |
| A target that cannot be derived on a modelled write command is denied while a run is active | R-008, R-014, R-018, R-019, R-025 | `marks an attached redirection as unresolvable when its operand is <Form>` (3 rows); `marks a relative operand behind a directory option of <Prefix> as unresolvable` (5 rows); `marks <Form> behind a prefix word as unresolvable` (6 rows); `AC-36 denies an attached redirection to a variable`, `AC-36 denies an option of a prefix word that is not modelled`, `AC-36 denies a relative operand behind env with the directory option` (both suites) |
| An uncovered form behind a prefix option is reported and not denied | R-020 | `reports an uncovered form behind a prefix option` |
| File tools of both runtimes | rows of the first execution | unchanged cases of both entry suites, which passed in the same run |

## Criteria left unchecked

- `spec.md`: AC-59, AC-60, AC-61, AC-62 (pending integration CI).
- `user-story.md`: the last criterion, on the Linux hook-suite job and the Windows shard jobs (pending integration CI).

## Counts

| File | Total | Checked | Unchecked |
| --- | --- | --- | --- |
| `spec.md` | 86 | 82 | 4 |
| `user-story.md` | 23 | 22 | 1 |
