# Branch diff scope

Timestamp: 2027-01-02T18-06
Command: git diff --name-status 5dcb9339ef5d012be12b24990b7e1d0db2a1c44c
EXIT_CODE: 0
Output Summary:
- the operand is the output of git merge-base origin/main HEAD, run after git fetch origin main.
- untracked files: none (git status --porcelain was empty).
- changed paths outside the feature folder: scripts/dev_tools/push_down_codex_and_agents_customizations.py (M), scripts/dev_tools/push_down_codex_virtual_resources.py (A), tests/scripts/dev_tools/test_push_down_codex_pack_publication.py (A).
- every other changed path is below .dev/active/1375-codex-publisher-core-pack-omits-library-folders/.
- every changed path equals or is matched by a Write Set entry; no other publisher and no existing test file changed; no .claude/agent-memory/ path changed.
- note: origin/main is two commits ahead of the merge base (release 3.0.0, 9d5094026), which the branch does not contain. Those commits change only .codex/config.toml, its bundle copy, and the package.json and package-lock.json files of the extension and MCP server; none overlaps the Write Set.
