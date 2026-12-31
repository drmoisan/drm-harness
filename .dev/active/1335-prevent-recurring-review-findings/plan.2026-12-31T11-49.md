# prevent-recurring-review-findings - Plan

- **Issue:** #1335
- **Parent (optional):** none
- **Owner:** drmoisan
- **Last Updated:** 2026-12-31T11-49
- **Status:** Ready for preflight
- **Version:** 1.0
- **Work Mode:** full-feature
- **Runtime tiers:** pester=CURRENT, pytest=CURRENT

## Required References

- Requirements: `spec.md` (governs) and `user-story.md` in this folder. Context: `research/2026-12-31-recurring-review-findings-research.md`.
- Policies: `.claude/rules/general-code-change.md`, `.claude/rules/general-unit-test.md`, `.claude/rules/powershell.md`, `.claude/rules/python.md`.
- Tool routes, launchers, command-text restrictions, and the batch budget: the `execution-environment` skill.
- Task checks, phase gates, and the final QA loop: `## Test Cadence (Mandatory)` in the `atomic-plan-contract` skill.

`<FEATURE>` is `.dev/active/1335-prevent-recurring-review-findings`. `SCRATCH` resolves to `<session scratchpad>/issue-1335/`. Evidence files carry the clock-read write time in place of `<timestamp>`, and a consumer selects the lexicographically greatest match. No artifact records a host path.

## Design Decisions

These settle points that `spec.md` leaves open. The test inventory pins each one.

- **D1, reading.** `Read-ReviewFindingSource` is the only function that accesses the disk. It has two parameter sets: `-Root` returns objects with `RelativePath` (forward slashes, relative to the root) and `Text` for each `remediation-inputs*.md`; `-Path` returns the text of one label or exclusion file.
- **D2, exit codes.** The entry script catches an error, writes its message to the error stream, and runs `exit 1`; success runs `exit 0`. Tests call the script in process and read `$LASTEXITCODE`, so no test starts a process.
- **D3, modes.** The presence of `-SampleSeed`, including seed 0, selects sample mode. `-LabelPath` is read only in report mode. `-SampleSize` and `-ExcludePath` are used only in sample mode. A sample size below 1 is an error.
- **D4, fields.** A field line is an optional list marker and optional bold marks, then a label and a colon. `Severity`, `Blocking`, `Remediability`, `Remediability-Evidence`, `Finding-Scope`, `File`, `Files`, and `Location` lines are fields and are not part of the description. The description is every other line of the block after its title. A field line never starts an item, whatever its value holds. For that rule only, a bold list item is also a field line when its bold text is a label (it ends with a colon or a colon follows it) that holds neither an identifier nor a severity word, such as `Expected behavior`, `Expected behavior after fix`, or `Acceptance criteria`; these lines stay in the description.
- **D5, sections.** The identifier is tested first, and a severity is not part of this test. A heading of level 2 to 5 that carries an identifier is one finding and never a section, and its own bullets and table rows are not split; this also holds when it is negated or nested in a section. A heading without an identifier that names blocking findings, required fixes, or a fix list, and is not negated, is a section at any depth, so "Required fixes (Blocking)" is a section and not a finding. The section ends at the next heading of the same or a higher level. Any other nested heading that passes the finding test is one item of the section. Nothing is split below an item heading or below its subheadings, unless a subheading is itself a section. A nested negated heading without an identifier, and everything below it, is outside the section. List items and table rows are split everywhere else in the section.
- **D6, titles.** A title is the heading text, the first line of a list item without its markers, or the cells of a table row joined by one space. The identifier is the first whole token in the title that matches the identifier form of `spec.md`, case-sensitive and with no letter, digit, or hyphen directly before or after it, so `PA-B1` and `FA-B1` differ and a timestamp such as `2026-12-31T11-49` holds none.
- **D7, severity.** The first of these that applies decides: (1) a negated form, which is not blocking; (2) the first severity word in the `Severity:` field; (3) a severity word in the title that is parenthesized, bracketed, or delimited, or a table cell that holds only a severity word. A word is delimited when a spaced dash, a slash, a `Severity:` label, or bold marks come directly before it and a dash, colon, comma, period, slash, bold mark, or the end of the title comes directly after it; (4) the words "blocking finding" in a heading that carries an identifier, which state Blocking; (5) a capitalized `BLOCKING` tag; (6) no stated severity, which is blocking for an item in a section and not blocking elsewhere. A stated Medium, Minor, Low, or Info is not blocking, inside a section as well as outside. Negation is read only from the title, the `Severity:` and `Blocking:` fields, and table cells, so "non-blocking" in descriptive prose does not change the result.
- **D8, earliest occurrence.** Occurrences are ordered by date, with `undated` last, then by relative path (ordinal), then by position. All source paths of a merged finding are kept for the exclusion rule.
- **D9, labels.** The label file has no header row. Path and title select a finding after repeated whitespace in the title is collapsed. A finding whose path and title are shared with another finding is not eligible for the sample. A row without three columns, a row that selects no single finding, and a label that is not a cause, `unclassified`, or `not_a_finding` are errors.
- **D10, short paths.** A relative path with one segment uses that segment as its feature.

