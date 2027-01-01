# Final QC, static steps

Timestamp: 2027-01-01T11-51
Command: the steps below, in this order
EXIT_CODE: 0 for every step
Head: 9695700f0e711c462332af83b24c763e46dbe19d
Pass type: full
Tier: CURRENT
Restart reason: none
Trigger files: none
Duration seconds: 163

Output Summary: one clean pass; no step changed a file or reported a finding.

| Step | Command | Exit code | Findings |
| --- | --- | --- | --- |
| Format | PoshQC format (write mode) on every scanned PowerShell file | 0 | 1197 files, 0 changed; `git status --porcelain` and `git diff` identical directly before and after |
| Lint | PSScriptAnalyzer with the repository settings on every scanned PowerShell file | 0 | 1189 files, 0 findings, so 0 in the `UXE` files |
| Leak scan | `Invoke-PoshQCLeakScan` | 0 | 0 failures; `config/poshqc-leak-allowlist.json` is not changed by this branch |
| Tier classification | `env -u VIRTUAL_ENV poetry run python -m scripts.dev_tools.check_quality_tiers` | 0 | `quality-tiers: OK (43 entries, 43 discovered projects)` |
| Type check | not applicable to PowerShell | - | - |
| Generated harness files | `Invoke-HarnessGeneration.ps1 -Check`; `generate_codex_agent_variants --check` | 0; 0 | no drift |
| Python | `poetry run black --check .`; `poetry run ruff check`; `poetry run pyright` | 0; 0; 0 | 0; 0; 0 |
| TypeScript, repository and extension | prettier check; eslint; tsc | 0; 0; 0 | 0; 0; 0 |
| File size | line counts below; the repository gate `tests/scripts/ci/FileSizePolicy.RepoGate.Tests.ps1` runs in the final Pester gate | 0 | no file above 500 lines |

The branch changes no Python or TypeScript file. Those steps ran to confirm the repository state.

## Line counts

No PowerShell production file is above 500 lines, so no split assessment is required. The bundle copies are byte-identical and have the same counts.

| File | Lines |
| --- | --- |
| `.claude/lib/ux-evidence/Invoke-UxEvidenceCapture.ps1` | 96 |
| `.claude/lib/ux-evidence/Invoke-UxPenpotAdapter.ps1` | 201 |
| `.claude/lib/ux-evidence/penpot-live-check-runbook.md` | 145 |
| `.claude/lib/ux-evidence/UxChromeResolution.psm1` | 155 |
| `.claude/lib/ux-evidence/UxEvidenceCapture.psm1` | 484 |
| `.claude/lib/ux-evidence/UxPenpotJournal.psm1` | 434 |
| `.claude/lib/ux-evidence/UxPenpotObservation.psm1` | 282 |
| `.claude/lib/ux-evidence/templates/ipc-mock-adapter.ts.template` | 49 |
| `.claude/lib/ux-evidence/templates/msw-handlers.ts.template` | 31 |
| `.claude/lib/ux-evidence/templates/preview-guidance.md` | 46 |
| `.claude/lib/ux-evidence/templates/sidecar-mock-adapter.ts.template` | 52 |
| `.claude/lib/ux-evidence/templates/storybook-story.tsx.template` | 41 |
| `tests/scripts/claude-lib/ux-evidence/Invoke-UxEvidenceCapture.Tests.ps1` | 156 |
| `tests/scripts/claude-lib/ux-evidence/Invoke-UxPenpotAdapter.Tests.ps1` | 258 |
| `tests/scripts/claude-lib/ux-evidence/UxChromeResolution.Tests.ps1` | 153 |
| `tests/scripts/claude-lib/ux-evidence/UxEvidenceCapture.Contract.Tests.ps1` | 88 |
| `tests/scripts/claude-lib/ux-evidence/UxEvidenceCapture.Process.Tests.ps1` | 290 |
| `tests/scripts/claude-lib/ux-evidence/UxEvidenceCapture.Tests.ps1` | 257 |
| `tests/scripts/claude-lib/ux-evidence/UxEvidenceCapture.Viewport.Tests.ps1` | 137 |
| `tests/scripts/claude-lib/ux-evidence/UxEvidence.Fixtures.ps1` | 103 |
| `tests/scripts/claude-lib/ux-evidence/UxEvidence.Manifest.Tests.ps1` | 71 |
| `tests/scripts/claude-lib/ux-evidence/UxPenpot.Fixtures.ps1` | 25 |
| `tests/scripts/claude-lib/ux-evidence/UxPenpotFixtures.Tests.ps1` | 44 |
| `tests/scripts/claude-lib/ux-evidence/UxPenpotJournal.Tests.ps1` | 452 |
| `tests/scripts/claude-lib/ux-evidence/UxPenpotObservation.Tests.ps1` | 269 |
| `tests/scripts/claude-lib/ux-evidence/UxPenpotRunbook.Tests.ps1` | 38 |
| `tests/scripts/claude-lib/ux-evidence/UxPreviewTemplates.Tests.ps1` | 80 |
| `tests/fixtures/ux-penpot/*.json` (21 files) | 72 at most |
