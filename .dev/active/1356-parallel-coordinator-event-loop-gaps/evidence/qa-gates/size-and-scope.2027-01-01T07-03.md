# Size and scope at the reviewed head

Timestamp: 2027-01-01T07-03
Command: git show <merge-base|HEAD>:<path> (byte length) and git diff --name-only <merge-base> HEAD
EXIT_CODE: 0
Output Summary: 45 changed paths at the reviewed head; skill and agent together +3085 bytes; skill limit +3500 bytes holds. This record supersedes the earlier size-and-scope record, which describes an earlier head.

- `.claude/skills/parallel-orchestrate/SKILL.md`: 112691 to 116190 bytes (+3499); bundle copy byte-identical: True
- `.claude/agents/parallel-orchestrator.md`: 30850 to 30436 bytes (-414); bundle copy byte-identical: True
- Contract test file: 499 lines

Changed paths outside the feature folder:
- `.claude/agents/parallel-orchestrator.md`
- `.claude/skills/parallel-orchestrate/SKILL.md`
- `extensions/drm-harness/resources/claude-customizations/.claude/agents/parallel-orchestrator.md`
- `extensions/drm-harness/resources/claude-customizations/.claude/skills/parallel-orchestrate/SKILL.md`
- `extensions/drm-harness/test/lib/validate/parallel-orchestrator-state-core.test.ts`
- `tests/scripts/claude-hooks/validate-orchestrator-output.artifact-type-dispatch.Tests.ps1`
- `tests/scripts/claude-runtime/parallel-coordinator-event-loop-skill-contract.Tests.ps1`
- `tests/scripts/dev_tools/test_validate_parallel_orchestrator_state.py`
