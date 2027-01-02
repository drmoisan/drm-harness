# Preflight Fixes

Timestamp: 2027-01-01T09-59
Plan: .dev/active/1327-ux-approval-capture-and-write-boundaries/plan.2026-12-30T20-18.md (Version 0.8)

Second and final single-pass preflight of the plan, after the one planner revision that answered `repeat-preflight-return.2027-01-01T09-14.md`. Requirements: `spec.md` Version 0.7 and `user-story.md`. Every fix below edits task text, plan preamble, `## Settled Facts`, `## Requirement Test Inventory`, or `## Open Questions / Notes`. No task was added, removed, or reordered (67 tasks before and after). No substantive defect was found. The plan validator (Python CLI, `plan` subcommand, run from a script under SCRATCH) exited 0 before and after the fixes.

## Fix 1

- Location: revision note (preamble) and the introduction of `## Requirement Test Inventory`
- Defect class: stale citation (spec version)
- Change made: both now cite `spec.md` Version 0.7; the inventory introduction also states the `PF-` prefix of preflight rows.
- Basis: the `Version` line of `spec.md` (0.7).

## Fix 2

- Location: `## Settled Facts` item 7, P7-T8, and the first bullet of `## Open Questions / Notes`
- Defect class: stale sentence (a file described as outside the spec inventory and as a scope-check exception)
- Change made: the three places now state that `## Proposed File Inventory` of the spec names `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.Tests.ps1`. The scope check of P7-T8 has no exception; it keeps the condition that the diff of that file holds only the one test of P6-T11.
- Basis: table `Existing test files edited` of `## Proposed File Inventory` in `spec.md` Version 0.7.

## Fix 3

- Location: design binding `Receipt library layout`, P1-T5 acceptance, row R-075, row R-226, and the accessor bullet of `## Open Questions / Notes`
- Defect class: stale sentence (the accessor described as a planner addition outside the spec)
- Change made: the texts cite DD-14 and `## API / CLI Surface` of the spec for `Get-UxApprovalReceiptPolicy`; the export count is stated as the nine functions of the API surface. The asserted export set is unchanged.
- Basis: DD-14 (`Policy accessor`) and the function table of `## API / CLI Surface` in `spec.md` Version 0.7.

## Fix 4

- Location: design binding `Receipt library layout`, P1-T2, new row PF-001
- Defect class: missing literal that the spec assigns to the plan, and a missing test that an existing task can own
- Change made: the binding names the three properties of the object that `Get-UxApprovalReceiptPolicy` returns (`LifetimeMinutes`, `SchemaVersion`, `AcceptedCaptureEvent` with the keys `claude` and `codex`) and states that the accessor declares no parameter. P1-T2 gains the named case `declares no parameter on the policy accessor and returns exactly the three named properties`. P1-T1 implements the accessor and already refers to the binding.
- Basis: DD-14 of `spec.md` ("The plan names the properties of the returned object"; "It takes no input").

## Fix 5

- Location: `## Settled Facts` item 7
- Defect class: changed existing behavior without a stated disposition for one asserting test
- Change made: the item now names test `classifies <Label> as implementation path <Expected>` of `tests/scripts/codex-hooks/legacy-codex-hook-contracts.Tests.ps1`, which calls `Test-ImplementationPath` of the Codex gate, with the disposition unchanged because unaffected.
- Basis: a search of `tests/` for `Test-ImplementationPath` returns four files; three were already dispositioned, and no row of this test names a `.dev/ux/` path.

## Fix 6

- Location: P3-T2, new row PF-002
- Defect class: missing test that an existing task can own
- Change made: P3-T2 gains the rows `classifies a target with the outside-root marker as an other path at <State>`. P3-T1 implements the policy that receives the marker.
- Basis: DD-16 of `spec.md`, `Normalization` ("a target outside that root is an other path"); the plan tested the marker only under an unreadable profile.

## Fix 7

- Location: P4-T2, P4-T4, new row PF-003
- Defect class: missing test that an existing task can own
- Change made: P4-T2 and P4-T4 gain the named case `treats a directory at the state path as no run` for the production default of `-StateExists` of each boundary entry. P4-T1 and P4-T3 implement the seam.
- Basis: DD-16 of `spec.md` (each entry function takes the seam; "A directory at the state path is not a file, so it is the first row"); the plan tested the default only in the capture hooks.

## Checks with no change

- The three defects of `repeat-preflight-return.2027-01-01T09-14.md` are resolved: DD-14 with P1-T5 to P1-T7; DD-15 with P6-T10 to P6-T16; DD-16 with the design bindings, P3-T3, and the state rows of P2 and P4.
- `config/poshqc-shard-weights.json`: no entry is required for a new suite. `Get-PoshQCShardTestFileWeight` weighs an unlisted file by the median (test `SW02-UNLISTED-FILE-USES-MEDIAN`), and the suites under `tests/scripts/claude-lib/ux-workflow/` have no entry.
- Gate suites: the Codex gate has 500 physical lines and the Claude gate 503; `.dev/ux/` appears in one gate suite only (`enforce-orchestration-preimplementation-gate.Tests.ps1`, updated by P6-T11 before P6-T12). No suite pins the dot-source list or the function list of the gate files beyond the ones `## Settled Facts` item 7 names. `config/harness-parity-matrix.json` holds no entry kind for a hook helper file.
- The brief is updated by P6-T17 in its four copies, and the `Mirror parity` Pre-Mortem bullet names that task.
- Every phase gate of Phases 1 to 6 runs `enforcement-hooks-no-python-invocation.Tests.ps1` and `test-name-uniqueness.Tests.ps1`.
- `quality-tiers.yml` keeps the `.claude/lib/ux-workflow` entry and gains `.claude/lib/ux-approval` (P1-T1); the `ux-approval` pair is added to `VIRTUAL_RESOURCE_DIRECTORIES` in both publishers (P6-T2, P6-T3).
- Every test name, symbol, and file cited in `## Settled Facts` that was checked exists in the tree.
