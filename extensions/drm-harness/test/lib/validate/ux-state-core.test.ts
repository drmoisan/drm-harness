import { describe, expect, it } from "@jest/globals";
import * as fs from "node:fs";
import * as path from "node:path";

import { validateUxStateText } from "../../../src/lib/validate/ux-state-core";
import { RULE } from "./ux-state-rule-rows";
import {
  approvedGate,
  DELETE,
  type Row,
  stateText,
} from "./ux-state-test-support";

/**
 * Tests of the `ux-state` validator rules (issue #1326, schema S1). The groups,
 * ids, and messages are those of `tests/scripts/dev_tools/test_validate_ux_state.py`;
 * the wrong-type rows are in `ux-state-core-types.test.ts`, and the `rule` row data
 * is in `ux-state-rule-rows.ts`.
 */

const VALID: readonly Row[] = [
  ["minimal", { fixture: DELETE }, []],
  [
    "nullables",
    {
      profile_id: "web-react",
      pending_decision: null,
      blocker_detail: null,
      remaining_questions: [],
      target_refs: [],
      fixture: true,
    },
    [],
  ],
  ["stage-audit_discovery", { stage: "audit_discovery" }, []],
  ["stage-structure", { stage: "structure" }, []],
  ["stage-visual", { stage: "visual" }, []],
  ["stage-interaction", { stage: "interaction" }, []],
  ["stage-handoff", { stage: "handoff" }, []],
  [
    "stage-complete",
    {
      stage: "complete",
      "gates.G1": approvedGate("G1"),
      "gates.G2": approvedGate("G2"),
      "gates.G3": approvedGate("G3"),
      "gates.G4": approvedGate("G4"),
    },
    [],
  ],
  [
    "all-gate-statuses",
    {
      "gates.G1": approvedGate("G1"),
      "gates.G2.status": "in_review",
      "gates.G3.status": "stale",
      "gates.G4.status": "reopened",
    },
    [],
  ],
  [
    "finding-dispositions",
    {
      blocking_findings: [
        { id: "F-1", gate: "G2", disposition: "open" },
        { id: "F-2", gate: "G2", disposition: "resolved" },
        { id: "F-3", gate: "G2", disposition: "accepted" },
      ],
    },
    [],
  ],
  [
    "human-with-pending",
    {
      blocked_reason: "human_decision_required",
      pending_decision: {
        gate: "G1",
        question: "Approve the brief?",
        options: ["approve", "revise"],
      },
    },
    [],
  ],
  ["non-mechanical-null-detail", { blocked_reason: "external_dependency" }, []],
  [
    "last-updated-fractional-seconds",
    { last_updated: "2026-12-31T00:00:00.125Z" },
    [],
  ],
  ["last-updated-leap-day", { last_updated: "2028-02-29T23:59:59Z" }, []],
  ["next-action-no-break-space", { next_action: "\u00a0" }, []],
];

const MISSING_KEY: readonly Row[] = [
  [
    "schema_version",
    { schema_version: DELETE },
    ["UX state missing required key: schema_version."],
  ],
  [
    "artifact_type",
    { artifact_type: DELETE },
    ["UX state missing required key: artifact_type."],
  ],
  [
    "workflow_slug",
    { workflow_slug: DELETE },
    ["UX state missing required key: workflow_slug."],
  ],
  [
    "repository",
    { repository: DELETE },
    ["UX state missing required key: repository."],
  ],
  [
    "profile_id",
    { profile_id: DELETE },
    ["UX state missing required key: profile_id."],
  ],
  [
    "record_root",
    { record_root: DELETE },
    ["UX state missing required key: record_root."],
  ],
  ["stage", { stage: DELETE }, ["UX state missing required key: stage."]],
  ["gates", { gates: DELETE }, ["UX state missing required key: gates."]],
  [
    "pending_decision",
    { pending_decision: DELETE },
    ["UX state missing required key: pending_decision."],
  ],
  [
    "blocked_reason",
    { blocked_reason: DELETE },
    ["UX state missing required key: blocked_reason."],
  ],
  [
    "blocker_detail",
    { blocker_detail: DELETE },
    ["UX state missing required key: blocker_detail."],
  ],
  [
    "remaining_questions",
    { remaining_questions: DELETE },
    ["UX state missing required key: remaining_questions."],
  ],
  [
    "target_refs",
    { target_refs: DELETE },
    ["UX state missing required key: target_refs."],
  ],
  [
    "blocking_findings",
    { blocking_findings: DELETE },
    ["UX state missing required key: blocking_findings."],
  ],
  [
    "next_action",
    { next_action: DELETE },
    ["UX state missing required key: next_action."],
  ],
  [
    "last_updated",
    { last_updated: DELETE },
    ["UX state missing required key: last_updated."],
  ],
];

