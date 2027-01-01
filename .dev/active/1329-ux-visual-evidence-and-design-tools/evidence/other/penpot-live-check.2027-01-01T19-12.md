# Live Penpot check: verified

Timestamp: 2027-01-01T19-12
Command: `pwsh -NoProfile -File .claude/lib/ux-evidence/Invoke-UxPenpotAdapter.ps1 -Action live-status -WorkflowSlug penpot-live-check`
EXIT_CODE: 0
Status: verified
Missing prerequisite: none
Output Summary: the adapter returned `status: verified` from the journal of the live run. This record follows `penpot-live-check.2027-01-01T11-51.md`, which was correct when written and is unchanged.

## Who did what

- The main session ran the live check at the owner's request, in the file `UX workflow test`. The journal times are 2027-01-01T19:10:43Z to 19:11:34Z.
- The epic orchestrator wrote this record. It ran the command above and computed the hashes below from the stored files. It did not call Penpot.
- Items marked "reported" come from the main session's message and were not checked again.

## Results

| Step | Result | Basis |
| --- | --- | --- |
| Scoped read | passed | journal state `scope_verified` |
| Create a shape, width 120 | dispatched and confirmed | journal |
| Change the width to 160, then back to 120 | each dispatched and confirmed | journal |
| SVG export, 425 bytes | passed | journal state `export_verified`; stored hash below |
| SVG hash equals the digest computed inside the plugin (I2) | holds | reported |
| Plugin data and the plugin digest are available (I3) | holds | reported |
| A PNG export cannot be stored by the agent (I1) | does not hold in Claude Code: the export is saved as a file | reported |
| Interrupted write (runbook section 6) | not exercised live | reported |

The journal stores the session id of the writes as `live-check`, not as a Penpot session id.

## Files

| File | SHA-256 | Committed copy |
| --- | --- | --- |
| `.dev/ux/penpot-live-check/evidence/penpot/f2a22c10-a2c7-80cf-8009-2e8f67f2311e.svg` | `4dafb7aa9a439e213a480efdfaea3c2ce1ea40e52fdcd5c6e843dd059f479127` | `penpot-live-check.2027-01-01T19-12.svg` |
| `.dev/ux/penpot-live-check/evidence/penpot-export/index.desktop.png` | `82ecc83bd1cea7ed360c4af3984cfccc5a1ba7db7c5ef95a29c06ae37f51b4c6` | `penpot-live-check.2027-01-01T19-12.png` |
| `.dev/ux/penpot-live-check/alternatives/penpot-export/index.html` | `e253b1823f736993cac1e912ff47352222d2f651de9a220058e873419a4df30f` | `penpot-live-check.2027-01-01T19-12.html` |
| `artifacts/orchestration/ux-penpot/penpot-live-check.journal.jsonl` | `e648ecae35329e8c3c1c96e699677a9c5729c7995f706a5512a51af79bc85d8e` | `penpot-live-check.2027-01-01T19-12.journal.jsonl` |

The files under `.dev/ux/penpot-live-check/` were removed from the integration worktree on 2027-01-01 after every one had a committed copy with the same hash.

## Findings to correct before the integration pull request

1. Penpot returned a width of 120 as 120.0000048 and 119.9999976 (reported). `Compare-UxPenpotReadBack` compares property values exactly, so the fallback without plugin data can misjudge an applied change. This follows from reading the code; the fallback was not run.
2. The runbook states I1 as an assumption that does not hold in Claude Code.
3. The runbook does not say where to read the required session id (`penpot.currentUser.sessionId`, reported).
