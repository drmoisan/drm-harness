# Remediation Plan: Planner Fan-In Route of the Epic Merge Gate (Issue #1331, Cycle 1)

- Issue: 1331
- Work Mode: full-bug
- Remediation-Mode: proportionate
- Requirements source: `.dev/active/1331-fast-merge-gate-denies-epic-planner-fan-in/remediation-inputs.2027-01-01T15-25.md` (F1, F2, F3, F4, A1, A2)
- Runtime tiers: pester=CURRENT pytest=CURRENT jest=CURRENT jest-extension=CURRENT bats=CURRENT

## Conventions

- `<FEATURE>` is `.dev/active/1331-fast-merge-gate-denies-epic-planner-fan-in`. `SCRATCH` is `<session scratchpad>/issue-1331/`. Evidence records the token, never an absolute path or a host name.
- Evidence files are `<FEATURE>/evidence/<kind>/<name>.<timestamp>.md` with `Timestamp:`, `Command:`, `EXIT_CODE:`, and `Output Summary:`.
- `HELPER` is `enforce-epic-merge-gate-direct-planner.ps1` in four byte-identical copies: `.claude/hooks/`, `.codex/hooks/`, and the hook folders of both bundles under `extensions/drm-harness/resources/`.
- `CLAUDE-GATE` and `CODEX-GATE` are `.claude/hooks/enforce-epic-merge-gate.ps1` and `.codex/hooks/enforce-epic-merge-gate.ps1`, each with its bundle copy.
- `FIXTURE` is `tests/fixtures/epic_merge_gate_direct_planner/decision-table.json`.
- `SEVEN` is both `enforce-epic-merge-gate-direct-planner.Tests.ps1` suites, its `Parity` and `Seam` suites, `enforce-epic-merge-gate.PlannerFanIn.Tests.ps1`, `enforce-epic-merge-gate-planner-fan-in.Tests.ps1`, and `epic-plan-fan-in-skill-contract.Tests.ps1`.
- Tool routes and launchers follow the `execution-environment` skill. Each task from Phase 1 on ends with a task check over the selection it names, recorded in `<FEATURE>/evidence/other/task-check.P<N>-T<M>.<timestamp>.md`. Selections name files, never a test directory.
- Every change narrows what the route admits. The leg, its suites, its decision table, and the `-Path` validation of `Get-EpicOrchestratorCheckpointContent` stay unchanged. No git call is added.

## Design Decisions

### D1. Target identity (F1)

Order 3 of `Get-EpicMergeGateDirectPlannerDetail` starts with one check, before any checkpoint read: exactly one member of `Entries` has `Root` equal to `TargetRoot` through `Test-EpicMergeGateDirectPlannerText`, and its `Branch` equals `Branch` the same way. Otherwise the function returns the stage T text. The leg selects the target with `-ceq`, which compares by culture, so the helper must check again. Two entries whose roots normalize to the same text are ambiguous and give T.

### D2. Command grammar (F2, A1, F1 item 2)

`Get-EpicMergeGateDirectPlannerOperand` requires exactly one `-C` with an absolute value: it starts with one `/` that no second `/` follows, or with an ASCII letter, a colon, and `/`. The words are:

- Bare word: the first character is an ASCII letter, a digit, `_`, `.`, or `/`; later characters may also be `:`, `@`, `%`, `+`, `=`, or `-`. This refuses `--%` and every other leading dash, `@name`, and a leading `=`. A comma is refused everywhere, because PowerShell reads it as an array operator.
- Quoted word, single or double: at least one character; no control character, no character from U+2018 to U+201E, no backslash, no U+FFFD, and no double quote inside; and the word is not `--%`, which PowerShell also drops when it is quoted. A double-quoted word also holds no `$`, backtick, or `!`.

New K3 text: `stage K3 (shape): a planning fan-in merge is one command of the form git -C <absolute path> merge --no-ff [--no-edit] [-m <message> | -F <file>] <head_sha>.`

The leg's stage S text and the orchestrator-state rule keep the optional `-C`, because they belong to the execution-time leg. Both `epic-plan` skill dialects already give an absolute `-C`. The execution-environment briefs state neither form for the planner route. None of them changes.

Reasons for the quoted-word limits: PowerShell treats typographic quotes as quotes; legacy native argument passing drops an empty argument, splits at an unescaped double quote, and lets a trailing backslash consume the closing quote; NUL ends a Windows command line.

