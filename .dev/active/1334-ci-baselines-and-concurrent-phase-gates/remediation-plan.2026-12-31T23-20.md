# Remediation Plan: CI Coverage Gate (Issue #1334, Cycle 2)

- **Issue:** #1334
- **Inputs:** `remediation-inputs.2026-12-31T23-20.md`, finding F10. Its Required result items are cited below as RR-1 to RR-7; its Do Not Do section applies.
- **Remediation-Mode:** proportionate
- **Runtime tiers:** pester=CURRENT, pytest=CURRENT, jest-extension=CURRENT
- **Status:** Draft

## Execution Context

- `<W>` is the item worktree root and `<FEATURE>` is `.dev/active/1334-ci-baselines-and-concurrent-phase-gates`. Tool routes and launchers: `execution-environment` skill.
- `SCRATCH` = `<session scratchpad>/issue-1334/`.
- "The script" is `.agents/skills/test-execution-policy/scripts/Invoke-PhaseGate.ps1`. It exists in four copies: that source, the generated `.claude` copy, and one bundle copy under each of `extensions/drm-harness/resources/claude-customizations/` and `extensions/drm-harness/resources/codex-and-agents-customizations/`.
- Precondition (orchestrator): `origin/main` is merged into the branch before P0-T1.
- After this cycle (orchestrator, S9): refresh the CI baselines for the current merge base and run `compare` for pester and pytest (RR-7). No task here can prove RR-7, because it compares CI with CI.

## Design

**Seam.** `Invoke-PhaseGateProcess` gets one optional last parameter, `[scriptblock] $StartFromInfo`, which receives the finished `ProcessStartInfo` and returns the process object. Its default starts the process with `[System.Diagnostics.Process]::Start`, written alone on its own line. Everything else in the function keeps its order: build, redirect, environment, start, read, wait, kill at the limit, result, dispose. `Invoke-PhaseGate` and its `StartProcess` seam do not change, and no caller passes the new parameter. The launcher is not a model here: its tests replace its whole start seam and never run the default.

**Default seams of `Invoke-PhaseGate`.** Two defaults use .NET calls that cannot be mocked, so each becomes an equivalent command:

| Seam | Now | After |
|---|---|---|
| `WriteText` | `Directory.CreateDirectory`, `File.WriteAllText` | `New-Item -ItemType Directory -Force`, then `Set-Content -LiteralPath -NoNewline -Encoding utf8NoBOM`, both with `-ErrorAction Stop`: same folder creation and same bytes |
| `Clock` | `[datetime]::UtcNow` | `Get-Date -AsUTC`: same UTC value |

`RemovePath`, `GetLockDirectory`, and `Sleep` already use mockable commands and stay as they are, as does the script entry.

**Lines that may stay uncovered.** One: the `[System.Diagnostics.Process]::Start` line in the default of `$StartFromInfo`, because running it starts a real process. `IPGD-PROCESS-DEFAULT-START` checks its text instead. RR-3 allows three; any other uncovered line is a defect of this plan's tests.

### Phase 0 — Static Baseline

- [ ] [P0-T1] Record the PowerShell static baseline in `<FEATURE>/evidence/remediation-baseline/`.
  - Run format check, analyzer, leak scan, `Invoke-HarnessGeneration.ps1 -Check`, and the Codex variants `--check` on the unchanged tree. No test suite runs.
  - Cite the existing `Phase 0 baseline`: the newest `<FEATURE>/evidence/baseline/ci-baseline.pester.*.md` and `ci-baseline.pytest.*.md`. Record whether the merge base each names is the current one; a difference is a note for S9, not a failure.
  - Cite `<FEATURE>/evidence/other/task-check.cycle1.P0-T1.2026-12-31T22-31.md` for the starting coverage of the script (173 of 190 lines).
  - Acceptance: `<FEATURE>/evidence/remediation-baseline/static-powershell.<timestamp>.md` holds each command, exit code, and finding count, and the citations.

### Phase 1 — Testable Process Start and Default Seams

- [ ] [P1-T1] Add the `$StartFromInfo` seam and the two command-based defaults to `.agents/skills/test-execution-policy/scripts/Invoke-PhaseGate.ps1` (RR-1, RR-4, RR-6).
  - Make the changes of `## Design` and nothing else, and describe the new parameter in the function's help. Exit codes, started processes, and command words stay the same.
  - Produce the `.claude` copy with the generator and both bundle copies in this task.
  - Acceptance: every existing test in `Invoke-PhaseGate.Tests.ps1` passes with that file unchanged, the four copies have one SHA-256, and generator `-Check` reports no drift.