### Causes

This table defines each cause for the rules and for hand labelling. The patterns start from `issue-1335-classify.py` in `SCRATCH`, corrected by R1 to R7; its `gist` line selection and its `docs_only` rule are not carried over. The order is the test order.

| Cause | Meaning, and words the rule must match |
|---|---|
| `ci_pending` | The only open point is a CI result: "awaiting CI", "pending CI", "CI-dependent", or disposition wait |
| `merge_conflict` | Conflict with, or being behind, the base branch: "merge conflict", "behind main" |
| `dependency_advisory` | A package advisory: "npm audit", "advisory", "GHSA" |
| `coverage` | `evidence`: report absent, stale, or from a selection run. `threshold`: a figure below a floor or a regression |
| `registry_manifest` | An entry missing from a manifest, registry, or ledger: "quality-tiers", "pack manifest", `QT008`, "has no entry" |
| `mirror_parity` | Copies or runtimes that diverge. A divergence word such as "differs", "diverges", or "out of sync" is required |
| `file_size` | A file-size tier or limit: "file size", "800-line limit" |
| `static_analysis` | Formatter, linter, analyzer, or type checker result: "Pyright", "PSScriptAnalyzer", "Ruff" |
| `test_strength` | A missing, weak, or non-isolated test: "cannot fail", "untested", "missing test" |
| `document_text` | Wrong, stale, or contradictory prose: "contradicts", "stale wording" |
| `ac_evidence_record` | An unchecked criterion or a missing evidence record: "criterion unchecked", "missing evidence" |

## Rule and Test Inventory

Every case is required. A case name begins with its identifier, and a table-driven test has one row per value listed. `RF` cases are in `tests/scripts/dev-tools/ReviewFinding.Tests.ps1`, `RE` cases in `tests/scripts/dev-tools/Get-ReviewFindingReport.Tests.ps1`, and `test_` names in the pytest files that the tasks name.

