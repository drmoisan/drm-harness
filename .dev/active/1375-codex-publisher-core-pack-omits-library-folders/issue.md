# codex-publisher-core-pack-omits-library-folders (Issue #1375)

- Date captured: 2027-01-01
- Author: repository owner
- Status: Promoted -> .dev/active/1375-codex-publisher-core-pack-omits-library-folders/ (Issue #1375)

> Automation note: Keep the section headings below unchanged; the promotion tooling maps each of them into the GitHub bug issue template.

- Issue: #1375
- Issue URL: https://github.com/drmoisan/drm-harness/issues/1375
- Last Updated: 2027-01-02
- Work Mode: full-bug

## Summary

The Python Codex publisher run with `--packs core` leaves out 19 library files that the core pack manifest lists. It exits 0 and reports nothing missing.

## Environment

- OS/version: Debian, Linux 6.12
- Python version: the repository's Poetry environment
- Command/flags used: `poetry run python -m scripts.dev_tools.push_down_codex_and_agents_customizations --destination <folder> --packs core`
- Data source or fixture: the bundled Codex resources; the publisher file is identical on `main` at `5435fdaaa`

## Steps to Reproduce

1. Publish to an empty folder without `--packs`.
2. Publish to a second empty folder with `--packs core`.
3. Count the files under `.codex/lib/` in both folders and compare them with `pack-manifests/core.json`.

## Expected Behavior

Every `.codex/lib/` file that `core.json` lists is published when the core pack is selected: `codex-routing` 3, `development-docs` 1, `discovery-validation` 14, `epic-wave` 4.

## Actual Behavior

Only the 3 files of `codex-routing` are published. `development-docs` (1), `discovery-validation` (14), and `epic-wave` (4) are missing. The run without `--packs` publishes all 22.

## Logs / Screenshots

- [x] Attached minimal logs or screenshot
- Snippet: `core exit 0: 3 .codex/lib/codex-routing`; `full exit 0: 3 codex-routing, 1 development-docs, 14 discovery-validation, 4 epic-wave`

## Impact / Severity

- [ ] Blocker
- [ ] High
- [x] Medium
- [ ] Low

## Suspected Cause / Notes

The missing folders are those of `VIRTUAL_RESOURCE_DIRECTORIES` in `scripts/dev_tools/push_down_codex_and_agents_customizations.py`; the pairs of `VIRTUAL_RESOURCE_PAIRS` are published. The exact cause is not confirmed. The behavior of the TypeScript publisher with the same selection was not measured. The UX epic (#1325) adds `.codex/lib/ux-workflow` to the same list, so it would be affected too.

## Proposed Fix / Validation Ideas

- [ ] Unit coverage areas: for each pack, every manifest path whose source exists is published, including the library folders
- [ ] Unit coverage areas: a manifest path that is not published causes an explicit error
- [ ] Parity test: the Python and TypeScript publishers select the same files for the same packs
- [ ] Manual verification notes: repeat the steps above and compare the counts

## Next Step

- [ ] Promote to GitHub issue (bug-report template)
- [ ] Move to active fix folder / branch
