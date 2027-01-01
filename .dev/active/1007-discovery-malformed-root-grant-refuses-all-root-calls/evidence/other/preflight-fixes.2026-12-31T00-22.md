# Preflight Fixes

Timestamp: 2026-12-31T00-22
Plan: .dev/active/1007-discovery-malformed-root-grant-refuses-all-root-calls/plan.2026-12-30T18-59.md

## Fix 1 — [P4-T5] search token

- Defect class: unsatisfiable search literal whose correction keeps the assertion's meaning (validator-blind).
- Finding: `git grep -c -e "instead of skipping it" -- extensions/drm-harness/test/` also matches the out-of-scope tests "rejects a malformed record in the partition instead of skipping it" (`discovery-authorization.binding.test.ts`) and "rejects a malformed record in the directory instead of skipping it" (`discovery-authorization.test.ts`), which the plan never edits, so the no-match condition could never hold.
- Change: the asserted token is now `rejects a malformed grant`, which matches only the root-grant test that [P2-T1] deletes.

## Fix 2 — [P2-T1] task-check acceptance

- Defect class: acceptance wording against the expected task-ordering state (validator-blind).
- Finding: `repo-automation-service-discovery.doctor.test.ts` reaches `discovery-root-grant.ts` through `repo-automation-service-discovery-agent`; if the selection includes it, the [P1-T2] `[expect-fail]` test still fails until [P2-T3].
- Change: the acceptance states that this is the only permitted failure in that file, which [P2-T3] makes pass.

## Fix 3 — [P2-T2] task-check acceptance

- Defect class: acceptance wording against the expected task-ordering state (validator-blind).
- Finding: `repo-automation-service-discovery.doctor.test.ts` imports `discovery-store-test-helpers`, which [P2-T2] edits, so it is in the task-check selection while the [P1-T2] `[expect-fail]` test still fails.
- Change: the acceptance states that this is the only permitted failure in that file, which [P2-T3] makes pass.
