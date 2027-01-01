# prevent-recurring-review-findings — Spec

- **Issue:** #1335
- **Parent (optional):** none
- **Owner:** drmoisan
- **Last Updated:** 2026-12-31
- **Status:** Draft
- **Version:** 1.0
- **Work Mode:** full-feature
- **Research:** `research/2026-12-31-recurring-review-findings-research.md`

## Overview

Rework after feature review is the largest avoidable cost found so far, and its causes have not been analyzed reproducibly. This feature delivers:

1. a PowerShell classifier and a committed report of recorded review findings by cause;
2. three preventions, each placed before independent review.

Independent feature review does not change.

## Selected Causes and Preventions

The frequencies below come from reading findings and grouping them by hand in the research. They are the cases identified since 2026-10, not an exhaustive count, and they are not classifier output.

| Cause | Hand-grouped frequency since 2026-10 | Of which since 2026-11-20 | Prevention |
|---|---|---|---|
| Unclassified `.claude/lib` folder (QT008) | 5 findings, 5 features | 2 findings, 2 features | P1: tier check after staging |
| Statement left false by a change elsewhere | 19 findings, 11 features | 9 findings, 5 features | P2: self-review row |
| Runtimes that differ on edge values | 6 findings, 3 features | 5 findings, 2 features | P3: self-review row |

P1 is deterministic and would have reported all five recorded cases. The effect of P2 and P3 is inferred, because it depends on how an agent applies them.

## Behavior

### P1: Tier check after staging

