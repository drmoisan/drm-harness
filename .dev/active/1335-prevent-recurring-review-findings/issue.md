# prevent-recurring-review-findings (Issue #1335)

- Date captured: 2026-12-31
- Author: repository owner
- Status: Promoted -> .dev/active/1335-prevent-recurring-review-findings/ (Issue #1335)

- Issue: #1335
- Issue URL: https://github.com/drmoisan/drm-harness/issues/1335
- Last Updated: 2026-12-31
- Work Mode: full-feature

## Problem / Why

Rework after feature review is the largest avoidable cost found so far. 41 of 72 past features with recorded stage timing had remediation, at a median of 1.9 hours of wall-clock time. The repository holds 509 remediation-input files across 265 feature folders, and their causes have not been analyzed.

## Proposed Behavior

1. Classify the recorded review findings by cause with a reproducible script and a stated sampling check.
2. For the most frequent causes that are preventable, add the cheapest effective prevention: a deterministic check where possible, otherwise an item in the existing executor self-review.
3. Leave independent feature review unchanged.

## Acceptance Criteria (early draft)

- [ ] A committed analysis reports finding counts by cause, with method and limits.
- [ ] Each selected cause names its frequency and the prevention added for it.
- [ ] Each new deterministic check has tests that fail on a recorded example of the finding and pass on the corrected form.
- [ ] Independent feature review and its blocking criteria are unchanged.
- [ ] Added instruction text is offset by text removed or replaced where possible.

## Constraints & Risks

Older findings may already be fixed by later tooling, so recent findings carry more weight. Adding many checks would create new overhead; choose few. False positives in a blocking check cost more time than they save.

## Test Conditions to Consider

- [ ] Classifier on blocking, non-blocking, malformed, and older-format files
- [ ] Each new check against recorded true examples and clean examples

## Next Step

- [ ] Promote to GitHub issue (feature request template)
- [ ] Create `.dev/active/prevent-recurring-review-findings/` folder from the template