| Case | Rule and rows | Task |
|---|---|---|
| RF-READ-ROOT | The root set requests `remediation-inputs*.md` recursively and returns root-relative forward-slash paths for an absolute root, a relative root, and a nested file | P1-T1 |
| RF-READ-ERRORS | A missing root throws; a failed file read throws and names the relative path | P1-T1 |
| RF-READ-TEXT | The path set returns the file text; a missing file throws | P1-T1 |
| RF-DATE | File name date; first of two file name dates; text date when the name has none; a folder date is not used; `undated`; an impossible date is skipped | P1-T1 |
| RF-FEATURE | Second segment under `active`, `archive`, `completed`, `potential`; nested file; one-segment path (D10) | P1-T1 |
| RF-SPLIT-LEVEL | Levels 2, 3, 4, and 5 start a block; levels 1 and 6 do not; a block ends at the next heading | P1-T1 |
| RF-SPLIT-FENCE | A heading, a bold list item, and a table row inside a backtick or tilde fence start nothing | P1-T1 |
| RF-SECTION-ITEMS | For each of the three section names: bold list items and table rows that pass the finding test become items, those with neither an identifier nor a severity do not, the heading is not a finding, a plain list item starts nothing | P1-T1 |
| RF-SECTION-SCOPE | Ends at the same level and at a higher level; a nested finding heading, with an identifier or with only a severity, is one item; a "Non-blocking findings" heading is not a section, and nested in a section its bold items yield no finding (D5) | P1-T1 |
| RF-SECTION-SCOPE, identifier headings | "Blocking finding CR-4: ..." with no bold items gives one blocking finding; followed by bold field bullets, by bold bullets that hold identifiers, or by a table with identifiers, it still gives exactly one, both alone and nested in a section; the same bold bullets below its plain subheading start nothing; "Non-blocking finding CR-4: ..." is one finding that is not blocking, alone and nested; "Required fixes (Blocking)" and a section heading with a timestamp stay sections and are not findings; a section nested below an identifier heading still splits (D5, D6) | P1-T1 |
| RF-FINDING-TEST (R6) | One and four capital letters, with and without hyphen, accepted; five letters, lowercase, digits only, and a timestamp rejected; severity without identifier accepted; neither rejected | P1-T1 |
| RF-FINDING-TEST, field lines | Inside a section, each starts no item: `- **Severity:** Blocking`; a bold bullet for each D4 field label, and for `Expected behavior:`, `Expected behavior after fix:`, and `Acceptance criteria:`, whose value holds an identifier; the colon inside and outside the bold marks. `- **CR-1:** ...` and `- **Missing test: CR-3**` each start one. An `Expected behavior after fix:` line stays in the description of the item before it (D4) | P1-T1 |
| RF-BLOCKING | Blocking, Blocker, Critical, High, Major; `BLOCKING` tag; a section item without severity, as list item, table row, and nested identifier heading; field, title, and table-cell forms; outside a section, the delimited titles "R-01 — Blocking — x", "F1 — Major: x", "R8 — Major, x", "R1 — Blocking. x", "FR-614-001 — P0 / Blocker — x", "F-1 — Severity: Blocking — x", "RF-1 x — Blocking", and "R-1 — x. **Blocking.**"; a `Severity: Blocking` field below a "(Minor)" title (D7) | P1-T1 |
| RF-NOT-BLOCKING | Medium, Minor, Low, and Info, each outside and inside a section; an identifier with no severity outside a section; "F1 — Minor: x"; an undelimited severity word outside a section, as in "F1 — High load drops x"; "non-blocking" title; "(Non-blocking, Major)" title; `Severity: Non-blocking`; `Blocking: none`; a negated item inside a section; "Blocking finding CR-4 (Minor)"; a `Severity: Minor` field below "Blocking finding CR-4" and beside a `BLOCKING` tag; "non-blocking" in prose leaves a Blocking finding blocking (D7) | P1-T1 |
| RF-PASS | `PASS` yields none; `REMEDIATION_REQUIRED`, `AWAITING_CI`, and no verdict are parsed; a fenced verdict is ignored | P1-T1 |
| RF-MALFORMED | Empty text, text without headings, an unclosed fence, a broken table row, and an older-format file raise nothing; a file that yields nothing is counted | P1-T1 |
| RF-R1 | `awaiting_ci` gives wait and `ci_pending` for a title that matches another cause; `autonomous`, `external_dependency`, `policy_hold`, `human_decision_required` give rework; missing and empty give not stated; the wait value is not found in prose | P1-T2 |
| RF-R2 | "bundle copies" without a divergence word is not `mirror_parity`, and with one it is; a phrase for each of the eleven causes in a `File`, `Files`, or `Location` line matches nothing | P1-T2 |
| RF-R3 | An absent report and a selection run give `evidence`, also when a percentage is present; a figure below the floor gives `threshold`; "coverage" in a test name gives neither | P1-T2 |
| RF-R4 | `QT008` and `has no entry` each give `registry_manifest` | P1-T2 |
| RF-R5 | A `SKILL.md` or `spec.md` path in a location line does not give `document_text` | P1-T2 |
| RF-CAUSE | One row per cause and one for `unclassified` | P1-T2 |
| RF-ORDER | One row per adjacent cause pair: text matching both gives the earlier; a title match for a later cause wins over a description match for an earlier one; the description is used when the title matches nothing | P1-T2 |
| RF-R7-FILE | The same identifier twice in one file, with different titles, is one finding; `PA-B1` and `FA-B1`, `FR-614-001` and `FR-614-003`, `R1-1` and `R1-2`, and `PA-1` and `PA-1R` in one file stay separate | P1-T3 |
| RF-R7-ACROSS | The same identifier and title in two files of one feature is one finding; title case and repeated whitespace ignored; a different title, a different feature, and a different identifier each stay separate | P1-T3 |
| RF-R7-NOID | Findings without an identifier merge by title and stay separate by title | P1-T3 |
| RF-R7-GENERIC | "Finding R1 (code review F1)", "R1", and "Finding R1" are generic; equal first description lines merge, different ones stay separate, and differing field lines before the description do not separate them | P1-T3 |
| RF-R7-EARLIEST | The earliest occurrence supplies date, cause, and disposition, also when its path sorts later; `undated` sorts last; equal dates use path order (D8) | P1-T3 |
| RF-STABLE | The same input in reversed file order gives an identical report and an identical sample; ordinal order is used for paths that differ in case; findings keep file position | P1-T3, P1-T4 |
| RF-SAMPLE | The same seed gives the same sample and another seed a different one; source path, title, and text are shown; no cause name, disposition, or period is added by the tool | P1-T4 |
| RF-SAMPLE-SIZE | A size equal to the eligible count passes; one more is an error; zero is an error | P1-T4 |
| RF-EXCLUDE | A finding is not eligible when its first occurrence, or only a later one, is in a listed file; blank rows are ignored; duplicate path and title are not eligible (D9) | P1-T4 |
| RF-LABELS | Counts by classifier, by hand, and agreed; `not_a_finding` counts as a disagreement; each D9 error; whitespace in the title is collapsed | P1-T4 |
| RF-REPORT-PERIOD | 2026-09-30, 2026-10-01, 2026-11-19, 2026-11-20, and `undated` fall in the stated periods, and all four periods are printed in order | P1-T4 |
| RF-REPORT-COUNTS | Distinct features come before distinct findings; two findings of one feature count one feature; wait, rework, and not stated are separate; every cause is printed, also at zero, in the fixed order and then `unclassified`; coverage sub-types are printed | P1-T4 |
| RF-REPORT-FILES | Files read, files with no parsed finding (including a PASS file), and unclassified findings | P1-T4 |
| RF-REPORT-AGREEMENT | Agreement is in the same row as the cause count; "not sampled" is printed without labels and for a cause absent from the sample | P1-T4 |
| RF-REPORT-LIMITS | Method and limits state the reworded-title limit, the later-files limit, that there is no pass threshold, and that the hand-grouped figures in `spec.md` are separate from these totals | P1-T4 |
| RE-DEFAULT-ROOT | The resolved root is passed to the read function for `.dev` and `docs/features`; a failed resolution gives exit 1; an explicit `-Root` does not call the resolver | P1-T5 |
| RE-REPORT, RE-SAMPLE | Report mode prints the report and exits 0; sample mode prints the sample and exits 0; seed 0 selects sample mode; `-LabelPath` with a seed is not read | P1-T5 |
| RE-DEFAULT-SIZE | With 41 eligible findings and no size, 40 are printed; an explicit size is used | P1-T5 |
| RE-EXCLUDE, RE-LABEL | The file text reaches the sample and the report respectively | P1-T5 |
| RE-EMPTY | No matching file prints a report with zero counts and exits 0 | P1-T5 |
| RE-ERRORS | Exit 1 with a message and no standard output for a missing root, an unreadable file, an unreadable label file, an unreadable exclusion file, a label row that matches nothing, and an oversized sample | P1-T5 |
| RE-SURFACE | The parameters are exactly `Root`, `LabelPath`, `SampleSeed`, `SampleSize`, and `ExcludePath`; the script defines no function; the module calls disk commands only inside `Read-ReviewFindingSource` | P1-T5 |

