> **Correction, 2027-01-02 (UTC).** The `Output Summary:` says that no measured text whose governed command runs loses its denial. For the direct merge leg this has no basis, and neither has the sentence "No denial is removed" of section 4 as far as it concerns the corrected reader. The broad comparison of section 1 counts values of the functions of the leg and does not run its full decision; only the short list of section 4 reaches the leg. A later comparison in which the leg is reached shows that the corrected reader loses a denial of this leg: see `evidence/other/safety-stop-direct.2027-01-02T03-12.md`. The reader measured here is not delivered: `hook-command-payload.ps1` equals main. The comparison of the delivered gate rules, with controls for the direct leg, is `evidence/other/decision-comparison.2027-01-02T08-09.md`.

Timestamp: 2027-01-01T21-56
Command: pwsh -NoProfile -NonInteractive -File SCRATCH/y-multi.ps1, y-pairs.ps1, y-full.ps1, y-direct.ps1, y-pa.ps1, x-case.ps1, x-probe.ps1 (decision functions only, PATH emptied, at most two processes, each under nice -n 15); python3 SCRATCH/y-pairs.py, y-cmp.py, x-judge.py, x-judge2.py, y-fj.py
EXIT_CODE: 0
Output Summary: With the candidate code no measured text whose governed command runs loses its denial, in both runtimes. The CRLF rule is confirmed. Two further losses of the committed reader were found and are closed by small, stricter rules: a merge that the reader cannot read, and two commands in the pull request author gate. No production or test file was changed.

`BS` is one backslash, `LF` a line feed, `CRLF` a carriage return and a line feed. "Old" is the code of `origin/main`, "fixed" the committed branch, "candidate" the branch plus the code under Measured code. Session state for merges: an epic checkpoint records pull request 99 as green and nothing records 12.

## 1. CRLF rule of the reader

Candidate condition: today's join for the whole text when it holds `<<` or a backslash directly before CRLF.

- M3 (the merge text of class 2) and P8 (the `git -C` text of class 2) of `safety-stop-merge-gate.2027-01-01T21-19.md` are denied again in both runtimes.
- N1, N3, N4, and M1 (N1 without `-f commit_title=a`) are denied by the old code and by the candidate. With a plain line break, N1 and M1 are allowed by the old code and denied by the candidate.
- Broad comparison, old against candidate, both runtimes, sets spec, wrap, c-merge, c-gql, c-direct, c-operand, c-confirm, c-allow in full and general, hd, dn at 8000, 7000, and 8000 texts per seed: for every gate classification the shell model finds no governed command that runs among the lost denials. The rows that differ in `operand`, `wrapped`, and `selector` are sub-results; the gate result built from them (`preimpl`) loses 3 texts, none with a governed command that runs, and every path of each governed command is kept or was missing before.
- Cost: a governed command after an even run before CRLF stays admitted, as today (follow-up).

## 2. More than one merge in one text

Old, fixed, and candidate decisions of the full merge gate. Counts are equal in the two runtimes.

| Rows | Old | Candidate |
|---|---|---|
| 168 texts of two actions: 14 pairs, each with 12 separators (LF, `;`, `&&`, `||`, `|`, `&`, BS BS LF with and without a blank, BS BS CRLF, CRLF, four BS LF, `&&` LF) | 143 allowed, 25 denied | 168 denied |
| 24 wrapped or grouped pairs: subshell, group, `sh -c`, nested `sh -c`, `eval`, `pwsh -Command`, command substitution, backticks, `timeout`, `env`, function body, redirection, heredoc into `sh`, here-string into `bash`, variable run by `eval` or `sh -c`, `$GH`, `gh pr -R o/r merge`, one GraphQL call with two mutations | allowed | denied |
| 55 single merges | allowed | 53 allowed, 2 denied (section 3) |
| `--disable-auto` for two pull requests; prose, `grep`, and commit messages that name merges | allowed | allowed |

Single merges that stay admitted: `gh pr merge 99 --merge`; the same with `--squash`, `--delete-branch`, `--auto`, `--match-head-commit`; without a number; by URL; with `-R`; `gh pr merge 99 --disable-auto`; one REST or GraphQL merge, also when the operation is named like the mutation; inside `sh -c`, `bash -lc`, nested `sh -c`, `eval`, `pwsh -Command`, `env`, `timeout`, `nohup`, `time`, a subshell, a group, or a substitution; split by a one-backslash continuation; before or after `gh pr checks`, `gh pr view`, `gh run list`, `sleep`, `git fetch`, `git pull`, `echo`, or a GET of `pulls/99`; with a `--body` or heredoc that mentions another merge.

Newly denied although each command alone is admitted:

