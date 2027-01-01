# Recurring Review Findings: Causes and Preventions (Issue #1335)

- Date: 2026-12-31
- Issue: #1335
- Branch: `feature/prevent-recurring-review-findings-1335`
- Method: file reading and text search only. No script, test, or validator was run for this research.
- Data: `issue-1335-findings.tsv`, `issue-1335-sample-blind.md`, `issue-1335-sample-key.tsv`, and the two scripts that produced them, in SCRATCH.

## Recommendation

Three preventions are recommended. Five were permitted; the other candidates did not have enough recent, preventable evidence.

| Rank | Prevention | Kind | Evidence since 2026-10 | Of which since 2026-11-20 |
|---|---|---|---|---|
| 1 | Run the existing tier check after staging and before the pre-review commit | Deterministic, existing script | 5 findings, 5 features | 2 findings, 2 features |
| 2 | Self-review row: search for other statements of a changed rule | Instruction | 19 findings, 11 features | 9 findings, 5 features |
| 3 | Self-review row: edge-value rows in the shared corpus of a rule implemented in two or more runtimes | Instruction | 6 findings, 3 features | 5 findings, 2 features |

Prevention 1 ranks first because it is deterministic, needs no new code, and would have reported all five recorded cases. Prevention 2 addresses more findings, but its effect depends on how well an agent performs the search, so its yield is uncertain.

The counts for preventions 2 and 3 come from reading the findings and grouping them by hand. They are the cases identified, not an exhaustive count.

## Evidence Strength

**Verified by reading files**

- The blind labels, the key, and the agreement figures.
- The five unclassified-folder findings and their text.
- `check_quality_tiers.py` is invoked only by the two `tier-classification` steps of `.github/workflows/_quality-checks.yml`.
- No pytest test runs project discovery on the live tree.
- The text regions recorded by the process-reduction ledger at the proposed edit points.

**Inferred**

- That the two self-review rows would have caused an agent to find the recorded defects.
- That the tier check costs seconds. No recorded duration was found.
- The corrected category totals, which rest on a 60-row sample.
- The content of #1333 and #1334, which is taken from the delegation text. No local record of either was found.

## Current State

### Sampling check of the classifier (task 1)

All 60 findings were labelled before the key was opened.

- Overall agreement: 38 of 60 (63%).
- Recent rows: 31 of 45 (69%). Older rows: 7 of 15 (47%).
- If "test isolation" counts as `test_strength` (S6, S44), agreement is 40 of 60 (67%).

| Cause | Blind label | Key | Agreed |
|---|---|---|---|
| ci_pending | 12 | 10 | 10 |
| coverage_evidence | 8 | 7 | 6 |
| coverage_threshold | 2 | 4 | 1 |
| merge_conflict | 4 | 2 | 2 |
| dependency_advisory | 2 | 2 | 2 |
| registry_manifest | 2 | 2 | 1 |
| test_strength | 4 | 4 | 1 |
| static_analysis | 1 | 1 | 1 |
| document_text | 3 | 4 | 2 |
| ac_evidence_record | 1 | 0 | 0 |
| file_size | 1 | 1 | 1 |
| mirror_parity | 0 | 3 | 0 |
| logic_or_other | 17 | 20 | 11 |
| not a finding | 3 | 0 | 0 |

Disagreements, as blind label / key:

| Sample | Blind / key | Sample | Blind / key |
|---|---|---|---|
| S4 | merge_conflict / mirror_parity | S37 | logic_or_other / mirror_parity |
| S6 | logic_or_other / test_strength | S44 | logic_or_other / test_strength |
| S12 | coverage_evidence / coverage_threshold | S45 | merge_conflict / registry_manifest |
| S16 | registry_manifest / logic_or_other | S46 | test_strength / logic_or_other |
| S17 | logic_or_other / mirror_parity | S47 | test_strength / logic_or_other |
| S18 | ci_pending / document_text | S50 | logic_or_other / test_strength |
| S21 | test_strength / coverage_threshold | S51 | not a finding / logic_or_other |
| S30 | document_text / logic_or_other | S53 | not a finding / logic_or_other |
| S32 | ci_pending / logic_or_other | S54 | coverage_evidence / coverage_threshold |
| S33 | logic_or_other / document_text | S57 | coverage_threshold / logic_or_other |
| S36 | ac_evidence_record / coverage_evidence | S59 | not a finding / logic_or_other |

Rule changes that address the systematic errors:

1. **Waits are missed.** `META` in the classifier drops the `Remediability:` line before matching. Read that line as a separate field with the values wait and rework. An `awaiting_ci` value is a wait whatever the title says.
2. **`mirror_parity` fires on file lists.** The words "bundle copies" in a `Files` or `Location` line trigger it, and none of its 3 sampled rows was correct. Ignore location lines and require a word that states divergence.
3. **`coverage_threshold` fires on the word "coverage" in a test name or on an absent report.** Test for "absent from the report" and "selection run" first. Report both coverage causes as one cause with two sub-types.
4. **`registry_manifest` misses tier findings.** Add `QT008` and `has no entry`.
5. **`document_text` fires on a path.** A `SKILL.md` or `spec.md` path in a location line is not evidence of a text defect.
6. **Older files yield false items.** Field bullets such as `File:` and `Expected behavior` are counted as findings; 3 of the 15 older samples were not findings. Require an identifier or a severity for each item.
7. **Carried findings are counted again in each cycle.** #952 AC-28 and #990 AC7 each appear four times. Report distinct features first and findings second.

Direction of the corrected estimates:

| Cause | Supplied total since October (findings) | Correction |
|---|---|---|
| logic_or_other | 95 | Overstated. 11 of 20 sampled rows agreed, which suggests roughly 50 to 55. |
| ci_pending | 51 | Understated. The key found 10 of 12, which suggests roughly 60. |
| mirror_parity | 13 | Largely overstated. 0 of 3 sampled rows agreed. |
| coverage_evidence and coverage_threshold | 49 and 19 | Reliable only when combined. |

These are estimates from a small sample. The report should be regenerated with the corrected rules before any total is quoted as a result.

### Waits compared with rework (task 3)

`AWAITING_CI` findings are waits, not defects. Beyond the rows already labelled `ci_pending`, these recent rows are also waits: #935 COV-1, #1012 R2, #1020 F2, #1036 PA-1, #1048 A1 and A2, #977 R2, #1253 R2 and R3, #1257 CR-7, and #1306 R2. No prevention is proposed for them, because changing how they block would change the review criteria.

### Residual sub-causes since 2026-10-15 (task 2)

| Sub-cause | Features | Recurrence after 2026-11-20 |
|---|---|---|
| Statement or procedure text wrong or contradicted elsewhere | #1138, #1162, #1169, #1219, #1025, #1248, #1286 | Yes |
| Shell-command text parsing in gates | #952, #1034, #1097, #1160, #1169, #1188 | None seen after 2026-11-15 |
| Waits classified as logic | Listed above | Yes |
| Test gaps | #935, #984, #1019, #1188 | One related case, #1257 CR-2 |
| PowerShell case handling | #1157 F3, #1233 F1, #1257 CR-4 | Yes, by three different mechanisms |
| Repository-wide suites or checks red in CI and not run locally | #1159 F2, #1296 C1 to C4, #1016 F3 | One feature, #1296 |

