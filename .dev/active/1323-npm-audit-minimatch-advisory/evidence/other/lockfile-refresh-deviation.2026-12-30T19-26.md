# Lockfile refresh note (P1-T2, P1-T3)

Timestamp: 2026-12-30T19-26
Command: npx --yes npm@11 --prefix <manifest dir> update minimatch --package-lock-only --ignore-scripts --no-audit --no-fund (root and extensions/drm-harness)
EXIT_CODE: 0
Output Summary: Both refreshes changed 8 lines per lockfile. The narrowing path was not needed: no unrelated package moved and no license field changed.

Changed lines per lockfile:
- node_modules/minimatch: 11.0.10 to 11.0.31 (version, resolved, integrity), satisfying the override ^11.0.25.
- minimatch dependency fields: @isaacs/nonrecursive-glob-match ^1.1.0 to ^1.1.14 and brace-expansion ^5.0.12 to ^5.1.6 (dependency ranges declared by minimatch 11.0.31).
- node_modules/@isaacs/nonrecursive-glob-match: 1.1.0 to 1.1.14 (version, resolved, integrity). This is a dependency of the new minimatch whose declared range ^1.1.14 requires the change, so it is the deviation recorded as the plan permits.
- node_modules/brace-expansion stays at 5.0.12: the brace-expansion override ^5.0.12 in package.json governs the resolved version, so the ^5.1.6 range recorded under minimatch does not move it.
