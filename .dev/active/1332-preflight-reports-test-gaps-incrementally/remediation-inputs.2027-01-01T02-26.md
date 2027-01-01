# Remediation Inputs (Issue #1332)

- Feature folder: `.dev/active/1332-preflight-reports-test-gaps-incrementally`
- Entry timestamp: 2027-01-01T02-26
- Trigger: merge conflict between pull request #1344 (head `d9af08f5b57d235dd27416cf8c7ad18e401042ec`) and `origin/main` (`63bd5c69db1142bf45ee8a3924a0d01cccce8a6d`)
- Canonical issue number: 1332

Remediation-Mode: proportionate

The cycle changes no acceptance criterion and no public interface. It changes only files in the branch diff, their mirrors, and the two renamed ledger files.

## Findings

### F1. The branch conflicts with its merge base (synthetic finding for the merge conflict)

- Severity: Blocking
- Remediability: autonomous
- Conflicted files with `origin/main`: `.dev/engineering/process-reductions/README.md`
- Second source: branch `feature/prevent-recurring-review-findings-1335` (pull request #1345), which will reach `main` before #1344. The coordinator supplies its head SHA after that branch is synced with `main`. At its present head `e6dee96f4` it conflicts with this branch in the four copies of `atomic-plan-contract/SKILL.md` (`.claude/`, `.agents/`, and the two bundle copies under `extensions/drm-harness/resources/`).

Cause: issue #1334 took ledger number 0018 in `main`, and this branch also added an entry 0018. Issue #1335 adds `## Final-Phase Self-Review Rows (Mandatory)` to the contract near text that this branch changed.

Required result:

1. `origin/main` is merged with a merge commit, without a rebase. The second source is merged the same way in a later merge commit.
2. The ledger keeps both entries. `main` keeps 0018 (`0018-ci-baselines-and-concurrent-phase-gates.md`). This branch's entry becomes 0019: the entry file, the patch file, the `reduction:` value, the README index row, and every current citation of this branch's entry as 0018. Records that describe what a past run did (evidence, earlier audits, the executed plan, commit messages) keep their text; one short note in the ledger entry states the renumbering.
3. Patch 0019 describes the combined tree and passes `git apply -R --check` there. The commit that carries the final patch contains the line `reduction: 0019`.
4. The four contract copies keep the rules of all sides. Mirrors are identical where parity requires it, and generated files come from `Invoke-HarnessGeneration.ps1`, not from hand edits.
5. No statement in the files that more than one side changed contradicts another. Read in full, for this purpose, `atomic-plan-contract`, `orchestrate`, the `atomic-executor` source, and the test-cadence rule texts. Points to compare: the preflight and inventory rules of this branch; the `ci-merge-base` baselines and concurrent phase gates of #1334; the admission rule of #1339; the self-review rows of #1335.

### F2. Outdated sentence in this branch's ledger entry

- Severity: Info
- Remediability: autonomous

The `## Summary` of this branch's ledger entry says that the merge-commit line holds the issue number as a stand-in. The line already holds the pull request number. Correct the sentence during the renumbering.

### F3. Inaccurate comment on the inventory row parser

- Severity: Info
- Remediability: autonomous

The comment on `_parse_row` (Python) and `parseRow` (TypeScript) in the inventory validator does not describe the behavior accurately (see `code-review.2026-12-31T21-22.md`). Correct the comment in both ports. No behavior changes.

## Out of scope

- The other non-blocking findings of `code-review.2026-12-31T21-22.md`, which concern files outside the branch diff or the pull request description.
- The pull request description, which `pr-author` updates after this cycle.
