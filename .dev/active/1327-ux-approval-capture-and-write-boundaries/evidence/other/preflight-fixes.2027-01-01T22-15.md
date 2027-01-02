# Preflight Fixes - Remediation Plan, Cycle 3 (Issue #1327)

Timestamp: 2027-01-01T22-15
Plan: `.dev/active/1327-ux-approval-capture-and-write-boundaries/remediation-plan.2027-01-01T21-39.md`
Signal: PREFLIGHT: ALL CLEAR
Command: `env -u VIRTUAL_ENV poetry -C <worktree> run python -m scripts.dev_tools.validate_orchestration_artifacts plan <plan path>` (repository Python CLI, `plan` subcommand), run before and after the fixes
EXIT_CODE: 0
Output Summary: `plan validation passed` on the edited plan. Seven in-place fixes, no substantive defect. 25 tasks and 295 physical lines, with a `## Size Justification` section.

## Fixes

1. `### Existing tests that assert the changed behavior`, `CMD` bullet | count error | "The three cases that pass records" changed to "The two cases that pass records". The bullet names two cases, and `ux-write-boundary-command.Tests.ps1` holds two cases that call the function with records (`fails closed for a record without scan text`, `tolerates a null segment list and a null record`).
2. `### Probe table (rule E, mechanical)`, group `Quoted substitution` | missing probe case of the inputs (`Probe Duty Before the Gate`: a substitution beside a redirection of the enclosing command) | wrapper `echo "$({C})" > out/fixture.log` added with its own unresolvable `redirection` record. The own record follows from the existing `Opaque` rule; the present parser returns that record for `echo "$(date)" > src/main/fixture.ts`.
3. `### Probe table (rule E, mechanical)`, group `Body content` | missing probe case of the inputs (a body with a group) | wrapper `echo "$({ {C}; })"` added, mode `exact`.
4. `## Requirement Test Inventory` | missing row for fixes 2 and 3 | row `PF-001` added, owned by P2-T1 and P2-T6, test `PT` `ROW`.
5. `## Requirement Test Inventory`, R-005 and R-006 | wrong task list | P2-T6 added to both rows. The `PT` cases reach rule L7 and the result of F12 through `-CommandText`, which P2-T6 adds, so they pass only after that task.
6. [P1-T1] | acceptance of a later task not derivable from the task text | the task now states how `ux-approve-skill-contract.Tests.ps1` reads a help block: the first block comment; the uncovered section from "Uncovered classes" to "Limit statement (DD-12)" with none of `NotebookEdit`, `apply_patch`, and `sed -i`; and the covered form "output redirection" named outside that section. Without this the case `AC-51 keeps the uncovered section apart from the covered tools` fails in P1-T5 for the new file, because the operator notes that move do not name a covered tool.
7. [P1-T6] | gate union narrower than the task-check rule | the union now includes each other contract suite that reads a brief copy changed in P1-T4, found by the task-check selection rule.

## Checks Made (no defect)

- The claim that the parser file may not dot-source a sibling holds: `imports nothing and performs no I/O` in `ux-write-boundary-command.Tests.ps1` asserts zero dot-source commands in the file.
- Search of `tests/`, both `core.json` manifests, `scripts/`, `config/`, `quality-tiers.yml`, `extensions/drm-harness/src`, `extensions/drm-harness/test`, and `packages/` for `ux-write-boundary-command`, `enforce-ux-write-boundary`, and the function names: every suite that pins the twin file set is named in the plan with a disposition (`PAR`, `XID`, `SKC`). The hook-dependency suites find edges from the AST, so the new guarded dot-source gains rows without a list edit. `legacy-codex-hook-contracts.Tests.ps1` holds explicit name lists that do not require a new helper. The publishers name the `ux-approval` library folder only.
- Wrapper templates: 72 templates (the 70 of the plan and the two added), each with six command texts, checked for syntax only with `bash -n` (GNU bash 5.2.37) at niceness 15, one process at a time; 432 checks, 0 invalid. No template was executed.
- Expected results per wrapper mode were compared with the design rules and, where the present parser already decides the row, with an in-memory probe of the present parser (22 synthetic texts, one process at niceness 15). The modes `exact`, `open`, `closed`, and `after-cd` and the own records of the wrappers agree with the present parser for the unquoted positions. The fail-before claims of R-023, R-025, and R-026 hold: the escaped-blank operand is split into two operands of class `other` today, `>&` before a substitution returns the target `echo` today, and the line after an arithmetic shift returns no record today.
- Line budgets: the parser has 479 lines; the moved scan is 36 lines and the operator paragraph 12, and the plan allows the recursion helper in the new file, so the bound can be met. The entry files gain one line each.
- Task order: the four fail-before tasks carry `[expect-fail]`, and each names the task that makes its cases pass.
- Coordinator content: present (class closure by position, F14, F12, no task for F3, F4, F11, the split, the generated table with representative tests and full-table evidence, the two-process niceness-15 limit, AC-35 not narrowed, confirmation pass P3-T3 to P3-T7 after the last non-evidence change, then P3-T8).
- Both named suites, `enforcement-hooks-no-python-invocation.Tests.ps1` and `test-name-uniqueness.Tests.ps1`, are in the unions of P1-T6 and P2-T9.

## Residual Risks (not defects)

- An escaped tab is read as a space by the F12 placeholder rule, so the operand of such a name differs from the file name by one character.
- `APPENDIX-B` describes some texts in prose; the recheck of P2-T8 covers the texts that stand in code spans.
- Scratch files of this preflight are under `SCRATCH` and are not evidence.