const GATE_VALUE: readonly Row[] = [
  [
    "status-done",
    { "gates.G1.status": "done" },
    [
      'UX state gates.G1.status must be one of: not_started, in_review, approved, stale, reopened; found: "done".',
    ],
  ],
  [
    "status-case-variant",
    { "gates.G1.status": "Approved" },
    [
      'UX state gates.G1.status must be one of: not_started, in_review, approved, stale, reopened; found: "Approved".',
    ],
  ],
  [
    "approved-without-record-path",
    { "gates.G1": approvedGate("G1"), "gates.G1.approval_record_path": null },
    [
      "UX state gates.G1.approval_record_path is required when status is approved.",
    ],
  ],
  [
    "approved-without-manifest",
    { "gates.G1": approvedGate("G1"), "gates.G1.manifest_sha256": null },
    ["UX state gates.G1.manifest_sha256 is required when status is approved."],
  ],
  [
    "record-path-outside-approvals",
    { "gates.G1.approval_record_path": ".dev/ux/fixture-checkout/G1-1.json" },
    [
      'UX state gates.G1.approval_record_path must start with ".dev/ux/fixture-checkout/approvals/"; found: ".dev/ux/fixture-checkout/G1-1.json".',
    ],
  ],
  [
    "manifest-uppercase",
    {
      "gates.G1.manifest_sha256":
        "BBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBB",
    },
    [
      'UX state gates.G1.manifest_sha256 must be null or 64 lowercase hexadecimal characters; found: "BBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBB".',
    ],
  ],
  [
    "manifest-63-chars",
    {
      "gates.G1.manifest_sha256":
        "bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb",
    },
    [
      'UX state gates.G1.manifest_sha256 must be null or 64 lowercase hexadecimal characters; found: "bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb".',
    ],
  ],
  [
    "manifest-trailing-newline",
    {
      "gates.G1.manifest_sha256":
        "bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb\n",
    },
    [
      'UX state gates.G1.manifest_sha256 must be null or 64 lowercase hexadecimal characters; found: "bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb\\n".',
    ],
  ],
  [
    "depends-on-gate-G5",
    { "gates.G1.depends_on": ["gate:G5"] },
    [
      'UX state gates.G1.depends_on[0] must be "gate:G1" to "gate:G4" or "input:<tag>"; found: "gate:G5".',
    ],
  ],
  [
    "depends-on-empty-input",
    { "gates.G1.depends_on": ["input:"] },
    [
      'UX state gates.G1.depends_on[0] must be "gate:G1" to "gate:G4" or "input:<tag>"; found: "input:".',
    ],
  ],
  [
    "depends-on-whitespace-input",
    { "gates.G1.depends_on": ["input:brief", "input: "] },
    [
      'UX state gates.G1.depends_on[1] must be "gate:G1" to "gate:G4" or "input:<tag>"; found: "input: ".',
    ],
  ],
  [
    "missing-status",
    { "gates.G1.status": DELETE },
    ["UX state gates.G1 missing required key: status."],
  ],
  [
    "missing-approval-record-path",
    { "gates.G1.approval_record_path": DELETE },
    ["UX state gates.G1 missing required key: approval_record_path."],
  ],
  [
    "missing-manifest-sha256",
    { "gates.G1.manifest_sha256": DELETE },
    ["UX state gates.G1 missing required key: manifest_sha256."],
  ],
  [
    "missing-depends-on",
    { "gates.G1.depends_on": DELETE },
    ["UX state gates.G1 missing required key: depends_on."],
  ],
];

const INVARIANT: readonly Row[] = [
  [
    "I1-gate-order",
    { "gates.G2": approvedGate("G2") },
    ["UX state gates.G2 must not be approved before gates.G1 is approved."],
  ],
  [
    "I2-human-without-pending",
    { blocked_reason: "human_decision_required" },
    [
      "UX state pending_decision is required when blocked_reason is human_decision_required.",
    ],
  ],
  [
    "I3-mechanical-without-detail",
    { blocked_reason: "validator_failed" },
    [
      "UX state blocker_detail is required when blocked_reason is the technical failure validator_failed.",
    ],
  ],
  [
    "I4-none-with-pending",
    {
      pending_decision: {
        gate: "G1",
        question: "Approve the brief?",
        options: ["approve", "revise"],
      },
    },
    ["UX state pending_decision must be null when blocked_reason is none."],
  ],
  [
    "I5-complete-unapproved",
    { stage: "complete", "gates.G1": approvedGate("G1") },
    ["UX state stage must not be complete before gates.G2 is approved."],
  ],
];

