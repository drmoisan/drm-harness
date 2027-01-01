# Code Review: Task context and risk-scaled process (#1336)

**Review Date:** 2027-01-01
**Reviewer:** feature-review
**Feature Folder:** `.dev/active/1336-task-context-and-risk-scaled-process`
**Base Branch:** `origin/main` (merge base `b89bb1b70ded92855714c12bf324451fdfc6366d`)
**Head Branch:** `feature/task-context-and-risk-scaled-process-1336` (`327308fe926160c6afd0c4b66252636f0e4ddaf4`, no pull request yet)
**Review Type:** First full review

---

## Executive Summary

The branch changes 189 files.

**What changed:**
Plan rule G15 requires a `Context:` block on each code task of a plan stamped at or after 2027-01-02T05:00Z. Seven recorded risk signals select the `small` or `large` route, and seven completion checks verify the record in Python, TypeScript, and PowerShell. A valid `small` decision lifts the three-file batch cap. The executor may stop a small-path run with one `ROUTE-ESCALATION` line. The instruction text, bundles, and ledger follow.

**Top 3 risks:**
1. The extension ships an orchestrator memory note that orders the opposite route rule (finding F1, Blocking).
2. The signals are self-reported. A wrong `false` gives the shorter path. The specification accepts this, and review and CI stay required.
3. The G15 cutoff is a fixed instant less than one day after this review. Plans stamped after it need the block only once this branch is merged, so a later merge makes plans written in between invalid (Info row below).

**PR readiness recommendation:** **No-Go** until F1 is corrected. The code itself has no Blocking finding.

---

## Findings Table

| Severity | File | Location | Finding | Recommendation | Rationale | Evidence |
|---|---|---|---|---|---|---|
| Blocking | `extensions/drm-harness/resources/claude-customizations/.claude/agent-memory/orchestrator/feedback_small_bug_uses_minor_audit.md` | F1: description, first paragraph, and "How to apply"; also the matching index line in `MEMORY.md` beside it | The note tells the orchestrator: "At change-budget routing, if a bug impacts only 1-3 production files, select small path + minor-audit." This is the file-count rule that the branch replaces. Both files are in the core pack manifest, and the `orchestrator` agent declares `memory: project`, so consumers' orchestrators load the index. | Rewrite the note and the index line to select the small path by the risk rule, with no file count. Keep the statements about `minor-audit`, `issue.md`, and no `spec.md`. Add a contract-test row and refresh the ledger entry and patch. | `spec.md` section 5 requires every statement that the `1-3` search shows to be false to be updated. A one-file hook bug is the case of user-story scenario 3, and the note sends it to the small path. | `search-dispositions.2027-01-01T05-39.md`, first table row; `pack-manifests/core.json`; `.claude/agents/orchestrator.md` frontmatter |
| Minor | `config/orchestration-routing.json` | `routes.small.description` and `routes.large.description`, with two bundle copies | The descriptions still say "inside the applicable language budget" and "outside small-path budget". For a Claude standalone run this is no longer true. The search terms did not match this text. | Reword both descriptions so that they hold for Claude (risk rule) and Codex (language budget). | The escalation step sends the orchestrator to this file for its `large` lists. No code reads the descriptions. | File read at the head |
| Minor | branch history | commits of P4-T2 to P4-T7 | The commits that remove the Phase-0-only run and the separate preflight carry no `reduction: 0020` token, and the ledger entry landed in a later commit. | Do not rewrite the history. In the next reduction, commit the text and its entry together with the token. | The ledger README asks for the entry in the same commit, and the review workflow asks for the token in the subject. The entry exists and is complete, so the Blocking condition is not met. | `git log` from the merge base; `git show --stat` of the P4-T2 and P4-T10 commits |
| Minor | `.dev/engineering/process-reductions/0020-risk-scaled-small-path.md` | `## Summary`, `Merge commit:` line | The line reads `pending (PR #1336)`. 1336 is the issue number, not a pull request number. | Write the pull request number when the pull request exists. | The README defines the number as the pull request number. The self-review records this as intended until then. | File read; self-review row 71 |
| Warning | `extensions/drm-harness/jest.config.cjs` | whole file | The file has 719 logical lines, in the advisory tier of 700 lines. | Look for a split when the threshold list next grows. | File-size advisory; the branch adds 9 lines. | Logical line count at the head |
| Info | `scripts/dev_tools/plan_gate_context.py` and its TypeScript twin | `PLAN_CONTEXT_CUTOFF` | The cutoff is 2027-01-02T05:00Z. If this branch merges after it, a plan stamped between the cutoff and the merge fails G15 when it is validated again. | Merge before the cutoff, or check the open parallel items for such plans at merge time. | The specification chose a future instant to protect parallel items, and that holds only for an earlier merge. | Constant and `spec.md` section 1.4 |
| Info | `scripts/dev_tools/plan_gate_context.py` | `_is_code_task` | A task that only runs a script and starts with a verb outside the list is read as a code task. Under a new stamp, this item's own task P4-T8 ("Regenerate ... with `Invoke-HarnessGeneration.ps1`") gives a finding. | None now. The planner can start such a task with `Run`. | It follows the exact rule of section 1.2, and preflight fixes it in place. | Reviewer call of `evaluate_plan_gates` with the stamp `2027-01-02T00-00` |
| Info | `.claude/agents/atomic-executor.md`, `.claude/agents/atomic-planner.md` | single-pass preflight summaries | The short lists of trivial defects name G11 and G12 but not G15. | Add G15 when the sections are next edited. | Both defer to the contract skill, which lists G15. | Files read |

One Blocking finding. The size report, the stored patch, the mirrors, and the generated files were recomputed or compared and are correct.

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
- The batch-budget helper returns `$false` on any failure, and terminal checkpoints keep the cap. A test reads the inline signal names from the syntax tree and compares them with the module.
- The escalation check runs after the `BLOCKED` check and directly before the unchecked-task refusal, so no other message changes. An empty `-UnresolvedMode` prevents a missing marker from being read as a valid mode.
- A load failure of the new module blocks through the existing dependency guard.

### Instruction text audit

- Three small-path sections became one. The planner return, the combined run, the one revision, the halt, the manual bootstrap, and the kept controls are stated once.
- The direct-mode limit of three files stays and is separated from the route choice.
- The Codex and Copilot differences are listed as gaps.

---

## Test Quality Audit

### Reviewed test and QA artifacts

- All ten new test files and both corpora.
- The phase-gate, final, sync-check, coverage-comparison, and net-size artifacts.
- The reviewer's Pester run at the head: 65 files, 2311 tests, 0 failures.

### Quality assessment prompts

- **Determinism:** no clock, random value, network, or process.
- **Isolation:** one condition per row.
- **Speed:** pure functions and text matching.
- **Diagnostics:** case IDs match the requirement inventory.
- **Gap:** `RSR-*` rows do not read the shipped agent-memory notes, so the suite did not report F1.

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

The implementation matches the specification in code, tests, and generated text. One shipped instruction file still states the replaced rule and must be corrected before the pull request. The Minor and Info rows do not block.