## Implementation Plan (Atomic Tasks)

### Phase 0 — Baseline Capture

- [x] [P0-T1] Capture the static baselines: PowerShell format and analyzer results, and Python Black, Ruff, and Pyright results, across the repository, into `<FEATURE>/evidence/baseline/`.
  - Acceptance: `<FEATURE>/evidence/baseline/static-powershell.<timestamp>.md` and `<FEATURE>/evidence/baseline/static-python.<timestamp>.md` record each command, exit code, and finding count.
- [x] [P0-T2] Run the full Pester suite once with coverage as the `Phase 0 baseline`, reading `artifacts/pester/pester-junit.xml` and `artifacts/pester/powershell-coverage.xml`.
  - Acceptance: `<FEATURE>/evidence/baseline/pester.<timestamp>.md` records pass and fail counts and repo-wide line coverage. The two new PowerShell files have no pre-change figure.
- [x] [P0-T3] Run the full pytest suite once with coverage and a terminal report as the `Phase 0 baseline`, into `<FEATURE>/evidence/baseline/`.
  - Acceptance: `<FEATURE>/evidence/baseline/pytest.<timestamp>.md` records pass and fail counts and repo-wide line and branch coverage. No Python production file is in scope.

### Phase 1 — Classifier

No task in this phase runs the classifier on live finding files. Tests use inline text and mocks, create no files, and read no live finding file.

