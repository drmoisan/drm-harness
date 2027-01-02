Timestamp: 2027-01-02T00-54
Command: git diff --name-only 245f8a0f1 HEAD; git status --short; sha256sum of the 18 copies
EXIT_CODE: 0
Output Summary:
Merge base of `origin/main` and `HEAD`: 245f8a0f1. Head: 0860857c7.
- Outside the feature folder the diff holds 26 files, and the list equals the 26 files in the Write Set of the plan: 18 hook copies, 6 new test files, and 2 changed test files. Nothing under `.claude/agent-memory/` changed.
- Uncommitted or untracked at the time of the check: the plan file and the evidence files of this phase only.
- Copies: `hook-command-payload.ps1`, `enforce-epic-merge-gate-command.ps1`, and `enforce-epic-merge-gate-direct.ps1` have one hash in four directories each; each merge gate and the pull request author gate equal their bundle copy.
- Line counts: reader 499, command helper 281, direct helper 693, merge gate 499 (Claude) and 477 (Codex), pull request author gate 409.
- No settings permission, hook registration, manifest, dependency list, skill, rule, `CLAUDE.md`, or `AGENTS.md` is in the diff. No production file was added.
- No file that the spec lists as not writable is in the diff.

Existing tests changed under the disposition rule:

| File | Change | Reason |
|---|---|---|
| `tests/scripts/claude-hooks/EpicMergeGateReview.Cases.Helpers.ps1` | The expected value of `nokey-chain-semicolon`, `nokey-chain-and`, `nokey-chain-or`, `nokey-chain-background`, `nokey-chain-newline`, and `nokey-chain-second-bare` changes from `allow` to `EPIC_MERGE_GATE_MULTIPLE_ACTIONS`; the help sentence states it | Each text holds two merges, which rule G1 denies |
| `tests/scripts/claude-hooks/enforce-epic-merge-gate.ReviewGuard.Tests.ps1` | The row selection of the token test reads `-clike 'REVIEW_GATE_*'` instead of `-cne 'allow'` | The test covers the same rows as before; the six rows above carry another token |
