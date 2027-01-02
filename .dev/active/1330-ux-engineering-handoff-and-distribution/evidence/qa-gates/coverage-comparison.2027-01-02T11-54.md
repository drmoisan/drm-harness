# Coverage comparison and scope check of remediation cycle 1 (issue #1330)

Timestamp: 2027-01-02T11-54
Head: a4441980801bc785a15416338eae73a7bf64952a (every final gate)
BASE: 338728e336d28c7570d86e341aa3d08595bc322a (merge base of the integration branch and `HEAD`)
Command: comparison of the final-QC artifacts with the `Phase 0 baseline` artifacts; `git diff --name-only BASE HEAD`; `wc -l` over the changed files
EXIT_CODE: 0

## Tests

| Suite | Baseline | Final | New failing tests |
| --- | --- | --- | --- |
| Pester | 44324 passed, 0 failed, 13 skipped | 45488 passed, 0 failed, 13 skipped | none |
| pytest | 18118 passed, 0 failed, 7 skipped | 18129 passed, 0 failed, 7 skipped | none |
| jest-extension | 7928 passed, 0 failed, 1 skipped | 7940 passed, 0 failed, 1 skipped | none |

The final Pester run has 56 tests more than the final run before this cycle: 28 render, 14 document, 10 write-scope hook, and 4 refusal tests. pytest has 3 more. Jest has the same number.

## Coverage

| Scope | Baseline line | Final line | Baseline branch | Final branch | Result |
| --- | --- | --- | --- | --- | --- |
| PowerShell repository | 97.31% | 97.34% | not measured | not measured | no drop |
| `UxImplementationHandoff.psm1` (new) | - | 100.00% | - | - | at least 85% |
| `UxHandoffDocument.psm1` (new) | - | 100.00% | - | - | at least 85% |
| `Invoke-UxImplementationHandoff.ps1` (new) | - | 100.00% | - | - | at least 85% |
| `enforce-ux-agent-write-scope.ps1` (changed) | 100.00% | 100.00% | - | - | no drop |
| `UxEvidenceCapture.psm1` (changed) | 98.67% (148 / 150) | 98.68% (150 / 152) | - | - | no drop |
| Python repository | 98.04% (36156 / 36880) | 98.04% (36157 / 36881) | 95.60% | 95.60% | no drop |
| `push_down_codex_and_agents_customizations.py` (changed) | 98.23% | 98.25% | 88.89% | 88.89% | no drop |
| TypeScript repository | 97.78% (80957 / 82788) | 97.79% (80959 / 82790) | 95.41% | 95.41% | no drop |
| `codex-agents-customizations.ts` (changed) | 98.57% | 98.58% | 95.94% (71 / 74) | 95.95% (71 / 74) | no drop |

A comparison of every file shows a difference for the changed module only, in Python and in TypeScript. The baseline cuts the branch figure of 71 / 74 to 95.94, and the final artifact rounds it. The merge of the integration branch lowered no figure, so no drop needs an attribution.

## File size

No new or changed production, test, or script file has more than 800 lines. One has 500 lines or more:

- `tests/scripts/claude-runtime/ux-skills-and-agents-contract.Tests.ps1`, 541 lines: an existing file of #1328; this child changes one row. Split assessment: the coordinator, phase skill, and agent groups could become separate files. They share the section readers and the label tables, so a split belongs to a change that edits these groups.

`.claude/lib/ux-workflow/UxImplementationHandoff.psm1` has 499 lines; rendering is already in `UxHandoffDocument.psm1`. `config/harness-parity-matrix.json` (12805 lines) and the Claude `core.json` (603 lines) are data, not script files.

## Scope check against BASE

| Check | Result |
| --- | --- |
| `package.json`, `pyproject.toml`, and lock files | no change |
| `config/` | only `config/harness-parity-matrix.json` |
| `scripts/dev_tools/potential_to_issue.py`, `.claude/agents/prd-feature.md`, `.codex/agents/prd-feature.toml` | no change |
| `extensions/drm-harness/src/` | only `lib/push-down/codex-agents-customizations.ts` |
| `scripts/dev_tools/` | only `push_down_codex_and_agents_customizations.py` |
| Changes of this cycle outside the feature folder | the two writer modules and the write-scope hook with their copies, six Pester files, and one pytest file |
| Golden entry, promotion reader, and folder readers | unchanged in this cycle |
| Existing files of `.claude/lib/`, `.claude/hooks/`, and `.codex/hooks/` | only `enforce-ux-agent-write-scope.ps1` and `UxEvidenceCapture.psm1`, with their Claude bundle copies; the three writer files are the only additions |
| `ux-write-boundary-command*.ps1` and their tests | no change |
| Existing skill texts | only `execution-environment`, `ux-orchestrate`, and `ux-design`, in their source, generated, and bundle copies |
| `extensions/drm-harness/resources/lib/` | only the three writer copies and the new `ux-evidence/` tree of 12 files |

Output Summary: no new failing test, no coverage drop, every threshold met, and no change outside the planned scope.

## Criteria Checked Again

Both criteria are in `user-story.md`, and both boxes are checked again. The tests below passed in the final gates.

| Criterion | Tests | Result |
| --- | --- | --- |
| First: the entry contains every handoff element | `entry subsections appear in order and are non-empty (fixture)`; `renders an object with a member named Keys`; `refuses evidence that is an object of blank members (fixture)` | PASS |
| Fourth: the promotion path consumes the entry with every subsection and citation | `test_golden_entry_promotes_with_every_subsection_and_citation`; `test_escaped_markers_start_no_section`, for both section readers; `input text in <Place> starts no section for the <Reader> reader (fixture)`, 26 cases | PASS |

Result: PASS
