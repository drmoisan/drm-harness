"""Row data of the ``rule`` group of the ``ux-state`` validator tests (issue #1326).

Each row edits one value of the valid fixture state so that it breaks its key
rule, and lists the exact expected errors. ``test_validate_ux_state.py`` runs them.
"""

from __future__ import annotations

from tests.scripts.dev_tools.ux_state_test_support import (
    DELETE,
    Row,
    open_gate,
)

RULE: tuple[Row, ...] = (
    (
        "schema-version-2",
        {"schema_version": 2},
        ["UX state schema_version must be 1; found: a number."],
    ),
    (
        "schema-version-bool",
        {"schema_version": True},
        ["UX state schema_version must be 1; found: true."],
    ),
    (
        "artifact-type-orchestrator-state",
        {"artifact_type": "orchestrator-state"},
        ['UX state artifact_type must be "ux-state"; found: "orchestrator-state".'],
    ),
    (
        "workflow-slug-uppercase",
        {
            "workflow_slug": "Fixture-checkout",
            "record_root": ".dev/ux/Fixture-checkout/",
        },
        [
            (
                "UX state workflow_slug must be kebab-case (lowercase letters and "
                'digits separated by single hyphens); found: "Fixture-checkout".'
            )
        ],
    ),
    (
        "workflow-slug-double-hyphen",
        {
            "workflow_slug": "fixture--checkout",
            "record_root": ".dev/ux/fixture--checkout/",
        },
        [
            (
                "UX state workflow_slug must be kebab-case (lowercase letters and "
                'digits separated by single hyphens); found: "fixture--checkout".'
            )
        ],
    ),
    (
        "workflow-slug-leading-hyphen",
        {"workflow_slug": "-fixture", "record_root": ".dev/ux/-fixture/"},
        [
            (
                "UX state workflow_slug must be kebab-case (lowercase letters and "
                'digits separated by single hyphens); found: "-fixture".'
            )
        ],
    ),
    (
        "workflow-slug-trailing-hyphen",
        {"workflow_slug": "fixture-", "record_root": ".dev/ux/fixture-/"},
        [
            (
                "UX state workflow_slug must be kebab-case (lowercase letters and "
                'digits separated by single hyphens); found: "fixture-".'
            )
        ],
    ),
    (
        "workflow-slug-non-ascii",
        {
            "workflow_slug": "fixture-caf\u00e9",
            "record_root": ".dev/ux/fixture-caf\u00e9/",
        },
        [
            (
                "UX state workflow_slug must be kebab-case (lowercase letters and "
                'digits separated by single hyphens); found: "fixture-caf\xe9".'
            )
        ],
    ),
    (
        "workflow-slug-trailing-newline",
        {
            "workflow_slug": "fixture-checkout\n",
            "record_root": ".dev/ux/fixture-checkout\n/",
        },
        [
            (
                "UX state workflow_slug must be kebab-case (lowercase letters and "
                'digits separated by single hyphens); found: "fixture-checkout\\n".'
            )
        ],
    ),
    (
        "repository-empty",
        {"repository": ""},
        ['UX state repository must be a non-empty string; found: "".'],
    ),
    (
        "repository-whitespace",
        {"repository": " \t\n\r\u000b\f"},
        [
            (
                'UX state repository must be a non-empty string; found: " '
                '\\t\\n\\r\\u000b\\f".'
            )
        ],
    ),
    (
        "profile-id-empty",
        {"profile_id": ""},
        ['UX state profile_id must be null or a non-empty string; found: "".'],
    ),
    (
        "record-root-mismatch",
        {"record_root": ".dev/ux/fixture-other/"},
        [
            (
                'UX state record_root must be ".dev/ux/fixture-checkout/"; found: '
                '".dev/ux/fixture-other/".'
            )
        ],
    ),
    (
        "stage-unknown",
        {"stage": "review"},
        [
            (
                "UX state stage must be one of: audit_discovery, structure, visual, "
                'interaction, handoff, complete; found: "review".'
            )
        ],
    ),
    (
        "stage-case-variant",
        {"stage": "Visual"},
        [
            (
                "UX state stage must be one of: audit_discovery, structure, visual, "
                'interaction, handoff, complete; found: "Visual".'
            )
        ],
    ),
    (
        "gates-missing-G4",
        {"gates.G4": DELETE},
        ["UX state gates must have exactly the keys G1, G2, G3, G4."],
    ),
    (
        "gates-extra-G5",
        {"gates.G5": open_gate()},
        ["UX state gates must have exactly the keys G1, G2, G3, G4."],
    ),
    (
        "gates-key-case-variant",
        {"gates.G1": DELETE, "gates.g1": open_gate()},
        ["UX state gates must have exactly the keys G1, G2, G3, G4."],
    ),
    (
        "pending-decision-gate-G5",
        {
            "blocked_reason": "human_decision_required",
            "pending_decision": {
                "gate": "G5",
                "question": "Approve the brief?",
                "options": ["approve", "revise"],
            },
        },
        [
            (
                "UX state pending_decision.gate must be one of: G1, G2, G3, G4; found: "
                '"G5".'
            )
        ],
    ),
    (
        "pending-decision-question-empty",
        {
            "blocked_reason": "human_decision_required",
            "pending_decision": {
                "gate": "G1",
                "question": "",
                "options": ["approve", "revise"],
            },
        },
        ['UX state pending_decision.question must be a non-empty string; found: "".'],
    ),
    (
        "pending-decision-options-empty",
        {
            "blocked_reason": "human_decision_required",
            "pending_decision": {
                "gate": "G1",
                "question": "Approve the brief?",
                "options": [],
            },
        },
        ["UX state pending_decision.options must not be empty."],
    ),
    (
        "pending-decision-option-empty-string",
        {
            "blocked_reason": "human_decision_required",
            "pending_decision": {
                "gate": "G1",
                "question": "Approve the brief?",
                "options": ["approve", ""],
            },
        },
        [
            (
                "UX state pending_decision.options[1] must be a non-empty string; "
                'found: "".'
            )
        ],
    ),
    (
        "pending-decision-missing-gate",
        {
            "blocked_reason": "human_decision_required",
            "pending_decision": {
                "question": "Approve the brief?",
                "options": ["approve", "revise"],
            },
        },
        ["UX state pending_decision missing required key: gate."],
    ),
    (
        "pending-decision-missing-question",
        {
            "blocked_reason": "human_decision_required",
            "pending_decision": {"gate": "G1", "options": ["approve", "revise"]},
        },
        ["UX state pending_decision missing required key: question."],
    ),
    (
        "pending-decision-missing-options",
        {
            "blocked_reason": "human_decision_required",
            "pending_decision": {"gate": "G1", "question": "Approve the brief?"},
        },
        ["UX state pending_decision missing required key: options."],
    ),
    (
        "blocked-reason-unknown",
        {"blocked_reason": "waiting"},
        [
            (
                "UX state blocked_reason must be a member of the shared blocked_reason "
                'vocabulary; found: "waiting".'
            )
        ],
    ),
    (
        "blocked-reason-case-variant",
        {"blocked_reason": "None"},
        [
            (
                "UX state blocked_reason must be a member of the shared blocked_reason "
                'vocabulary; found: "None".'
            )
        ],
    ),
    (
        "blocker-detail-empty",
        {"blocker_detail": ""},
        ['UX state blocker_detail must be null or a non-empty string; found: "".'],
    ),
    (
        "blocker-detail-whitespace",
        {"blocker_detail": " "},
        ['UX state blocker_detail must be null or a non-empty string; found: " ".'],
    ),
    (
        "remaining-questions-empty-entry",
        {"remaining_questions": ["Which width?", ""]},
        ['UX state remaining_questions[1] must be a non-empty string; found: "".'],
    ),
    (
        "target-refs-empty-entry",
        {"target_refs": [""]},
        ['UX state target_refs[0] must be a non-empty string; found: "".'],
    ),
    (
        "target-refs-whitespace-entry",
        {"target_refs": [" "]},
        ['UX state target_refs[0] must be a non-empty string; found: " ".'],
    ),
    (
        "finding-id-empty",
        {"blocking_findings": [{"id": "", "gate": "G1", "disposition": "open"}]},
        ['UX state blocking_findings[0].id must be a non-empty string; found: "".'],
    ),
    (
        "finding-id-duplicate",
        {
            "blocking_findings": [
                {"id": "F-1", "gate": "G1", "disposition": "open"},
                {"id": "F-1", "gate": "G2", "disposition": "open"},
            ]
        },
        ['UX state blocking_findings[1].id must be unique; found again: "F-1".'],
    ),
    (
        "finding-gate-G5",
        {"blocking_findings": [{"id": "F-1", "gate": "G5", "disposition": "open"}]},
        [
            (
                "UX state blocking_findings[0].gate must be one of: G1, G2, G3, G4; "
                'found: "G5".'
            )
        ],
    ),
    (
        "finding-disposition-deferred",
        {"blocking_findings": [{"id": "F-1", "gate": "G1", "disposition": "deferred"}]},
        [
            (
                "UX state blocking_findings[0].disposition must be one of: open, "
                'resolved, accepted; found: "deferred".'
            )
        ],
    ),
    (
        "finding-missing-id",
        {"blocking_findings": [{"gate": "G1", "disposition": "open"}]},
        ["UX state blocking_findings[0] missing required key: id."],
    ),
    (
        "finding-missing-gate",
        {"blocking_findings": [{"id": "F-1", "disposition": "open"}]},
        ["UX state blocking_findings[0] missing required key: gate."],
    ),
    (
        "finding-missing-disposition",
        {"blocking_findings": [{"id": "F-1", "gate": "G1"}]},
        ["UX state blocking_findings[0] missing required key: disposition."],
    ),
    (
        "next-action-empty",
        {"next_action": ""},
        ['UX state next_action must be a non-empty string; found: "".'],
    ),
    (
        "next-action-whitespace",
        {"next_action": " \t"},
        ['UX state next_action must be a non-empty string; found: " \\t".'],
    ),
    (
        "last-updated-offset",
        {"last_updated": "2026-12-31T00:00:00+00:00"},
        [
            (
                "UX state last_updated must be an ISO 8601 UTC date-time in the form "
                'YYYY-MM-DDThh:mm:ssZ; found: "2026-12-31T00:00:00+00:00".'
            )
        ],
    ),
    (
        "last-updated-date-only",
        {"last_updated": "2026-12-31"},
        [
            (
                "UX state last_updated must be an ISO 8601 UTC date-time in the form "
                'YYYY-MM-DDThh:mm:ssZ; found: "2026-12-31".'
            )
        ],
    ),
    (
        "last-updated-free-text",
        {"last_updated": "yesterday"},
        [
            (
                "UX state last_updated must be an ISO 8601 UTC date-time in the form "
                'YYYY-MM-DDThh:mm:ssZ; found: "yesterday".'
            )
        ],
    ),
    (
        "last-updated-non-ascii-digits",
        {"last_updated": "\u0662\u0660\u0662\u0666-12-31T00:00:00Z"},
        [
            (
                "UX state last_updated must be an ISO 8601 UTC date-time in the form "
                "YYYY-MM-DDThh:mm:ssZ; found: "
                '"\u0662\u0660\u0662\u0666-12-31T00:00:00Z".'
            )
        ],
    ),
    (
        "last-updated-trailing-newline",
        {"last_updated": "2026-12-31T00:00:00Z\n"},
        [
            (
                "UX state last_updated must be an ISO 8601 UTC date-time in the form "
                'YYYY-MM-DDThh:mm:ssZ; found: "2026-12-31T00:00:00Z\\n".'
            )
        ],
    ),
    (
        "last-updated-impossible-date",
        {"last_updated": "2026-02-30T00:00:00Z"},
        [
            (
                "UX state last_updated must be an ISO 8601 UTC date-time in the form "
                'YYYY-MM-DDThh:mm:ssZ; found: "2026-02-30T00:00:00Z".'
            )
        ],
    ),
    (
        "last-updated-century-not-leap",
        {"last_updated": "2100-02-29T00:00:00Z"},
        [
            (
                "UX state last_updated must be an ISO 8601 UTC date-time in the form "
                'YYYY-MM-DDThh:mm:ssZ; found: "2100-02-29T00:00:00Z".'
            )
        ],
    ),
    (
        "last-updated-month-13",
        {"last_updated": "2026-13-01T00:00:00Z"},
        [
            (
                "UX state last_updated must be an ISO 8601 UTC date-time in the form "
                'YYYY-MM-DDThh:mm:ssZ; found: "2026-13-01T00:00:00Z".'
            )
        ],
    ),
    (
        "last-updated-day-zero",
        {"last_updated": "2026-12-00T00:00:00Z"},
        [
            (
                "UX state last_updated must be an ISO 8601 UTC date-time in the form "
                'YYYY-MM-DDThh:mm:ssZ; found: "2026-12-00T00:00:00Z".'
            )
        ],
    ),
    (
        "last-updated-hour-24",
        {"last_updated": "2026-12-31T24:00:00Z"},
        [
            (
                "UX state last_updated must be an ISO 8601 UTC date-time in the form "
                'YYYY-MM-DDThh:mm:ssZ; found: "2026-12-31T24:00:00Z".'
            )
        ],
    ),
    (
        "last-updated-minute-60",
        {"last_updated": "2026-12-31T00:60:00Z"},
        [
            (
                "UX state last_updated must be an ISO 8601 UTC date-time in the form "
                'YYYY-MM-DDThh:mm:ssZ; found: "2026-12-31T00:60:00Z".'
            )
        ],
    ),
    (
        "last-updated-second-60",
        {"last_updated": "2026-12-31T00:00:60Z"},
        [
            (
                "UX state last_updated must be an ISO 8601 UTC date-time in the form "
                'YYYY-MM-DDThh:mm:ssZ; found: "2026-12-31T00:00:60Z".'
            )
        ],
    ),
)
