Timestamp: 2027-01-02T15-29
Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh jest-extension <the 29 test files listed below> --verbose
EXIT_CODE: 0
Output Summary:
- Tests: 29 files passed, 273 tests passed, 0 failed.
- Both tests of `registered-command-ids.test.ts` pass, with the previous extension absent and installed (pass-after of P1-T1).
- `npm run lint`: exit 0, 0 findings. `npm run typecheck` (includes `typecheck:test`): exit 0, 0 errors. Prettier check over the `format` globs: exit 0, all files formatted.
- Search of `extensions/drm-harness/src` and `extensions/drm-harness/test` for `LEGACY_COMMAND_SUFFIXES`, `LEGACY_COMMAND_IDS`, `LEGACY_EXTENSION_ID`, and `command-aliases`: 0 matches.
- Case-insensitive search for `alias` in `extensions/drm-harness/src/legacy-identity/` and `extensions/drm-harness/src/extension.ts`: 0 matches.

Changed files: the files of task P1-T2 in the plan (11 modified or deleted under `src/` and `test/`, and `jest.legacy-identity-coverage.json`).

Selection rule: every test file under `extensions/drm-harness/test` that imports or names a changed module, the harness, or the doubles. `extension.integration.test.ts` and `extension.collect-commit-context.integration.test.ts` are left out because the integration lane runs in CI only.

- `test/claude-worktree-session-command.test.ts`
- `test/codex-worktree-session-command.test.ts`
- `test/discovery-artifact-commands.test.ts`
- `test/extension.collect-commit-context-inprocess.test.ts`
- `test/extension.collect-pr-context-gh-resolution.test.ts`
- `test/extension.collect-pr-context.test.ts`
- `test/extension.discovery-commands.test.ts`
- `test/extension.legacy-identity-wiring.test.ts`
- `test/extension.list-mcp-tools.test.ts`
- `test/extension.new-active-feature-folder-inprocess.test.ts`
- `test/extension.new-active-feature-folder.test.ts`
- `test/extension.new-potential-bug-entry-inprocess.test.ts`
- `test/extension.potential-to-issue.test.ts`
- `test/extension.push-down-claude-customizations.test.ts`
- `test/extension.resolve-atomic-plan-prompt.test.ts`
- `test/extension.resolve-hard-lock-prompt.test.ts`
- `test/extension.resolve-policy-audit-template.test.ts`
- `test/extension.run-poshqc-commands.test.ts`
- `test/extension.run-poshqc-suite.test.ts`
- `test/extension.test.ts`
- `test/extension.workflow-commands.test.ts`
- `test/legacy-identity/guard-marker.test.ts`
- `test/legacy-identity/legacy-identity-activation.test.ts`
- `test/legacy-identity/legacy-identity-coverage.test.ts`
- `test/legacy-identity/legacy-identity-map.test.ts`
- `test/legacy-identity/readme-deprecation-note.test.ts`
- `test/legacy-identity/registered-command-ids.test.ts`
- `test/legacy-identity/settings-migration-plan.test.ts`
- `test/legacy-identity/settings-migration.test.ts`
