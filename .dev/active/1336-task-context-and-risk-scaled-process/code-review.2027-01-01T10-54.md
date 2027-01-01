# Code Review: Task context and risk-scaled process (#1336)

**Review Date:** 2027-01-01
**Reviewer:** feature-review
**Feature Folder:** `.dev/active/1336-task-context-and-risk-scaled-process`
**Base Branch:** `origin/main` (merge base `7f04459d66987d1e48fb9f80eb36f66c4259aced`)
**Head Branch:** `feature/task-context-and-risk-scaled-process-1336` (`1efa2fa8416de8153f1ea3337e7634fa2cb3a251`, pull request #1361)
**Review Type:** Full re-audit after remediation cycle 2

---

## Executive Summary

The branch changes 223 files.

**What changed:**
Plan rule G15 requires a `Context:` block on each code task of a plan stamped at or after 2027-01-02T05:00Z. Seven recorded risk signals select the `small` or `large` route, and seven completion checks verify the record in Python, TypeScript, and PowerShell. A valid `small` decision lifts the three-file batch cap. The executor may stop a small-path run with one `ROUTE-ESCALATION` line. The instruction text, bundles, and ledger follow. Remediation cycle 1 corrected the shipped orchestrator memory note, its index line, and two route descriptions. Cycle 2 replaced three hashtable constructions in the batch-budget route helper after CI finding CI1.

**Top 3 risks:**
1. The signals are self-reported. A wrong `false` gives the shorter path. The specification accepts this, and review and CI stay required.
2. The G15 cutoff is a fixed instant about 13 hours after this review. A later merge makes plans written in between invalid (Info row below).
3. Local PoshQC format and analyzer runs on Linux skip dot folders. Direct checks cover the changed files now; CI must confirm the analyzer and the merged PowerShell coverage.

**PR readiness recommendation:** **Go**, subject to green CI on the head. No Blocking finding exists.

---

## Findings Table

| Severity | File | Location | Finding | Recommendation | Rationale | Evidence |
|---|---|---|---|---|---|---|
| Minor | branch history | commits of P4-T2 to P4-T7 | The commits that remove the Phase-0-only run and the separate preflight carry no `reduction: 0020` token, and the ledger entry landed in a later commit. | Do not rewrite the history. In the next reduction, commit the text and its entry together with the token. | The ledger README asks for the entry in the same commit, and the review workflow asks for the token in the subject. The entry exists and is complete, so the Blocking condition is not met. Both remediation cycles followed the rule. | `git log` from the merge base |
| Warning | `extensions/drm-harness/jest.config.cjs` | whole file | The file has 719 logical lines, in the advisory tier of 700 lines. | Look for a split when the threshold list next grows. | File-size advisory; the branch adds 9 lines. | Logical line count at the head |
| Info | `scripts/dev_tools/plan_gate_context.py` and its TypeScript twin | `PLAN_CONTEXT_CUTOFF` | The cutoff is 2027-01-02T05:00Z. If this branch merges after it, a plan stamped between the cutoff and the merge fails G15 when it is validated again. | Merge before the cutoff, or check the open parallel items for such plans at merge time. | The specification chose a future instant to protect parallel items, and that holds only for an earlier merge. | Constant and `spec.md` section 1.4 |
| Info | `scripts/dev_tools/plan_gate_context.py` | `_is_code_task` | A task that only runs a script and starts with a verb outside the list, such as "Regenerate", is read as a code task. | None now. The planner can start such a task with `Run`. | It follows the exact rule of section 1.2, and preflight fixes it in place. | Code read against `spec.md` section 1.2 |
| Info | `.claude/agents/atomic-executor.md` | single-pass preflight summary | The short list of trivial defects names G11 and G12 but not G15. | Add G15 when the section is next edited. | The section defers to the contract skill, which lists G15. | File read |
| Info | `scripts/powershell/PoshQC/PoshQC.FileDiscovery.psm1` (not changed by the branch) | `Get-PoshQCFile`, default enumeration | `Get-ChildItem -Recurse` without `-Force` skips dot folders on Linux, so local format and analyzer stages do not read hook files. | Record a separate bug item. Until it is corrected, check changed files below dot folders directly. | The defect exists on `main` and allowed finding CI1 to pass every local gate and two reviews. CI reads these folders, so the merge control is intact. | File read; `remediation-inputs.2027-01-01T09-47.md` |

No Blocking finding. The stored patch and the mirrors were compared again and are correct.

### Disposition of finding CI1 (remediation inputs stamped 2027-01-01T09-47)

| Required result | Result | Evidence |
|---|---|---|
| Zero analyzer findings in the four copies | Resolved | 12 findings in `static.2027-01-01T09-50.md`, 0 in `task-check.P1-T1.2027-01-01T10-00.md` and `phase-gate.P1.2027-01-01T10-50.md`. The reviewed code holds no hashtable construction that the rule reports |
| No suppression and no `@{}` | Resolved | The diff adds neither to the helper |
| Ordinal comparison and every route decision stay | Resolved | The dictionaries use `StringComparer.Ordinal`. All 124 `BUD-` cases pass in the JUnit report, including the new name-case rows, which also passed before the edit |
| The four copies stay identical | Resolved | The reviewer computed one SHA-256 digest for all four |

### Disposition of the findings stamped 2027-01-01T09-26

The Minor row on the merge line of ledger entry 0020 is resolved: it names pull request #1361. The other rows stay open, are not blocking, and are repeated above.

### Disposition of the findings stamped 2027-01-01T08-19

| Finding | Result | Evidence |
|---|---|---|
| F1, result 1: note and index line | Resolved | Both files name `## Route Decision and Small Path` and no file count. The statements on `minor-audit`, `issue.md`, and no `spec.md` remain, and the file name and `name` field are unchanged |
| F1, result 2: contract row | Resolved | `RSR-MEMORY-RISK-RULE` fails in `route-statement-fail.2027-01-01T08-34.md` and passes for both files in the JUnit report at the head |
| F1, result 3: disposition record | Resolved | `search-dispositions.2027-01-01T08-36.md`, first row: updated |
| F1, result 4: ledger and patch | Resolved | The five paths are listed, the patch reverses cleanly, and commit `827f12e1e` carries the token |
| Minor: stale route descriptions | Resolved | `RSR-ROUTE-DESCRIPTION` passes for three identical copies |
| Other Minor, Warning, and Info rows | See the disposition stamped 2027-01-01T09-26 | Findings table above |

---

## Implementation Audit

### Python implementation audit

#### What changed well

- `resolve_route_decision` accepts `object` and returns `small` only for the one exact form; every other value falls to `large`.
- `bool` is checked with `isinstance`, so `0` and `1` are invalid signals.
- G15 reads only unfenced lines and detects a fence inside a block by the gap in line numbers.

### TypeScript implementation audit

#### What changed well

- The twins use the same order of checks and the same text. `null` and arrays are excluded from the object test.
- Both new modules have a coverage threshold entry.

### PowerShell implementation audit

#### What changed well

- Names and values are compared ordinally, so a zero-width suffix is not treated as equal.
- `Dictionary[string, object]` is an exact replacement here: property names are never null, a missing key reads as null under strict mode, and `Count` has the same meaning.
- The batch-budget helper returns `$false` on any failure, which `BUD-READ-FAILURE` now tests, and terminal checkpoints keep the cap. A test compares the inline signal names with the module.
- The escalation check runs after the `BLOCKED` check and directly before the unchecked-task refusal, so no other message changes. An empty `-UnresolvedMode` prevents a missing marker from being read as a valid mode.
- A load failure of the new module blocks through the existing dependency guard.

### Instruction text audit

- Three small-path sections became one. The planner return, the combined run, the one revision, the halt, the manual bootstrap, and the kept controls are stated once.
- The direct-mode limit of three files stays and is separated from the route choice.
- No Claude instruction file, including the shipped memory notes, selects the route by file count.
- The Codex and Copilot differences are listed as gaps.

### Merge audit

- The merges of #1356 and #1360 had no conflict, and neither merge commit holds a manual change.
- The pull request has no later merge from `origin/main`; the merge base still equals its head.

---

## Test Quality Audit

### Reviewed test and QA artifacts

- All ten new test files and both corpora.
- The phase-gate, final, remediation-gate, sync-check, coverage-comparison, and net-size artifacts.
- The JUnit report of the cycle 2 gate: 1612 cases, 0 failures. The `ESC-` and `RD-` suites last ran in the sync check of #1360 and in the CI shards of the previous head, where all passed.

### Quality assessment prompts

- **Determinism:** no clock, random value, network, or process.
- **Isolation:** one condition per row.
- **Speed:** pure functions and text matching.
- **Diagnostics:** case IDs match the requirement inventory.
- **Earlier gaps closed:** the contract rows read the shipped memory note and its index, and the failure path of the route helper has a test.

---

## Security / Correctness Checks

| Check | Status | Evidence |
|---|---|---|
| No secrets in code | PASS | Leak scan in the static artifacts reports 0 failures |
| No unsafe subprocess or command construction | PASS | The new modules start no process |
| Input validation at boundaries | PASS | Signals, keys, and the escalation line are matched exactly |
| Error handling remains explicit | PASS | Invalid input keeps the stricter result in each runtime |
| Configuration / path handling is safe | PASS | `issue.md` is read only beside the resolved plan |
| Gate strength | PASS | The cap is lifted only for a complete all-`false` record; `feature-review` and `ci_gate` stay required on `small` |

---

## Research Log

No external research was required.

---

## Verdict

The implementation matches the specification in code, tests, and instruction text, and both earlier Blocking findings, F1 and CI1, are resolved. The Minor, Warning, and Info rows do not block.
