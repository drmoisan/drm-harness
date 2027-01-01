# Epic Kickoff: ux-gated-workflow

Planned by epic-planner on 2026-12-31T20:15:00Z. All child features are prepared: issues promoted, active
folders created, research complete, spec/user-story written, atomic plans approved, preflight
ALL CLEAR. Planning state: artifacts/orchestration/epic-planner-state.json (branch:
epic/ux-gated-workflow-integration).

## Invocation Prompt

Run `/epic-run ux-gated-workflow` to execute this epic, or paste the prompt below.

Use the epic-orchestrator subagent to execute the prepared epic at
.dev/epics/ux-gated-workflow/epic.md. The integration branch
epic/ux-gated-workflow-integration already contains every prepared feature folder and approved atomic
plan; child features resume at atomic execution from their committed plan-path rather than
re-planning. Execute per the epic-orchestrate skill: wave-scheduled child orchestrator runs in
isolated worktrees, merge-on-green fan-in to the integration branch, and the final
integration-to-main PR. Epic issue: #1325 (epic_issue_num 1325). Fast mode: true. Child CI: integration_only.
Stop at the integration-to-main PR; do not merge main, publish, or release.

## Feature Summary

| issue_num | feature_folder | wave | complexity | plan-path |
| --- | --- | --- | --- | --- |
| 1326 | .dev/active/1326-ux-run-state-and-approval-manifest | 0 | C3 | .dev/active/1326-ux-run-state-and-approval-manifest/plan.2026-12-30T20-18.md |
| 1327 | .dev/active/1327-ux-approval-capture-and-write-boundaries | 1 | C4 | .dev/active/1327-ux-approval-capture-and-write-boundaries/plan.2026-12-30T20-18.md |
| 1329 | .dev/active/1329-ux-visual-evidence-and-design-tools | 1 | C3 | .dev/active/1329-ux-visual-evidence-and-design-tools/plan.2026-12-30T20-19.md |
| 1328 | .dev/active/1328-ux-skills-and-agents | 2 | C3 | .dev/active/1328-ux-skills-and-agents/plan.2026-12-30T20-19.md |
| 1330 | .dev/active/1330-ux-engineering-handoff-and-distribution | 3 | C3 | .dev/active/1330-ux-engineering-handoff-and-distribution/plan.2026-12-30T20-19.md |

## Execution Hold

Do not start execution yet. The UX build is held until #1288, #1332, and #1333 are merged to
main and epic/ux-gated-workflow-integration has been synced with main (merge origin/main into the
integration branch and push). Release the hold only after both conditions are verified.

**Hold released on 2027-01-01 (UTC).** #1288 (PR #1338), #1332 (PR #1344), and #1333 (PR #1343) are
merged to main, and the integration branch contains origin/main at dfceb57c3 (sync commit
81c78dc44). The plans were cleared before that sync. Before each child starts, compare the files
that its plan cites with the synced branch, and repeat preflight where a cited file changed.

## Execution Notes

- Keep wave order: #1326 (wave 0); #1327 and #1329 (wave 1); #1328 (wave 2); #1330 (wave 3).
  The Phase 0 step of #1327 through #1330 halts until its upstream features are merged to the
  integration branch.
- #1326 and #1327 both add `quality-tiers.yml` entries (`ux-workflow` and `ux-approval`). Keep
  both entries when syncing.
- #1327: run `env -u VIRTUAL_ENV poetry -C <worktree> install` in its worktree before Phase 0.
  An agent-memory commit before P7-T8 falls outside that task's scope check; do not loosen the
  P7-T8 scope check.
- #1327 carries owner decision D3 (accepted): UserPromptExpansion capture plus a PreToolUse
  Skill deny hook. The live `/ux-approve` check is a manual verification item and is unverified.
- #1328 P2-T1 uses an injectable receipt-store-root seam.
- #1329 carries its own `.claude/lib` bundle copies and `core.json` entries.
- #1330 P3-T2: the placement test matches only `ux-` path segments.
- UX-12 Penpot live check requires owner sign-in (D6) and is unverified.
- Synthetic fixtures only; acceptance scenarios UX-01 to UX-16 are required. Intake records are in
  `.dev/epics/ux-gated-workflow/intake/`.
- Preparation records (item checkpoints, owner-directive ledgers, decision files) are kept in
  the main checkout at `artifacts/orchestration/handoff/ux-<issue>/`.
- Fast-mode fan-in: the direct merge gate denies planner fan-in without an epic checkpoint
  (#1331); epic-orchestrator fan-in under its own checkpoint is the supported path.