Remaining differences between POSIX shells and PowerShell for accepted characters, and why each is safe (F2 item 4):

| Accepted text | Difference | Why it is safe |
|---|---|---|
| `@`, `%`, `+`, `=`, `:`, `.` inside a bare word | PowerShell gives some of them an operator meaning at the start of a token or in expression mode | In argument mode inside a word they are literal in both shells, and the first character is limited. |
| `-` and `:` inside a bare word | PowerShell splits a parameter token at `:` or `.` | Only a token that starts with a dash is a parameter token, and no word may start with one. |
| A number-like bare word or operand | PowerShell can parse it as a number | It stays one argument with its source text. A changed text would not resolve to a different commit that git accepts under the verified id. |
| `$`, backtick, parentheses, braces, `*`, `!`, `;`, `&` in single quotes | None | Both shells keep them literal. |
| A doubled quote, as in `'a''b'` | POSIX joins the parts; PowerShell inserts a quote | The grammar accepts one quoted segment per word, so the form is refused. |
| Other non-ASCII text in quotes, including dashes and spaces | PowerShell treats some as syntax when bare | Inside quotes they are literal in both, and bare words are ASCII only. |

### D3. Checkpoint readers (F3, F4, A2)

- The epic and planner readers return `''` when the path exists and its content is `$null`, and `$null` only when nothing exists at the path. A directory at the path therefore also reads as `''`. Order 3 already maps `''` to T, and order 4 maps it to K1. The leg maps both values to no checkpoint, so its decisions do not change.
- `CLAUDE-GATE`: both readers stay on the one `$direct = Get-EpicMergeGateDirectMergeDecision` line. Each assigns `$p`, calls `Get-EpicOrchestratorCheckpointContent -Path $p`, and returns `''` when the result is `$null` and `Test-Path -LiteralPath $p` is true. The epic `$p` stays `Get-WorktreeRunCheckpointPath -Kind epic`; the planner `$p` is the string `"$Root/artifacts/orchestration/epic-planner-state.json"`. The file stays at 500 lines.
- `CODEX-GATE`: `$readEpic` and `$readPlanner` compose `$p` as such a string and differ only in name and file name, which the test `passes the planner reader from the Codex entry point` requires. `$readChild` does not change.
- `Join-Path` is not used for these paths: it fails for a drive that the host does not have, and on Windows it changes the separator.

### D4. Residual risks after the correction

The header of `HELPER`, `## Risks & Mitigations` of `spec.md`, and the test `states each residual risk in the helper header` state the same six: policy-level control; no fetch; change between the hook and the merge; net change only at K8; `branch.<name>.mergeOptions` and directory-rename settings; and, new, a listed worktree folder that was replaced by a link to another worktree, where the gate verifies the listed branch and git merges in the link target. The `cd` risk and the zero-length risk are removed.

### D5. Ledger 0017

Two `Current` fences quote changed lines: the block of the Claude gate that holds the `$direct =` line, and the block of the Codex gate that holds `$readEpic`, `$readChild`, and `$readPlanner`. They change in the task and commit of the reader correction, with `reduction: 0017` in the subject. No `Prior` fence changes. The ledger quotes neither `HELPER` nor the K3 text.

## Pre-Mortem

- Review checklists: the self-review records a probe for each of P1 to P7 of `code-review.2027-01-01T15-25.md`, a superseded-statement search for the old K3 text, the `cd` risk, and the zero-length risk, and edge values for both runtimes.
- Coverage: `HELPER` and both gates hold at least 85% line coverage in each runtime copy, read from the one coverage run of [P1-T6]; the new branches are covered by fixture and gate rows.
- Mirror parity: every `HELPER` and gate edit ships with its copies in the same commit, and the identity tests run in the task check. The execution-environment brief is unchanged, because it does not state the K3 text or an optional `-C` for the planner route.
- File size: `CLAUDE-GATE` is at its contract maximum of 500 lines, so its correction adds no line; `CODEX-GATE` stays at or below 500, and the parity bound of the leg is not affected.
- Test isolation: [P1-T6] runs one `Invoke-PoshQCParallelTest` and one `pytest -n auto`; no Jest-covered file changes. Each is re-run only after a fix. New tests use mocks with synthetic paths and create no temporary file.
- CI-only behavior: the four Windows failures of F4 can be confirmed only by CI on the corrected head. AC-1, AC-20, and AC-27 stay unchecked as pending-CI.
- Evidence: fail-before and pass-after results name every new row for both runtimes and are written only under `<FEATURE>/evidence/`.