- [x] [P1-T1] Create `scripts/dev-tools/ReviewFinding.psm1` with `Read-ReviewFindingSource` and the parsing functions (date, feature, block splitting, finding test, blocking test, PASS files) per `### Parsing` of `spec.md` and D1, D4 to D7, and D10. Create `tests/scripts/dev-tools/ReviewFinding.Tests.ps1`.
  - Acceptance: every case the inventory assigns to P1-T1 exists and passes. The read cases mock the disk commands inside the module.
- [x] [P1-T2] Add classification and disposition to `scripts/dev-tools/ReviewFinding.psm1`: the ordered cause table under `### Causes`, the title and then the description, coverage sub-types, and corrections R1 to R5.
  - Acceptance: every case the inventory assigns to P1-T2 exists in `tests/scripts/dev-tools/ReviewFinding.Tests.ps1` and passes.
- [ ] [P1-T3] Add carried-finding merging (R7) and ordering to `scripts/dev-tools/ReviewFinding.psm1` per **Carried findings** and **Ordering** in `spec.md` and D8.
  - Acceptance: every case the inventory assigns to P1-T3 exists in `tests/scripts/dev-tools/ReviewFinding.Tests.ps1` and passes; the reversed-order case asserts on the merged findings here.
- [ ] [P1-T4] Add the blind sample, label agreement, and Markdown report functions to `scripts/dev-tools/ReviewFinding.psm1` per `### Report` and `### Sampling check` of `spec.md`, D3, and D9. The sample shuffle uses a seeded generator over findings in the order of D8.
  - Acceptance: every case the inventory assigns to P1-T4 exists in `tests/scripts/dev-tools/ReviewFinding.Tests.ps1` and passes; the reversed-order case also asserts on the report and sample text.
- [ ] [P1-T5] Create the entry script `scripts/dev-tools/Get-ReviewFindingReport.ps1` with the five parameters of `### Surface` in `spec.md`, following `scripts/dev-tools/Get-StageTimingReport.ps1` for the default root, and D2 and D3. Create `tests/scripts/dev-tools/Get-ReviewFindingReport.Tests.ps1`, mocking `Resolve-DevelopmentDocsRoot` and `Read-ReviewFindingSource`.
  - Acceptance: every `RE` case exists and passes, and each exit code is asserted through `$LASTEXITCODE`.
- [ ] [P1-T6] [phase-gate] Run the phase gate over the union of the Phase 1 test selections, which includes both new test files under `tests/scripts/dev-tools/`.
  - Acceptance: one clean pass recorded in `<FEATURE>/evidence/qa-gates/phase-gate.P1.<timestamp>.md`. Both new production files are below the 700-line advisory tier.

### Phase 2 — Holdout, Report, and Preventions

P2-T1 to P2-T3 run in order. Until P2-T2 is complete, no command prints a classifier label or count for a live finding.

