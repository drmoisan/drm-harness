# Preflight Fixes

Timestamp: 2026-12-31T17-21
Plan: .dev/active/1335-prevent-recurring-review-findings/plan.2026-12-31T11-49.md

- PREFLIGHT-FIX: ## Design Decisions (D7) | wording precision | Rule (2) named the `Severity:` field without saying which word decides when the field holds two, as in the recorded value "Blocking (Medium)", or none, as in "FAIL". It now names the first severity word in the field. A field with no severity word falls through to the later rules.
- PREFLIGHT-FIX: ## Rule and Test Inventory (RF-NOT-BLOCKING) | wording precision | The undelimited row "F1 — High load drops x" is not blocking only outside a section, because D7 (6) makes the same item blocking inside one. The row now states "outside a section".
- PREFLIGHT-FIX: ## Rule and Test Inventory (RF-BLOCKING) | wording precision | The delimited titles are now stated to be outside a section. Inside one, D7 (6) gives blocking without D7 (3), so the row could not fail.