### Phase 0 — Reset and Static Baseline

- [x] [P0-T1] In `.dev/active/1331-fast-merge-gate-denies-epic-planner-fan-in/spec.md`, clear the boxes of AC-1, AC-3, AC-4, AC-7, AC-15, AC-20, and AC-27.
  - Acceptance: exactly these seven boxes change to unchecked, and no acceptance-criteria text changes.
- [x] [P0-T2] Record the PowerShell static baseline (format check and analyzer, run directly over the changed-file set of this plan because the local PoshQC run skips dot-folders) in `<FEATURE>/evidence/baseline/remediation-static-baseline.<timestamp>.md`.
  - Acceptance: both results have exit code 0, and the file cites `<FEATURE>/evidence/baseline/ci-baseline.pester.2027-01-01T11-18.md` and `ci-baseline.pytest.2027-01-01T11-18.md` as the existing `Phase 0 baseline`. No test suite runs in this phase.

### Phase 1 — Corrections

- [x] [P1-T1] [expect-fail] Add the rows of the table below to `tests/fixtures/epic_merge_gate_direct_planner/decision-table.json`, and let a row override `worktree_listing` in `tests/scripts/claude-hooks/EpicMergeGateDirectPlanner.Cases.Helpers.ps1`.
  - Change: `Get-EpicMergeGateDirectPlannerTableDefect` knows the key `worktree_listing`, and `Initialize-EpicMergeGateDirectPlannerCase` picks it from the row before the defaults. `reasons.K3` does not change in this task, so that a new row fails because the merge was admitted.
  - T rows make no planner read and no git call after the listing. K3 rows read each live root once.

    | Row | Input | Expect |
    |---|---|---|
    | `T-C-ZERO-WIDTH` | quoted `-C` with U+200B; a second listed worktree has exactly that path and is on `epic/zw-integration` | T |
    | `T-C-DECOMPOSED` | listed path with U+00E9, `-C` with `e` and U+0301 | T |
    | `T-C-BACKSLASH-LISTED` | single-quoted `-C` with a backslash for a slash; a second listed worktree has that raw path | T |
    | `K3-C-BACKSLASH` | the same `-C`, default listing | K3 |
    | `K3-C-TYPOGRAPHIC` | quoted `-C` with U+2019 that equals a listed path | K3 |
    | `K3-NO-C`, `K3-C-RELATIVE` | the rows `ADMIT-NO-C` and `ADMIT-C-RELATIVE`, renamed | K3 |
    | `K3-C-DOUBLE-SLASH` | `-C //synthetic-worktrees/integration` | K3 |
    | `K3-TYPOGRAPHIC-SINGLE` | `-m 'a’ origin/unlisted ‘b' <sha>` | K3 |
    | `K3-TYPOGRAPHIC-DOUBLE` | the same with double quotes, U+201D, and U+201C | K3 |
    | `K3-STOP-PARSING`, `K3-SPLAT`, `K3-LEADING-EQUALS` | `-m --%`, `-m @name`, `-m =name` | K3 |
    | `K3-COMMA` | `-m a, <sha>` | K3 |
    | `K3-QUOTE-IN-QUOTE` | `-m 'a" origin/unlisted "b' <sha>` | K3 |
    | `K3-MESSAGE-BACKSLASH` | `-m 'note\' <sha>` | K3 |
    | `K3-MESSAGE-EMPTY`, `K3-MESSAGE-TAB` | `-m ''`; a tab inside single quotes | K3 |
    | `K3-STOP-PARSING-QUOTED`, `K3-STOP-PARSING-DOUBLE` | `-m '--%' <sha>`; the same with double quotes | K3 |
    | `K3-C-REPLACEMENT` | quoted `-C` with U+FFFD that equals a listed path | K3 |
    | `ADMIT-C-ACCENTED` | quoted `-C` with U+00E9 that equals the listed path by code unit | ADMIT |

  - Acceptance: both helper suites run. Every new T and K3 row fails because the decision is admitted, and `ADMIT-C-ACCENTED` passes; the result per row and runtime is in `<FEATURE>/evidence/regression-testing/remediation-fail-before.<timestamp>.md`. If a row is already denied, the evidence names its reason and its correction to a form that the current helper admits; the row is not counted as fail-before until then. `ADMIT-MESSAGE`, `ADMIT-MESSAGE-QUOTED`, and `ADMIT-FILE` are unchanged and pass.
