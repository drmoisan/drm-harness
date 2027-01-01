# Acceptance criteria check-off (issue #1008)

Timestamp: 2026-12-31T22-31
Command: read of `spec.md` `## Acceptance Criteria` against the evidence listed below
EXIT_CODE: 0
Output Summary: 10 of 10 criteria verified by local evidence and checked off in `spec.md`. No criterion depends on a CI result, so none is pending-CI.

Work mode is `full-bug`, so `spec.md` is the only source. Pester case names are in `DiscoveryCapability.Tests.ps1`, Describe `observation evidence`, and pass in `evidence/regression-testing/pass-after.*.md` and `evidence/qa-gates/pester-final.*.md`.

| AC | Result | Evidence |
|---|---|---|
| 1 acceptance conditions of a `SHELL` deny | PASS | `agent_id`: `rejects a SHELL deny recorded for another agent_id`. Hash: row `wrong-hash` and the letter-case test. Parse and bounds: rows `unparseable`, `future-dated`, `one second in the future`, `one second past the TTL`. Inclusive limits: the exactly-`TtlSeconds` and exactly-at-`Now` tests. The empty-registered-hash condition was confirmed by code inspection and by the no-record test: an empty hash also rejects the sentinel record, so the `SHELL` condition cannot be isolated |
| 2 deficiency naming the reason, unsupported status, attribution unaffected | PASS | six rows of `reports forbidden_tools_denied unsupported for a <Name> SHELL deny while trusted_attribution holds`; `reports one deficiency for each rejected same-agent SHELL deny` |
| 3 no masking of a later valid record | PASS | `accepts a later valid SHELL deny when an earlier same-agent SHELL deny is stale` |
| 4 preserved no-record message | PASS | `keeps the no SHELL deny message when no same-agent SHELL deny exists or the registered hash is empty` |
| 5 fresh matching observations stay supported | PASS | `reports <HostName> supported with three hashed handlers, seven controls and denied probe evidence` for three hosts, and the three hook suites |
| 6 mirrors byte-identical, contract tests pass | PASS | equal SHA-256 values in `evidence/other/task-check.P2-T2.*.md`; `DiscoveryValidation.Manifest.Tests.ps1` in the final Pester gate; `evidence/qa-gates/pytest-contract-final.*.md` |
| 7 new Pester tests with fail-before evidence, no temporary files | PASS | `evidence/regression-testing/fail-before.*.md` (ten named failures); records come from `Add-GateSentinelObservation -Shell` over the in-memory store |
| 8 coverage and size | PASS | 99.5098% against 99.4845% at baseline; 517 lines (`evidence/qa-gates/coverage-delta.*.md`) |
| 9 no writer, schema, Python, TypeScript, or manifest change; other suites pass | PASS | scope list in `evidence/qa-gates/coverage-delta.*.md`; all named suites are in the final Pester gate with 0 failures |
| 10 full PowerShell toolchain pass | PASS | `evidence/qa-gates/final-qc-static-powershell.*.md` and `evidence/qa-gates/pester-final.*.md` |

Pending-CI: none. The CI run on the pull request head is still a merge condition of the repository. It is owned by the orchestrator and is not an acceptance criterion of this spec.
