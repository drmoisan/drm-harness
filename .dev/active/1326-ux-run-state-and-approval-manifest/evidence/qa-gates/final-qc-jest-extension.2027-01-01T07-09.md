# Final QC: Jest (extension)

Timestamp: 2027-01-01T07-09
Command: `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh jest-extension --coverage --coverageReporters=json-summary --coverageReporters=text-summary --coverageDirectory=SCRATCH/issue-1326-jcov-final3`
EXIT_CODE: 0
Pass type: full
Tier: CURRENT
Restart reason: final loop restarted at P3-T1 after the integration merge (see `final-qc-pester` of this loop)
Trigger files: none
Duration seconds: 51
Head: a8d16c52877ef96be60f87781b8f89926b024233 (code identical to the merge commit 8d28ab1c583ca9037e751036b28d4ae3d1eff174; only files of this feature folder differ)

Output Summary:

- Passing run: 2027-01-01T07-07 UTC. 462 suites passed; 7790 tests passed, 0 failed, 1 skipped (baseline 454 suites, 7606, 0, 1). The increase includes tests that the integration merge added.
- Total: line 80530 of 82361, 97.77% (baseline 97.76%); branch 13049 of 13680, 95.38% (baseline 95.31%).
- The per-file thresholds of `jest.config.cjs`, including those spread from `jest.ux-workflow-coverage.json`, were in force and Jest exited 0.
- Queue timeouts: 0.

| File under `extensions/drm-harness/src/` | Baseline line / branch | Final line / branch |
|---|---|---|
| `mcp-repo-automation-tool-definitions.ts` | 100% / 100% | 100% / 100% |
| `mcp-tool-definitions.ts` | 100% / 100% | 100% / 100% |
| `mcp-tool-inputs.ts` | 94.98% / 95% | 95% / 95% |
| `lib/push-down/codex-agents-customizations.ts` | 98.56% / 95.94% | 98.56% / 95.94% |
| `lib/validate/orchestration-artifacts.ts` | 100% / 97.61% | 100% / 97.64% |
| `lib/validate/ux-state-core.ts` | new file | 100% / 100% |
