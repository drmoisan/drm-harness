# Preflight Fixes: Remediation Plan, Cycle 1

Timestamp: 2027-01-01T08-30
Plan: `.dev/active/1336-task-context-and-risk-scaled-process/remediation-plan.2027-01-01T08-19.md`

1. P1-T2 | literal formatting | States that the note's frontmatter `description` omits the `##` heading, which an unquoted YAML value reads as a comment. The asserted text of the memory row is unchanged.
2. P1-T3 | citation correction | The copy-comparison tests named under "Existing tests" are four; added the byte-identity test of `claude-config-carriage.test.ts`.
3. P1-T4 and R-004 | wrong inventory row | `ProcessReductionChain.Ledger.Tests.ps1` does not fail when a changed file is absent from both the ledger list and the patch. P1-T4 now extends the `Required` list of the `RSR-LEDGER-ENTRY` row with the five paths, with a `Context:` block and acceptance, and R-004 names that row.
4. P1-T5 | missing test in the gate selection | Added `OrchestratorStateRoutingMatrix` and `legacy-codex-hook-contracts` (Pester) and `orchestrator-state-routing.promotion-type`, `orchestrator-state-promotion-type-parity`, `codex-discovery-routing`, and `claude-config-carriage` (Jest), which read a repository copy of the routing configuration.
5. P1-T5 | path citation | Added the `push-down/` prefix to `push-down-bundle-manifest-completeness` and `push-down-harness.real-bundle`.

Validation after the edits: `python -m scripts.dev_tools.validate_orchestration_artifacts plan` on the plan exited 0.
