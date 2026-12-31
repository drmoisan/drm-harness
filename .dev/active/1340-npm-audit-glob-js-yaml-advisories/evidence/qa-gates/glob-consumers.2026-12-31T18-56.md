# AC-5 on glob 15.0.20 (P2-T8)

Timestamp: 2026-12-31T18-56
Command: sh SCRATCH/issue-1340-x-ac5.sh post (same fixture and three operations as the baseline, root node_modules installed from the refreshed lockfile)
EXIT_CODE: 1
Output Summary: Installed glob 15.0.20. c8 exit 0 and mocha exit 0 with discovered file sets equal to the baseline. vscode-test exit 1, the same exit code and error class as the baseline (ERR_REQUIRE_CYCLE_MODULE on Node 20.19.2), so the P2-T8 acceptance (EXIT_CODE 0 for each tool) is NOT met for @vscode/test-cli. At baseline the cycle error named the ESM-only minimatch 11.0.31 (c8's nested test-exclude, line 5, after glob 14 loaded); after the change it names glob 15.0.20 (dist/esm/index.min.js, the module-sync export, line 4 of the same file). Both failures arise when @vscode/test-cli loads c8's CommonJS test-exclude, which require()s an ESM-only package that is already in the loader cycle. The failure exists before the change and is not caused by glob 15 alone; removing glob 15 would leave the minimatch failure.

| Tool | Command | EXIT_CODE | glob installed | Files discovered | Baseline equal |
|---|---|---|---|---|---|
| c8 11.0.0 | c8 --all --src src --reporter=text node run.js | 0 | 15.0.20 | src/a.js, src/b.js, src/sub/c.js (0% with --all), plus run.js | yes |
| mocha 12.0.3 | mocha --dry-run 'test/**/*.test.js' | 0 | 15.0.20 | 3 specs: a, b, c (3 passing) | yes |
| @vscode/test-cli 0.0.16 | vscode-test --config .vscode-test.mjs --list-configuration | 1 | 15.0.20 | none: ERR_REQUIRE_CYCLE_MODULE at load | same failure as baseline |
