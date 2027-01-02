# Sync check after the merge of #1386 (issue #1385, P2-T1)

Timestamp: 2027-01-02T14-59
Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath <the selection below>; the same launcher with pytest and jest; the format, lint, and type-check steps of each language
EXIT_CODE: 0
Duration seconds: 56
Output Summary: every stage passes in one pass on commit aa59c9949c9ac91c3f29e1b22748332521ca3265. Pester 7689 passed, 0 failed, 0 skipped; pytest 81 passed, 0 failed; Jest 14 passed, 0 failed.

Static stages:

| Language | Format | Lint | Type check |
| --- | --- | --- | --- |
| PowerShell | exit 0, 0 of 56 files to rewrite (each PowerShell file that either side changed) | exit 0, 0 findings | none for this language |
| Python | black exit 0 | ruff exit 0 | pyright exit 0 |
| TypeScript | prettier exit 0 | eslint exit 0 | tsc exit 0 for both project files |

- Generated files: `Invoke-HarnessGeneration.ps1 -Check` exit 0, no drift; `generate_codex_agent_variants --check` exit 0.
- Pester selection: that of the Phase 1 gate, and the suites of the paths that the merge brought: both `enforce-ux-write-boundary.ApprovedGates` suites (425 passed), `ux-write-boundary-policy`, `ux-write-boundary-path-match`, the `ux-evidence` library suites, `ux-review-corrections-text-contract`, `record-subagent-routing-attestation.UxState`, the other suites that name the Codex routing attestation hook (`codex-epic-runtime-contracts`, `discovery-capability`, `discovery-start`, `epic-child-launch-attestation`, `epic-provenance`, `model-profile-attestation`, `subagent-attestation-command`, `subagent-attestation-persistence`), `DiscoveryCapability`, and `HarnessHookParity.RepoGate`. `enforcement-hooks-no-python-invocation` (46) and `test-name-uniqueness` (5) are included.
- pytest and Jest selections: those of the Phase 1 gate.
