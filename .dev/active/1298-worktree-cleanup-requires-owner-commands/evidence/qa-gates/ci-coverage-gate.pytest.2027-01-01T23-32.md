Timestamp: 2027-01-01T23-32
Command: Invoke-TestCadence.ps1 compare -Suite pytest -HeadRunId 53213581031 -BaselineEvidence .dev/active/1298-worktree-cleanup-requires-owner-commands/evidence/baseline/ci-baseline.pytest.2027-01-01T19-57.md -Format evidence
EXIT_CODE: 0
Output Summary:
- Head: 605fa48b681981b1f9bf1de316df9de12726dddb (reviewed head), CI run 53213581031, conclusion success.
- pytest: status pass; reason COMPARE_OK; no findings.
- The script also printed a PropertyNotFoundException for the property `reason` while it rendered the reason text. The error affects that display line only; the result JSON carries the reason COMPARE_OK.
