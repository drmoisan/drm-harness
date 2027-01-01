# expired-grant-pruning-allows-replay (Plan)

- **Issue:** #1355
- **Parent (optional):** none
- **Owner:** drmoisan
- **Last Updated:** 2026-12-31T22-38
- **Status:** Ready for preflight
- **Version:** 1.0
- **Work Mode:** minor-audit
- **Requirements source:** `.dev/active/1355-expired-grant-pruning-allows-replay/issue.md`, section `## Acceptance Criteria` (AC-1 to AC-8), and no other document
- **Runtime tiers:** jest-extension=CURRENT

`<FEATURE>` is `.dev/active/1355-expired-grant-pruning-allows-replay`. Tool routes, the test launcher, command-text restrictions, and `SCRATCH` follow the `execution-environment` skill; `SCRATCH` is `<session scratchpad>/issue-1355/`. Test cadence follows `## Test Cadence (Mandatory)` of the `atomic-plan-contract` skill. Every command artifact carries `Timestamp:`, `Command:`, `EXIT_CODE:`, and `Output Summary:`.

**Fail-closed evidence rule:** if a required baseline, QA, or coverage-comparison artifact is missing, the audit verdict is BLOCKED or INCOMPLETE, never PASS.

## Design

1. `pruneExpiredRootGrants` keeps its order and behavior: it removes the grant, and only when that removal returned does it remove the latch.
2. `consumeRootGrant` creates the latch exclusively and then reads the grant file again through `io.readText` (the confirmation read), directly and not through `readGrantText`, which would turn a failed read into a value.
   - Not null: the call is admitted. The content is not decoded again.
   - Null: the call removes its own latch and is refused with `AUTHORIZATION_EXPIRED`. The message states that the grant was removed while the call was being admitted and ends with the existing skipped suffix. A `DiscoveryAuthorityError` from this removal is tolerated and the refusal is still raised; any other error propagates.
   - The read throws: the error propagates unchanged, the latch stays, and the call is not admitted.
3. On the refused path, `consumeOptionalRootGrant` appends the `selectedInvalid` entry of its second scan, when present, after the `skipped` entries. `appendSkipWarnings` and the warning text are unchanged.

## Single-Use Argument

**Assumption on names.** A grant name is published at most once. `Get-DiscoveryAuthorizationNonce` supplies 80 random bits for each grant. The non-replacing move in `Write-DiscoveryStoreFileAtomic` protects only a name that still exists; after a prune the name is free, so uniqueness then rests on the nonce alone.

**Scope of the argument.** A crash is the end of a process. Loss of directory changes in a power failure is outside the guarantee, as it already was for the exclusive create, because the adapter does not flush. Every consumer of the store must run the code with the confirmation; a server of an older build that is still running does not confirm.

**Invariant I.** A latch is removed only by a process for which the grant is already gone: the prune after its removal of the grant returned, and the consumer after its confirmation read returned null. "Gone" means that no later open of the name succeeds. `remove` also returns when the file was already absent, so this holds for every one of several concurrent prunes.

**Proof.** Suppose calls X and Y are both admitted with one grant, and X created its latch first. The exclusive create of Y succeeded, so the latch of X was removed in between. By Invariant I the grant was gone before that removal, therefore before the create of Y, therefore before the confirmation read of Y, which follows its create. That read cannot succeed, so Y is refused or fails. This contradicts the assumption. No clock value appears in the argument, so a suspended process or a wrong clock does not affect it.

**Interleavings of AC-3** (A is a consumer that scanned the grant as live):

| Prune position | Result for A |
|---|---|
| Between the scan and the latch (with or without another consumer B) | The create succeeds, the confirmation is null, A removes its latch and is refused |
| Between the latch and the confirmation | The confirmation is null and A is refused; the prune may already have removed the latch of A |
| After the confirmation | A is admitted; any later latch is created after the grant is gone, so its owner is refused |
| Two prunes at once | Both satisfy Invariant I; either may remove the latch of A, and A is refused if the grant was gone at its confirmation |
| Interrupted between the two removals | The grant is gone. An existing latch refuses A as `AUTHORIZATION_CONSUMED`; without one, A is refused by its confirmation |