- [ ] [P1-T2] Create `tests/scripts/claude-skills/test-execution-policy/Invoke-PhaseGate.DefaultSeams.Tests.ps1` with the tests of `## Test Cases` (RR-1, RR-2, RR-3, RR-5).
  - Dot-source the `.claude` copy, so that coverage is attributed as in the existing file. Use a small in-memory fake process and a small set of fake `Invoke-PhaseGate` seams defined in this file. Each default-seam test leaves out only the seam it tests.
  - Add the new test file to `## Files Changed` of `.dev/engineering/process-reductions/0018-ci-baselines-and-concurrent-phase-gates.md` as `source (created)`, so that the revert steps also delete it. The commit subject carries `reduction: 0018`.
  - Acceptance: every `IPGD` test passes. No test starts a process, sleeps, or writes a file, and a console writer that a test replaces is restored.
- [ ] [P1-T3] [phase-gate] Run the remediation gate inline in coverage mode and record it in `<FEATURE>/evidence/qa-gates/`.
  - Stages 1 to 6 across the repository, then the unit stage over the selection in `## Gate Selection`, with coverage for PowerShell, the only changed language. The gate is inline because the final phase follows it. A failure or rewrite restarts it from formatting.
  - Acceptance: one clean pass, recorded in `<FEATURE>/evidence/qa-gates/remediation-gate.cycle2.<timestamp>.md` with the selection and its rule, the counts per suite, the covered and total lines of the script, and each uncovered line by its text and reason. At most 3 lines are uncovered, and the expected number is 1. The file also records the common SHA-256 of the four copies and that both generator checks report no drift.

### Phase 2 — Self-Review

- [ ] [P2-T1] Write the self-review in `<FEATURE>/evidence/qa-gates/`.
  - Resolve the `template`, `code-review-template`, and `feature-audit-template` selectors with `resolve_policy_audit_template_asset`, and walk each checklist against the branch diff from the merge base of `origin/main` and `HEAD`. Add one row for each of RR-1 to RR-6 and one for each Do Not Do item. List RR-7 as pending-CI.
  - Fix each FAIL row and run P1-T3 again before rewriting the file.
  - Acceptance: `<FEATURE>/evidence/qa-gates/self-review.<timestamp>.md` holds PASS, FAIL, or N/A per row, with no FAIL row.

## Test Cases

The fake process records every call in order: output read, each wait with its argument, kill with its argument, exit code read, and dispose.

| Test | Case | Asserts |
|---|---|---|
| `IPGD-PROCESS-START-INFO` | words that include an empty word and one with a space | the seam is called once; file, words, and working directory are unchanged; no shell; standard error is not redirected |
| `IPGD-PROCESS-ENVIRONMENT` | a new variable; `PATH` replaced; `PATH` removed with `$null`; no change | the variable has the value or is absent, and all other variables equal those of an unmodified `New-TestSuiteProcessStartInfo` |
| `IPGD-PROCESS-OUTPUT` | with `-Capture` | standard output is redirected, reading starts before the wait, and `Output` is the fake's text |
| `IPGD-PROCESS-OUTPUT` | without `-Capture` | standard output is inherited and never read, and `Output` is empty |
| `IPGD-PROCESS-END` | exit codes 0, 1, and 75 | the code is returned, `TimedOut` is false, there is one wait with the given limit, no kill, and one dispose as the last call |
| `IPGD-PROCESS-LIMIT` | with and without `-Capture` | the process tree is killed (`$true`), then an unlimited wait, then the exit code is read; `TimedOut` is true, `Output` is empty, and dispose is the last call |
| `IPGD-PROCESS-DISPOSE` | the wait throws | the error reaches the caller and the process is disposed once |
| `IPGD-PROCESS-DEFAULT-START` | the parsed default of `$StartFromInfo` | it holds one call, `[System.Diagnostics.Process]::Start`, with the received start information |
| `IPGD-DEFAULT-WRITE` | a passing `run`, with `New-Item` and `Set-Content` mocked | the result folder is created before the first write; the first text has status `running` and the last `passed`; each write names the literal path, has no added newline, and uses UTF-8 without a byte-order mark |
| `IPGD-DEFAULT-REMOVE` | a `run` without a clone marker, where the checkout exists and the dependency record does not; `Test-Path` and `Remove-Item` mocked | the checkout is removed once, recursively and with force; nothing is removed for the absent record |
| `IPGD-DEFAULT-LOCK-DIRECTORY` | `Get-TestExecutionCurrentLockDirectory` mocked | the clone target and the lock path lie beneath the mocked directory |
| `IPGD-DEFAULT-CLOCK` | `Get-Date` mocked only for `-AsUTC`, with a clone that takes 15 seconds | `started_utc` equals the mocked time and `total_seconds` is 15 |
| `IPGD-DEFAULT-SLEEP` | `Start-Sleep` mocked; the fake lock is busy on its first opening and free on its second | one sleep of 2000 milliseconds, then exit 0 |
| `IPGD-ENTRY` | the script called with `&` and the word `start`, with the console error writer replaced and restored | exit code 2 and a line that starts with `PHASE_GATE_INVALID_INPUT:`; the action is invalid, so nothing starts and nothing is written |

