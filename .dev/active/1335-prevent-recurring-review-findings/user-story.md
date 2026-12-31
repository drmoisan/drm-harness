# `prevent-recurring-review-findings` — User Story

- Issue: #1335
- Owner: drmoisan
- Status: Draft
- Last Updated: 2026-12-31

## Story Statement

- As the repository owner, I want recorded review findings counted by cause with a reproducible method, so that I can direct prevention work at causes that recur.
- As an orchestrator, I want known recurring defects found before the pre-review commit, so that a feature does not enter a remediation cycle for them.

## Problem / Why

Rework after feature review is the largest avoidable cost found so far. 41 of 72 past features with recorded stage timing had remediation, at a median of 1.9 hours of wall-clock time. The repository held 509 remediation-input files across 265 feature folders when the issue was written, and their causes had not been analyzed.

## Personas & Scenarios

- **Repository owner.** Decides which process changes are worth their cost, and needs counts whose accuracy is stated.
  - Scenario: the owner opens the committed report, compares causes by distinct features and by period, sees waits separated from rework, and reads the measured agreement beside each count before relying on it.
- **Orchestrator.** Prepares a feature for independent review.
  - Scenario: a feature adds a folder under `.claude/lib` without a tier entry. After staging, the tier check reports QT008. The orchestrator adds the entry, stages it, and runs the check again before the commit. No remediation cycle is opened for it.
- **Executor.** Completes the final-phase self-review.
  - Scenario: a change alters a documented default. The self-review search finds a second document that states the old default, and the executor corrects it before review.

## Acceptance Criteria

The detailed, testable form of each criterion is in `spec.md`.

- [x] A committed analysis reports finding counts by cause and period, with waits separated from rework and with method, limits, and measured holdout agreement stated.
- [x] Each selected cause names its frequency and the prevention added for it, and hand-grouped frequencies are identified as such and kept separate from classifier totals.
- [x] The tier check has a test that fails on the recorded example of the finding and a test that passes on the corrected form.
- [x] Independent feature review and its blocking criteria are unchanged.
- [x] Added instruction text is offset by the removed duplicate paragraph where possible, and the measured net change is reported.

## Non-Goals

- Changing independent review, its verdicts, or how CI waits are handled.
- Preventing every recorded cause. Three preventions were selected; the research lists the rejected candidates.
- The work of #1332, #1333, #1334, #1294, and #1288.