- [x] [P1-T2] [expect-fail] Add gate rows to `tests/scripts/claude-hooks/enforce-epic-merge-gate.PlannerFanIn.Tests.ps1` and `tests/scripts/codex-hooks/enforce-epic-merge-gate-planner-fan-in.Tests.ps1`.
  - `GATE-EMPTY-PLANNER`: the planner checkpoint file exists and its content is `$null`; expect the K1 text.
  - `GATE-EMPTY-EPIC`: an epic checkpoint file exists with `$null` content beside a valid planner checkpoint; expect the stage T text.
  - `GATE-DRIVE-ROOT`: all roots are `D:/synthetic-worktrees/...`; expect admission, and expect that the epic and planner readers receive exactly `D:/synthetic-worktrees/<name>/artifacts/orchestration/<file>` for each live root, compared without separator normalization.
  - `GATE-DIRECTORY-PLANNER` and `GATE-DIRECTORY-EPIC`: the same as the two empty rows, with a directory at the checkpoint path.
  - Claude rows mock `Get-EpicOrchestratorCheckpointContent` and `Test-Path`. Codex rows take the scriptblocks assigned to `$readEpic` and `$readPlanner` from the AST of `.codex/hooks/enforce-epic-merge-gate.ps1`, mock `Test-Path` and `Get-Content` for the synthetic paths, and pass both to `Invoke-CodexEpicMergeDecision`.
  - Acceptance: the five new rows fail in both runtimes for the stated reason, and the result is added to the evidence file of [P1-T1]. The existing rows pass; none is skipped, changed, or limited to one operating system.
  - Selection: both gate suites and the seven `enforce-gate-suites.EpicStateIsolation*.Tests.ps1` suites, which read every gate suite.
- [x] [P1-T3] Correct the four `HELPER` copies, starting with `.claude/hooks/enforce-epic-merge-gate-direct-planner.ps1`, per D1, D2, and D4, and set `reasons.K3` in `FIXTURE` to the new text.
  - Change: the identity check in order 3; the grammar and the K3 text; and the header's order list, shape check, comparison rule, and residual risks. The test `states each residual risk in the helper header` in `tests/scripts/claude-hooks/enforce-epic-merge-gate-direct-planner.Parity.Tests.ps1` lists the six risks and asserts that the two removed risks are absent.
  - Selection: both helper suites, the `Parity` and `Seam` suites, both `enforce-epic-merge-gate-direct.Tests.ps1` suites, and `enforce-epic-merge-gate-direct.Parity.Tests.ps1`.
  - Acceptance: every row of [P1-T1] passes in both runtimes; the four copies are identical; the existing leg suites pass without an edit; the result is in `<FEATURE>/evidence/regression-testing/remediation-pass-after.<timestamp>.md`.
- [x] [P1-T4] Correct the epic and planner readers in `.claude/hooks/enforce-epic-merge-gate.ps1` and `.codex/hooks/enforce-epic-merge-gate.ps1` with both bundle copies per D3, and update the two `Current` fences of D5 in `.dev/engineering/process-reductions/0017-epic-fast-mode.md` in the same commit.
  - Selection: every `enforce-epic-merge-gate*.Tests.ps1` suite of both hook folders, which name or load the gates and supply their line coverage, `session-root-reads-850.Constraints.Tests.ps1`, `legacy-codex-hook-contracts.Tests.ps1`, `hook-dependency-guard-completeness.Tests.ps1`, and the `ProcessReductionChain` and `ProcessReductionLedger` suites under `tests/scripts/dev-tools/`.
  - Acceptance: the five rows of [P1-T2] pass in both runtimes and are added to the pass-after evidence of [P1-T3]; the existing gate rows pass; each gate equals its bundle copy; the commit subject carries `reduction: 0017`.
- [x] [P1-T5] Update the technical text of `.dev/active/1331-fast-merge-gate-denies-epic-planner-fan-in/spec.md` to D1 to D4.
  - Change: the order 3 and order 8 rows; `**Comparison rules.**`, `**JSON rule.**`, and `**Operand and shape (order 8).**`; the reader descriptions for both gates; and the residual risks in `## Risks & Mitigations`.
  - Acceptance: the file states the new K3 form and the six risks; the old K3 form and the two removed risks no longer occur as current behavior; no acceptance-criteria text changes. Selection: the `Parity` suite of the helper.