const TOLERANCE: readonly Row[] = [
  ["unknown-top-level-key", { coordinator_note: { fixture: true } }, []],
];

const RENDERING: readonly Row[] = [
  [
    "error-prefix",
    { stage: DELETE, next_action: "" },
    [
      "UX state missing required key: stage.",
      'UX state next_action must be a non-empty string; found: "".',
    ],
  ],
  [
    "no-python-repr",
    { stage: 'it\'s "new"' },
    [
      'UX state stage must be one of: audit_discovery, structure, visual, interaction, handoff, complete; found: "it\'s \\"new\\"".',
    ],
  ],
  [
    "non-ascii-value",
    { stage: "r\u00e9vision \u2713" },
    [
      'UX state stage must be one of: audit_discovery, structure, visual, interaction, handoff, complete; found: "r\u00e9vision \u2713".',
    ],
  ],
  [
    "lone-surrogate",
    { stage: "\ud800" },
    [
      'UX state stage must be one of: audit_discovery, structure, visual, interaction, handoff, complete; found: "\\ud800".',
    ],
  ],
];

const ROOT: readonly (readonly [
  id: string,
  text: string,
  expected: string[],
])[] = [
  ["array-root", "[]", ["UX state root must be a JSON object."]],
  ["string-root", '"ux-state"', ["UX state root must be a JSON object."]],
  ["null-root", "null", ["UX state root must be a JSON object."]],
  ["invalid-json", '{"schema_version": 1,', ["UX state is not valid JSON."]],
  ["empty-text", "", ["UX state is not valid JSON."]],
  ["nan-literal", '{"schema_version": NaN}', ["UX state is not valid JSON."]],
];

describe("valid", () => {
  it.each(VALID)("%s", (_id, edits, expected) => {
    // Arrange
    const text = stateText(edits);

    // Act
    const errors = validateUxStateText(text);

    // Assert
    expect(errors).toEqual(expected);
  });
});

describe("missing_key", () => {
  it.each(MISSING_KEY)("%s", (_id, edits, expected) => {
    // Arrange
    const text = stateText(edits);

    // Act
    const errors = validateUxStateText(text);

    // Assert
    expect(errors).toEqual(expected);
  });
});

describe("rule", () => {
  it.each(RULE)("%s", (_id, edits, expected) => {
    // Arrange
    const text = stateText(edits);

    // Act
    const errors = validateUxStateText(text);

    // Assert
    expect(errors).toEqual(expected);
  });
});

describe("gate_value", () => {
  it.each(GATE_VALUE)("%s", (_id, edits, expected) => {
    // Arrange
    const text = stateText(edits);

    // Act
    const errors = validateUxStateText(text);

    // Assert
    expect(errors).toEqual(expected);
  });
});

describe("invariant", () => {
  it.each(INVARIANT)("%s", (_id, edits, expected) => {
    // Arrange
    const text = stateText(edits);

    // Act
    const errors = validateUxStateText(text);

    // Assert
    expect(errors).toEqual(expected);
  });
});

describe("tolerance", () => {
  it.each(TOLERANCE)("%s", (_id, edits, expected) => {
    // Arrange
    const text = stateText(edits);

    // Act
    const errors = validateUxStateText(text);

    // Assert
    expect(errors).toEqual(expected);
  });
});

describe("rendering", () => {
  it.each(RENDERING)("%s", (_id, edits, expected) => {
    // Arrange
    const text = stateText(edits);

    // Act
    const errors = validateUxStateText(text);

    // Assert
    expect(errors).toEqual(expected);
  });
});

describe("valid", () => {
  it("schema-version-one-point-zero", () => {
    // Arrange: the raw number keeps its fraction only in the text.
    const text = stateText().replace(
      '"schema_version":1,',
      '"schema_version":1.0,',
    );

    // Act
    const errors = validateUxStateText(text);

    // Assert
    expect(text).toContain('"schema_version":1.0,');
    expect(errors).toEqual([]);
  });
});

describe("root", () => {
  it.each(ROOT)("%s", (_id, text, expected) => {
    // Arrange / Act
    const errors = validateUxStateText(text);

    // Assert
    expect(errors).toEqual(expected);
  });
});

describe("docs", () => {
  it("header-comment-states-contract", () => {
    // Arrange
    const source = fs.readFileSync(
      path.resolve(__dirname, "../../../src/lib/validate/ux-state-core.ts"),
      "utf8",
    );
    const header = source.slice(0, source.indexOf("*/"));
    const keys = Object.keys(JSON.parse(stateText()) as object);

    // Act
    const missing = [...keys, "I1", "I2", "I3", "I4", "I5", "I6"].filter(
      (term) => !header.includes(term),
    );

    // Assert
    expect(missing).toEqual([]);
  });
});