| Text | Reason |
|---|---|
| Two merges of the same pull request, or two merges that are both proven | The gate resolves one number for one text; the simplest fail-closed rule is one merge per command |
| A merge together with `gh pr merge <N> --disable-auto`, in either order | The gate reads the number of the first match, so `--disable-auto` for 99 proved a merge of 12 |
| A merge together with any `gh api` call on `pulls/<N>/merge`, also a GET | The gate already governs that path whatever the method |
| A merge with a one-backslash continuation followed by the words of another merge | One command in a shell; the count also reads the text with the break kept, so that a join cannot hide a merge |
| A governed merge inside a text that the reader cannot read in full and that names a second merge in prose | The words are counted when a record is not structural |

Not governed today and unchanged: a merge after `if` or `then`, in a `for` loop, piped as text into `sh`, or given to `ssh`, `docker exec`, `sudo`, or `find -exec`; one written merge that runs more than once through `xargs`; a selector held in a variable.

## 3. A merge that the reader cannot read

`pwsh -c 'gh pr merge 12 --merge BS LF --squash'`: old denies (the join hides the unbalanced quote reading and yields number 12), fixed allows, because the match is then Indeterminate, no number is found, and the gate falls back to the session evidence for 99. PowerShell runs the merge of 12, so the denial is correct. 43 of 170 texts whose number changed behaved this way.

Rule: when the text is in scope, holds no structural merge, and yields no number, it is denied. The old code already admits `$GH pr merge 12 --merge` on the evidence for 99; the rule closes that too. Newly denied single merges: `$GH pr merge 99 --merge` (command word in a variable) and `gh pr merge 99 --merge # it's the merge` (unbalanced quote in a comment). Both are admitted again when they are written plainly.

Full decisions on 5000 random c-merge texts per runtime, old against candidate: 2 (Claude) and 4 (Codex) texts change from denied to allowed. In each, the merge that runs names no readable pull request number (`12BS` or the number on the next line), and the gate admits that merge on its own, so the denial was incorrect.

## 4. Direct git merges

The leg resolves only the target of the first merge. With `/plain` on a feature branch and `/int` on a fast-mode integration branch, `git -C /plain merge x; git -C /int merge --no-ff <sha>` is allowed by the old code, and the second command alone is denied. The same holds with BS BS LF and for two pulls. The candidate evaluates each further merge alone when the leg does not apply, and denies these. `git -C /plain merge x; git -C /int merge origin/main`, two merges in `/plain`, and two plain pulls stay allowed. No denial is removed, because the first evaluation is unchanged. The planner fan-in route of #1331 requires exactly one merge that is the whole text, and is not changed.

Follow-up, not changed: `git -C /plain merge x; git -C /int push origin HEAD:main` is allowed, because a push is not a merge action and the leg reads the merge first.

## 5. Other gates with evidence for one target

19,470 (Claude) and 13,970 (Codex) texts of two commands, old against fixed and old against candidate:

| Gate | Result with the fixed reader |
|---|---|
| Pull request author (Claude only) | 95 correct denials lost, for example `gh pr edit 5 --title t BS BS LF gh pr edit 6 --body y`. The gate reads only the first command. Open today with a plain line break |
| Epic and parallel worktree removal | None lost; every target is authorized on its own |
| Poetry, promotion, test execution, preimplementation | None lost |
| Docs-complete | None; only one plain merge is resolved |

Rule for the pull request author gate: after the existing checks admit a text, deny it when it holds more than one `gh pr create` or `gh pr edit` and at least one of them is a create or carries `--body` or `--body-file`. With it, no correct denial is lost. 6 incorrect denials disappear (an admissible create followed by an `echo` or `gh pr view` line and a comment with an apostrophe). Newly denied although each command alone is admitted: a create together with any edit, two creates, and a body edit together with any other edit. Two label or title edits stay admitted, and so does one create with `git push` before it or `gh pr view` after it.

## Measured code

This text was measured. The implementation adds help, messages, and formatting. New function of `enforce-epic-merge-gate-command.ps1` with its two patterns:

