# Preflight Fixes — Issue #1326 (final preflight under OD-2)

Timestamp: 2026-12-31T16-02
Plan: .dev/active/1326-ux-run-state-and-approval-manifest/plan.2026-12-30T20-18.md
Directive: PREFLIGHT VALIDATION ONLY (single-pass preflight; no task executed, no box checked)

## Fixes Applied In Place (task text only)

1. [P2-T1] | ambiguous wording, meaning preserved | The `parameters` row text required `ByteReader` and `Clock` to be mandatory for every contract function, but several contract functions declare neither (`Get-UxGateState`, `Get-UxBlockerClassification`) or only `ByteReader` (`Get-UxApprovalManifestHash`). The text now reads "mandatory wherever the function declares them", which matches the spec's Contract Changes rule that every reading function takes a mandatory seam and adds no parameter.

## Prior Round-3 Defects (verified resolved)

1. P1-T1 to P1-T3 type-column rows: present in P1-T1 task text and inventory rows for `gates`, gate value, `pending_decision`, `pending_decision.options`, `remaining_questions`, `target_refs`, `blocking_findings`, `blocking_findings` entry, gate `depends_on`, `repository`, `next_action`, `last_updated`.
2. P2-T2 reuse binding recomputation through `Get-UxApprovalManifestHash`, with `manifest-bytes-changed`, `manifest-unreadable`, `workflow-slug-differs`: present in task text and inventory.
3. P2-T3 shipped exact values: present in task text and inventory `shipped[*]` rows.
4. P2-T4 `state-malformed-gates-extra-G5`: present in task text and inventory.

## Re-validation

- `env -u VIRTUAL_ENV poetry -C <worktree> run python -m scripts.dev_tools.validate_orchestration_artifacts plan <plan>`: exit 0, `plan validation passed` (re-run after the fix).