- [ ] [P2-T1] Draw the blind holdout after P1-T6 has passed. Derive the exclusion list from the path in each `## S<n>` heading of `issue-1335-sample-blind.md` in `SCRATCH`, record the SHA-256 of `scripts/dev-tools/ReviewFinding.psm1`, and then run the entry script with `-SampleSeed 13350 -SampleSize 40` and `-ExcludePath`.
  - Acceptance: `<FEATURE>/evidence/other/` holds `review-finding-exclusions.<timestamp>.txt` (sorted unique paths of all 60 headings, each present below `.dev`), `review-finding-sample.<timestamp>.md` (40 findings, none with a source path in the exclusion list, no classifier label), and `review-finding-draw.<timestamp>.md` (seed, size, exclusion file name, module hash, command, exit code 0). A listed file that has moved is listed under its current path, and the draw record states it.
- [ ] [P2-T2] Label the 40 findings by hand from the blind sample under `<FEATURE>/evidence/other/` alone, using the meanings under `### Causes`, `unclassified`, or `not_a_finding`.
  - Acceptance: `<FEATURE>/evidence/other/review-finding-labels.<timestamp>.tsv` has 40 rows of source path, title, and label. `<FEATURE>/evidence/other/review-finding-labelling.<timestamp>.md` records the draw file used, the labelling start and end times, and that no classifier label was read. Labels are not changed after this task.
- [ ] [P2-T3] Generate `<FEATURE>/review-finding-report.md` from the standard output of `scripts/dev-tools/Get-ReviewFindingReport.ps1` with `-LabelPath` and no hand edit.
  - Acceptance: the report contains every item listed under `### Report` of `spec.md`, and its agreement figures cover 40 labelled findings. `<FEATURE>/evidence/other/review-finding-report-inputs.<timestamp>.txt` lists each input path with its SHA-256. `<FEATURE>/evidence/other/review-finding-generation.<timestamp>.md` records the module hash, which equals the draw hash, the label file, the report hash, and a second run with identical bytes.
  - Redraw rule: if `ReviewFinding.psm1` changes after P2-T1 for any reason, repeat P2-T1 to P2-T3 with the seed increased by 1 and the source paths of the superseded sample added to the exclusion list. Superseded evidence is kept.
- [ ] [P2-T4] Add prevention P1. Extend step 2 of `## Pre-Feature-Review Commit` in `.claude/skills/orchestrate/SKILL.md` and step 1 of `## Pre-Review Commit` in `.agents/skills/orchestrate/SKILL.md` with the command, the reason for the order, the main-checkout form, and the four-row condition table of `spec.md`, directly after `git add -A`; add and renumber no step. Copy each file to its bundle copy. Add the tests below to `tests/scripts/dev_tools/test_check_quality_tiers.py` and `tests/scripts/dev_tools/test_single_pass_preflight_contracts.py`.
  - `test_recorded_agent_memory_folder_without_entry_fails_with_qt008`: a tracked file below `.claude/lib/agent-memory` and no entry gives exit 1 and one `QT008` row that names the folder.
  - `test_recorded_agent_memory_folder_with_entry_passes`: the same tracked files with the entry give exit 0.
  - `test_staging_step_runs_tier_check`: in all four copies, the staging step alone holds `git add -A` followed by the full command, Poetry, and the absolute `--repo-root` form for a missing `yaml`.
  - `test_staging_step_states_tier_check_conditions`: parametrized over the four copies and the four table rows (skip when `quality-tiers.yml` or the script is absent; continue on exit 0; correct, stage, and run again on QT002 to QT008; state QT009, an import failure, or any other failure in the final report and continue).
  - `test_staging_step_numbering_unchanged`: the following step still delegates to the commit-message agent (Claude) or runs `collect_commit_context` (Codex), and the step count is 5.
  - Acceptance: the five tests pass; existing tests in both files pass unedited. Regression selection: `agent-memory-skill-contract.Tests.ps1`, `concurrent-review-skill-contract.Tests.ps1`, `ProcessReductionChain.Ledger.Tests.ps1`, both `test_push_down_*_resource_contracts.py` files, and every other test file that names an edited path.
