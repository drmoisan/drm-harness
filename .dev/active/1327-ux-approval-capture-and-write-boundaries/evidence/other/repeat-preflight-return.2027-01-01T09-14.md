# Repeat preflight return - issue #1327

Timestamp: 2027-01-01T09-14
Plan: .dev/active/1327-ux-approval-capture-and-write-boundaries/plan.2026-12-30T20-18.md
Command: atomic-executor delegation with DIRECTIVE: PREFLIGHT VALIDATION ONLY (repeat pass; plan cleared at 4d886564a, tree at integration tip ff4f1ee33)
EXIT_CODE: 1
Output Summary: PREFLIGHT: REVISIONS REQUIRED. CONVERGENCE: FURTHER ROUNDS LIKELY. Eight trivial fixes were made in place (record: preflight-fixes.2027-01-01T09-11.md); the plan validator (Python CLI, `plan` subcommand) exited 0 after the fixes. Three substantive defects remain; two need a design or scope decision, so the run halts before P0-T1 with no task checked and no implementation change.

## Substantive defects

1. Receipt-lookup seam (design or scope change). Sources: DD-5, DD-7, P1-T1 to P1-T4, P2-T1 to P2-T4 of this feature; schema S3 and `## Cross-Child Dependencies` (item `Receipt lookup`) of `.dev/active/1326-ux-run-state-and-approval-manifest/spec.md`; `Get-UxReceiptMismatch` in `.claude/lib/ux-workflow/UxApprovalRecord.psm1`.
   - The merged #1326 `-ReceiptLookup` seam of `Test-UxApprovalRecord` and `Get-UxResumptionReport` takes `receipt_sha256` and `session` and returns an object with the fields `gate`, `option`, `repository`, `workflow_slug`, `receipt_sha256`, `session`, `recorded_at`, `expires_at`, each compared strictly. The #1326 spec states that this child supplies the real lookup.
   - This feature's DD-5 receipt uses `repository_root`, `repository_sha256`, `workflow`, `session_id`, `created_at` and has no `receipt_sha256` field. DD-7 `Find-UxApprovalReceipt` looks up by gate, option, and scope, returns `Receipt` only for `Found`, and has no lookup by hash.
   - Decision needed: (a) this feature delivers the seam (field names of the upstream shape, a by-hash lookup, changes to DD-5, DD-7, `## API / CLI Surface`, AC-01, AC-24, and the P1 and P2 tasks and tests), or (b) spec.md `## Contract Changes` assigns an adapter with the exact field mapping to `ux-skills-and-agents` (#1328).

2. `.dev/ux/` write classification (design or scope change). Sources: `## Orchestrator Decisions` item 1 and `## Cross-Child Dependencies` of the #1326 spec.
   - The #1326 spec defers the preimplementation-gate classification of `.dev/ux/**/*.json` writes in a consuming repository to this child. This feature's spec, user story, and plan hold no requirement, task, test, or out-of-scope statement for it. `.dev/epics/ux-gated-workflow/epic.md` assigns it to no child.
   - Decision needed: add the gate leg to this feature (four copies of the preimplementation gate files, suites, parity suite, brief item, new tasks), or state it out of scope in spec.md and name the owning child.

3. Upstream accessors (settled by the planner without a spec change once 1 and 2 are decided). Sources: P2-T1, P2-T3, P3-T1, P3-T2, the `Path matching` design binding.
   - `UxWorkflow.psm1` exports no function that returns `workflow_slug`; only `Read-UxStateDocument` of `UxGateState.psm1` returns the state content. `Read-UxGateState` returns `STATE_MISSING` for an absent and for an unreadable file, so DD-6 and DD-8 need a stated existence seam.
   - The library exports no path-matching function and the upstream spec defines no semantics for `**` and `*`; the plan must state the matching rule and add P3-T2 rows.

## State at halt

- No plan task is checked. No production or test file was changed.
- Changed files: the plan (in-place trivial fixes) and the two evidence records of this pass.
- The planner delta proposed by the preflight executor is in the orchestrator checkpoint of the item worktree under `repeat_preflight.defects` (uncommitted, `artifacts/` is ignored) and is summarized above.