The existing staging step is extended: step 3 of `## Pre-Feature-Review Commit` in the Claude `orchestrate` skill (step 2 before the merge of issue #1334, which added the phase-gate check as step 2) and step 1 of `## Pre-Review Commit` in the Codex `orchestrate` skill. This change adds or renumbers no step. The check runs directly after `git add -A`, because it reads only tracked and staged files.

Command: `python -m scripts.dev_tools.check_quality_tiers --repo-root <worktree>`, run through Poetry. When the worktree environment lacks `yaml`, it is run from the main checkout with an absolute `--repo-root`.

| Condition | Action |
|---|---|
| `quality-tiers.yml` or the script is absent | Skip |
| Exit 0 | Continue to the commit |
| Exit 1 with any of QT002 to QT008 | Correct the manifest, stage it, and run the check again before the commit |
| Any other failure, including QT009 or an import failure | State it in the run's final report and continue; CI still runs the check |

One measured run on this worktree took 0.7 seconds and exited 0. `check_quality_tiers.py` itself does not change.

### P2 and P3: Self-review rows

A short new section adds two rows to the final-phase self-review. Each row uses the existing PASS, FAIL, and N/A rules.

- **P2, superseded statements.** When the diff changes a rule, a default, a command, or the order of a procedure, search the repository for the old wording and for the name of the thing changed, and read the rest of any changed procedure document. Record each other statement as updated, still correct, or out of scope with a reason. A statement that is now false is a FAIL. The row is N/A when the diff changes none of these.
- **P3, multi-runtime edge values.** When the diff changes a rule implemented in two or more of Python, TypeScript, and PowerShell, the shared test corpus has a row for each applicable value: null, blank, whitespace-only, case-variant key or value, and non-ASCII text. An omitted value is recorded with a reason. A missing applicable row is a FAIL. The row is N/A when no such rule changed.

Placement:

| Skill | Insertion point |
|---|---|
| `.claude/skills/atomic-plan-contract/SKILL.md` | Directly before `## Planner Adversarial Self-Review (Mandatory)` |
| `.agents/skills/atomic-plan-contract/SKILL.md` | Directly before `## Preflight Validation (Planner ↔ Executor)` |

The Codex skill has no `## Planner Adversarial Self-Review (Mandatory)` heading. Both insertion points directly follow the `## Expect-Fail Test Tasks` section, and neither is in a process-reduction ledger region. The `Final-phase self-review` bullet is recorded by the ledger and stays unedited.

### Text offset

In both `atomic-plan-contract` skills, delete the `Output Summary:` paragraph under `## Non-Overridable Evidence Path Clause`. The identical paragraph under `## Phase 0 Requirements` stays, as do the three lines above the deleted paragraph, which the ledger records. The change in bytes of each of the four skill files is measured and reported, and a net increase is stated as an increase.

## Classifier

### Surface

`scripts/dev-tools/Get-ReviewFindingReport.ps1` is a thin entry script. `scripts/dev-tools/ReviewFinding.psm1` holds the logic. One read function in the module accesses the disk; every other function takes text or objects.

| Parameter | Meaning |
|---|---|
| `-Root` | Folder searched recursively for `remediation-inputs*.md`. Default: the root from `Resolve-DevelopmentDocsRoot`, as in `Get-StageTimingReport.ps1` |
| `-LabelPath` | Optional tab-separated file of hand labels: source path, title, label. Adds the agreement figures to the report |
| `-SampleSeed` | Prints a blind sample instead of the report |
| `-SampleSize` | Sample size. Default 40 |
| `-ExcludePath` | Optional file listing source paths, one per line, that the sample must not use |

Output is Markdown on standard output with paths relative to `-Root`. Exit code 0 means the output was written, including when no file matches. A missing root, an unreadable file, a label row that matches no finding, or a sample larger than the available findings is an error with exit code 1.

### Parsing

- **Date.** The first ISO date in the file name, otherwise the first in the text, otherwise `undated`.
- **Feature.** The second path segment below `-Root`, which is the folder below the lifecycle folder (`active`, `archive`, `completed`, or any other).
- **Block splitting.** Each heading of level 2 to 5 outside a code fence starts a block that ends at the next heading. In a section whose heading names blocking findings, required fixes, or a fix list, each bold list item or table row starts its own item, and the heading itself is then not a finding. A heading that carries an identifier, such as "Blocking finding CR-4: ...", is always one finding and never a section, and its own bullets are not split.
- **Finding test.** An item needs an identifier or a severity. An identifier is one whole token: one to four capital letters, an optional hyphen, and digits, with any hyphen-joined prefix groups (which may hold digits, as in `R1-F1`), further digit groups, and one trailing capital letter included. `PA-B1` and `FA-B1`, and `FR-614-001` and `FR-614-003`, are therefore different identifiers. A field bullet such as `File:`, `Severity:`, or `Expected behavior after fix:` never starts an item, even when its value holds an identifier or a severity.
- **Blocking.** A block is blocking when its severity is Blocking, Blocker, Critical, High, or Major, stated in a field, in brackets, or as a delimited word of the title such as "R-01 — Blocking — ..." or "F1 — Major: ...", when it carries a `BLOCKING` tag, or when it is an item in a section named above and states no severity. A stated severity of Medium, Minor, Low, Info, or Nit makes it not blocking, also inside such a section. A negated form such as "non-blocking" or "Blocking: none" makes it not blocking. Only blocking findings are counted.
- **PASS files.** A file with `Review-Verdict: PASS` yields no finding.
- **Malformed and older files.** They are parsed by the same rules and never cause an error. A file that yields nothing is counted as a file with no parsed finding.

### Classification

Causes are tested in a fixed order against the title and then the description, and the first match applies. A finding that matches none is `unclassified`. The causes are `ci_pending`, `merge_conflict`, `dependency_advisory`, `coverage`, `registry_manifest`, `mirror_parity`, `file_size`, `static_analysis`, `test_strength`, `document_text`, and `ac_evidence_record`.

Corrections to the draft rules used in the research:

| Rule | Correction |
|---|---|
| R1 | `Remediability:` is read as a separate field. `awaiting_ci` gives disposition wait and cause `ci_pending`, whatever the title says. Any other stated value gives rework. A missing or empty value is reported as not stated |
| R2 | `mirror_parity` requires a word that states divergence. `Files` and `Location` lines are ignored for every cause |
| R3 | Coverage is one cause with sub-types `evidence` and `threshold`. An absent report or a selection run is tested first and gives `evidence`. The word "coverage" in a test name does not match |
| R4 | `registry_manifest` also matches `QT008` and `has no entry` |
| R5 | A Markdown path in a location line does not give `document_text` |
| R6 | The finding test above rejects items with neither an identifier nor a severity |
| R7 | A carried finding is counted once, as defined below |

**Carried findings.** Within one file, findings with the same identifier are one finding. Across files of one feature, findings with the same identifier and the same title are one finding; case and repeated whitespace in the title are ignored. A finding without an identifier is matched by title. A generic title, one with no words left after the identifier, the word "Finding", and any parenthesized review reference are removed (for example "Finding R1 (code review F1)"), is compared by the first description line instead. The earliest occurrence supplies the date, cause, and disposition. The same identifier with a different title is a different finding, because identifiers are reused between cycles.

**Ordering.** Files are ordered by relative path (ordinal) and findings by position. The same input files and parameters give identical output.

### Report

The generated report is committed as `review-finding-report.md` in the feature folder. It is not edited by hand. It contains:

- for each cause and period, distinct features first and distinct findings second, with separate figures for wait, rework, and not stated;
- the periods before 2026-10-01, 2026-10-01 to 2026-11-19, from 2026-11-20, and `undated`;
- files read, files with no parsed finding, and unclassified findings;
- beside each cause's count, the holdout agreement: sampled findings given that cause by the classifier, those given it by hand, and those on which both agree, or "not sampled";
- method and limits, including that a reworded carried title is counted again and that later remediation files change a regenerated report.

### Sampling check

The research's 60 labels were used to correct the rules, so agreement on them is not an independent measure. A fresh holdout is used:

1. Draw at least 40 findings with a recorded seed. `-ExcludePath` lists the source files of the original 60; a finding with any occurrence in those files is not eligible.
2. The blind sample shows source path, title, and text, and no classifier label.
3. Label the sample by hand before the corrected classifier's labels are seen. `not_a_finding` is a permitted label and counts as a disagreement.
4. Report agreement as measured. There is no pass threshold. Low agreement for a cause is visible beside that cause's count.
5. If a parsing or cause rule changes after labelling, draw and label a new sample with a new seed.

The seed, exclusion list, blind sample, labels, and the SHA-256 of `ReviewFinding.psm1` at the draw are kept under `evidence/other/`.

## Files

| File | Change |
|---|---|
| `scripts/dev-tools/ReviewFinding.psm1`, `scripts/dev-tools/Get-ReviewFindingReport.ps1` | New |
| `tests/scripts/dev-tools/ReviewFinding.Tests.ps1`, `tests/scripts/dev-tools/Get-ReviewFindingReport.Tests.ps1` | New |
| `.claude/skills/orchestrate/SKILL.md`, `.agents/skills/orchestrate/SKILL.md` | P1 |
| `.claude/skills/atomic-plan-contract/SKILL.md`, `.agents/skills/atomic-plan-contract/SKILL.md` | P2, P3, text offset |
| The bundle copy of each skill above | Byte-identical copy |
| `tests/scripts/dev_tools/test_check_quality_tiers.py` | Recorded failing and corrected examples |
| `tests/scripts/dev_tools/test_single_pass_preflight_contracts.py` | Pin P1, P2, and P3 text |
| `review-finding-report.md` in the feature folder | New, generated |

Bundle copies are under `extensions/drm-harness/resources/claude-customizations/` and `extensions/drm-harness/resources/codex-and-agents-customizations/`. No dependency is added.

## Test Strategy

- Classifier tests pass inline text to the pure functions and mock the read function in the entry-script tests. They create no files and do not read live finding files.
- Tier check tests use the existing injected file lister. With a tracked `.claude/lib/agent-memory` file, the row without the manifest entry exits 1 with QT008, and the row with the entry exits 0.
- `ProcessReductionChain.Ledger.Tests.ps1` runs after the skill edits.

## Constraints and Risks

- A folder first added during a remediation cycle is not covered by P1, because the Pre-R4 commit is a separate step whose text the ledger records.
- P2 does not find contradictions that share no words with the changed text. P3 does not reliably find defects that need specific code points.
- #1332 and #1334 may edit other sections of `atomic-plan-contract`. The change that lands second merges `main` and copies the skill to its bundle again.

## Out of Scope

- The work of #1332, #1333, #1334, #1294, and #1288.
- Any change to review criteria, verdicts, or the handling of `awaiting_ci`.
- The candidates rejected in the research.

## Acceptance Criteria

- [x] AC-1: Classifier tests cover blocking, non-blocking, malformed, and older-format input, block splitting, PASS files, the date fallback, and each correction R1 to R7.
- [x] AC-2: Tests show that carried findings are merged as defined, that the same identifier with a different title stays separate, that two generic titles with different descriptions stay separate, and that output is identical for the same input supplied in a different file order.
- [x] AC-3: Entry-script tests cover the default root, report and sample output, and exit code 0 and each stated error condition.
- [x] AC-4: `review-finding-report.md` is committed, is the output of the committed classifier, and contains every item listed under Report.
- [x] AC-5: The holdout sample meets the size, seed, exclusion, and labelling-order rules under Sampling check, its evidence is committed, and the report shows the measured agreement beside each cause's count.
- [x] AC-6: Both `orchestrate` skills run the tier check inside the existing staging step, directly after `git add -A`, with the skip and failure table, and contract tests pin the command and the skip condition.
- [x] AC-7: The tier check tests fail the recorded `.claude/lib/agent-memory` example with QT008 and pass it when the entry is present.
- [x] AC-8: Both `atomic-plan-contract` skills contain rows P2 and P3 at the stated insertion points, contract tests pin both rows, the `Final-phase self-review` bullet is unedited, and the ledger chain suite passes.
- [x] AC-9: The duplicate `Output Summary:` paragraph is deleted from both `atomic-plan-contract` skills, and the measured byte change of each skill file is reported, with any net increase stated as an increase.
- [x] AC-10: Each edited skill file is byte-identical to its bundle copy.
- [x] AC-11: The branch diff from the merge base contains no change to the `feature-review` or `feature-reviewer` agents, `scripts/harness-generation/sources/agents/feature-review.json`, the `feature-review-workflow` skills, the templates under `extensions/drm-harness/resources/templates/policy_audit/`, or the `*feature-review-coverage*` hooks, in any runtime or bundle copy.
- [x] AC-12: The final local QA loop passes for PowerShell and Python, and the new PowerShell files meet the line coverage threshold.
- [ ] AC-13 (CI-dependent): All required CI checks pass on the PR head.