**Crash points.** Consumer before the create: no effect. Consumer after the create and before the confirmation: the grant is spent and admitted nothing. Consumer after a null confirmation and before its removal: an orphan latch. Prune before the first removal: no effect. Prune between the removals: an orphan latch. A crash therefore never admits a second call. An orphan latch has three sources: a crash, a failed latch removal, and a failed confirmation read on a grant that was already removed. The third is new. An orphan is one small file whose grant name is not used again.

**Platform semantics.**
- Linux (documented POSIX behavior, local file system): `O_CREAT|O_EXCL` and `unlink` are atomic on the name, and an open after `unlink` fails with `ENOENT`, which the adapter maps to null.
- Windows (documented behavior, not tested here): `CREATE_NEW` is exclusive. While another handle is open, a deleted name can remain delete-pending unless POSIX delete semantics apply. Opens and creates on it then fail with an access error, not `ENOENT` or `EEXIST`; the adapter maps that error to `AUTHORITY_IO`, so the call is not admitted. The name counts as gone from that moment.
- `createNodeAuthorityStoreIO` uses only `writeFileSync` with flag `wx`, `readFileSync`, and `unlinkSync` for these operations. No rename is involved.
- The argument assumes a local file system. A network file system with client-side name caching is outside the guarantee, as it already was for the exclusive create.

## Test Plan

Test names are binding. All tests use `MemoryStoreIO`; other processes run inside a one-shot hook at a named store operation. No timers, files, or real processes are used.

New file `extensions/drm-harness/test/discovery-root-grant.interleaving.test.ts`:

| ID | Test name | Asserts | Before the fix |
|---|---|---|---|
| T1 | refuses the second consumer when a prune removes the grant and latch before its latch | "Steps to Reproduce": before the create of A, B consumes and C prunes at a later instant. B is admitted; A is `AUTHORIZATION_EXPIRED`; no grant or latch remains | fails |
| T2 | refuses a consumer whose grant is pruned between its scan and its latch | As T1 without B; no latch remains | fails |
| T3 | refuses a consumer whose grant is pruned between its latch and its confirmation | C prunes directly after the create of A; A is `AUTHORIZATION_EXPIRED`; no latch remains | fails |
| T4 | admits a consumer whose grant is pruned after its confirmation and refuses the replay | C prunes directly after the second read of the grant, and the test asserts that this hook ran; A is admitted; a replay is `DISCOVERY_HOST_BINDING_REQUIRED` | fails |
| T5 | refuses a suspended consumer when two prunes overlap | Before the create of A, B consumes and a second prune runs between the two removals of the first; A is `AUTHORIZATION_EXPIRED`; no latch remains | fails |
| T6 | refuses a suspended consumer as consumed when a prune stops before the latch | B consumes, the prune stops after removing the grant; A is `AUTHORIZATION_CONSUMED`; the latch of B remains | passes |
| T7 | refuses a suspended consumer when a prune stops and no latch exists | As T6 without B; A is `AUTHORIZATION_EXPIRED`; no latch remains | fails |
| T8 | keeps the latch of a consumer interrupted before its confirmation | The confirmation raises a plain `Error`, which propagates by identity; the latch stays; the next call is `AUTHORIZATION_CONSUMED`; a call after expiry removes grant and latch | fails |
| T9 | propagates a failed confirmation read and keeps the latch | The confirmation raises `AUTHORITY_IO`, which propagates by identity; the latch stays; the next call is `AUTHORIZATION_CONSUMED` | fails |
| T10 | names the removed grant and the skipped files in the confirmation refusal | The message starts with `AUTHORIZATION_EXPIRED: ` and contains `removed while this call was being admitted`; it has the skipped suffix only when a malformed neighbour exists | fails |
| T11 | refuses when its own latch cannot be removed | The latch removal raises `AUTHORITY_IO`; the call is still `AUTHORIZATION_EXPIRED` and the latch remains | fails |
| T12 | propagates a non-authority error of its own latch removal | A plain `Error` propagates by identity; the call is not admitted | fails |
| T13 | confirms the grant after the latch and removes nothing on admission | The last two operations are the create of the latch and the read of the grant; no remove operation exists | fails |
| T14 | admits at most one call in every interleaving of two consumers and two prunes | See below | fails |

