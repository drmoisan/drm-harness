# Feature Audit: UX skills and agents (#1328)

**Audit Date:** 2027-01-02 (UTC)
**Feature Folder:** `.dev/active/1328-ux-skills-and-agents`
**Base Branch:** `epic/ux-gated-workflow-integration`
**Head Branch:** `feature/ux-skills-and-agents-1328`
**Work Mode:** `full-feature`
**Audit Type:** Acceptance review (first review)

---

## Scope and Baseline

- **Base branch:** `epic/ux-gated-workflow-integration`
- **Head branch/commit:** `feature/ux-skills-and-agents-1328` (commit `93046839de58e1340dbcc6d9c4ee3b7fbef8380c`)
- **Merge base:** `128a6b99208422720a4fca8f44d0ac510fab9cb9`
- **Evidence sources:**
  - Primary: `artifacts/pr_context.summary.txt` (generated 2027-01-02 08:26 UTC for this head)
  - Secondary baseline diff: `artifacts/pr_context.appendix.txt` and `git diff` against the merge base
  - Feature evidence: `.dev/active/1328-ux-skills-and-agents/evidence/`, including `qa-gates/final-qc.*.2027-01-02T08-21.md`, `qa-gates/coverage-comparison.2027-01-02T08-21.md`, and `qa-gates/local-final-qc.2027-01-02T08-23.md`
  - Additional evidence: `artifacts/pester/pester-junit.xml` and the coverage reports of the final runs, and the probes in Appendix B of `policy-audit.2027-01-02T08-31.md`
- **Requirements source:** `spec.md` (39 criteria) and `user-story.md` (19 criteria)
- **Work mode resolution note:** `issue.md` carries the explicit marker `- Work Mode: full-feature`.
- **Scope note:** the audit covers the full branch diff. This fast-mode epic child has no pull request and no child CI run, so criteria that require integration CI stay open and are recorded as pending.

---

## Acceptance Criteria Inventory

**Authoritative AC source files for this run:**
- `.dev/active/1328-ux-skills-and-agents/spec.md` — 39 criteria
- `.dev/active/1328-ux-skills-and-agents/user-story.md` — 19 criteria

AC-01 to AC-39 and US-1 to US-19 name the checkbox lines of the two `## Acceptance Criteria` sections in file order. The source files hold the full text. This review changed no criterion text. The checkbox lines under `## Definition of Done` and `## Seeded Test Conditions (from potential)` are not acceptance criteria.

| Group | Identifiers | Subject |
|---|---|---|
| Coordinator and brief | AC-01 to AC-09 | Operations, frontmatter, gate order, presentation, approval recording, non-consent list, handoff, brief sections, resolved citations |
| UX-03, UX-04, UX-10, UX-15 | AC-10 to AC-15 | Alternatives, candidates, readiness, shared foundation, review sections, state coverage |
| Agents and routing | AC-16 to AC-22 | Agent files, tool lists, Codex variants, family lists, deployment and model results |
| Write-scope hook | AC-23 to AC-29 | Rules U0 to U6, coverage, registration, disclosures |
| Generation and distribution | AC-30 to AC-34 | Generator, matrix, manifests, contract tests, scope note |
| Phase 0 and CI | AC-35 to AC-39 | Contract record, local final QC, three integration-CI criteria |

---

## Acceptance Criteria Evaluation

`C` is `ux-skills-and-agents-contract.Tests.ps1` (385 tests, 0 failures), and `H` is `enforce-ux-agent-write-scope.Tests.ps1` (86 tests, 0 failures), both in the JUnit file of the final run.

### spec.md

