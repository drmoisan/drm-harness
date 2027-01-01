Timestamp: 2027-01-01T09-07
Scope: issue #1292, `Test-OrchestrationGateForeignRepositoryCommand` (condition 3)
Plan change: none. The plan's design text is unchanged; this record holds the addition that the execution delegation required.

## Addition

Condition 3 of the predicate requires, from the command text alone and before the worktree listing or any common-directory read:

1. The text holds no PowerShell stop-parsing token `--%`.
2. Every segment is exactly `git`, one or more `-C <path>` pairs, and then `add` or `commit`. No other git global option, no leading environment assignment, and no other subcommand is admitted.
3. Each selector is quoted as a whole or not at all, and only a space or a tab separates the words up to the subcommand.

## Rationale

The plan's five conditions decide where each segment acts. They do not decide whether git then starts a nested command in the session repository. The three commands below are denied by the gate before the fix and met all five original conditions, so the exit would have allowed them.

- `git -C <other> -c core.editor='git add g' commit`
- `GIT_EDITOR='git add g' git -C <other> commit`
- `git -C <other> commit --% -m 'a | git add g #'`

## Mutation evidence

The predicate was evaluated with and without the addition over the same commands on both surfaces (script `SCRATCH/issue-1292-trial.ps1`; in-memory listing and common directories). Without the addition it returned true for each of the three commands and for these further forms, which were found during implementation. With the addition it returned false for each, with zero listing calls and zero common-directory calls.

- `GIT_CONFIG_COUNT=`, `GIT_CONFIG_KEY_0=`, `GIT_CONFIG_VALUE_0=`, `PATH=`, and any other leading assignment.
- `--exec-path=<path>` and `--namespace=<name>`.
- Subcommands other than `add` and `commit`: `archive -o <session file>`, `submodule foreach`, `rebase --exec`, `commit-tree`.
- `git -C '<other>'add commit`: PowerShell ends the argument at the closing quote and runs `git -C <other> add commit`, while a POSIX shell joins the two parts. With the session root in the quotes, the PowerShell reading acts on the session repository.
- A selector holding a no-break space, which the two shells separate differently.

## Rows

Predicate suites (`tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-foreign.Tests.ps1` and `tests/scripts/codex-hooks/enforce-orchestration-preimplementation-gate-foreign.Tests.ps1`). Every rejecting row asserts zero listing calls and zero common-directory calls.

- `A1 returns true for <Form>`: a wholly quoted selector that holds a space; repeated spaces.
- `A2 returns false for the git option form <Form>`: `-c core.editor` after the selector; `-c core.editor` before the selector; `-c` with another key; `--exec-path=`; `--namespace=`; `-p`.
- `A3 returns false for <Form> even when the target resolver accepts the option`: `--config-env=<x>`; `--config-env <x>`. Condition 1 already rejects this option, so the row mocks the resolver to accept it; only the shape check then rejects.
- `A4 returns false for a leading <Name>= assignment`: `GIT_EDITOR`, `GIT_SEQUENCE_EDITOR`, `GIT_PAGER`, `GIT_SSH_COMMAND`, `GIT_CONFIG_COUNT`, `EDITOR`, `VISUAL`, `PAGER`, `PATH`, `UNRELATED`.
- `A5 returns false for a PowerShell stop-parsing token`.
- `A6 returns false for the foreign subcommand form <Form>`: `rebase --exec`; `submodule foreach` chained after an add; `bisect run`; `archive` into the session root; `commit-tree`.
- `A7 returns false for a selector that <Form>`: PowerShell ends at a closing quote; is quoted in part; holds a no-break space outside quotes.

Gate suites (`tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.ForeignRepository.Tests.ps1` and `tests/scripts/codex-hooks/enforce-orchestration-preimplementation-gate-foreign-repository.Tests.ps1`), with listing and common-directory mocks that would otherwise permit the exit:

- `G19 denies a foreign command that can run a nested command in the session repository (<Form>)`: `-c core.editor`; leading `GIT_EDITOR=`; PowerShell stop-parsing token; `submodule foreach` after an add; selector PowerShell ends at a closing quote. These rows pass before the fix, so the twelve expected failures of [P2-T3] are unchanged.