T14 enumerates all schedules. Two `consumeRootGrant` calls and two direct `pruneExpiredRootGrants` calls on the same grant run over one shared in-memory state, one store operation per step. A step re-runs the process from its start with its recorded results (including recorded errors), performs the next operation, and stops at the one after it by throwing a private sentinel `Error`. A depth-first search visits each distinct state (shared files plus recorded results) once. Assertions: no state has more than one admitted call; at least one state has exactly one; when all four processes have finished, no file remains under `root-grants/`. Every visited state is also the state after a crash of the unfinished processes, and the prunes ignore expiry, so no time margin is assumed.

Additions to `extensions/drm-harness/test/repo-automation-service-discovery.doctor.test.ts`:

| ID | Test name | Asserts | Before the change |
|---|---|---|---|
| T15 | names an invalid root grant bound to the doctor call and answers context-missing | A doctor grant with a foreign host gives the `(context-missing)` finding and one `DISCOVERY_ROOT_GRANT_SKIPPED` warning that names the file and `(envelope fields)`; the file remains and no latch exists | fails |
| T16 | lists skipped neighbours before the invalid grant of the doctor call | With `z-junk.json` beside that grant, the warnings name `z-junk.json` first and the grant second | fails |

Existing tests and their disposition:

- `discovery-root-grant.scan.test.ts`, "prunes an expired grant with its latch and lists it": updated. It asserts that the last read precedes the first removal, which the confirmation read breaks. The assertion is limited to the operations before the create of the latch; its other assertions are unchanged.
- The same file: "admits its own grant beside an undecodable neighbour and latches it" counts writes and listings only; "scans without removing or writing" calls `scanRootGrants` only; "propagates every read error other than AUTHORITY_IO" fails during the scan; the lost-race row of "appends the skipped suffix to a refusal only when files were skipped" fails at the create. All unchanged, as are the remaining cases.
- `discovery-root-grant.test.ts`: unchanged. "reports a lost latch race as consumed and propagates other store failures" replaces `createExclusive` with a throwing stub, so no confirmation is reached.
- `repo-automation-service-discovery.doctor.test.ts`: unchanged. No existing case has an invalid grant bound to the doctor call, and "propagates a non-authorization error raised while listing skipped files" still counts two listings.
- `repo-automation-service-discovery-agent.test.ts`: unchanged; its assertions cover added files only.
- `repo-automation-service-discovery.test.ts`: unchanged; it consumes one current grant and expects the second call to be refused, which still holds.
- `discovery-sentinel.test.ts`, `discovery-authorization.test.ts`, `discovery-authorization.binding.test.ts`, `mcp-tools.discovery.test.ts`, `mcp-server.discovery.test.ts`, and the `mcp-discovery-*` suites: unchanged; they use other latches or stub `consumeDiscoveryRootGrant`.
- `discovery-authority.node-io.test.ts`: unchanged; it already proves the mapping of `ENOENT`, `EEXIST`, and other errors on which the argument relies.

## Pre-Mortem

- Review checklists: the risk is an argument that review cannot verify; T14 checks every interleaving mechanically and the self-review task walks the three templates before hand-off.
- Coverage: `discovery-root-grant.ts` and `repo-automation-service-discovery-agent.ts` already have entries in `extensions/drm-harness/jest.discovery-coverage.json` (90 percent line and 75 percent branch); T9 to T12 cover each new branch, and the comparison task checks both files for a drop.
- Mirror parity: not applicable; neither TypeScript file has a bundle copy, the PowerShell modules are not edited, and no fact of the execution-environment brief changes.
- File size: new interleaving tests go to a new file, because `discovery-root-grant.scan.test.ts` is already above the guidance tier; `discovery-root-grant.ts` passes the guidance tier slightly and stays below the 700 advisory tier.
- Test isolation: each test builds its own `MemoryStoreIO`; hooks are instance fields, so nothing global needs restoring. The Jest gates run through the normal parallel workers; no Pester gate and no full pytest gate apply, and the one Markdown edit is checked by its one contract test file.
- CI-only behavior: the tests use virtual forward-slash paths and no file system, so the Ubuntu and Windows legs behave the same.
- Evidence: every artifact goes to `<FEATURE>/evidence/<kind>/` with a clock-read UTC stamp; the failing run is recorded before any production edit.

