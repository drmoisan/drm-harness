# Pre-existing gap: Python Codex publisher in pack-selected mode (#1326)

Timestamp: 2027-01-01T04-03
Command: poetry run python -m scripts.dev_tools.push_down_codex_and_agents_customizations --destination SCRATCH/dest-core --packs core
EXIT_CODE: 0
Output Summary: Run before any #1326 implementation change. With `--packs core` the destination `.codex/lib/` holds only the three `codex-routing` files. Nothing is published from `epic-wave`, `development-docs`, or `discovery-validation`, although the Codex `core.json` lists their files. The same command without `--packs` publishes all three directories.

- Cause: `_RoutingConfigFileSystem.__init__` lists stored resources through `ExcludingFileSystem`, which compares the stored path under `extensions/drm-harness/resources/lib/` with the manifest's `.codex/lib/` paths and drops each file when the source root is the repository root.
- Effect on #1326: `.codex/lib/ux-workflow/` is registered by the same pattern, so the Python CLI with `--packs` does not publish it either. Python full-tree mode is unaffected. By code reading, the TypeScript publisher is unaffected in both modes.
- Disposition: outside the scope of #1326, because the correction changes shared publisher behavior. A separate issue is needed; none was filed by this run.
- Related decision: the `profiles/` folder is registered as a second virtual directory pair, because both publishers list only files directly under a virtual root. No publisher logic changes.
