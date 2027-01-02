# CLI publication with the core pack

Timestamp: 2027-01-02T18-05
Command: env -u VIRTUAL_ENV poetry run python -m scripts.dev_tools.push_down_codex_and_agents_customizations --destination SCRATCH/issue-1375-cli-core --packs core
EXIT_CODE: 0
Output Summary:
- destination: an existing, empty folder under SCRATCH.
- comparison by SCRATCH/issue-1375-compare.py: exit 0.
- core.json lists 374 paths; 375 files are present; .codex/lib listed 50, present 50.
- listed-minus-present: empty.
- present-minus-listed: config/orchestration-routing.json, which is a VIRTUAL_RESOURCE_PAIRS destination; no excess outside the pairs.