PowerShell single-element unrolling (#1163 F1, #1169 F1) appears in only two features and is below the three-feature threshold. The remaining rows are specific to one feature.

### Existing checks for the frequent causes (task 3)

| Cause | Existing check | Where it runs | Assessment |
|---|---|---|---|
| Unclassified `.claude/lib` folder | `find_classification_errors`, called by `scripts/dev_tools/check_quality_tiers.py` (#734, captured 2026-09-27) | CI only | Run it earlier |
| Coverage report absent or scoped | `Get-FeatureReviewCoverageFreshnessDecision` and `Get-FeatureReviewCoverageReportScope` | Review stop hook | Changed by #1228. Later cases are few and differ from each other. |
| Stale or contradictory statement | Contract tests, for pinned text only | Local and CI | No general check exists |
| Runtime divergence on edge values | Shared corpora, for example `tests/fixtures/orchestrator_state_child_ci/` | Local and CI | The mechanism exists; the rows were missing |
| Repository-wide guard suites | The suites themselves | Local full run and CI | Missed when the full run was waived |
| Merge conflict with `main` | Merge-conflict handling in the orchestrate skill | S9 | Mostly caused by later movement of `main` |
| File size | Edit hook and CI check | Local and CI | One finding since October |

**Why the tier check is missed locally.** `list_tracked_files` runs `git ls-files -z`, so a new folder is invisible until it is staged. The pytest test `test_committed_quality_tiers_yml_matches_live_tree` checks only that each manifest entry is an existing folder; it does not run discovery. A full local pytest run can therefore pass while CI reports QT008. #1156 records this: 16729 tests passed and the check then failed.

## Preventions

### 1. Tier check after staging

- **Frequency.** Five findings in five features, one finding file each:
  - #1097, `remediation-inputs.2026-11-08T23-33.md`, F1
  - #1156, `remediation-inputs.2026-11-14T04-29.md`, R1
  - #1159, `remediation-inputs.2026-11-14T07-57.md`, F1
  - #1273, `remediation-inputs.2026-12-05T11-29.md`, R1
  - #1274, `remediation-inputs.2026-12-05T11-32.md`, R3
- **Cost of the defect.** The entry is in a file outside the branch diff, so the finding forces the full remediation path. It is the reason, or one of the reasons, for that path in all five.
- **Input.** The staged index and `quality-tiers.yml`.
- **Command.** `python -m scripts.dev_tools.check_quality_tiers --repo-root <worktree>`, run through Poetry. When the worktree environment lacks `yaml`, run it from the main checkout with `poetry -C <main checkout>`.
- **Decision rule:**

  | Condition | Action |
  |---|---|
  | `quality-tiers.yml` or the script is absent | Skip |
  | Exit 0 | Continue to the commit |
  | Exit 1 with any of QT002 to QT008 | Correct the manifest, stage it, and run the check again before the commit |
  | QT009, an import failure, or any other failure to start | Record it and continue; CI still runs the check |

- **True example (#1273).** `QT008: discovered project '.claude/lib/agent-memory' has no entry`, exit 1.
- **Clean example (#1273, main checkout).** `quality-tiers: OK (38 entries, 38 discovered projects)`, exit 0.
- **False-positive risk.** Low. It is the same decision CI makes on the same tracked files.
- **Runtime.** Expected to be seconds: one `git ls-files` call and one YAML parse.
- **Where invoked.** Step 2 of `## Pre-Feature-Review Commit` (Claude) and step 1 of `## Pre-Review Commit` (Codex), directly after `git add -A`. Concurrent review runs the same steps before the pull request is opened, so both review modes are covered.
- **Would have caught.** All five. Each folder was part of the change that went to review, and rule R4 discovers any staged `.claude/lib/<name>` folder.
- **Would not have caught.** A folder first added during a remediation cycle, because the Pre-R4 commit is a separate step. That text lies inside ledger entry 0011 and is left unchanged.

### 2. Self-review row: superseded statements

- **Frequency.** 19 findings in 11 features: #1031 F4, #1033 F2, #1094 RF-1, RF-2 and RF-5, #1097 (three finding files), #1158 F1, #1169 F2, #1219 R1, R2 and R4, #1228 F1, #1256 F1, #1274 R4, and #1286 R1 to R3. The last five features fall after 2026-11-20.
- **Input.** The branch diff.
- **Rule.** When the diff changes a rule, a default, a command, or the order of a procedure, search the repository for the old wording and for the name of the thing changed. Read the rest of any changed procedure document as well. Record each other statement as updated, still correct, or out of scope with a reason. A statement that is now false is a FAIL row. The row is N/A when the diff changes none of these.
- **True example (#1219 R2).** After the workflow began to run markdownlint and Vale, `feature-templates/epic/documentation-estate/epic.md` still said "Linting is optional; the page check is the required page gate."
- **Clean example (#1219, after cycle 1).** `consumer-onboarding.md` opens with "Lint steps are part of the written workflow.", and no "Linting is optional" text remains under `.dev/engineering/documentation-estate/` or `tests/`.
- **False-positive risk.** Low for blocking, because an agent judges each match and "still correct" is a valid disposition.
- **Runtime.** A few searches and the reading of their matches. Not measured.
- **Verification.** For #1219 R2 the review itself states that "a repository search for the R1 sentence found" the file, so the search is known to work there. For #1286 R1 to R3 the conflicting statements are in the same runbook, so reading the rest of the document would show them. The remaining cases are inferred.
- **Would not have caught.** Contradictions that share no words with the changed text, and statements that a later merge of `main` makes false.

### 3. Self-review row: multi-runtime edge values

- **Frequency.** Six findings in three features: #1161 PA-1, #1233 F1 and F2, and #1272 F1 to F3.
- **Input.** Changed rules that are implemented in two or more of Python, TypeScript, and PowerShell.
- **Rule.** The shared corpus that every implementation runs has a row for each applicable value: null, blank, whitespace-only, a case-variant key or value, and non-ASCII text. Each omitted value is recorded with a reason. A missing applicable row is a FAIL. The row is N/A when no such rule changed.
- **True example (#1233 F1).** A checkpoint with `"Conclusion"` and `"Head_Sha"` produced three errors in Python and none in PowerShell.
- **Clean example.** The corrected form that finding requires: one corpus fixture with case-variant keys whose expected errors are pinned by the Python, TypeScript, and PowerShell suites.
- **False-positive risk.** Low to moderate. An agent could add rows of little value, so the rule says "applicable" and accepts a recorded reason.
- **Runtime.** A few data rows in suites that already run.
- **Would have caught.** #1233 F1 (case) and F2 (null), and probably #1161 PA-1 if the whitespace row included a non-ASCII blank.
- **Would not reliably have caught.** #1272 F1 to F3. Those needed specific code points, such as U+FFFE and letters added in Unicode 16 and 17, which a general non-ASCII row would probably miss.

## Rejected Candidates

| Candidate | Reason |
|---|---|
| Run repository-wide guard suites when the full run is waived | One feature since 2026-11-20 (#1296, four findings), under a one-time owner waiver. The normal final QA loop runs these suites. The isolation discovery suite alone has a recorded shard weight of 271487, about 4.5 minutes if the unit is milliseconds. #1334 is also changing phase gates. |
| New coverage-artifact presence check | #1228 already changed the reviewer and the stop hook. |
| Merge check against `main` before review | Conflicts mostly come from `main` moving later. One case since 2026-11-20 (#1251). |
| Self-review row for tests that cannot fail | Six features in October and November, with little recurrence since. The self-review already walks the code-review template, and #1332 is changing how test gaps are found. |
| Analyzer for ShouldProcess or array unrolling | Low frequency. A syntax rule for unrolling would also report correct code. |
| More gate command-parser rules | Bounded by decision D18 of #1160, with no recurrence seen after 2026-11-15. |
| List untracked files in the tier check | It would let an unrelated local folder fail the check, the failure pattern of #1016 F3. Running after staging avoids this. |
| Different handling of `AWAITING_CI` | It would change the review criteria. |
| npm advisory or file-size checks | Advisories are external and have an exception mechanism. File size is already enforced. |

## Behavior Semantics

- **Order.** Self-review check, memory commit point, staging, tier check, commit message, commit, review. The tier check must follow staging.
- **Success.** The tier check exits 0 or is skipped because the repository has not adopted tiers.
- **Failure.** A manifest error is corrected before the commit. It opens no remediation cycle.
- **Self-review rows.** Both follow the existing PASS, FAIL, and N/A rules. The orchestrator check still reads only for a FAIL row, so a self-review written before this change stays valid.
- **Destination repositories.** The tier check is skipped where the manifest or script is absent. The self-review rows need no tool.
- **Independent review.** No reviewer agent, review skill, template, verdict rule, or blocking criterion changes.

## Requirements Mapping

| Draft criterion in `issue.md` | Design |
|---|---|
| A committed analysis reports counts by cause, with method and limits | Classifier script and module with the seven rule changes, plus a generated report in the feature folder |
| Each selected cause names its frequency and prevention | The three sections above |
| Each new deterministic check fails on a recorded example and passes on the corrected form | Test rows for `.claude/lib/agent-memory` with and without its entry |
| Independent review is unchanged | No review surface is in the file list |
| Added text is offset where possible | See Instruction Size |

No numeric acceptance criterion is proposed for `spec.md`. The classifier totals will change when its rules are corrected.

## Implementation Surface

### Files to change

| File | Change | Copy status |
|---|---|---|
| `.claude/skills/orchestrate/SKILL.md` | Extend step 2 of `## Pre-Feature-Review Commit` | Hand-edited; byte-identical bundle copy |
| `.agents/skills/orchestrate/SKILL.md` | Extend step 1 of `## Pre-Review Commit` | Hand-edited; byte-identical bundle copy |
| `.claude/skills/atomic-plan-contract/SKILL.md` | Add a short section with the two rows; delete one duplicate paragraph | Hand-edited; byte-identical bundle copy |
| `.agents/skills/atomic-plan-contract/SKILL.md` | Same | Hand-edited; byte-identical bundle copy |
| `tests/scripts/dev_tools/test_single_pass_preflight_contracts.py` | Pin the tier sentence and both rows | Existing file |
| `tests/scripts/dev_tools/test_check_quality_tiers.py` | Add the recorded true and clean examples | Existing file |
| `scripts/dev-tools/Get-ReviewFindingReport.ps1` and `scripts/dev-tools/ReviewFinding.psm1` | New classifier | Not bundled |
| `tests/scripts/dev-tools/Get-ReviewFindingReport.Tests.ps1` and `tests/scripts/dev-tools/ReviewFinding.Tests.ps1` | New tests | Not bundled |

The bundle copies are under `extensions/drm-harness/resources/claude-customizations/` and `extensions/drm-harness/resources/codex-and-agents-customizations/`.

### Process-reduction ledger

Editing text inside a region that a ledger entry records breaks `ProcessReductionChain.Ledger.Tests.ps1`.

- **Safe: staging steps.** The text of both staging steps is in no ledger entry or patch.
- **Not safe: the `Final-phase self-review` bullet.** Patches 0001 and 0008 record it, so the new rows must not be added there.
- **Safe: directly before `## Planner Adversarial Self-Review (Mandatory)`.** Neither that heading nor `## Expect-Fail Test Tasks` appears in any entry or patch. Put the new section between them, with a heading that names the final-phase self-review.
- **No new entry.** The change adds checks and reduces none.

### Pinned text to preserve

- `test_pre_feature_review_commit_starts_with_self_review_check` requires step 1 to remain the self-review check.
- `agent-memory-skill-contract.Tests.ps1` requires the memory pointer and `checked path list` in both commit sections. That paragraph refers to "step 2" (Claude) and "step 1" (Codex), so extend the existing steps instead of adding a numbered one.
- `push-down-privacy-wording.Tests.ps1` and `less-evidence-contract.Tests.ps1` pin the existing self-review bullet, which stays unchanged.

### Instruction size

- **Delete** the second `Output Summary:` paragraph of `atomic-plan-contract`, under `## Non-Overridable Evidence Path Clause`. It repeats the paragraph under `## Phase 0 Requirements`. It is in no ledger region, and a search of `tests/` found no test that pins its wording.
- **Keep** the three lines above it, although they are also duplicated. Entry 0005 records them.
- The deletion offsets only part of the added text. Keep each new row to two or three sentences.

### Classifier language and location

Use PowerShell in `scripts/dev-tools`, following `Get-StageTimingReport.ps1` and `StageTiming.psm1`: a thin entry script, one read function, and pure functions for parsing, classification, and formatting.

- The folder already has a T4 tier entry.
- `scripts` is a root in `config/poshqc-coverage.json`, so the new files are measured without a configuration change.
- The folder is not pushed down, so no pack-manifest entry is needed.
- Recent specifications in this repository direct against new Python files.

### Overlap with work in flight

| Issue | Overlap |
|---|---|
| #1332 | Edits `atomic-plan-contract` (`### Single-Pass Preflight`) and the executor and planner agents. Same skill file, different section. |
| #1334 | Probably edits `## Test Cadence (Mandatory)` in the same skill. Different section. |
| #1333 | Orchestrator stop hook. No shared file expected. |
| #1294, #1288 | Parallel planning. No shared file expected. |

Whichever change lands second must merge `main` and copy the skill to its bundle again.

## Testing Implications

- **Classifier.** Cover current-format, older-format, malformed, and non-blocking inputs; wait and rework values; a carried finding; and one row for each corrected rule. Pass text to the pure functions, because tests may not create files.
- **Tier check.** Add one failing row and one passing row for `.claude/lib/agent-memory` through the injected file lister.
- **Skill text.** Pin the tier sentence, its skip condition, and both rows in all four copies.
- **Regression.** Run the ledger chain suite after the skill edits, because it is the suite most likely to fail.

## Automation Feasibility

All of the work can be done by agents in the repository. There is no third-party interface, credential, or manual step. The tier check and the classifier are command-line tools with exit codes or text output.

## Pre-Mortem

- Review checklists: the reviewer could find that a new row restates a template item or changes review behavior. The plan keeps both rows in the executor self-review and lists the review surfaces as unchanged.
- Coverage: the new PowerShell files are in the coverage denominator and could fall below 85% if logic sits in the entry script. The plan keeps the logic in the module and tests both files.
- Mirror parity: a skill edit could miss its bundle copy or the Codex counterpart. The plan names all four copies of each edit and runs the bundle parity tests.
- File size: the classifier could grow past the 500-line guidance if its rule table and parser share a file with the formatting code. The plan splits the module if it approaches that size.
- Test isolation: classifier tests could read live finding files and change as new ones are added. The plan uses inline text and one parallel run per gate.
- CI-only behavior: the ledger chain suite fails if an edit lands inside a recorded region. The plan uses the insertion points named above and runs that suite before the push. The tier check is run after staging, because before staging it gives a false pass.
- Evidence: quoted totals could disagree with the corrected classifier, or an artifact could contain a host path. The plan regenerates the report after the rule changes and writes scratch locations as SCRATCH.