```powershell
function Get-EpicMergeGateMultipleActionDecision {
    param([AllowEmptyString()][AllowNull()][string] $CommandText)
    $source = [string]$CommandText
    $broken = [regex]::Replace($source, '\\+\r?\n', "`n")
    $shell = [regex]::Replace([regex]::Replace([regex]::Replace($source, '\\+\r\n', "`n"), '(?<!\\)((?:\\\\)*)\\\n', '$1 '), '\\+\n', "`n")
    $inScope = $false; $most = 0; $unreadable = $false
    foreach ($text in @(@($source, $broken, $shell) | Select-Object -Unique)) {
        if (Test-EpicMergeGateCommandInScope -CommandText $text) { $inScope = $true }
        $count = 0; $unresolved = $false
        foreach ($match in @(Get-CommandLineInvocation -CommandText $text -CommandWord 'gh' -SubcommandPath @('pr', 'merge'))) {
            if ($match.Status -eq 'Structural') { $count++ } else { $unresolved = $true }
        }
        foreach ($match in @(Get-CommandLineInvocation -CommandText $text -CommandWord 'gh' -SubcommandPath @('api'))) {
            $tokens = @($match.Segment.Tokens) -join ' '
            if ($match.Status -ne 'Structural') { $unresolved = $true }
            elseif (Test-EpicMergeGateApiMutationText -Text $tokens) { $count += [Math]::Max(1, [regex]::Matches($tokens, $script:EpicMergeGateMutationFieldPattern).Count) }
        }
        if ($unresolved -and $count -eq 0 -and $text -ceq $source -and $inScope -and $null -eq (Get-EpicMergeGateSelectorPrNumber -CommandText $source)) { $unreadable = $true }
        if ($unresolved) { $count = [Math]::Max($count, [regex]::Matches(($text -replace '[\\"'']', ''), $script:EpicMergeGateActionWordPattern).Count) }
        $most = [Math]::Max($most, $count)
    }
    $denied = $unreadable -or ($inScope -and $most -gt 1)
    return [ordered]@{ Denied = $denied; Reason = $(if ($denied) { 'EPIC_MERGE_GATE_BLOCKED: EPIC_MERGE_GATE_MULTIPLE_ACTIONS: x' } else { $null }); Count = $most }
}
$script:EpicMergeGateMutationFieldPattern = '(?i)(?<!\bmutation\s+)\b(?:' + ($script:EpicMergeGateMutationNames -join '|') + ')[\s,]*\('
$script:EpicMergeGateActionWordPattern = '(?i)(?<![\w-])pr(?:\s+-\S+(?:\s+(?!-|merge\b)\S+)?)*\s+merge(?![\w-])|pulls/\d+/merge(?![\w-])|(?<!\bmutation\s+)\b(?:' + ($script:EpicMergeGateMutationNames -join '|') + ')[\s,]*\('
```

Direct leg, before the final return of `Get-EpicMergeGateDirectMergeDecision`:

```powershell
        if (-not $stage.Applies -and ($invocations.merge.Count + $invocations.pull.Count) -gt 1) {
            foreach ($word in @('merge', 'pull')) {
                foreach ($match in @($invocations[$word])) {
                    if ($stage.Applies) { break }
                    $single = @{ merge = @(); pull = @(); push = @() }; $single[$word] = @($match)
                    $stage = Get-EpicMergeGateDirectStageDetail -CommandText $text -Invocations $single -GetSessionRoot $GetSessionRoot -ReadEpicCheckpointText $ReadEpicCheckpointText -ReadChildCheckpointText $ReadChildCheckpointText -ReadPlannerCheckpointText $ReadPlannerCheckpointText
                }
            }
        }
```

Pull request author gate, called when `Get-PrAuthorBypassReason` returns nothing:

```powershell
function Get-PrAuthorMultipleCommandReason {
    param([string] $CommandText)
    $count = 0; $gated = $false; $unresolved = $false
    foreach ($sub in 'create', 'edit') {
        foreach ($match in @(Get-CommandLineInvocation -CommandText $CommandText -CommandWord 'gh' -SubcommandPath @('pr', $sub))) {
            if ($match.Status -ne 'Structural') { $unresolved = $true } else {
                $count++
                if ($sub -eq 'create' -or @($match.Segment.Tokens) -match '^--body(?:-file)?(?:=|$)') { $gated = $true }
            }
        }
    }
    if ($unresolved) {
        $scan = $CommandText -replace '[\\"'']', ''
        $words = [regex]::Matches($scan, '(?i)(?<![\w-])pr(?:\s+-\S+(?:\s+(?!-|create\b|edit\b)\S+)?)*\s+(create|edit)(?![\w-])')
        $count = [Math]::Max($count, $words.Count)
        if ($scan -match '--body' -or @($words | Where-Object { $_.Groups[1].Value -eq 'create' }).Count) { $gated = $true }
    }
    if ($count -gt 1 -and $gated) { return 'PR_AUTHOR_SKILL_BLOCKED: PR_AUTHOR_MULTIPLE_COMMANDS: x' }
    return $null
}
```

Call sites of the first function: in the Claude gate at the end of the out-of-scope branch before its allow, and after the review guard before every allow branch; in the Codex gate after the review shape decision and before the out-of-scope return. The review guard keeps its own denial reasons.
