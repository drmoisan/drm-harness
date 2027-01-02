# Branch diff scope after the correction

Timestamp: 2027-01-02T18-37
Command: git fetch origin main; git diff --name-status --merge-base origin/main; git status --porcelain
EXIT_CODE: 0
Output Summary:
- git status --porcelain: empty, so there are no untracked or uncommitted paths. The two artifacts of this task and the next are added afterwards inside the feature folder.
- changed paths outside the feature folder: docs/ux-gated-workflow.md (M), scripts/dev_tools/push_down_codex_and_agents_customizations.py (M), scripts/dev_tools/push_down_codex_virtual_resources.py (A), tests/scripts/dev_tools/test_push_down_codex_pack_publication.py (A), tests/scripts/ux-workflow/acceptance/UxAcceptance.Traceability.Tests.ps1 (M).
- every other changed path is under .dev/active/1375-codex-publisher-core-pack-omits-library-folders/.
- every path equals or is matched by a Write Set entry of the main plan.
- the only existing test file changed is the traceability test file; no other publisher's production file changed. No agent-memory path changed.