## Write Set

- `extensions/drm-harness/src/discovery-root-grant.ts` (modify)
- `extensions/drm-harness/src/repo-automation-service-discovery-agent.ts` (modify)
- `extensions/drm-harness/test/discovery-root-grant.interleaving.test.ts` (create)
- `extensions/drm-harness/test/discovery-root-grant.scan.test.ts` (modify)
- `extensions/drm-harness/test/repo-automation-service-discovery.doctor.test.ts` (modify)
- `.dev/engineering/legacy-discovery-and-parity/enforcement.md` (modify)

## Implementation Plan

### Phase 0 — Baseline Capture

- [x] [P0-T1] Capture the static baseline of `extensions/drm-harness/` in `<FEATURE>/evidence/baseline/static-typescript.<timestamp>.md`
  - Run Prettier in check mode, ESLint, and the package `typecheck` script, without rewriting a file.
  - Acceptance: the artifact records the command, exit code, and finding count of each of the three steps.
- [x] [P0-T2] Capture the `Phase 0 baseline` of the `jest-extension` suite in coverage mode in `<FEATURE>/evidence/baseline/jest-extension.<timestamp>.md`
  - One local run; the cadence has no CI baseline for this suite.
  - Acceptance: the artifact records pass and fail counts, repo-wide line and branch coverage, line and branch coverage of the two source files of the write set, and `Duration seconds:`.
- [x] [P0-T3] Record the AC-6 search for other code that removes a root grant or its latch in `<FEATURE>/evidence/other/root-grant-removal-search.<timestamp>.md`
  - Scope: `extensions/drm-harness/src/`, `packages/`, `scripts/`, `.claude/hooks/`, `.claude/lib/`, `.codex/hooks/`, and the copies under `extensions/drm-harness/resources/`. Patterns: first `root-grants`, `RootGrant`, `.consumed`, and `drm-copilot/discovery` (the protected root, so that a removal of a parent directory is found); then, in every file that matches, removal and replacement calls (`remove(`, `unlink`, `rename`, `rmSync`, `rmdir`, `rmtree`, `Remove-Item`, `Directory]::Delete`, `File]::Delete`, `File]::Move`, `WriteAllText`).
  - Acceptance: the artifact carries `SearchScope:`, `SearchPatterns:`, and `SearchResult:`, and states for each match which file it removes or replaces. The expected result is that only `pruneExpiredRootGrants` removes a grant or its latch, and that `Write-DiscoveryStoreFileAtomic` removes only its staging file. A contrary match stops execution and is reported.

### Phase 1 — Implementation

- [ ] [P1-T1] [expect-fail] Create `extensions/drm-harness/test/discovery-root-grant.interleaving.test.ts` with T1 to T14 and record its run on the unchanged source
  - Evidence: `<FEATURE>/evidence/regression-testing/fail-before-interleaving.<timestamp>.md`, with `ExpectedExitCode: 1`.
  - Acceptance: the run exits 1; T6 passes; every other test fails on the assertion that the table states, not on a compile or setup error; T1 and T14 fail because two calls are admitted. No file under `src/` has changed.
- [ ] [P1-T2] [expect-fail] Add T15 and T16 to `extensions/drm-harness/test/repo-automation-service-discovery.doctor.test.ts` and record their run on the unchanged source
  - Evidence: `<FEATURE>/evidence/regression-testing/fail-before-doctor.<timestamp>.md`, with `ExpectedExitCode: 1`.
  - Acceptance: T15 and T16 fail because the warning for the invalid grant is missing; every existing case of the file passes.
