# Remediation baseline citation (issue #1327, attempt 4, [P0-T2])

Timestamp: 2027-01-02T04-43
Command: read of the lexicographically greatest `evidence/baseline/pester-baseline.*.md`, `pytest-baseline.*.md`, and `jest-extension-baseline.*.md`, and of the greatest `evidence/qa-gates/coverage-delta.*.md` and `confirmation-comparison.*.md` of the feature folder; `git rev-parse HEAD`; no test suite ran
EXIT_CODE: 0
Head: 12cbc7f29f38c948225e22666fb27053ce36f37c
Output Summary: the orchestration Phase 0 baseline artifacts are cited and not re-run. Line coverage before this cycle: `SOURCE` 223 of 223 (100.00%) in both hook trees; `SCAN` 148 of 148 (100.00%) in both hook trees; `ENTRY` 117 of 123 (95.12%) in `.claude/hooks` and 119 of 128 (92.97%) in `.codex/hooks`. `STRUCT` does not exist before this cycle and has no figure.

## Cited artifacts

| Artifact | Role |
| --- | --- |
| `evidence/baseline/pester-baseline.2027-01-01T10-21.md` | orchestration Phase 0 baseline of the Pester gate (36668 tests, 0 failed; repo-wide line 97.1824%) |
| `evidence/baseline/pytest-baseline.2027-01-01T10-21.md` | orchestration Phase 0 baseline of the pytest gate (17814 passed, 0 failed; line 96.7412%, branch 92.8777%) |
| `evidence/baseline/jest-extension-baseline.2027-01-01T10-21.md` | orchestration Phase 0 baseline of the extension Jest gate (7795 passed, 0 failed; line 97.7769%, branch 95.3874%) |
| `evidence/qa-gates/coverage-delta.2027-01-01T23-45.md` | per-file line coverage of `SOURCE`, `SCAN`, and `ENTRY` from the remediation gate of cycle 3 |
| `evidence/qa-gates/confirmation-comparison.2027-01-02T00-17.md` | comparison of the last full confirmation pass (cycle 3) with the Phase 0 baseline; the same per-file figures |

## Figures before this cycle

| File | Covered lines | Total lines | Line coverage |
| --- | --- | --- | --- |
| `.claude/hooks/ux-write-boundary-command.ps1` (`SOURCE`) | 223 | 223 | 100.00% |
| `.codex/hooks/ux-write-boundary-command.ps1` (`SOURCE`) | 223 | 223 | 100.00% |
| `.claude/hooks/ux-write-boundary-command-scan.ps1` (`SCAN`) | 148 | 148 | 100.00% |
| `.codex/hooks/ux-write-boundary-command-scan.ps1` (`SCAN`) | 148 | 148 | 100.00% |
| `.claude/hooks/enforce-ux-write-boundary.ps1` (`ENTRY`) | 117 | 123 | 95.12% |
| `.codex/hooks/enforce-ux-write-boundary.ps1` (`ENTRY`) | 119 | 128 | 92.97% |
| `ux-write-boundary-command-structure.ps1` (`STRUCT`) | none | none | new in this cycle; judged against the 85% line threshold |

Repo-wide figures of the cycle 3 confirmation pass: Pester line 97.2786% (57730 of 59345), pytest line 96.7681% and branch 92.9445%, extension Jest line 97.7879% and branch 95.4117%. PowerShell has no branch-coverage measurement.
