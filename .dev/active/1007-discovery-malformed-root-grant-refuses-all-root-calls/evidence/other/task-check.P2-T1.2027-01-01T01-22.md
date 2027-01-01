# Task check P2-T1 (#1007)

Timestamp: 2027-01-01T01-22
Command: env XDG_STATE_HOME=<W>/artifacts/test-state sh <W>/.claude/skills/test-execution-policy/scripts/run-test-suite.sh jest-extension <the 20 selected files below>
EXIT_CODE: 1
ExpectedExitCode: 1
Output Summary: 297 tests in 20 suites, 296 passed, 1 failed. "admits its own grant beside an undecodable neighbour and latches it" passes. The one failure is the permitted P1-T2 `[expect-fail]` test, which now reports the verified capability and lacks only the skip warning that P2-T3 adds.

- Changed files: `extensions/drm-harness/src/discovery-root-grant.ts`, `extensions/drm-harness/test/discovery-root-grant.test.ts`.
- Rule: every `*.test.ts` under `extensions/drm-harness/test/` whose import specifiers name `discovery-root-grant`, `discovery-store-test-helpers`, `repo-automation-service-discovery-agent`, or one of the four test-support modules that import them.
- Selection (in `extensions/drm-harness/test/`): `discovery-authority-provider`, `discovery-authorization.binding`, `discovery-capabilities-session`, `discovery-finalization.refusals`, `discovery-finalization`, `discovery-host-workflow`, `discovery-input-manifest`, `discovery-invocation-record`, `discovery-invocation.refusals`, `discovery-invocation`, `discovery-root-grant.scan`, `discovery-root-grant`, `discovery-sentinel.contract`, `discovery-sentinel`, `mcp-discovery-authority-tools.gate`, `repo-automation-service-discovery-agent.finalize`, `repo-automation-service-discovery-agent`, `repo-automation-service-discovery.doctor`, `repo-automation-service-discovery-identity`, `repo-automation-service-discovery` (each `.test.ts`).
- Static steps on the changed files: `npx prettier --write` exit 0 (unchanged), `npx eslint` exit 0, `npx tsc -p ./ --noEmit` exit 0, `npx tsc -p tsconfig.jest.json --noEmit` exit 0.