## Existing Tests

| Test | Disposition |
|---|---|
| `Invoke-PhaseGate.Tests.ps1`, all | unchanged. `IPG-RUN-PROCESS-ALLOWLIST` replaces `StartProcess`, whose parameters stay the same. `IPG-CHECKOUT-LOCATION` pins the text of the `GetLockDirectory` default, which does not change. `IPG-DEFAULT-SEAMS` and `IPG-DEFAULT-LISTING` use defaults that do not change |
| the same file, `IPG-NO-SEAM-VARIABLE` and `IPG-HOOK-CLEAN` | unchanged. The new seam is a parameter, the entry still passes only `ArgumentList`, and no runner is named |
| `Invoke-TestSuite.Tests.ps1`, `New-TestSuiteProcessStartInfo` cases | unchanged; that function is not edited |
| `ci-baseline-gate-wording.Tests.ps1` | unchanged; no skill or agent text changes |
| Pack manifests, `push-down-shared-layer.ts`, and their parity tests | unchanged; no distributed file is added, and copies are compared by content |
| `FileSizePolicy.RepoGate.Tests.ps1`, `HarnessGeneration.RepoGate.Tests.ps1`, `cross-tree-helper-identity.Tests.ps1`, and the ledger tests | unchanged |

## Gate Selection

Rule: the mirrored tests of the script, the tests that name it, and the parity, size, and ledger tests of the changed paths.

- **Pester:** `Invoke-PhaseGate.Tests.ps1` and `Invoke-PhaseGate.DefaultSeams.Tests.ps1` under `tests/scripts/claude-skills/test-execution-policy/`; `ci-baseline-gate-wording.Tests.ps1` and `runtime-tier-ledger.Tests.ps1` under `tests/scripts/claude-runtime/`; `tests/scripts/codex-hooks/cross-tree-helper-identity.Tests.ps1`; `tests/scripts/ci/FileSizePolicy.RepoGate.Tests.ps1`; `tests/scripts/harness-generation/HarnessGeneration.RepoGate.Tests.ps1`; `ProcessReductionChain.Ledger.Tests.ps1` and `ProcessReductionLedger.Index.Tests.ps1` under `tests/scripts/dev-tools/`.
- **pytest,** under `tests/scripts/dev_tools/`: `test_push_down_claude_resource_contracts.py`, `test_push_down_codex_and_agents_resource_contracts.py`, `test_push_down_claude_pack_manifest_completeness.py`, `test_push_down_codex_and_agents_pack_manifest_completeness.py`, `test_push_down_pack_manifest_dependency_closure.py`.
- **jest-extension,** under `extensions/drm-harness/test/lib/push-down/`: `push-down-shared-layer.test.ts`, `push-down-bundle-manifest-completeness.test.ts`, `push-down-harness.real-bundle.test.ts`, `claude-pack-manifest-completeness.test.ts`.

## Pre-Mortem

- **Review checklists:** P2-T1 walks all three templates. The likeliest finding is a test that only runs lines; each row of `## Test Cases` states what it asserts.
- **Coverage:** the gate reads the script's uncovered lines by text. The previous base had 1528 missed lines. With one uncovered line in about 190 added lines, the repo-wide percentage is expected to be at or above its baseline. That figure is judged only at S9, because a selection cannot give it. No file is excluded.
- **Mirror parity:** P1-T1 produces all copies in one task, and P1-T3 compares hashes and runs both generator checks. No fact in the `execution-environment` brief changes, so no brief task is needed.
- **File size:** the script is at 500 lines and grows by a few; that tier is guidance only. New tests go in a new file because the existing one is at 748. The new file is expected to stay below 500.
- **Test isolation:** no test uses a real process, sleep, wall clock, or temporary file. Suites run as one `Invoke-PoshQCParallelTest`, one `pytest -n auto`, and Jest with its normal workers, each run again only after a fix.
- **CI-only behavior:** CI measures Pester coverage on Windows in `poshqc / PowerShell QC`. Path assertions normalize separators, and environment names are compared as the platform compares them.
- **Evidence:** all files are under `<FEATURE>/evidence/`, with clock-read stamps. RR-7 stays pending-CI until S9 and is not reported as PASS here.