- [ ] [P1-T6] [phase-gate] Run the one remediation gate and record it in `<FEATURE>/evidence/qa-gates/phase-gate.P1.<timestamp>.md`.
  - Stages 1 to 6 run repository wide, including direct `Invoke-Formatter` and `Invoke-ScriptAnalyzer` runs over the changed hook files and `scripts/harness-generation/Invoke-HarnessGeneration.ps1 -Check`.
  - Unit stage in coverage mode: Pester over `SEVEN` and the union of the selections of [P1-T1] to [P1-T5], and pytest over `tests/scripts/dev_tools/test_push_down_claude_resource_contracts.py` and `tests/scripts/dev_tools/test_push_down_codex_and_agents_resource_contracts.py`.
  - Acceptance: every stage passes in one pass with zero failures; line coverage is at least 85% for the `.claude` and `.codex` copies of `HELPER` and of both gates; no changed line is uncovered. A failure or a rewritten file restarts the gate from stage 1 after the fix.

### Phase 2 — Verification and Self-Review

- [ ] [P2-T1] Set the boxes of AC-3, AC-4, AC-7, and AC-15 in `.dev/active/1331-fast-merge-gate-denies-epic-planner-fan-in/spec.md` from the results of [P1-T3], [P1-T4], and [P1-T6], and record the status of all seven criteria in `<FEATURE>/evidence/other/remediation-ac-status.<timestamp>.md`.
  - Acceptance: each of the four boxes is checked only with a named passing test in the evidence. AC-1, AC-20, and AC-27 stay unchecked and are listed as pending-CI, with Windows CI on the corrected head as the required evidence.
- [ ] [P2-T2] Compare the files changed in this cycle with `## Write Set` and record the result in `<FEATURE>/evidence/qa-gates/remediation-scope-diff.<timestamp>.md`.
  - Acceptance: no changed file lies outside the write set, apart from evidence, review, agent-memory, and this plan file; the leg, its suites and decision table, settings, validators, and the orchestrator-state rule are unchanged in this cycle.
- [ ] [P2-T3] Perform the self-review of the whole branch diff against the merge base of `origin/main` and `HEAD`, and write `<FEATURE>/evidence/qa-gates/self-review.<timestamp>.md`.
  - Method: load the checklists with `resolve_policy_audit_template_asset` and the selectors `template`, `code-review-template`, and `feature-audit-template`. Include the rows named in the Pre-Mortem bullet `Review checklists`.
  - Acceptance: every row is PASS or N/A with a reason. A FAIL row is fixed, [P1-T6] is run again, and the row is reviewed again.

## Requirement Test Inventory