- [ ] [P2-T5] Add preventions P2 and P3 and the text offset. Insert `## Final-Phase Self-Review Rows (Mandatory)` with the two rows, in the wording of `spec.md`, directly before `## Planner Adversarial Self-Review (Mandatory)` in `.claude/skills/atomic-plan-contract/SKILL.md` and directly before `## Preflight Validation (Planner ↔ Executor)` in `.agents/skills/atomic-plan-contract/SKILL.md`. Delete the `Output Summary:` paragraph under `## Non-Overridable Evidence Path Clause` in both. Copy each file to its bundle copy. Add the tests below to `tests/scripts/dev_tools/test_single_pass_preflight_contracts.py`.
  - `test_self_review_rows_section_placement`: in all four copies the section directly follows `## Expect-Fail Test Tasks` and directly precedes the heading stated for that runtime.
  - `test_superseded_statement_row`: parametrized over the four copies; the row states the four triggers, both searches, reading the rest of a changed procedure document, the three dispositions with a reason for out of scope, the FAIL rule, and the N/A rule.
  - `test_multi_runtime_edge_value_row`: parametrized over the four copies; the row states two or more of the three runtimes, each of the five values, the reason for an omitted value, the FAIL rule, and the N/A rule.
  - `test_output_summary_paragraph_appears_once`: in all four copies the paragraph occurs once, under `## Phase 0 Requirements`, and the three lines that preceded the deleted paragraph remain in their section.
  - Acceptance: the four tests pass and existing tests pass unedited. `ProcessReductionChain.Ledger.Tests.ps1` passes with no ledger file changed. Regression selection also includes `test_scratch_location_contracts.py`, `validate-planner-output.PreMortem.Tests.ps1`, `planning-contract-wording.Tests.ps1`, `parallel-gate-wording.Tests.ps1`, `test-cadence-wording.Tests.ps1`, `runtime-tier-wording.Tests.ps1`, `less-evidence-contract.Tests.ps1`, `push-down-privacy-wording.Tests.ps1`, `HarnessGeneration.RepoGate.Tests.ps1`, both bundle resource contract files, and every other test file that names an edited path.
  - Byte evidence (AC-9, AC-10): `<FEATURE>/evidence/other/skill-byte-change.<timestamp>.md` compares the four edited skill files of P2-T4 and P2-T5 with the merge base of `origin/main` and `HEAD`. It lists bytes before, bytes after, and the signed difference for each file and the total, and calls any net increase an increase. It also records that each file is byte-identical to its bundle copy, and that the `Final-phase self-review` bullet in both `atomic-plan-contract` skills equals its merge-base text.
- [ ] [P2-T6] [phase-gate] Run the phase gate over the union of the Phase 2 test selections, which includes `tests/scripts/dev-tools/ProcessReductionChain.Ledger.Tests.ps1`.
  - Acceptance: one clean pass recorded in `<FEATURE>/evidence/qa-gates/phase-gate.P2.<timestamp>.md`, including the ledger chain suite.

### Phase 3 — Final QA

If any step fails or rewrites a file, fix it and restart at P3-T1. A change to `ReviewFinding.psm1` also applies the redraw rule in P2-T3 before the restart.

- [ ] [P3-T1] Run the final static checks: PowerShell format and analyzer, and Python Black, Ruff, and Pyright, into `<FEATURE>/evidence/qa-gates/`.
  - Acceptance: `<FEATURE>/evidence/qa-gates/final-static-powershell.<timestamp>.md` and `<FEATURE>/evidence/qa-gates/final-static-python.<timestamp>.md` record each command, exit code 0, zero files rewritten, and no finding that is absent from the baseline.
- [ ] [P3-T2] Run the full Pester suite once with coverage and compare it with the P0-T2 artifact in `<FEATURE>/evidence/baseline/`.
  - Acceptance: `<FEATURE>/evidence/qa-gates/final-pester.<timestamp>.md` records baseline and post-change figures, no new failing test, no repo-wide drop, and line coverage of at least 85 percent for each of the two new PowerShell files.
- [ ] [P3-T3] Run the full pytest suite once with coverage and a terminal report and compare it with the P0-T3 artifact in `<FEATURE>/evidence/baseline/`.
  - Acceptance: `<FEATURE>/evidence/qa-gates/final-pytest.<timestamp>.md` records baseline and post-change line and branch figures, no new failing test, and no repo-wide drop.
