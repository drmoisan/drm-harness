/**
 * Fixture builders shared by the `ux-state` validator tests (issue #1326).
 *
 * Every payload is a labeled fixture: it carries `"fixture": true` and
 * `fixture-` prefixed identifiers. The rows of the test files use the same
 * group names and ids as `tests/scripts/dev_tools/test_validate_ux_state.py`.
 */

/** Marks a key that an edit removes instead of replacing. */
export const DELETE = "$DELETE";

const FIXTURE_SHA256 = "b".repeat(64);

/** Edits of the valid fixture: dotted key path to the new value, or to `DELETE`. */
export type Edits = Readonly<Record<string, unknown>>;

/** One table row: id, edits of the valid fixture, and the expected errors. */
export type Row = readonly [id: string, edits: Edits, expected: string[]];

/** Return a gate that has not been started. */
export function openGate(): Record<string, unknown> {
  return {
    status: "not_started",
    approval_record_path: null,
    manifest_sha256: null,
    depends_on: [],
  };
}

/** Return an approved fixture gate with both bindings and its preceding-gate tag. */
export function approvedGate(gate: string): Record<string, unknown> {
  const number = Number(gate.slice(1));
  return {
    status: "approved",
    approval_record_path: `.dev/ux/fixture-checkout/approvals/${gate}-1.json`,
    manifest_sha256: FIXTURE_SHA256,
    depends_on: number === 1 ? [] : [`gate:G${number - 1}`],
  };
}

/** Return the JSON text of the valid fixture state with the edits applied in order. */
export function stateText(edits: Edits = {}): string {
  const state: Record<string, unknown> = {
    schema_version: 1,
    artifact_type: "ux-state",
    workflow_slug: "fixture-checkout",
    repository: "fixture-owner/fixture-app",
    profile_id: null,
    record_root: ".dev/ux/fixture-checkout/",
    stage: "audit_discovery",
    gates: {
      G1: openGate(),
      G2: openGate(),
      G3: openGate(),
      G4: openGate(),
    },
    pending_decision: null,
    blocked_reason: "none",
    blocker_detail: null,
    remaining_questions: ["Which widths are in scope?"],
    target_refs: ["src/checkout"],
    blocking_findings: [],
    next_action: "Interview the owner for the brief.",
    last_updated: "2026-12-31T00:00:00Z",
    fixture: true,
  };
  for (const [path, value] of Object.entries(edits)) {
    const keys = path.split(".");
    const last = keys.pop() ?? "";
    let target = state;
    for (const key of keys) {
      target = target[key] as Record<string, unknown>;
    }
    if (value === DELETE) {
      delete target[last];
    } else {
      target[last] = structuredClone(value);
    }
  }
  return JSON.stringify(state);
}
