# Task check: P6-T5

Timestamp: 2027-01-01T15-43
Command: PoshQC format and `Invoke-ScriptAnalyzer` (repository settings) on the changed PowerShell files; then `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath <selection>` (and the launcher `pytest` suite on the selected Python tests when listed)
EXIT_CODE: 1

Output Summary:

- Changed files: .claude/settings.json, .codex/config.toml, .claude/hooks/pretooluse-dispatch.json, .codex/hooks/pretooluse-dispatch.json, and the bundle copy of each
- Selection and rule: Pester: claude-settings, the two harness RepoGate suites, HarnessGeneration.RepoGate, the three hook-dependency-failure suites, cleanup-merged-worktrees-workflow.EndToEnd, cross-tree-helper-identity, docs-authoring-roles.Registration, PreToolUseDispatch.Parity, ux-hooks.Registration, ux-write-boundary.Parity, legacy-codex-hook-contracts, owner-directive-pass-down.Registration, test-execution-policy.Registration, hook-dependency-guard-completeness, PreToolUsePayload.Contract, codex-bundle-hook-probe, hook-imported-modules-no-stdout, codex-epic-runtime-contracts, the two enforce-ux-write-boundary suites, enforce-ux-approve-typed-invocation, and the two scans; Python: manifest closure, two manifest completeness, two resource contract, and Codex core manifest closure files. Rule: registration, registry, matrix, settings, and mirrored-file contracts of the changed files.
- Note: One launcher run per suite is shared by P6-T5 to P6-T9. Pester totals from the shard logs: 2079 passed, 68 failed, 8 skipped; the 68 failures are exactly the rows 'states <Line> in brief copy <Copy>' of ux-write-boundary.Parity.Tests.ps1 (17 statements in each of the four brief copies), tag expect-fail, open until P6-T17; launcher exit 1 is by design. The 8 skipped rows are existing rows (six 'has parity envelopes' rows of hooks with a NoEnvelope reason, two of test-execution-policy.Registration). Python: 51 passed. Invoke-HarnessGeneration.ps1 -Check reports no drift. Each of the four files equals its bundle copy; the Claude settings hold no UserPromptSubmit key; claude-settings.Tests.ps1 passes without an edit; the Codex registry timeout sum is 750. The settings file edited is the repository source file of the feature branch in the worktree (hook registrations only; no permission entry changed).
- Result lines of the run (START and END are UTC clock and epoch seconds; EXIT is the launcher exit code; exit 75 is a queue timeout that was retried):

```text
CLOCK 2027-01-01T15-40
== static
files 9; formatted 0; analyzer findings 0
STATIC_EXIT 0
== selected ps tests
START 2027-01-01T15-40 1798818029
Invoke-PoshQCParallelTest: workers=4; wall-clock=187.43s; exit code=1
END 2027-01-01T15-43 1798818218 EXIT 1
QUEUE_TIMEOUTS 0
tests=171 failures=0 errors=0 skipped=0 passed=171
repo line 974/56807 = 1.71%
== selected py tests
START 2027-01-01T15-43 1798818218
============================== 51 passed in 1.24s ==============================
END 2027-01-01T15-43 1798818220 EXIT 0
QUEUE_TIMEOUTS 0
CLOCK 2027-01-01T15-43
```
