# Code Review: Prevent recurring review findings (Issue #1335)

---

**Review Date:** 2026-12-31
**Reviewer:** feature-review
**Feature Folder:** `.dev/active/1335-prevent-recurring-review-findings`
**Base Branch:** `main`
**Head Branch:** `feature/prevent-recurring-review-findings-1335`
**Review Type:** Initial review

---

## Executive Summary

The reviewer read the full source, test, and skill diff and the execution evidence, reproduced the committed report and the blind sample from the recorded inputs, probed the parser with additional input, and re-ran the changed suites. The implementation matches the specification.

**What changed:**
A PowerShell module parses recorded remediation-inputs files, classifies blocking findings by cause, merges carried findings, and renders a report and a seeded blind sample. Both `orchestrate` skills run the existing tier check directly after staging. Both `atomic-plan-contract` skills gain two self-review rows and lose one duplicate paragraph.

**Top 3 risks:**
1. The report's counts are easy to read as more accurate than they are: agreement is 26 of 40, and 177 of 504 findings are unclassified.
2. A small number of blocking findings in recorded files are not counted, and the report does not say so.
3. The effect of the two self-review rows depends on how an agent applies them, as the specification states.

**PR readiness recommendation:** **Go** — there is no Blocker or Major finding; CI must confirm the full pass.

---

## Findings Table

| Severity | File | Location | Finding | Recommendation | Rationale | Evidence |
|---|---|---|---|---|---|---|
| Minor | `scripts/dev-tools/ReviewFinding.psm1` | `ConvertFrom-ReviewFindingText`; `Format-ReviewFindingReport`, `## Input` and `## Method and limits` | A numbered heading such as `### Finding 1: Three evidence files lack ...` inside `## Blocking Findings` is dropped, because it holds neither an identifier nor a severity. The report does not state this limit, and it puts such files in one figure with PASS files: 172 files without a finding, of which 73 do not carry the verdict PASS. | In a follow-up, accept a nested heading of a blocking section that begins with a number or with `Finding <n>`, or print the two file counts separately and state the limit. | The finding test in `spec.md` requires this result, so the code conforms. The undercount is small: 7 headings in 5 files, against 504 distinct findings. A module change also starts the redraw rule of the plan, so a fix is better made separately. | Reviewer probe over the 521 recorded inputs. Examples: `archive/0930-host-bootstrap-does-not-install-poetry/remediation-inputs.2026-10-16T04-12.md` and `active/2026-11-06-execution-env-test-worktree-filter-1019/remediation-inputs.2026-11-06T17-59.md`. |
| Minor | `.dev/active/1335-prevent-recurring-review-findings/review-finding-report.md` | `## Causes, all periods`; `## Method and limits` | The report says "by hand" and does not state that the labels were set by the executing agent that also wrote the classifier. That fact, and the labelling time of less than one minute for 40 findings, is only in the labelling and self-review evidence. | State the labeller in the pull request description, and add a line to the report's limits when the module next changes. | The owner reads the agreement figure in the report before relying on a count. A labeller who knows the rules tends to raise agreement. The specification does not require an independent person. | `review-finding-labelling.2026-12-31T18-43.md`; the draw and label commits are 44 seconds apart. |
| Info | `.dev/active/1335-prevent-recurring-review-findings/review-finding-report.md` | `## Period: from 2026-11-20` | `unclassified` is the largest group: 177 of 504 findings overall and 24 of 61 in the latest period. Titles such as "Finding R1 (code review F1)" are among them. | Use the report for the causes with high agreement, `ci_pending`, `coverage`, and `registry_manifest`, and read findings for the others. | The three preventions rest on hand-grouped frequencies and not on these totals, so the selection is not affected. | Report tables; reviewer listing of the 24 titles. |
| Info | `.claude/skills/orchestrate/SKILL.md` and `.agents/skills/orchestrate/SKILL.md` | Staging step | The step names the module, its argument, and "through Poetry in module form", not the literal command of `spec.md`. | None required. | A bundle contract test rejects the literal invocation of a script that is not pushed down. The same wording form is already used in the `execution-environment` and `epic-orchestrate` skills, and the text is sufficient to run the command. | `test_every_skill_script_reference_is_bundled`; reviewer search for "in module form". |
| Info | `scripts/dev-tools/ReviewFinding.psm1` | Whole file | The file has 698 logical lines, two below the advisory tier. | Split parsing from reporting when the module next grows. | No tier is reached now, so this is not a file-size Warning. | Logical line count at the head. |

No Blocker or Major findings. No covered file is at or above 700 lines, so there is no file-size Warning.

---

## Implementation Audit

### Python implementation audit

#### What changed well

- The recorded QT008 example and its corrected form use the injected reader and lister, so both run without a repository.
- The contract tests are parametrized over all four skill copies and assert that the check stands in the staging step only.

#### Typing and API notes

- New functions are fully annotated. There is no suppression and no `Any`. `check_quality_tiers.py` is unchanged.

#### Error handling and logging

- Not applicable; no production Python changed.

### PowerShell implementation audit

#### What changed well

- One function reads the disk, and a syntax-tree test enforces it.
- Ordering is ordinal throughout, and output is complete before any of it is written, so an error leaves standard output empty.
- The merge handles an occurrence that links two earlier groups, with a test.

#### API and safety notes

- The script reads files and writes standard output only. It starts no process and evaluates no text.
- Patterns bound their gaps. A finding with a body of 4000 repeated words parsed and classified in 227 ms.

#### Error handling and logging

- Missing roots, unreadable files, invalid label rows, and oversized samples each give a specific message and exit 1.

---

## Test Quality Audit

### Reviewed test and QA artifacts

- `tests/scripts/dev-tools/ReviewFinding.Tests.ps1` and `ReviewFinding.Report.Tests.ps1` — cover each rule of the specification with positive and negative rows.
- `tests/scripts/dev-tools/Get-ReviewFindingReport.Tests.ps1` — asserts exit codes, exact messages, and empty output on errors.
- `tests/scripts/dev_tools/test_check_quality_tiers.py` and `test_single_pass_preflight_contracts.py` — the recorded example and the skill text.
- `evidence/qa-gates/review-rerun.2026-12-31T21-10.md` — Pester 278 tests with 0 failures; pytest 81 passed.

### Quality assessment prompts

- **Determinism:** inline text and a supplied seed.
- **Isolation:** no shared mutable state; the module is removed after each file.
- **Speed:** no process start and no disk write.
- **Diagnostics:** exact-value comparison.

---

## Security / Correctness Checks

| Check | Status | Evidence |
|---|---|---|
| No secrets in code | PASS | Diff inspection. |
| No unsafe subprocess or command construction | PASS | No process is started. |
| Input validation at boundaries | PASS | Label rows, sample size, and paths are checked. |
| Error handling remains explicit | PASS | One catch block, which reports and exits 1. |
| Configuration / path handling is safe | PASS | `-LiteralPath` reads and root-relative output paths. |

---

## Research Log

No external research was required.

---

## Verdict

The change is ready for the normal pull request flow. The two Minor findings are suitable for a follow-up or for the pull request description.
