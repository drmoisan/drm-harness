# AC-5 matrix: glob 14.0.7 against glob 15.0.20 on three Node versions (P2-T8)

Timestamp: 2026-12-31T18-59
Command: sh SCRATCH/issue-1340-matrix.sh (runs c8, mocha, and vscode-test against the pre-change lockfile install in SCRATCH/issue-1340-glob14 holding glob 14.0.7, and against the worktree node_modules holding glob 15.0.20, each on Node 20.19.2, 20.20.0, and 26.13.0 through npx node@<version>); output in SCRATCH/issue-1340-matrix.txt, re-run independently into SCRATCH/issue-1340-matrix-rerun.txt with an identical result
EXIT_CODE: 0 (comparison version Node 20.20.0: c8, mocha, and vscode-test each exit 0 on glob 15.0.20 with file sets equal to glob 14.0.7; the script itself exits 0)
Output Summary: On Node 20.20.0 all three tools exit 0 on glob 15.0.20 and discover the same files as on glob 14.0.7. The other two Node versions fail identically before and after the change, so they do not indicate a glob 15 regression. This artifact supersedes the Node 20.19.2-only reading of glob-consumers.2026-12-31T18-56.md in this folder, which is left unchanged.

## Failures that exist before the change

1. vscode-test exits 1 on Node 20.19.2 on glob 14.0.7 (before the change) and on glob 15.0.20 (after). Error: ERR_REQUIRE_CYCLE_MODULE, raised when c8's CommonJS test-exclude require()s an ESM-only package already in the loader cycle (minimatch before the change, glob after). Node 20.20.0 loads the cycle without error.
2. c8 exits 1 on Node 26.13.0 on glob 14.0.7 (before the change) and on glob 15.0.20 (after). Error: "ReferenceError: require is not defined in ES module scope", a yargs ES-module error unrelated to glob.

Both failures are present in the pre-change install, so neither is caused by this change.

## Why Node 20.20.0 is the comparison version

The P0-T6 baseline (evidence/baseline/glob-consumers.2026-12-31T18-33.md) ran vscode-test on Node 20.19.2, where it fails and has no discovered file set, so no 20.19.2 comparison of discovered files is possible for that tool. Node 20.20.0 is the one tested version on which all three tools exit 0 on both glob versions, so it is the only version that yields a file-set comparison for every tool. Node 20.20.0 is within the Node 20 line that glob 15 supports.

## Matrix (6 rows: 2 glob versions x 3 Node versions)

| glob | Node | c8 exit | c8 files | mocha exit | mocha | vscode-test exit | vscode-test files |
|---|---|---|---|---|---|---|---|
| 14.0.7 | 20.19.2 | 0 | a.js, b.js, c.js, run.js | 0 | 3 passing | 1 (ERR_REQUIRE_CYCLE_MODULE) | none |
| 14.0.7 | 20.20.0 | 0 | a.js, b.js, c.js, run.js | 0 | 3 passing | 0 | test/a.test.js, test/b.test.js, test/sub.test.js |
| 14.0.7 | 26.13.0 | 1 (require is not defined in ES module scope) | none | 0 | 3 passing | 0 | test/a.test.js, test/b.test.js, test/sub.test.js |
| 15.0.20 | 20.19.2 | 0 | a.js, b.js, c.js, run.js | 0 | 3 passing | 1 (ERR_REQUIRE_CYCLE_MODULE) | none |
| 15.0.20 | 20.20.0 | 0 | a.js, b.js, c.js, run.js | 0 | 3 passing | 0 | test/a.test.js, test/b.test.js, test/sub.test.js |
| 15.0.20 | 26.13.0 | 1 (require is not defined in ES module scope) | none | 0 | 3 passing | 0 | test/a.test.js, test/b.test.js, test/sub.test.js |

Tools: c8 `--all --src src --reporter=text node run.js`; mocha `--dry-run 'test/**/*.test.js'`; vscode-test `--config .vscode-test.mjs --list-configuration`. Fixture under SCRATCH, never in the tree.

## Comparison

- Per Node version, every row of glob 15.0.20 equals the row of glob 14.0.7: same exit codes, same file sets, same passing count, same error class.
- Node 20.20.0: glob 15.0.20 gives EXIT_CODE 0 for c8, mocha, and vscode-test, with file sets equal to glob 14.0.7 (c8: a.js, b.js, c.js, run.js; mocha: 3 passing; vscode-test: test/a.test.js, test/b.test.js, test/sub.test.js).
- Installed glob version on the post-change install: 15.0.20 (15.0.14 or later required).
