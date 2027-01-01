# Chrome smoke capture (non-gate)

Timestamp: 2027-01-01T11-26
Command: `pwsh -NoProfile -File .claude/lib/ux-evidence/Invoke-UxEvidenceCapture.ps1 -WorkflowSlug smoke -AlternativeId option-a -SourcePath .dev/ux/smoke/index.html`, with the working directory and all outputs under SCRATCH
EXIT_CODE: 0
Output Summary: the real host browser (Google Chrome 159, Linux, headless) captured one synthetic HTML page that embeds an SVG as a base64 data URI.

| Check | Result |
| --- | --- |
| Entries | One `html-source` and two `png-capture` entries, 0 failures, 0 warnings, `no_sandbox_used: false` |
| `desktop` | PNG, 1440 x 900 |
| `narrow` | PNG, 390 x 844; the page's 600-pixel media query applied, so the layout width is the viewport width |
| SHA-256 | The reported values equal `sha256sum` of the two stored files |
| Content | Both images were inspected: heading, text, and the embedded SVG are visible |
| Profile directory | No `ux-evidence-chrome-*` directory was left in the temporary directory |
| Second run, same identifier | Exit 1, two `UX_CAPTURE_NO_OUTPUT` records that name the existing files, files unchanged |

This is not gate evidence. Windows and macOS were not exercised with a real browser. No defect was found.
