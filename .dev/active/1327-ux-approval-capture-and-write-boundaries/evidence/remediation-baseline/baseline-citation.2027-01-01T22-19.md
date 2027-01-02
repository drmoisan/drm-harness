# Remediation baseline citation (issue #1327, cycle 3, [P0-T2])

Timestamp: 2027-01-01T22-19
Command: read of the lexicographically greatest `evidence/baseline/pester-baseline.*.md`, `pytest-baseline.*.md`, and `jest-extension-baseline.*.md`, and of the greatest `evidence/qa-gates/coverage-delta.*.md`, `confirmation-comparison.*.md`, and `confirmation-pester.*.md` of the feature folder; no test suite ran
EXIT_CODE: 0
Output Summary: the orchestration Phase 0 baseline artifacts are cited and not re-run. Line coverage before this cycle: `SOURCE` in `.claude/hooks` 226 of 226 (100.00%) and in `.codex/hooks` 226 of 226 (100.00%); `ENTRY` in `.claude/hooks` 116 of 122 (95.08%) and in `.codex/hooks` 118 of 127 (92.91%). `SCAN` (`ux-write-boundary-command-scan.ps1`) does not exist before this cycle and has no figure.

## Cited artifacts

| Artifact | Role |
| --- | --- |
| `evidence/baseline/pester-baseline.2027-01-01T10-21.md` | orchestration Phase 0 baseline of the Pester gate (36668 tests, 0 failed; repo-wide line 53978 of 55543, 97.1824%) |
| `evidence/baseline/pytest-baseline.2027-01-01T10-21.md` | orchestration Phase 0 baseline of the pytest gate (line 96.7412%, branch 92.8777%) |
| `evidence/baseline/jest-extension-baseline.2027-01-01T10-21.md` | orchestration Phase 0 baseline of the extension Jest gate (line 97.7769%, branch 95.3874%) |
| `evidence/qa-gates/coverage-delta.2027-01-01T20-44.md` | per-file line coverage of `SOURCE` from the remediation gate of cycle 2 |
| `evidence/qa-gates/confirmation-comparison.2027-01-01T21-26.md` | comparison of the last full confirmation pass (head 68a0ce773) with the Phase 0 baseline |
| `evidence/qa-gates/confirmation-pester.2027-01-01T21-26.md` | per-file line coverage of the feature files in that pass, the source of the `ENTRY` figures |

## Figures before this cycle (the five files)

| File | Covered lines | Total lines | Line coverage | Source |
| --- | --- | --- | --- | --- |
| `.claude/hooks/ux-write-boundary-command.ps1` (`SOURCE`) | 226 | 226 | 100.00% | coverage-delta, confirmation-pester |
| `.codex/hooks/ux-write-boundary-command.ps1` (`SOURCE`) | 226 | 226 | 100.00% | coverage-delta, confirmation-pester |
| `.claude/hooks/enforce-ux-write-boundary.ps1` (`ENTRY`) | 116 | 122 | 95.08% | confirmation-pester |
| `.codex/hooks/enforce-ux-write-boundary.ps1` (`ENTRY`) | 118 | 127 | 92.91% | confirmation-pester |
| `.claude/hooks/ux-write-boundary-command-scan.ps1` and its `.codex/hooks` copy (`SCAN`) | none | none | none | new in this cycle; judged against the 85% line threshold |

The `confirmation-comparison` artifact states the repo-wide figures only (Pester line 97.2652%, pytest line 96.7681% and branch 92.9445%, extension Jest line 97.7879% and branch 95.4117%); the per-file `ENTRY` figures of the same pass are in `confirmation-pester`. These files were created on this branch, so the Phase 0 baseline run holds no figure for them. PowerShell has no branch-coverage measurement.
