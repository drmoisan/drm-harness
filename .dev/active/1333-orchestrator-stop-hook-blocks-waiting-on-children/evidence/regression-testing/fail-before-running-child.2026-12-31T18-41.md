# Fail-before: running-child suite (P1-T1)

Timestamp: 2026-12-31T18-36
Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/claude-hooks/subagentstop-running-child.Tests.ps1
EXIT_CODE: 1
ExpectedExitCode: 1
Output Summary: 62 failed, 1 passed. Every RC case fails with `CommandNotFoundException` for `.claude/hooks/subagentstop-running-child.ps1`, which does not exist yet. The one pass is the isolation probe, which is not an RC row.

Suite: `tests/scripts/claude-hooks/subagentstop-running-child.Tests.ps1`. Fixtures: `tests/fixtures/subagentstop-running-child/agent-child-1.meta.json` and `agent-child-2.meta.json`.

| Row | Failing cases | Test name |
|---|---|---|
| RC-1 | 3 | returns the attributed running child when other entries are completed or failed; returns the attributed running child of a one-element array; returns both ids of two attributed running children |
| RC-2 | 3 | keeps an attributed candidate when the metadata of another is absent, unparseable, unreadable |
| RC-3 | 1 | returns one id and reads once for duplicate entries |
| RC-4 | 8 | returns no ids and reads nothing when agent_id is missing, a number, a one-element array, empty, 129 characters, a path segment, ending in a newline; accepts an agent_id of 128 characters |
| RC-5 | 5 | returns no ids and reads nothing when background_tasks is missing, null, empty, a string, a single object |
| RC-6 | 17 | returns no ids and reads nothing for each no-candidate entry |
| RC-7 | 5 | keeps the valid entry and reads only its metadata beside each malformed entry |
| RC-8 | 7 | returns no ids and reads nothing when agent_transcript_path is missing, blank, a number, a one-element array, with another leaf, with a leaf that differs in case; expands a transcript path that starts with a tilde |
| RC-9 | 7 | returns no ids when the metadata is null, unparseable, with an array root, without parentAgentId, non-string, another parent, differing in case |
| RC-10 | 1 | returns no ids and throws nothing when the reader throws for the only candidate |
| RC-11 | 1 | reads only the metadata file beside the transcript |
| RC-12 | 3 | returns the committed fixture text; returns null for an absent file; attributes child-1 and not child-2 when no reader is supplied |
| RC-13 | 1 | returns no ids for a null envelope |

Task check: formatter check and PSScriptAnalyzer on the new test file, exit 0, 0 findings. An earlier attempt at 18-32 was a queue timeout (exit 75), not a failure.
