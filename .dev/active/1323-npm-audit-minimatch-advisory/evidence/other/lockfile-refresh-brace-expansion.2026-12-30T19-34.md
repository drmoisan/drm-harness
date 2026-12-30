# brace-expansion lock alignment (orchestrator review finding on P1-T2, P1-T3)

Timestamp: 2026-12-30T19-34
Command: npx --yes npm@11 --prefix <manifest dir> update brace-expansion --package-lock-only --ignore-scripts --no-audit --no-fund (root and extensions/drm-harness)
EXIT_CODE: 0
Output Summary: Both lockfiles now lock node_modules/brace-expansion at 5.1.6 (was 5.0.12), which satisfies the ^5.1.6 range declared by minimatch 11.0.31. Supersedes the last bullet of the earlier lockfile-refresh-deviation note, which kept brace-expansion at 5.0.12 under the override.

- Reason: every patched minimatch (11.0.25 or later) declares brace-expansion ^5.1.6; the override ^5.0.12 admits 5.1.6, so the override was not changed.
- Changed per lockfile: node_modules/brace-expansion version, resolved, integrity only.
- balanced-match stays at 4.0.4 (node_modules/brace-expansion/node_modules/balanced-match), which satisfies brace-expansion's ^4.0.2; it did not move.
- No other package moved, and no license field was added or removed in the diff.
