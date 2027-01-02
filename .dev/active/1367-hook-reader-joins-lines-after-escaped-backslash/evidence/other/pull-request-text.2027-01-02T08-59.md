# Pull request text for #1374

> **Note of 2027-01-02 (main-session decision).** The reader defect is not fixed by this change and continues in issue #1382. The pull request closes #1367 with the stricter gate rules only. This replaces the earlier decision to leave #1367 open. The text below is corrected for this decision.

The first update was refused on 2027-01-02, before that decision. The model-routing gate requires an autoclose line in the delegation to the pull request author, and the decision in force at that time was to leave issue #1367 open. Exact text of the refusal:

> MODEL_ROUTING_RECEIPT_BLOCKED: AUTHOR_ASSERTED_AUTOCLOSE_MISSING: the checkpoint records issue-num 1367, so the Agent(pr-author) delegation prompt must carry the line 'Author-asserted autoclose issues: #1367' so the PR body emits '- Closes #1367'. Add that line on its own line, or omit it only for an epic child (epic_mode true).

Until the text below is applied, the published body is wrong: it describes a corrected reader and it says that no denial was lost.

**Title:** `fix(hooks): admit one merge per command text (#1367)`

**Body** (everything below this line):

---

## Summary

- **The reader defect is not fixed by this pull request.** The shared command reader equals `main`. The work on the reader continues in #1382. An earlier reader change on this branch was abandoned and is not in the diff.
- It delivers only the stricter gate rules G1 to G4. They add denials and remove none.
- Agents must now submit each merge, and each pull request create or body edit, as its own command. One plain merge of one pull request in its own command, such as `gh pr merge 99 --merge`, stays admitted under the existing evidence conditions.
- Production changes are in 14 copies of four gate files (Claude, Codex, and both bundles). No production file is added, and no settings permission, hook registration, manifest, dependency, skill, or rule changes.

## Why

- Some gates prove one target and then admit the whole text, so a second command in the same text ran without its own check, also with a plain `;` between the commands.
- A corrected reader was planned for the same change. Every measured form of it lost at least one correct denial. In the last form this was a text in which only the payload of a wrapper command forms the condition. The reader was therefore returned to `main`.

**Correction.** An earlier version of this description said that no denial was lost for the direct gate. That statement had no basis, because the comparison harness did not reach that gate.

## Gate rules

| Rule | Gate | Denied |
|---|---|---|
| G1 | Merge gate (Claude, Codex) | A text with more than one merge or enqueue action (`EPIC_MERGE_GATE_MULTIPLE_ACTIONS`) |
| G2 | Merge gate (Claude, Codex) | A text whose merge cannot be read and bound to a number (`EPIC_MERGE_GATE_UNREADABLE_ACTION`) |
| G3 | Direct leg (Claude, Codex) | A text in which any `git merge`, `git pull`, or push to `main` is denied alone |
| G4 | Pull request author gate (Claude) | More than one create or edit, when one is a create or sets a body (`PR_AUTHOR_MULTIPLE_COMMANDS`) |

### Newly denied forms

| Rule | Form |
|---|---|
| G1 | Two merges in one text, of different pull requests or of the same one, also when both are proven |
| G1 | A merge together with `--disable-auto`, with a `gh api` call on `pulls/<N>/merge` (also a GET), or with a merge mutation |
| G1 | A merge with a one-backslash continuation followed by the words of another merge |
| G1 | A merge in text that the reader cannot read in full and that names a second merge in prose |
| G2 | A merge whose command word is a variable, such as `$GH pr merge 99 --merge` |
| G2 | A merge in text with an open quote, such as `gh pr merge 99 --merge # it's the merge`, or in a payload that cannot be resolved |
| G2 | Text with an open quote or an unresolved shell payload and no merge word, such as `echo a # it's`, in a session that holds merge evidence. `main` denies it already in a session without evidence |
| G3 | A second merge or pull that is denied alone, after one that is not governed |
| G3 | A push to `main` from a fast-mode integration worktree beside a merge, a pull, or another push to `main`, in either order |
| G4 | A create together with any edit, two creates, or a body edit together with any other edit |

A form that is admissible on its own is admitted again when it is written plainly and submitted alone.

## The `if` block case (please review specifically)

With BS a backslash and LF a line feed: `git -C /int push origin topic BS BS LF --mirror LF if true; then git -C /int merge --no-ff <sha>; fi`. An earlier version of this change would have admitted this text. With the reader of `main` it stays denied as today.

## Verification

- **Comparison of `main` and this code:** zero texts change from denied to allowed. It covers the full decisions of the merge gate and the direct leg in both runtimes and of the author gate on Claude, with fixed, paired, and seeded texts. Every control passed on both sides first, for the direct leg with three session roots. Record: `evidence/other/decision-comparison.2027-01-02T08-09.md`.
- **Full local Pester run:** 39614 passed, 0 failed, 13 skipped. Five pytest contract files: 45 passed.
- **Failing run without the rules:** 230 rows fail as planned.
- **Coverage of the measured gate copies:** 93.15 to 100 percent; every changed executable line is covered.
- **Static checks:** format, analyzer, and leak scan without findings.
- **CI:** the full run [53273203759](https://github.com/drmoisan/drm-harness/actions/runs/53273203759) on `b6cb41d20` passed, including `CI Required Gate` and the PowerShell tests on Windows and Linux: 39627 PowerShell tests, 0 failed, 13 skipped (AC-20). Later commits change only documents of the feature folder, so their CI runs skip the heavy suites.
- **Coverage, CI to CI:** repository line coverage is 97.33 percent against a baseline of 97.32 percent, and no changed file is below its baseline (AC-18).

## Open items

- A governed command on the line after an escaped backslash, after a comment that ends in a backslash, or after a backslash before CRLF is still read as part of the command before it, and can be admitted as today. G1 denies two merges joined in this way; G3 and G4 do not cover it. This work continues in #1382.

## Review guide

1. `.dev/active/1367-hook-reader-joins-lines-after-escaped-backslash/spec.md`
2. `.claude/hooks/enforce-epic-merge-gate-command.ps1` (G1, G2) and its calls in both `enforce-epic-merge-gate.ps1`
3. `.claude/hooks/enforce-epic-merge-gate-direct.ps1` (G3) and `.claude/hooks/enforce-pr-author-skill.ps1` (G4)
4. The test files. The other copies repeat the reviewed sources.

Rollback: revert the gate files in every copy.

## GitHub Auto-close

- Closes #1367

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_018K3BZuAzZzTdaYcyF1wnaV
