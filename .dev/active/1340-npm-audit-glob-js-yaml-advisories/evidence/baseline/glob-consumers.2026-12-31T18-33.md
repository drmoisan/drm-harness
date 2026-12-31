# AC-5 baseline on glob 14.0.7 (P0-T6)

Timestamp: 2026-12-31T18-33
Command: sh SCRATCH/issue-1340-x-ac5.sh base (three operations run from a scratch fixture folder with root node_modules/.bin tools: c8, mocha, vscode-test)
EXIT_CODE: 1
Output Summary: Installed glob 14.0.7 (root node_modules). c8 exit 0 and mocha exit 0 discover the expected files. vscode-test exits 1 already at baseline with ERR_REQUIRE_CYCLE_MODULE: Node 20.19.2 cannot require() the ESM-only minimatch 11.0.31 (root override) in a cycle from c8's nested test-exclude, loaded by @vscode/test-cli. The failure precedes any glob call and exists before the change, so it is not a glob 15 regression.

Fixture (under SCRATCH, never in the tree): src/a.js, src/b.js, src/sub/c.js; test/a.test.js, test/b.test.js, test/sub.test.js; run.js; .vscode-test.mjs with files test/**/*.test.js.

| Tool | Command | EXIT_CODE | glob installed | Files discovered |
|---|---|---|---|---|
| c8 11.0.0 | c8 --all --src src --reporter=text node run.js | 0 | 14.0.7 | src/a.js, src/b.js, src/sub/c.js (all shown at 0% with --all), plus run.js |
| mocha 12.0.3 | mocha --dry-run 'test/**/*.test.js' | 0 | 14.0.7 | 3 specs: a, b, c (3 passing) |
| @vscode/test-cli 0.0.16 | vscode-test --config .vscode-test.mjs --list-configuration | 1 | 14.0.7 | none: ERR_REQUIRE_CYCLE_MODULE at load, before configuration discovery |