- [ ] [P3-T4] Verify the acceptance criteria on the staged tree. Stage the changed and new paths with `git add`, run the tier check of P2-T4 on this worktree, list the changed paths from the merge base of `origin/main` and `HEAD` together with `git status --porcelain`, and regenerate the report into `SCRATCH`.
  - Acceptance: `<FEATURE>/evidence/qa-gates/acceptance-criteria-checkoff.<timestamp>.md` has one row per criterion of `spec.md` and `user-story.md` with its evidence file, and records all of the following. The tier check exits 0. No path outside `<FEATURE>` contains `feature-review` or `templates/policy_audit` (AC-11). No new folder exists under `.claude/lib`. The module hash equals the draw hash, and the regenerated report equals the committed one.
  - AC-4 rule: the committed report equals the classifier output for the input list recorded at generation. If a merge or a review adds an input file after that, the comparison uses the recorded list, and the report is not regenerated for that reason alone.
  - The passing criteria are checked in `spec.md` and `user-story.md`. AC-13 is recorded as pending CI, stays unchecked, and is not an executor task.
- [ ] [P3-T5] Complete the final self-review in `<FEATURE>/evidence/qa-gates/` per **Final-phase self-review** in the `atomic-plan-contract` skill, using the selectors `template`, `code-review-template`, and `feature-audit-template`, and apply the new rows P2 and P3 to this branch as a trial.
  - Acceptance: `<FEATURE>/evidence/qa-gates/self-review.<timestamp>.md` has one PASS, FAIL, or N/A row per checklist item and no FAIL row. The P2 row lists the searches run, at least for the staging step, `check_quality_tiers`, the final-phase self-review, and the deleted paragraph, with a disposition for each other statement found. The P3 row states N/A with its reason, or lists the corpus rows. A FAIL is fixed and Phase 3 is run again before the file is rewritten.

## Pre-Mortem

- Review checklists: the reviewer could find that a rule in `spec.md` has no failing test. The inventory assigns each rule, default, boundary, and error to a named case, and P3-T5 walks the review templates.
- Coverage: logic in the entry script could leave it below the threshold. The logic is in the module, both files have their own suite, and P3-T2 checks each file.
- Mirror parity: a skill edit could miss its bundle copy or use the wrong Codex insertion point. The contract tests read all four copies, and the P2-T5 byte evidence records identity. The plan alters no fact that the execution-environment brief states, so no brief-update task is needed.
- File size: the module or its test file could grow past the advisory tier. The tests are table-driven, and P1-T6 checks the module. If the module test file approaches 700 lines, its report and sample cases move to `tests/scripts/dev-tools/ReviewFinding.Report.Tests.ps1`. `test_check_quality_tiers.py` and `test_single_pass_preflight_contracts.py` are each below 500 lines before the change.
- Test isolation: tests could read live finding files or leave a module loaded. They use inline text and mocks and remove the module in `AfterAll`. The gates are one `Invoke-PoshQCParallelTest` run and one `pytest -n auto` run, each re-run only after a fix. No TypeScript changes, so the full Jest suite is not applicable; the selections of P2-T4 and P2-T6 run `additive-index-wiring.test.ts` through Jest's normal parallel workers, because it reads the `orchestrate` skill.
- CI-only behavior: Windows path separators could change paths or order. RF-READ-ROOT pins forward slashes and RF-STABLE pins ordinal order. The tier check runs on the staged tree, because an unstaged folder gives a false pass.
- Evidence: the holdout could lose its independence, or later review files could make the report look wrong. The draw, label, and report order is recorded with hashes, the redraw rule covers later changes, and the AC-4 rule fixes the comparison to the recorded inputs.

## Test Plan

- Unit: the `RF` and `RE` Pester cases and the nine named pytest tests.
- Integration: none locally; CI runs those lanes.
- Manual: hand labelling in P2-T2, done by the executor.
- Coverage evidence: `evidence/baseline/pester.*.md` and `evidence/baseline/pytest.*.md` compared with `evidence/qa-gates/final-pester.*.md` and `evidence/qa-gates/final-pytest.*.md`.

## Open Questions / Notes

- The change adds checks and removes one duplicate paragraph, so it needs no process-reduction ledger entry.
- #1332 and #1334 may edit other sections of `atomic-plan-contract`. The change that lands second merges `main` and copies the skill to its bundle again.
