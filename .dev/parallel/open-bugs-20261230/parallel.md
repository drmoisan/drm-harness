---
parallel: open-bugs-20261230
mode: open
max_concurrency: 4
created_at: "2026-12-31T15:46:48Z"
items:
  - issue_num: 1008
    feature_folder: ".dev/active/1008-discovery-shell-deny-observation-lacks-hash-ttl-checks"
    kind: bug
    state: prepared
    blast_radius:
      paths:
        - ".claude/lib/discovery-validation/DiscoveryCapability.psm1"
        - "artifacts/pester/**"
        - "artifacts/test-execution/**"
        - "extensions/drm-harness/resources/claude-customizations/.claude/lib/discovery-validation/DiscoveryCapability.psm1"
        - "extensions/drm-harness/resources/lib/discovery-validation/DiscoveryCapability.psm1"
        - "schemas/discovery/v2/host-observation.schema.json"
        - "scripts/powershell/PoshQC/settings/pssa.settings.psd1"
        - "tests/scripts/claude-lib/discovery-validation/DiscoveryCapability.Tests.ps1"
        - "tests/scripts/claude-lib/discovery-validation/DiscoveryGate.TestSupport.ps1"
        - "tests/scripts/dev_tools/test_discovery_publication_contracts.py"
        - "tests/scripts/dev_tools/test_push_down_claude_resource_contracts.py"
        - "tests/scripts/dev-tools/Test-DiscoveryHostCapability.Entry.Tests.ps1"
      modules:
        - "poshqc"
        - "schemas"
      shared_surfaces: []
      contracts:
        - "SHELL"
        - "forbidden_tools_denied"
      source: declared
      computed_at: "2026-12-31T20:14:49Z"
  - issue_num: 1230
    feature_folder: ".dev/active/1230-docs-findings-limit-envelope-schema"
    kind: bug
    state: prepared
    blast_radius:
      paths:
        - ".claude/lib/docs/DocsFinding.psm1"
        - ".claude/lib/docs/schemas/v1/docs-command-envelope.schema.json"
        - ".dev/active/1230-docs-findings-limit-envelope-schema/research/2026-12-30T19-00-docs-findings-limit-envelope-schema-research.md"
        - ".dev/active/1230-docs-findings-limit-envelope-schema/spec.md"
        - "extensions/drm-harness/resources/claude-customizations/.claude/lib/docs/DocsFinding.psm1"
        - "scripts/powershell/PoshQC/settings/pssa.settings.psd1"
        - "tests/scripts/claude-lib/docs/DocsFinding.Tests.ps1"
        - "tests/scripts/claude-lib/docs/DocsSchemaContract.Tests.ps1"
        - "tests/scripts/dev_tools/test_push_down_claude_pack_manifest_completeness.py"
        - "tests/scripts/dev_tools/test_push_down_claude_resource_contracts.py"
        - "tests/scripts/dev_tools/test_push_down_pack_manifest_dependency_closure.py"
      modules:
        - "poshqc"
      shared_surfaces: []
      contracts:
        - "FINDINGS_LIMIT"
        - "error"
        - "surface-delta"
        - "validate-profile"
        - "warning"
      source: declared
      computed_at: "2026-12-31T20:14:49Z"
  - issue_num: 1301
    feature_folder: ".dev/active/1301-records-leg-zero-byte-checkpoint-read-as-absent"
    kind: bug
    state: prepared
    blast_radius:
      paths:
        - ".claude/hooks/enforce-completion-consistency.ps1"
        - ".claude/hooks/enforce-model-routing-receipt-records.ps1"
        - ".claude/hooks/enforce-model-routing-receipt.ps1"
        - ".dev/active/1296-records-only-changes-blocked-by-gates/spec.md"
        - "config/poshqc-coverage.json"
        - "extensions/drm-harness/resources/claude-customizations/.claude/hooks/enforce-model-routing-receipt-records.ps1"
        - "scripts/powershell/PoshQC/settings/pssa.settings.psd1"
        - "tests/scripts/claude-hooks/enforce-model-routing-receipt.RecordsLeg.Tests.ps1"
        - "tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-records.Parity.Tests.ps1"
        - "tests/scripts/claude-runtime/records-only-route-skill-contract.Tests.ps1"
        - "tests/scripts/dev_tools/test_push_down_claude_pack_manifest_completeness.py"
        - "tests/scripts/dev_tools/test_push_down_claude_resource_contracts.py"
        - "tests/scripts/dev_tools/test_push_down_pack_manifest_dependency_closure.py"
      modules:
        - "config"
        - "poshqc"
      shared_surfaces: []
      contracts: []
      source: declared
      computed_at: "2026-12-31T20:14:49Z"
pair_decisions:
  - a: 1008
    b: 1230
    reasons:
      - path_overlap
      - module_overlap
    hard: false
    cost: 10
    benefit: 90
    verdict: tolerated
  - a: 1008
    b: 1301
    reasons:
      - path_overlap
      - module_overlap
    hard: false
    cost: 10
    benefit: 45
    verdict: tolerated
  - a: 1230
    b: 1301
    reasons:
      - path_overlap
      - module_overlap
    hard: false
    cost: 10
    benefit: 45
    verdict: tolerated
---

# Parallel Run: open-bugs-20261230

Objective: fix open GitHub issues labeled bug. This generation runs three items concurrently: #1008, #1230, and #1301. The mode is open, so further items can be admitted with /parallel-add.

Not in this manifest:

- #1007: halted at preflight during the 2026-12-31 re-plan. Do not admit it from its pushed branch until a revised plan clears preflight.
- #1287 and #1293: deferred; likely sequential with each other.
- #1291, #1292, and #1307: deferred until #1333 and #1334 merge.
- #1331: deferred; it still needs preparation.
- #1298: deferred earlier; its preparation has not cleared.
- #1288: merged (PR #1338). #1082: dropped; already fixed by PR #1083.
