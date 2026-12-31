# Preflight Fixes (round two)

Timestamp: 2026-12-31T01-41
Plan: .dev/active/1293-coordinator-cannot-adopt-external-child/plan.2026-12-30T20-22.md

## Round-One Defects Confirmed Resolved

- Barrier statements: [P1-T1] asserts `does not register the item`, `reports the overlap to the operator`, `not a cohort-barrier violation`, and `PARALLEL_COHORT_BARRIER_VIOLATION`; [P2-T1] quotes each as a one-line literal.
- Field tokens: [P1-T1] asserts `state: in_flight`, `merge_status: worktree_created`, `pr_open`, `worktree_path`, `pr_number`, and `pr_url`; [P2-T1] quotes the multi-word ones and names the single-word ones.
- Merge tokens: [P1-T1] asserts `gh pr merge --merge` and `ci_green`; [P2-T1] quotes `gh pr merge --merge` and names `ci_green`.
- Concurrency tokens: [P1-T1] asserts `not_started` and `never refused for exceeding the cap`; [P2-T1] quotes and names both.
- Rule paragraph: [P1-T1] asserts that the paragraph holding `external_launch` contains `is not validated` and `adds no member to any enum`; [P2-T5] requires one physical line with those literals.

## Fix 1

- Location: [P1-T1]
- Defect class: literal formatting (asserted token not quoted)
- Observation: the task asserted "the adoption heading name" in `## Nesting Depth` and in the agent without stating the literal.
- Change made: the token is stated as "Adopting an Externally Launched Item (issue #1293)" without the `###` prefix. The assertion locations are unchanged.

## Fix 2

- Location: [P2-T2]
- Defect class: literal formatting (one-line requirement for an asserted literal)
- Observation: the `## Nesting Depth` statement had no requirement to name the subsection by the token that [P1-T1] asserts.
- Change made: the statement names "Adopting an Externally Launched Item (issue #1293)" on one physical line.

## Fix 3

- Location: [P2-T4]
- Defect class: literal formatting (one-line requirement for an asserted literal)
- Observation: `## Startup Protocol` of the agent is hard-wrapped in its numbered steps, so the heading name could span two lines.
- Change made: the heading name is required to stay on one physical line. The statement content is unchanged.

## Validator Runs

- `mcp__drm-harness__validate_orchestration_artifacts` (`artifact_type: plan`): ok.
- Branch-current Python CLI `scripts.dev_tools.validate_orchestration_artifacts plan`: `plan validation passed`, exit 0.
