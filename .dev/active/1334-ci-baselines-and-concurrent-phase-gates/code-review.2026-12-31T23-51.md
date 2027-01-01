# Code Review: CI baselines and concurrent phase gates (Issue #1334)

---

**Review Date:** 2026-12-31
**Reviewer:** feature-review
**Feature Folder:** `.dev/active/1334-ci-baselines-and-concurrent-phase-gates`
**Base Branch:** `main`
**Head Branch:** `feature/ci-baselines-and-concurrent-phase-gates-1334` (PR #1349)
**Review Type:** Re-review after remediation cycle 2 (head cd4a76efb)

---

## Executive Summary

The review covers the full branch diff from merge base 4b22c27b7. The reviewer read the whole phase-gate script, the new test file, and every change since 5402fb457. The contract, agent, orchestrate, TypeScript, and wording-test content is unchanged since the earlier reviews, which read it in full; this was confirmed by diff.

**What changed since the last review:** `Invoke-PhaseGateProcess` has an optional seam that starts the process. The default write and clock seams use PowerShell commands that tests can mock. A new file with 21 cases covers the process runner, the default seams, and the script entry. Main was merged, the CI baselines were refreshed, and the ledger names PR #1349.

**F10 is resolved in the code.** 189 of 191 lines of the script are covered, confirmed by a reviewer run. The CI comparison is made at S9.

**Top 3 risks:**
1. The repository-wide CI figure for this head is not known yet.
2. The benefit of the concurrent gate is not shown by the one measurement.
3. A damaged dependency record disables the concurrent gate until someone deletes the file by hand (F2). Gates then run inline.

**PR readiness recommendation:** **Go**, subject to the S9 CI gate and `compare`.

---

## Findings Table

| Severity | File | Location | Finding | Recommendation | Rationale | Evidence |
|---|---|---|---|---|---|---|
| Warning | `tests/scripts/claude-skills/test-execution-policy/Invoke-PhaseGate.Tests.ps1` | F9: whole file, 748 lines | The file is above the 700-line advisory tier. | Split it by `Describe` block when it next grows. | 52 lines remain before the 800-line limit. | Logical line count at the reviewed head. |
| Minor | `.agents/skills/test-execution-policy/scripts/Invoke-PhaseGate.ps1` | F2: `Invoke-PhaseGateInstall`, read of `dependencies.json` | If the run is killed while it writes this record, the invalid JSON makes every later run exit 3. Only a failed checkout or clean removes the clone marker, so nothing resets the record. | Treat an unreadable record as empty, so the dependencies are installed again. | The concurrent gate stays unavailable for the whole repository until someone deletes the file. Gates still run inline. | Code inspection. |
| Minor | `.agents/skills/test-execution-policy/scripts/Invoke-PhaseGate.ps1` | F3: `Invoke-PhaseGateInstall`, `poetry install --no-interaction` | The reused `.venv` keeps packages that a later lockfile no longer lists. | Use the Poetry form that removes unlisted packages. | A test that needs a removed package could pass in the gate checkout. The final QA loop and CI limit the exposure. | Code inspection; `git clean` keeps `.venv`. |
| Minor | `.agents/skills/test-execution-policy/scripts/TestCadenceTier.psm1` | F4: `Get-TestCadenceCadence`, CURRENT row | `resolve` reports `ci-merge-base` for every CURRENT suite, including `jest-extension` and Codex, `integration_only`, and fast-mode runs, which the contract keeps on a local baseline. | In a follow-up, let `resolve` report the local baseline for those cases. | The tool output and the contract disagree. AC-1 specifies this value and the contract text governs. | `## Phase 0 Requirements` of the contract. |
| Minor | `.claude/skills/feature-review-workflow/SKILL.md` | F5: step 5 and step 8; also `.claude/agents/feature-review.md` and `powershell-qa-gate` | These texts still require FAIL for a drop against the `Phase 0 baseline`, while the new sentence says that a local figure below a CI figure is not a finding. | Refer to the new sentence where the older rule is stated. | A later reviewer or executor could report a false drop. | Text search of the head. |
| Info | `.agents/skills/test-execution-policy/scripts/Invoke-PhaseGate.ps1` | F6: `Open-PhaseGateCheckoutLock`, `Invoke-PhaseGateRun` | The 60-minute limit includes waiting for other items' gates on the same repository. | Watch for timeouts when several items run together. | This fails closed and is specified. | Spec, `run` rules. |
| Info | `evidence/other/concurrent-gate-measurement.2026-12-31T20-07.md` | F7: comparison section | The gate was 6 s slower than its inline equivalent. | Give the figures to the owner with the pull request. | The spec asks for this if the gate is slower. | The cited file. |
| Info | `tests/scripts/claude-skills/test-execution-policy/Invoke-PhaseGate.DefaultSeams.Tests.ps1` | F11: `IPGD-DEFAULT-SLEEP`, second case | The default wait is checked by its parsed text, not run with a mock as the plan states. | Accept. | The test-purity hook denies any use of that command name in a Pester file. The text check permits only one utility command that receives the milliseconds, so a wrong command or argument fails. | Hook pattern list; the test; coverage line 480. |
| Info | `evidence/baseline/ci-baseline.pester.2026-12-31T23-43.md` | F12: whole file; also the pytest file with the same stamp | The refreshed baselines have no `Duration seconds` line, which the first ones have. | Add the line when the files are next written. | The first set satisfies AC-5, but a reader of the newest files does not see the time. | Text search of the three baseline files. |

F2 to F7 and F9 carry over; the code and text they name are unchanged. None needs a change before the merge.

### Resolved since the last review

- **F10**, Pester coverage drop in CI. Required results 1 to 6 of the inputs are met: the start seam and its fake-process tests; the default seams, with the F11 exception; two uncovered lines, both named; unchanged behavior; a new test file; and four equal copies without drift. Required result 7 is the S9 comparison.
- **F8**, ledger pull request number: entry 0018 now reads `Merge commit: pending (PR #1349)`.

---

## Implementation Audit

### PowerShell implementation audit

#### What changed well

- The seam wraps only the start of the process, so the environment changes, output reading, wait, kill, and disposal are all tested through production code.
- The parameter is last, optional, and unused by callers. `StartProcess` and the script entry are unchanged.

#### API and safety notes

- `New-Item -ItemType Directory -Force` and `Set-Content -NoNewline -Encoding utf8NoBOM` give the same folder and bytes as the .NET calls. The executor compared 24 cases, including paths with brackets and an asterisk.
- `Get-Date -AsUTC` returns a UTC `DateTime`, as `UtcNow` does.
- Exit codes, permitted processes, and command words do not change; the 85 existing cases pass unedited.

#### Error handling and logging

- Both write commands use `-ErrorAction Stop`. An error of the wait reaches the caller after one disposal.

### TypeScript implementation audit

- One data entry was added to `SHARED_LAYER_ECOSYSTEM_EXCEPTIONS`. No type or behavior changed.

---

## Test Quality Audit

The fake process records each call, so the tests assert order: output reading starts before the wait, and a run at the limit is killed with its process tree, waited for, read, and disposed. `IPGD-PROCESS-ENVIRONMENT` compares all other variables with an unmodified start record, and compares names as the platform does, which matters because CI measures coverage on Windows. The write test checks the literal path, the encoding, the absence of an added newline, and the first and last status.

### Reviewed test and QA artifacts

- `Invoke-PhaseGate.DefaultSeams.Tests.ps1`, read in full; reviewer run of 13 Pester files, 925 pass, 0 fail
- `evidence/qa-gates/remediation-gate.cycle2`, `ci-coverage-gate.*`, and the cycle 2 self-review
- `evidence/other/task-check.cycle2.*`, `evidence/remediation-baseline/`, and the refreshed CI baselines

### Quality assessment prompts

- **Determinism:** fake process, clock, wait, and lock.
- **Isolation:** state is built per case.
- **Speed:** no case waits.
- **Diagnostics:** run results carry the recorded error text as the reason.

---

## Security / Correctness Checks

| Check | Status | Evidence |
|---|---|---|
| No secrets in code | PASS | Diff inspection; leak scan reports 0 failures. |
| No unsafe subprocess or command construction | PASS | Argument list and no shell, asserted by `IPGD-PROCESS-START-INFO`. |
| Input validation at boundaries | PASS | `ConvertTo-PhaseGateRequest`, unchanged. |
| Error handling remains explicit | PASS | Each exit code has a message or a recorded status; F2 is minor. |
| Configuration / path handling is safe | PASS | Files are written and removed by literal path. |

---

## Verdict

Go, subject to S9. No Blocker, one Warning, four Minor, and four Info findings.