- R-001 | F1: only a code-unit identical root and branch are accepted | P1-T1, P1-T3 | TEST: `T-C-ZERO-WIDTH`, `T-C-DECOMPOSED`, and `ADMIT-C-ACCENTED` in both helper suites
- R-002 | F1: two entries with the same normalized root are ambiguous | P1-T1, P1-T3 | TEST: `T-C-BACKSLASH-LISTED` in both helper suites
- R-003 | F1: a backslash in the -C value is refused | P1-T1, P1-T3 | TEST: `K3-C-BACKSLASH` in both helper suites
- R-004 | F2: typographic quotes are refused in a message and in a path | P1-T1, P1-T3 | TEST: `K3-TYPOGRAPHIC-SINGLE`, `K3-TYPOGRAPHIC-DOUBLE`, and `K3-C-TYPOGRAPHIC` in both helper suites
- R-005 | F2: a bare word with a leading dash, at sign, or equals sign is refused | P1-T1, P1-T3 | TEST: `K3-STOP-PARSING`, `K3-SPLAT`, and `K3-LEADING-EQUALS` in both helper suites
- R-006 | F2: a comma, an inner double quote, a backslash, an empty word, and a control character are refused | P1-T1, P1-T3 | TEST: `K3-COMMA`, `K3-QUOTE-IN-QUOTE`, `K3-MESSAGE-BACKSLASH`, `K3-MESSAGE-EMPTY`, and `K3-MESSAGE-TAB` in both helper suites
- R-007 | F2: plain quoted messages stay admitted | P1-T1, P1-T3 | TEST: `ADMIT-MESSAGE`, `ADMIT-MESSAGE-QUOTED`, and `ADMIT-FILE` in both helper suites
- R-008 | F2: the remaining shell differences are listed with reasons | P1-T5 | NO-TEST: documentation; the table in D2 and the self-review row of P2-T3 are the evidence
- R-009 | F3: a zero-length planner checkpoint gives K1 | P1-T2, P1-T4 | TEST: `GATE-EMPTY-PLANNER` in both gate suites
- R-010 | F3: a zero-length epic checkpoint gives T | P1-T2, P1-T4 | TEST: `GATE-EMPTY-EPIC` in both gate suites
- R-011 | F3: an absent file still reads as absent | P1-T4 | TEST: `GATE-ABSENT-FILE keeps the stage T denial when no worktree holds a planner checkpoint`, and the absent roots of `GATE-DRIVE-ROOT` in both gate suites
- R-012 | F3 and A1: the residual risks are updated | P1-T3, P1-T5 | TEST: `states each residual risk in the helper header`
- R-013 | F3: ledger 0017 quotes the current reader lines | P1-T4 | TEST: `ProcessReductionLedger.Replay.Tests.ps1`
- R-014 | F4: the planner path is joined with a forward slash | P1-T2, P1-T4 | TEST: `GATE-READER-PATH reads the planner checkpoint beneath each live worktree root` and `GATE-DRIVE-ROOT`
- R-015 | F4: the four failed rows pass on Windows | P2-T1 | NO-TEST: needs the Windows CI run on the corrected head; recorded as pending-CI
- R-016 | A1: a missing, relative, or double-slash -C is refused | P1-T1, P1-T3 | TEST: `K3-NO-C`, `K3-C-RELATIVE`, and `K3-C-DOUBLE-SLASH` in both helper suites
- R-017 | A1: the decisions of the execution-time leg do not change | P1-T3, P1-T6 | TEST: both `enforce-epic-merge-gate-direct.Tests.ps1` suites, without an edit
- R-018 | A2: a drive root is admitted with exact reader paths on every host | P1-T2, P1-T4 | TEST: `GATE-DRIVE-ROOT` in both gate suites
- R-019 | The git calls of a route do not increase | P1-T3 | TEST: `uses the git calls of the spec table for every row` in both helper suites
- PF-001 | F2: a quoted stop-parsing token is refused, because PowerShell drops it too | P1-T1, P1-T3 | TEST: `K3-STOP-PARSING-QUOTED` and `K3-STOP-PARSING-DOUBLE` in both helper suites
- PF-002 | F1: a -C value with the replacement character names no decodable path and is refused | P1-T1, P1-T3 | TEST: `K3-C-REPLACEMENT` in both helper suites
- PF-003 | F3: a directory at a checkpoint path is not an absent checkpoint | P1-T2, P1-T4 | TEST: `GATE-DIRECTORY-PLANNER` and `GATE-DIRECTORY-EPIC` in both gate suites
- PF-004 | F3: the gate files stay within their 500-line contract | P1-T4 | TEST: `session-root-reads-850.Constraints.Tests.ps1` and `legacy-codex-hook-contracts.Tests.ps1`

## Write Set

- `.claude/hooks/enforce-epic-merge-gate-direct-planner.ps1` (modify)
- `.codex/hooks/enforce-epic-merge-gate-direct-planner.ps1` (modify)
- `extensions/drm-harness/resources/claude-customizations/.claude/hooks/enforce-epic-merge-gate-direct-planner.ps1` (modify)
- `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks/enforce-epic-merge-gate-direct-planner.ps1` (modify)
- `.claude/hooks/enforce-epic-merge-gate.ps1` (modify)
- `.codex/hooks/enforce-epic-merge-gate.ps1` (modify)
- `extensions/drm-harness/resources/claude-customizations/.claude/hooks/enforce-epic-merge-gate.ps1` (modify)
- `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks/enforce-epic-merge-gate.ps1` (modify)
- `tests/fixtures/epic_merge_gate_direct_planner/decision-table.json` (modify)
- `tests/scripts/claude-hooks/EpicMergeGateDirectPlanner.Cases.Helpers.ps1` (modify)
- `tests/scripts/claude-hooks/enforce-epic-merge-gate.PlannerFanIn.Tests.ps1` (modify)
- `tests/scripts/codex-hooks/enforce-epic-merge-gate-planner-fan-in.Tests.ps1` (modify)
- `tests/scripts/claude-hooks/enforce-epic-merge-gate-direct-planner.Parity.Tests.ps1` (modify)
- `.dev/engineering/process-reductions/0017-epic-fast-mode.md` (modify)
- `.dev/active/1331-fast-merge-gate-denies-epic-planner-fan-in/spec.md` (modify)
