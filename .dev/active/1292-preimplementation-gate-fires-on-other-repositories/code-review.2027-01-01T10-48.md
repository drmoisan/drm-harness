# Code Review: Preimplementation gate fires on other repositories (Issue #1292)

---

**Review Date:** 2027-01-01
**Reviewer:** feature-review
**Feature Folder:** `.dev/active/1292-preimplementation-gate-fires-on-other-repositories`
**Base Branch:** `main`
**Head Branch:** `bug/preimplementation-gate-fires-on-other-repositories-1292`
**Review Type:** Initial review, full branch diff

---

## Executive Summary

The reviewer read the full code, test, and documentation diff at head `1f63e68db`, the functions that the new predicate calls, the plan, and the execution evidence, and evaluated 46 adversarial command forms with the real predicate.

**What changed:**
Each gate calls `Test-OrchestrationGateForeignRepositoryCommand` after classification and before the epic-scope decision. The predicate returns true only for a command made entirely of `git -C <absolute path> add|commit` segments whose targets lie outside the session root and every registered worktree and have a different common git directory. The staging pattern no longer matches a hyphen-continued subcommand.

**Fail-closed assessment:**
No command text form was found that the predicate accepts and that either shell reads as an operation on this repository. The executor's addition to condition 3 (exact segment shape, no `--%`, no partial quoting) is necessary, is stricter than the spec, and is tested. One residual concerns the identity of the repository and not the command text: condition 5 compares path strings, so a second host path that git does not resolve is accepted. This was confirmed with a bind mount.

**Top 3 risks:**
1. The same repository under a bind mount or a comparable host alias is treated as another repository (Minor finding).
2. A foreign `git commit` runs the hooks and editor that the user or the foreign repository configures; the sibling help documents this.
3. CI had not completed on the reviewed head.

**PR readiness recommendation:** **Go** — there is no Blocker or Major finding; CI at the pull request head must be green before merge.

---

## Findings Table

| Severity | File | Location | Finding | Recommendation | Rationale | Evidence |
|---|---|---|---|---|---|---|
| Minor | `.claude/hooks/enforce-orchestration-preimplementation-gate-foreign.ps1` and its three copies | Condition 5, lines 151 to 160; `Get-OrchestrationGateRepositoryCommonDir` | The comparison of common directories is textual. git resolves symbolic links but not a bind mount, so `git -C <bind-mount path of this repository> add f` is accepted as foreign. The base gate resolves this target to the session root and denies it without a ready checkpoint. A Windows substituted drive and a macOS volume alias may behave in the same way; neither was tested. | In a follow-up, add the class to the documented residuals in the sibling help and the brief, or compare file identity (device and inode, or the Windows file identifier) of the two common directories and return false when they are equal or unreadable. | The help states that condition 5 identifies a different repository, and this case is an exception that is not documented. It is not blocking: it needs a host-level alias, the spec defines condition 5 as this comparison, the gate is a policy-level control, and the documented `commit-tree` and `update-ref` route needs no alias. | Scratch clone bind-mounted in a user namespace: the two common directories differed in text only, and the predicate returned true. |
| Info | `.claude/hooks/enforce-orchestration-preimplementation-gate-foreign.ps1` and its three copies | Condition 5 | A repository whose git directory lies inside this repository's git directory (an absorbed submodule, `.git/modules/<name>`) with a worktree outside every registered root would be accepted. | None required. If the follow-up above is made, apply the containment test of condition 4 to the common directory as well. | This repository has no `.gitmodules` file, and a submodule is a separate repository. Destination repositories receive the hook. | Source read; not executed. |
| Info | `.claude/hooks/enforce-orchestration-preimplementation-gate.ps1` and the Codex gate | Comment above the bookkeeping exemption | The edited comment line is longer than the lines around it. | Re-wrap it when the file is next edited. | The Codex file is at its 500-line pin, so the text was kept on the existing number of lines. | Diff read. |
| Info | `evidence/qa-gates/final-qc-pester.2027-01-01T10-39.md` | Output Summary | The artifact states 36472 tests and 19 skipped; the JUnit report states 36476 and 23. | None required. | Passed (36453) and failed (0) agree. | `artifacts/pester/pester-junit.xml`. |
| Info | `evidence/baseline/ci-baseline.pester.2027-01-01T08-46.md` and the pytest counterpart | Field lines | Trailing whitespace after empty field values. | None required. | Evidence records; no gate reads the whitespace. | `git diff --check`. |

No Blocker or Major findings. No covered file reaches the 700-line advisory tier.

---

## Implementation Audit

### PowerShell implementation audit

#### What changed well

- The predicate is evaluated from cheap to costly: text, then one listing, then one git process per target. Tests assert zero listing and zero common-directory calls for every text rejection.
- The segment rule is an allow-list of one shape. It rejects unknown git options and subcommands by default.
- `Test-OrchestrationCommandTextUnresolvable` closes the comment, here-document, here-string, substitution, backtick, and backslash differences between the shells.
- A relocation variable in the hook environment makes both common-directory reads equal, so the predicate returns false.

#### API and safety notes

- No existing signature, deny text, or exit code changed.
- The exit applies to the command leg only. A Write or Edit in another repository keeps its decision (G14).
- The new boundary `(?![\w-])` differs from `\b` only before a hyphen.

#### Error handling and logging

- A thrown listing, an empty listing, a non-zero exit, and empty output each return false or null. Two debug lines name the cause.
- A failed dot-source of the sibling is recorded and the gate denies (G16).

No Python, TypeScript, or C# file is in the diff.

---

## Test Quality Audit

### Reviewed test and QA artifacts

- The two predicate suites, the two gate suites, and the parity suite.
- `tests/scripts/claude-hooks/EpicStateIsolation.Baseline.Helpers.ps1` — the new mocks make the exit fail closed in existing suites, so their deny rows test the earlier decision path. The new suites override both mocks, so the exit itself is exercised.
- `evidence/regression-testing/fail-before.2027-01-01T09-48.md` — 12 expected failures and 58 passes before the fix.
- `artifacts/pester/pester-junit.xml` of the final full run — 297 cases named for the issue, 0 failures.

### Quality assessment prompts

- **Determinism:** every read is mocked.
- **Isolation:** the fixture would make each rejected command foreign without the check under test.
- **Speed:** in-memory only.
- **Diagnostics:** the resolved command text is in the failure message.

---

## Security / Correctness Checks

| Check | Status | Evidence |
|---|---|---|
| No secrets in code | PASS | Diff inspection. |
| No unsafe subprocess or command construction | PASS | One git call with an argument array; the path has passed the text conditions. |
| Input validation at boundaries | PASS | Conditions 1 to 4 run before any read of the target. |
| Error handling remains explicit | PASS | Each failure keeps the earlier decision. |
| Configuration / path handling is safe | PASS | Case-insensitive, whole-segment containment in both directions; the host-alias exception is the Minor finding. |

---

## Research Log

No external research was required.

---

## Verdict

The implementation matches the specification, and no remediation cycle is required by this review. The Minor finding is suitable for a follow-up issue. CI on the pull request head remains the confirmation.
