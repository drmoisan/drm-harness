# Review disposition inputs: repository-rename-references (#1306)

Review-Verdict: HALT_NON_REMEDIABLE
Timestamp: 2026-12-17T03-00
Issue: 1306
Base: origin/main
Merge-Base: 069a0eb4e6f0b88b85d57c823c11820ec1449d60
Reviewed-Head: 694901c6b36e97cd3eaf2be1d7dc8e7666a6a7bc

## Disposition

There are two non-remediable findings and zero autonomous findings. Create no remediation plan target and delegate no atomic-planner. REMEDIATION_PLAN: NONE. Local implementation, toolchain, coverage, and acceptance-criteria checks all pass (8 of 8 criteria verified). The two findings concern CI state on the pull request head.

## Finding R1

Severity: Blocking
Remediability: external_dependency
Remediability-Evidence: The failing npm audit jobs report advisory GHSA-rfgr-cjwv-66j6 (semver, moderate), published after the green main run at acaac56514; the diff changes no dependency, lockfile, or audit configuration, so no change inside this feature resolves it.
Finding-Scope: design

- Location: CI checks `npm-audit / npm audit (.)`, `npm-audit / npm audit (extensions/drm-harness)`, and `NPM Audit Gate` on head 694901c6b (run 49963639985, job 154004663422).
- Actual result: `NPM Audit Gate: FAIL NPM_AUDIT_UNEXCEPTED_ADVISORY: advisories at or above 'moderate' with no exception: GHSA-rfgr-cjwv-66j6 (semver, moderate)`.
- Coordinator-owned next action: the repository owner decides between a time-bounded entry in `config/npm-audit-exceptions.json` and a `semver` update, on its own item or on main, then re-runs the audit checks on this head (a rebase onto the fixed main also clears them).
- Expected exit condition: the three npm audit checks pass on the final PR head.
- The reviewer did not change any dependency or exception file.

## Finding R2

Severity: Blocking
Remediability: awaiting_ci
Remediability-Evidence: At review time `gh pr checks 1311` reported 24 pending, 9 pass, 3 fail, and 6 skipping checks on the head, so the required checks (poshqc, quality-checks7, root-typescript-tests, build-check, drm-harness-extension-tests) have no result.
Finding-Scope: contained

- Location: pull request #1311, head 694901c6b36e97cd3eaf2be1d7dc8e7666a6a7bc.
- Requirement: required CI succeeds on the final PR head before DONE (the item's orchestrator verifies `ci_gate.conclusion` is `success` and `ci_gate.head_sha` equals the final head).
- Verification commands: `gh pr checks 1311`; exact-head CI gate parser.
- Expected exit condition: every required remote check passes on the final head, apart from the R1 checks, which pass once R1 is resolved.

## Nonblocking notes

- The jest-extension final-QC artifact records a temporary detached worktree under SCRATCH that remains registered because the hook denied its removal. The orchestrator removes the registration.
- The first final Pester run exited 1 because of a host `python` PATH condition that also fails at the merge base; the confirmation run exited 0. The deviation is recorded in `evidence/other/deviation.P2-T3.2026-12-17T02-45.md`.

## Context Package

- PR context: artifacts/pr_context.summary.txt and artifacts/pr_context.appendix.txt.
- Policy audit: .dev/active/1306-repository-rename-references/policy-audit.2026-12-17T03-00.md.
- Code review: .dev/active/1306-repository-rename-references/code-review.2026-12-17T03-00.md.
- Feature audit: .dev/active/1306-repository-rename-references/feature-audit.2026-12-17T03-00.md.
- Plan: .dev/active/1306-repository-rename-references/plan.2026-12-11T18-35.md.

## Do Not Do

- Do not weaken the audit gate, add a broad exception, or edit a dependency inside this feature to clear R1.
- Do not report DONE or merge readiness from local gates alone.
- Do not create a remediation plan or delegate a planner for these non-autonomous findings.
