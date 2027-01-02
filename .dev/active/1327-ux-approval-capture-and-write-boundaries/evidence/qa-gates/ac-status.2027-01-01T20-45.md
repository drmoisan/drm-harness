# Acceptance criteria status after remediation cycle 2 (issue #1327, [P2-T2])

Timestamp: 2027-01-01T20-45
Command: read of `artifacts/pester/pester-junit.xml` of the P1-T7 remediation gate run (commit 569e0b95d) for the cases of rows R-001 to R-027; checkbox count of `spec.md` and `user-story.md`
EXIT_CODE: 0
Output Summary: AC-35 of `spec.md` and the user-story criterion that begins "Claude `Write`, `Edit`, and `NotebookEdit`, Codex `apply_patch`" are checked again, with no text change. Both had been unchecked by the second review for findings F9 and F10. Every case that the two check-offs rest on passed in the P1-T7 run (0 failures in 1872 tests). `spec.md`: 86 criteria, 82 checked, 4 unchecked (AC-59 to AC-62, pending integration CI). `user-story.md`: 23 criteria, 22 checked, 1 unchecked (the last criterion, pending integration CI).

`CMD` is `tests/scripts/claude-hooks/ux-write-boundary-command.Tests.ps1`; `CT` and `XT` are the Claude and the Codex `enforce-ux-write-boundary.Targets.Tests.ps1` suites. Class names are those of the class table of the remediation plan.

## Check-off 1: AC-35 (`spec.md`)

| Part of the criterion | Classes | Inventory rows | Passing cases in the P1-T7 run |
| --- | --- | --- | --- |
| A modelled command after a reserved word, an assignment form, a line continuation, an escaped name, or a wrapper word, on a governed path, is denied | P1, P4, P5, P6 | R-001, R-002, R-004, R-013, R-015, R-016, R-027 | `CMD` `reads the command behind <Prefix>` (25 rows, both copies); `CT`, `XT` `AC-35 denies rm after the reserved word then on a production path` and the other denial rows of R-013, R-015, and R-016; `AC-35 denies rm behind a prefix word named by its path on a production path` (row added after the extra probes) |
| A redirection before the command word, or between a prefix word and it, does not hide the word | P3 | R-003, R-013 | `CMD` `returns exactly the targets of <Form>` (a leading redirection; a redirection between env and the command); the matching `CT`, `XT` denial rows |
| A group, a subshell, a case branch, and a function body are read; a loop or case header gives no record | P2, P7 | R-011, R-014 | `CMD` `returns exactly the targets of <Form>` (a group, a subshell, and attached separators); `CT`, `XT` `AC-35 gives no output for ...` rows of R-014 |
| An operand ends at an input operator, so a file-name pattern matches | T1 | R-005, R-006, R-018 | `CMD` `returns exactly the targets of <Form>` (the heredoc, input redirection, and here-string rows, attached and spaced; a quoted `<`); `CT`, `XT` `AC-35 denies <Form> under a file-name pattern` (3 rows each) |
| `>&` with a file name, `&>`, `&>>`, `<>`, and operands after a split operator | O2, O3, O4, T3 | R-007, R-009, R-010, R-017 | `CMD` `returns exactly the targets of <Form>` (the descriptor-join rows, the operand rows after a descriptor duplication and after `&>>`, the read-write operator row); `CT`, `XT` `AC-35 denies the descriptor-join operator before a file name on a production path`; `AC-35 denies a redirection written against a descriptor duplication on a production path` and `... against an input duplication ...` (rows added after the extra probes) |
| `>&-` and a descriptor duplication give no target; `>|` and a substitution fail closed as before | O3, O5, O6 | R-008, R-024 | `CMD` `returns no target for a > that is not an operator: <Form>` (a closed descriptor); `marks a redirection as unresolvable when its operand is <Form>`, unedited |
| The target directory of `cp` and `mv` and the `sed` options in every spelling | D1, D2 | R-019, R-020, R-021 | `CT`, `XT` `AC-35 denies mv with the target directory option on a production path`, the four `cp` rows, and the three `sed` rows; `AC-35 denies sed with a suffix after a cluster that ends in the in-place letter on a production path` (row added after the extra probes); `AC-35 gives no output for cp from a production path into an other folder by option on a other path` and the suffix-value row |
| The same forms on an ungoverned path and a read-only command are not denied | P1, P7, O3, D1 | R-002, R-014, R-017, R-021 | `CMD` `returns no record for <Form>` (cat after the reserved word then); the `gives no output for` rows of both target suites |
| Existing rows of the criterion | O1, P6 | R-027 and the rows of the first execution and of cycle 1 | every existing row of `CMD`, `CT`, and `XT`, unedited |

## Check-off 2: the user-story criterion on covered tools and a target that cannot be derived

| Part of the criterion | Inventory rows | Passing cases in the P1-T7 run |
| --- | --- | --- |
| Bash write commands with a visible target are covered | R-001 to R-007, R-009 to R-011, R-013, R-015 to R-020, R-023 | the cases listed for AC-35; `CT`, `XT` `AC-38 denies <Tool> under the fixture store <StateCase>` (Bash with rm after a reserved word; Bash with the descriptor-join operator, each with no run) |
| A target that cannot be derived on a modelled write command is denied while a run is active | R-008, R-022, R-024 | `CMD` `marks an attached redirection as unresolvable when its operand is <Form>` (a variable after the descriptor-join operator); `CT`, `XT` `AC-36 denies a variable operand after the reserved word then` and `AC-36 denies a variable after the descriptor-join operator` |
| A shell fed by a heredoc is still reported as an uncovered form | R-012 | `CMD` `returns an uncovered-form record for <Form>` (a heredoc fed to a shell) |
| The copies are identical and the contract names are unchanged | R-025, R-026 | `ux-write-boundary.Parity.Tests.ps1` `AC-41 has one hash for <Twin> in every location` and `keeps <Twin> below 500 lines`; `CT`, `XT` `denies with exactly <Code>`; `ux-approve-skill-contract.Tests.ps1`, unedited |
| File tools of both runtimes | rows of the first execution | unchanged cases of both entry suites, which passed in the same run |

## Known limits that the check-offs do not cover

The forms that the extra probes found outside the plan's rules are listed in `evidence/other/extra-probes.2027-01-01T20-15.md`: a wrapper word outside the table of rule P (`timeout`, `stdbuf`, `eval`), an operand with an escaped space, and `>&` before a command substitution. AC-35 names literal operands of the modelled commands; the first two limits concern a command word that the model does not hold and an operand spelling that a directory pattern still matches. They are reported to the reviewer and are not claimed as covered.

## Criteria left unchecked

- `spec.md`: AC-59, AC-60, AC-61, AC-62 (pending integration CI).
- `user-story.md`: the last criterion, on the Linux hook-suite job and the Windows shard jobs (pending integration CI).

## Counts

| File | Total | Checked | Unchecked |
| --- | --- | --- | --- |
| `spec.md` | 86 | 82 | 4 |
| `user-story.md` | 23 | 22 | 1 |