- [ ] [P1-T3] Implement items 1 and 2 of `## Design` in `consumeRootGrant` of `extensions/drm-harness/src/discovery-root-grant.ts`
  - Update the function comment: a refusal by the confirmation writes a latch and removes it, every other refusal writes none. Add a comment at the confirmation that states the ordering reason. State in the comment of `pruneExpiredRootGrants` that the single-use guarantee depends on its removal order; its code does not change.
  - Update the one assertion of `discovery-root-grant.scan.test.ts` that `## Test Plan` names.
  - Acceptance: T1 to T14, `discovery-root-grant.scan.test.ts`, and `discovery-root-grant.test.ts` pass; the passing run is recorded in `<FEATURE>/evidence/regression-testing/pass-after-interleaving.<timestamp>.md`.
- [ ] [P1-T4] Implement item 3 of `## Design` in `consumeOptionalRootGrant` of `extensions/drm-harness/src/repo-automation-service-discovery-agent.ts`
  - Update the comment of `OptionalRootGrant.skipped` and of the function to name the invalid grant of the call itself.
  - Acceptance: T15, T16, and every existing case of the doctor suite pass.
- [ ] [P1-T5] Describe the confirmation in item 1 of `## Host-principal path` in `.dev/engineering/legacy-discovery-and-parity/enforcement.md`
  - State that the grant file is read again after the latch, that an absent file gives `AUTHORIZATION_EXPIRED`, and that the doctor also names an invalid grant bound to its own call.
  - Acceptance: the item states these three facts, and the contract test file that reads this document, `tests/scripts/dev_tools/test_discovery_documentation_contracts.py`, passes in the task check.
- [ ] [P1-T6] [phase-gate] Run the phase gate and record `<FEATURE>/evidence/qa-gates/phase-gate.P1.<timestamp>.md`
  - Stages 1 to 6, with the unit stage over the union of the test selections of P1-T1 to P1-T5.
  - Acceptance: one clean pass with zero failures; the artifact lists the union and the rule that produced it. No expected failure remains.

### Phase 2 — Final QC

- [ ] [P2-T1] Run Prettier, ESLint, and the type check on `extensions/drm-harness/` and record `<FEATURE>/evidence/qa-gates/static-typescript.<timestamp>.md`
  - Acceptance: each step exits 0 with zero findings, and Prettier in check mode reports no file to rewrite. A failure or a rewrite restarts Phase 2 from this task.
- [ ] [P2-T2] Run the full `jest-extension` suite in coverage mode and record `<FEATURE>/evidence/qa-gates/jest-extension.<timestamp>.md`
  - Acceptance: zero failing tests; the artifact records the same figures as the baseline, `Pass type: full`, `Tier: CURRENT`, `Restart reason:`, `Trigger files:`, and `Duration seconds:`. A failure is fixed and Phase 2 restarts from P2-T1.
- [ ] [P2-T3] Compare coverage with the baseline in `<FEATURE>/evidence/qa-gates/coverage-comparison.<timestamp>.md`
  - Acceptance: for both source files and repo-wide, the artifact lists baseline and final line and branch coverage. Both files meet their configured thresholds, no figure is below the baseline, and every added executable statement is covered.
- [ ] [P2-T4] Check off AC-1 to AC-8 in `.dev/active/1355-expired-grant-pruning-allows-replay/issue.md` and record `<FEATURE>/evidence/qa-gates/acceptance-criteria.<timestamp>.md`
  - Acceptance: the artifact maps each criterion to its tests and evidence, and a criterion is checked only when that evidence passes. It also lists every path changed since the merge base of `origin/main` and `HEAD`, including untracked files; outside `.dev/active/1355-expired-grant-pruning-allows-replay/`, `.dev/active/1007-discovery-malformed-root-grant-refuses-all-root-calls/` (review records carried by a cherry-picked commit), and the promotion records under `.dev/potential/`, the list equals `## Write Set`.
- [ ] [P2-T5] Perform the self-review and write `<FEATURE>/evidence/qa-gates/self-review.<timestamp>.md`
  - Resolve the templates only through `resolve_policy_audit_template_asset` with the selectors `template`, `code-review-template`, and `feature-audit-template`, and walk them against the branch diff from the merge base.
  - Acceptance: one PASS, FAIL, or N/A row per checklist item, the selector names recorded, and no FAIL row. A FAIL row is fixed and Phase 2 is run again before the self-review is rewritten.
