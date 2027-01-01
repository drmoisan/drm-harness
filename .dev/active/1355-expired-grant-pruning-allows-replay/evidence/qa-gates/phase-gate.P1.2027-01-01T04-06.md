# Phase gate P1 (P1-T6)

Timestamp: 2027-01-01T04-06
Command: npx prettier --check, npm run lint, npm run typecheck, then the launcher suites jest-extension and pytest over the union
EXIT_CODE: 0
Output Summary: One clean pass. 138 Jest tests and 32 pytest tests passed, 0 failed. No expected failure remains.

The next phase is the final phase, so the gate ran inline.

| Stage | Command | Exit code | Result |
|---|---|---|---|
| 1 Format | `npx prettier --check` with the globs of the `format` script | 0 | 0 files to rewrite |
| 2 Lint | `npm run lint` | 0 | 822 files, 0 errors, 0 warnings |
| 3 Type check | `npm run typecheck` | 0 | 0 errors |
| 4 Architecture boundaries | none | n/a | The repository has no `dependency-cruiser` configuration |
| 5 Unit tests, Jest | launcher `jest-extension` with the union | 0 | 9 suites, 138 passed |
| 5 and 6 Unit and contract tests, pytest | launcher `pytest` with the union | 0 | 32 passed |

Union (rule: the test files that each task check of P1-T1 to P1-T5 selected):

- Jest: `discovery-root-grant.interleaving`, `discovery-root-grant.scan`, `discovery-root-grant`, `repo-automation-service-discovery-agent`, `repo-automation-service-discovery-agent.finalize`, `repo-automation-service-discovery`, `repo-automation-service-discovery-identity`, `mcp-discovery-authority-tools.gate`, `repo-automation-service-discovery.doctor`
- pytest: `tests/scripts/dev_tools/test_discovery_documentation_contracts.py`

The phase changes no Python and no PowerShell file, so no static stage of those languages applies.
