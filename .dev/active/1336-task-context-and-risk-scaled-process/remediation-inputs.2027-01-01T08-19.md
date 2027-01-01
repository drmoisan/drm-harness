# Remediation Inputs: Task context and risk-scaled process (Issue #1336)

Timestamp: 2027-01-01T08-19
Review-Verdict: REMEDIATION_REQUIRED
Remediation-Path: full
Remediation-Mode: design
Issue: 1336
Base: main
Merge-Base: b89bb1b70ded92855714c12bf324451fdfc6366d
Reviewed-Head: 327308fe926160c6afd0c4b66252636f0e4ddaf4
Source review artifacts:
- `.dev/active/1336-task-context-and-risk-scaled-process/policy-audit.2027-01-01T08-19.md`
- `.dev/active/1336-task-context-and-risk-scaled-process/code-review.2027-01-01T08-19.md`
- `.dev/active/1336-task-context-and-risk-scaled-process/feature-audit.2027-01-01T08-19.md`

Remediation plan target: `.dev/active/1336-task-context-and-risk-scaled-process/remediation-plan.2027-01-01T08-19.md`

The path is full because the two files to correct are not in the branch diff, which the light path requires. The correction itself is a small text change. No earlier remediation cycle exists.

## Finding F1

Severity: Blocking
Remediability: autonomous
Remediability-Evidence: both files are tracked in this repository, and the correct text follows from `spec.md` section 2.2 without an external party or an owner decision.
Finding-Scope: contained

- Location: `extensions/drm-harness/resources/claude-customizations/.claude/agent-memory/orchestrator/feedback_small_bug_uses_minor_audit.md` (description, first paragraph, and "How to apply") and the `small-bug-uses-minor-audit` line of `MEMORY.md` in the same folder.
- Observed: the note tells the orchestrator to select the small path for a bug that impacts only 1-3 production files.
- Expected (`spec.md` section 5): every statement that the `1-3` search shows to be false is updated. Section 2.2: file count is not an input, and a one-file hook or validator change takes `large`.
- Effect: both files are in `pack-manifests/core.json`, and the `orchestrator` agent loads its memory index, so a destination repository receives two contradictory route rules.

Required result:

1. The note and the index line select the small path by the risk rule of `## Route Decision and Small Path` in the `orchestrate` skill and name no file count. The statements on `minor-audit`, the `## Acceptance Criteria` section of `issue.md`, and no `spec.md` on the small path stay. The file name and the `name` field stay, so the manifest and links are unchanged.
2. `tests/scripts/claude-runtime/risk-scaled-route-contract.Tests.ps1` gets a row that reads both files, requires the reference to the risk rule, and forbids the file-count text. The row fails before the correction and passes after it.
3. The disposition record states the two files as updated, in a newly stamped file.
4. Ledger entry 0020 lists the two files under `## Files Changed`, and the stored patch is written again after the last edit, in a commit whose subject carries `reduction: 0020`.

Verification commands:

- `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/claude-runtime/risk-scaled-route-contract.Tests.ps1 tests/scripts/dev-tools/ProcessReductionChain.Ledger.Tests.ps1`
- `env -u VIRTUAL_ENV sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest tests/scripts/dev_tools/test_push_down_claude_resource_contracts.py tests/scripts/dev_tools/test_push_down_claude_pack_manifest_completeness.py`
- `git apply -R --check .dev/engineering/process-reductions/patches/0020-risk-scaled-small-path.patch`

## Do Not Do

- Do not edit the other shipped memory notes, the risk rule, a validator, a hook, or an acceptance criterion.
- Do not remove the note or its manifest entry.
- Do not write to `.claude/agent-memory/`, which this checkout ignores.

## Notes Outside This Cycle

- The Minor, Warning, and Info rows of the code review need no change before the pull request. The stale descriptions in `config/orchestration-routing.json` may be corrected in the same cycle at the orchestrator's choice; that adds three files to the ledger list and the patch.
- The two CI-dependent criteria are verified at S9.
- The G15 cutoff is 2027-01-02T05:00Z. Merging before it avoids invalid plans in parallel items.
