# Pending integration CI and open owner-session items (issue #1330)

Timestamp: 2027-01-02T11-55
Head: a4441980801bc785a15416338eae73a7bf64952a (the commit of the final gates)
Command: `grep -n "^- \[ \]"` over `spec.md` and `user-story.md`
EXIT_CODE: 0
Output Summary: 5 criteria stay unchecked, each pending integration CI, and 2 owner-session items stay open.

## Criteria pending integration CI

| Criterion | Deciding check |
| --- | --- |
| `spec.md` line 254: acceptance and writer suites in `poshqc / PowerShell QC` | the Windows shard jobs of `poshqc / PowerShell QC`, with coverage, on the integration pull request |
| `spec.md` line 255: integration-lane tests with the UX files present | the integration lane, including `codex-bundle-publish.integration.test.ts` |
| `spec.md` line 268: required CI checks | the required checks of the integration pull request |
| `spec.md` line 273: behavior in all documented environments | the Windows jobs of the same pull request |
| `user-story.md` line 59: acceptance suite and distribution checks | the same checks |

## Open owner-session items

- OPEN: the live `/ux-approve` check of #1327 (the capture hook and the typed-invocation hook), by its verification record.
- OPEN: the interrupted Penpot write of UX-12, by `## 6. Interrupted write` of `.claude/lib/ux-evidence/penpot-live-check-runbook.md`, in an authenticated Penpot session.

No task ran these checks, and no fixture result stands for them.