| Criterion | Status | Evidence | Notes |
|---|---|---|---|
| AC-01 operations | PASS | `C`, four copies; skill text read | |
| AC-02 frontmatter | PASS | `C`; Claude copy read | |
| AC-03 gate order | PASS | `C`; skill text read | |
| AC-04 gate presentation | PASS | `C`; skill text read | |
| AC-05 approval recording | PASS | `C`; procedure run of this review: four gates recorded and valid | |
| AC-06 non-consent list | PASS | `C`; skill text read | |
| AC-07 handoff request | PASS | `C`; skill text read | |
| AC-08 brief sections and ten areas | PASS | `C`; skill text read | |
| AC-09 cited paths resolve | PASS | `C` | |
| AC-10 UX-03 | PASS | `C`; the capture command matches the parameters of the script | |
| AC-11 UX-04 | PASS | `C` | |
| AC-12 UX-10 | PASS | `C`; `Test-UxGateReadiness` read and executed | |
| AC-13 UX-15 | PASS | `C` | |
| AC-14 review sections | PASS | `C` | |
| AC-15 state coverage | PASS | `C` | |
| AC-16 agents and preloads | PASS | `C`; frontmatter read | |
| AC-17 tool lists | PASS | `C`; frontmatter read | |
| AC-18 Codex files and variants | PASS | 18 files in the diff; variant check exit 0 in `final-qc.static.python` | |
| AC-19 family lists | PASS | Diff of every authority; the copies have equal hashes | |
| AC-20 deployment results | PASS | Extended pytest, Pester, and Jest tests; the Jest suites were run again in this review | |
| AC-21 model results | PASS | Extended pytest and Pester tests | |
| AC-22 model routing citations | PASS | `C` | |
| AC-23 U0 | PASS | `H` | |
| AC-24 U1 and U2 | PASS | `H`; probes | |
| AC-25 U3 and U4 | PASS | `H`; probes | U4 covers a path that the command text contains. Other literal spellings are finding F1 of the code review, outside the criterion |
| AC-26 reasons and U6 | PASS | `H` | |
| AC-27 hook coverage and leak scan | PASS | 84 of 84 lines in the coverage file; leak scan 0 failures | |
| AC-28 registration | PASS | Diff; matrix comparison shows no changed entry; `mcp-tool-name-matchers.Tests.ps1` 47 tests, 0 failures | |
| AC-29 disclosures | PASS | `C`; skill text read | |
| AC-30 generation check | PASS | `final-qc.static.powershell`; repository gate 0 failures | |
| AC-31 parity matrix | PASS | 30 entries added in ordinal order; repository gate 0 failures | |
| AC-32 push-down tests | PASS | Full pytest and Jest runs, 0 failures; manifests read | |
| AC-33 scratch and consumer-name tests | PASS | Full pytest run, 0 failures | |
| AC-34 scope note | PASS | `spec.md` `## Scope Note for Wave 3`; 77 files are added outside the feature folder | |
| AC-35 Phase 0 record | PASS | `other/upstream-contracts.2027-01-02T06-54.md`; names confirmed in the modules | |
| AC-36 local final QC | PASS | `qa-gates/local-final-qc.2027-01-02T08-23.md` and the reports it names | |
| AC-37 Linux hook suites | UNVERIFIED | Pending integration CI | |
| AC-38 extension tests on two systems | UNVERIFIED | Pending integration CI | |
| AC-39 `CI Required Gate` | UNVERIFIED | Pending integration CI | |

### user-story.md

| Criterion | Status | Evidence | Notes |
|---|---|---|---|
| US-1, US-2 (operations, main session) | PASS | As AC-01 and AC-02 | |
| US-3 (brief) | PASS | As AC-08 | |
| US-4, US-5 (gate order, presentation) | PASS | As AC-03 and AC-04 | |
| US-6 (receipt-bound approval, non-consent list) | PASS | As AC-05 and AC-06 | |
| US-7 to US-10 (UX-03, UX-04, UX-10, UX-15) | PASS | As AC-10 to AC-13 | |
| US-11 to US-13 (agents, routing, reviewer tools) | PASS | As AC-16 to AC-21 | |
| US-14 (hook) | PASS | As AC-23 to AC-27 | |
| US-15 (disclosures) | PASS | As AC-29 | |
| US-16 (generation, matrix, push-down) | PASS | As AC-30 to AC-32 | |
| US-17 (Phase 0 record) | PASS | As AC-35 | |
| US-18 (Linux hook-suite job) | UNVERIFIED | Pending integration CI | |
| US-19 (`CI Required Gate`) | UNVERIFIED | Pending integration CI | |

---

## Summary

| Source | Total | PASS | PARTIAL | FAIL | UNVERIFIED |
|---|---|---|---|---|---|
| `spec.md` | 39 | 36 | 0 | 0 | 3 |
| `user-story.md` | 19 | 17 | 0 | 0 | 2 |

- No criterion failed. The five open criteria depend on integration CI and cannot be verified before the merge into the integration branch.
- Five non-blocking observations are in `code-review.2027-01-02T08-31.md`.
- No live session of the owner was used, and no check that needs one is reported as met.
- The commit step of the durable records (D13) remains an open epic decision.
- Recommendation: ready for the merge into the integration branch.

---

## Acceptance Criteria Check-off

- No criterion was newly checked off by this review. Every criterion evaluated as PASS was already checked, and this review confirms those check-offs.
- AC-37, AC-38, AC-39, US-18, and US-19 stay unchecked as pending integration CI.

### Acceptance Criteria Status

- Source: `.dev/active/1328-ux-skills-and-agents/spec.md`, `.dev/active/1328-ux-skills-and-agents/user-story.md`
- Total AC items: 58 (39 and 19)
- Checked off (delivered): 53 (36 and 17)
- Remaining (unchecked): 5 (3 and 2)
- Items remaining: AC-37 (`poshqc / PowerShell hook suites (Linux)`), AC-38 (`drm-harness-extension-tests`), AC-39 (`CI Required Gate`), US-18 (Linux hook-suite job), US-19 (`CI Required Gate`); all pending integration CI
