# Acceptance criteria status (issue #1327, [P7-T10])

Timestamp: 2027-01-01T18-05
Command: `python3 SCRATCH/issue-1327-inv.py` (existence of every test the inventory names) and `python3 SCRATCH/issue-1327-acstatus.py` (check-off in `spec.md` and `user-story.md`); test results from the third pass of the final QA loop (`evidence/qa-gates/pester-final.*.md`, `pytest-final.*.md`, `jest-extension-final.*.md`)
EXIT_CODE: 0
Output Summary: 82 of the 86 criteria of `spec.md` and 22 of the 23 criteria of `user-story.md` are checked. AC-59, AC-60, AC-61, AC-62, and US-23 are unchecked and pending integration CI. 48 criteria of `spec.md` and 13 of `user-story.md` were checked in this task; the others were checked in earlier phases. Every test or test file that a `TEST:` row of `## Requirement Test Inventory` names exists in the tree (205 `TEST:` rows, 319 names checked), and the final Pester, pytest, and extension Jest runs passed with 0 failures on commit 85b6a6360. The two live-session checks of DD-13 are unverified.

## AC Status Summary

| Source file | Total | Checked | Unchecked | Notes |
| --- | --- | --- | --- | --- |
| `spec.md` | 86 | 82 | 4 | AC-59 to AC-62: pending integration CI |
| `user-story.md` | 23 | 22 | 1 | US-23: pending integration CI |

Checked in this task (`spec.md`): AC-10, AC-25, AC-26, AC-27, AC-28, AC-29, AC-30, AC-31, AC-32, AC-33, AC-34, AC-35, AC-36, AC-37, AC-38, AC-39, AC-40, AC-41, AC-42, AC-43, AC-44, AC-45, AC-46, AC-47, AC-48, AC-49, AC-50, AC-51, AC-52, AC-53, AC-54, AC-55, AC-56, AC-57, AC-58, AC-63, AC-64, AC-65, AC-76, AC-77, AC-78, AC-79, AC-80, AC-81, AC-82, AC-83, AC-85, AC-86.

Checked in this task (`user-story.md`): US-10, US-11, US-12, US-13, US-14, US-15, US-16, US-17, US-18, US-19, US-20, US-21, US-22.

## Pending integration CI (unchecked)

| Criterion | What it waits for |
| --- | --- |
| AC-59 | the job `poshqc / PowerShell hook suites (Linux)` on the integration branch |
| AC-60 | the Windows PowerShell QC shard jobs, the aggregator `poshqc / PowerShell QC`, and `poshqc / PowerShell QC static` |
| AC-61 | the extension tests on `ubuntu-latest` and `windows-latest` and the Python contract tests in the `quality-checks7` jobs |
| AC-62 | `CI Required Gate` on the integration branch head that contains this feature |
| US-23 | the same CI jobs as AC-59 and AC-60 |

The CI-only lane file `tests/scripts/codex-hooks/codex-pretooluse-integration.Tests.ps1` was not run locally; its result is part of this pending evidence and is the only evidence of no checked criterion.

## Live-session checks of DD-13

Both checks of `evidence/other/live-session-verification.*.md` (P7-T11) are `Result: UNVERIFIED`: the owner-typed `/ux-approve` capture in a non-isolated Claude Code session, and the denial of a model call of the `Skill` tool for `ux-approve`. They are a manual owner item (owner decision D3) and are not a condition of any criterion checked here. The availability of `UserPromptExpansion` at the pinned Claude Code version and the `tool_input.skill` field name stay unverified until the owner runs them.

## Criteria of `spec.md`

`RL`, `CC`, `XC`, and the other two-letter tags are the suite tags of `## Requirement Test Inventory` in the plan. After the split recorded in `evidence/qa-gates/isolation-and-size.*.md`, a case that the inventory assigns to the Claude or Codex capture suite or boundary suite is in that suite or in its part file.

| Criterion | Status | Test or evidence (inventory rows) |
| --- | --- | --- |
| AC-01 | PASS (checked in an earlier phase) | R-003: TEST: CC `AC-01 writes one receipt for the Claude envelope fixture`<br>R-043: TEST: RL `builds field <Field>`, twelve field rows |
| AC-02 | PASS (checked in an earlier phase) | R-004: TEST: XC `AC-02 writes one receipt for the Codex envelope fixture` |
| AC-03 | PASS (checked in an earlier phase) | R-027: TEST: RL `AC-03 accepts gate <Gate>`; RL `AC-03 rejects <Case>`, rows `G0`, `G5`, `g2`, missing gate<br>R-029: TEST: RL `AC-03 rejects <Case>`, rows doubled space, tab<br>R-030: TEST: RL `AC-03 rejects <Case>`, rows leading space, text before, text after, second line, `/UX-APPROVE`; RL `AC-03 accepts trailing whitespace` |
| AC-04 | PASS (checked in an earlier phase) | R-028: TEST: RL `AC-04 accepts option <Case>` (1 character, 64 characters, leading digit, inner hyphen); RL `AC-04 rejects option <Case>` |
| AC-05 | PASS (checked in an earlier phase) | R-009: TEST: CC `AC-66 rejects command_name <Value>`, rows absent, `fixture-plugin:ux-approve`, `ux-approve-fixture`, `fixture-ux-approve`, `UX-APPROVE`<br>R-023: TEST: RL `AC-05 codex <Outcome> prefix <Prefix>`; XC `AC-05 <Outcome> prompt <Case>`<br>R-024: TEST: RL `AC-05 claude rejects the dollar prefix` |
| AC-06 | PASS (checked in an earlier phase) | R-032: TEST: RL `AC-06 hashes the untrimmed UTF-8 bytes`; CC, XC `hashes the delivered prompt without trimming` |
| AC-07 | PASS (checked in an earlier phase) | R-005: TEST: RL `reads the accepted event from the module constant`; CC, XC `accepts the event the library constant names`<br>R-006: TEST: CC, XC `AC-07 writes nothing for another hook_event_name`; CC `AC-07 writes nothing for an absent hook_event_name` |
| AC-08 | PASS (checked in an earlier phase) | R-039: TEST: RL `AC-08 returns the hash of the written bytes as the file-name id`; RL `AC-76 stores no field named <Name>`, row `receipt_sha256` |
| AC-09 | PASS (checked in an earlier phase) | R-040: TEST: RL `AC-09 writes no bytes when the file exists`; CC, XC `AC-13 states that no receipt was written for <Condition>`, row create-new collision |
| AC-10 | PASS (checked in P7-T10) | R-035: TEST: RL `AC-10 derives the store root from the fixture profile`; CC, XC `ENV` behavioral part<br>R-041: TEST: RL `AC-10 fails the assertion for a store root <Case>`, rows inside, equal; RL `AC-10 passes for a sibling root with a shared name prefix`<br>R-042: TEST: `ENV` in RL, BH, CC, XC, PO, CM, CB, XB, TI, GC |
| AC-11 | PASS (checked in an earlier phase) | R-036: TEST: RL `AC-11 repository_sha256 equals the key segment`<br>R-038: TEST: CC, XC `uses the enclosing fixture worktree for the state read and the repository key`<br>R-047: TEST: RL `AC-11 expires_at is created_at plus 60 minutes`; RL `derives expires_at from the lifetime constant` |
| AC-12 | PASS (checked in an earlier phase) | R-050: TEST: CC, XC `AC-12 exits 0 with no block decision for <Case>`; CC, XC `emits context JSON with no decision key` |
| AC-13 | PASS (checked in an earlier phase) | R-051: TEST: CC, XC `AC-13 gives no output for a non-matching prompt`<br>R-052: TEST: CC, XC `AC-13 states that no UX run is active and writes nothing`<br>R-054: TEST: CC, XC `AC-13 states that no receipt was written for <Condition>`, six rows; CC, XC `emits the internal-failure text when a library load failed` |
| AC-14 | PASS (checked in an earlier phase) | R-053: TEST: CC, XC `AC-14 names the gate, the option, and the hash without the store path` |
| AC-15 | PASS (checked in an earlier phase) | `evidence/qa-gates/generation-and-scope.*.md` (P7-T8): empty diff<br>R-002: TEST: `authorize-root-epic-invocation.Tests.ps1` unedited, with the empty diff recorded in `phase-gate.P2` and `generation-and-scope` |
| AC-16 | PASS (checked in an earlier phase) | R-060: TEST: LK `AC-16 returns Found with the parsed receipt and its hash` |
| AC-17 | PASS (checked in an earlier phase) | R-061: TEST: LK `AC-17 returns Missing for <Case>`, rows empty store, absent store, other option only<br>R-064: TEST: LK `AC-17 keeps Found beside a later candidate of another option` |
| AC-18 | PASS (checked in an earlier phase) | R-070: TEST: LK `AC-18 <Outcome> at <Instant>`, six rows; LK `derives the effective expiry from the lifetime constant` |
| AC-19 | PASS (checked in an earlier phase) | R-068: TEST: LK `AC-19 UnrelatedScope: <Field>`, four rows |
| AC-20 | PASS (checked in an earlier phase) | R-065: TEST: LK `AC-20 Malformed: <Condition>`, rows unparseable, each missing field, wrong type, `schema_version`, id mismatch, two event mismatches, unknown runtime, future `created_at`<br>R-067: TEST: LK `checks capture_event against the accepted-event constant` |
| AC-21 | PASS (checked in an earlier phase) | R-069: TEST: LK `AC-21 Replayed: <Case>`; LK `AC-21 accepts created_at equal to NotBefore` |
| AC-22 | PASS (checked in an earlier phase) | R-062: TEST: LK `AC-22 gives a Reason for status <Status>`; LK AC-19 and AC-20 rows<br>R-072: TEST: LK `AC-22 returns the latest Found`; LK `AC-22 prefers <First> over <Second>`; LK `AC-22 returns Found beside every other status` |
| AC-23 | PASS (checked in an earlier phase) | R-073: TEST: LK `AC-23 calls no write or directory-creation seam for status <Status>`; LK `AC-16 returns the same Found result on a second call` |
| AC-24 | PASS (checked in an earlier phase) | R-074: TEST: LK `AC-24 has no receipt-by-value parameter`; LK `AC-24 exports no other receipt writer` |
| AC-25 | PASS (checked in P7-T10) | R-079: TEST: PO `truth table: <State> with a <Class> path`, 21 rows |
| AC-26 | PASS (checked in P7-T10) | R-079: TEST: PO `truth table: <State> with a <Class> path`, 21 rows |
| AC-27 | PASS (checked in P7-T10) | R-081: TEST: PO `AC-27 lists the production path and omits the preview path`; PO `lists two denied targets each with its own code`; CB, XB `AC-27 denies a call over a preview and a production path` |
| AC-28 | PASS (checked in P7-T10) | R-080: TEST: PO `AC-28 classifies an overlapping path as production` |
| AC-29 | PASS (checked in P7-T10) | R-084: TEST: CB, XB `AC-29 gives no output for <Tool> with no fixture state`; CB, XB `AC-29 gives no output when the profile or upstream call fails with no fixture state` |
| AC-30 | PASS (checked in P7-T10) | R-082: TEST: PO, CB, XB `AC-30 names ux-state.json for <Case>` |
| AC-31 | PASS (checked in P7-T10) | R-085: TEST: CB, XB `AC-31 denies an injected error with UX_BOUNDARY_INTERNAL_ERROR` |
| AC-32 | PASS (checked in P7-T10) | R-093: TEST: CB `AC-32 reads <Field> for <Tool>`<br>R-094: TEST: CB `AC-32 denies <Tool> with <FieldCase>`; CB `AC-32 gives no output for <RunCase>` |
| AC-33 | PASS (checked in P7-T10) | R-088: TEST: PO, CB `AC-33 classifies a backslash path as <Class>`; XB `classifies a backslash path as its forward-slash form` |
| AC-34 | PASS (checked in P7-T10) | R-095: TEST: XB `AC-34 evaluates <PatchCase>`; XB `gives no output for a file tool that names no file` |
| AC-35 | PASS (checked in P7-T10) | R-096: TEST: CM `returns the literal target of <Command>`, nine rows; CB, XB `AC-35 <Outcome> <Command> on a <PathKind> path` |
| AC-36 | PASS (checked in P7-T10) | R-099: TEST: CM `marks <Kind> as unresolvable`, four rows; CM `resolves an absolute operand after cd`; CB, XB `AC-36 denies <Kind>`; CB, XB `AC-36 gives no output for <RunCase>` |
| AC-37 | PASS (checked in P7-T10) | R-087: TEST: CB `AC-37 uses the sibling fixture state for a sibling target`; XB `evaluates a sibling fixture worktree target against the sibling ux-state.json` |
| AC-38 | PASS (checked in P7-T10) | R-089: TEST: PO `AC-38 <Outcome> <Case>`; CB, XB `AC-38 denies <Tool> under the fixture store <StateCase>` |
| AC-39 | PASS (checked in P7-T10) | R-091: TEST: PO `AC-39 starts with the prefix and the first denied code in <Order>`; CB, XB `AC-39` |
| AC-40 | PASS (checked in P7-T10) | R-108: TEST: CM `returns an uncovered-form record for <Form>`, eight rows; CB, XB `AC-40 <Outcome> <RunCase>` |
| AC-41 | PASS (checked in P7-T10) | R-078: TEST: PY `AC-41 has one hash for <Twin> in every location`; PY `AC-41 fails for a mutated copy` |
| AC-42 | PASS (checked in P7-T10) | R-012: TEST: SK `AC-42 carries disable-model-invocation true in <Copy>`<br>R-015: TEST: `HarnessGeneration.RepoGate.Tests.ps1` unedited, with the generator check recorded in `generation-and-scope` |
| AC-43 | PASS (checked in P7-T10) | R-018: TEST: SK `AC-43 states <Statement> in <Copy>`, three statement rows per copy |
| AC-44 | PASS (checked in P7-T10) | R-013: TEST: RG `registers record-ux-approval under UserPromptExpansion with matcher ux-approve`; RG `registers no UserPromptSubmit hook in the Claude settings`<br>R-014: TEST: RG `registers record-ux-approval in a second Codex UserPromptSubmit table`<br>R-016: TEST: RG `equals its bundle copy: <File>` |
| AC-45 | PASS (checked in P7-T10) | R-016: TEST: RG `equals its bundle copy: <File>`<br>R-019: TEST: RG `keeps one PreToolUse registration in <Runtime>`; `PreToolUseDispatch.Parity.Tests.ps1` `registers exactly one PreToolUse entry, the dispatcher, in .claude/settings.json`<br>R-077: TEST: RG `registers enforce-ux-write-boundary last in the <Runtime> group`<br>R-123: TEST: `PreToolUseDispatch.Parity.Tests.ps1` `has parity envelopes for <Leaf>` and `<Runtime> envelope <Key> yields the same per-hook and combined decisions in both modes`<br>R-124: TEST: RG `sets the Codex dispatcher timeout to the registry sum`; `PreToolUseDispatch.Parity.Tests.ps1` `sets the Codex dispatcher timeout to the registry timeout sum` |
| AC-46 | PASS (checked in P7-T10) | R-017: TEST: RG `holds the matrix entry <Name>`; `HarnessParityMatrix.RepoGate.Tests.ps1`; `HarnessHookParity.RepoGate.Tests.ps1` `reports no H1 to H5 violation on the committed matrix` |
| AC-47 | PASS (checked in P7-T10) | R-109: TEST: PY `lists <Path> in <Manifest>`; the two pack-manifest completeness tests; `test_push_down_pack_manifest_dependency_closure.py` |
| AC-48 | PASS (checked in P7-T10) | R-110: TEST: `codex-agents-customizations.test.ts` (the P6-T2 test); `test_ux_approval_directory_publishes_stored_resources`; `test_ux_approval_resources_match_claude_lib_sources`<br>R-111: TEST: XC, XB `holds the two-branch import form`; `test_every_psscriptroot_occurrence_is_recognized` |
| AC-49 | PASS (checked in P7-T10) | R-112: TEST: PY `states <Line> in brief copy <Copy>`; `test_brief_copies_are_byte_identical`<br>R-193: TEST: GP `states <Statement> in brief copy <Copy>`; `test_brief_copies_are_byte_identical` |
| AC-50 | PASS (checked in P7-T10) | R-114: TEST: SK `AC-50 states <Statement> in <Location>` |
| AC-51 | PASS (checked in P7-T10) | R-107: TEST: SK `AC-51 lists <Class> in <Location>`; SK `AC-51 keeps the uncovered section apart from the covered tools`; SK `AC-51 states the carry contract in <Copy>` |
| AC-52 | PASS (checked in P7-T10) | R-106: TEST: SK `AC-52 states <Statement> in <Location>` |
| AC-53 | PASS (checked in P7-T10) | `evidence/other/contract-verification.2027-01-01T10-21.md` (P0-T7)<br>R-127: NO-TEST: evidence check `contract-verification` of P0-T7; a unit test cannot compare the tree with the spec text |
| AC-54 | PASS (checked in P7-T10) | `evidence/qa-gates/isolation-and-size.*.md` (P7-T9)<br>R-128: NO-TEST: evidence check `isolation-and-size` of P7-T9 (`Invoke-PoshQCLeakScan` and the fixture search) |
| AC-55 | PASS (checked in P7-T10) | `evidence/qa-gates/isolation-and-size.*.md` (P7-T9)<br>R-128: NO-TEST: evidence check `isolation-and-size` of P7-T9 (`Invoke-PoshQCLeakScan` and the fixture search) |
| AC-56 | PASS (checked in P7-T10) | `evidence/qa-gates/coverage-delta.*.md` (P7-T7)<br>R-129: NO-TEST: evidence check `coverage-delta` of P7-T7 |
| AC-57 | PASS (checked in P7-T10) | `evidence/qa-gates/isolation-and-size.*.md` (P7-T9), with the split points in the plan notes<br>R-130: TEST: PY `keeps <Twin> below 500 lines`; GP `keeps the helper at most 500 lines in every location`; with `isolation-and-size` of P7-T9 |
| AC-58 | PASS (checked in P7-T10) | R-131: TEST: `ClaudeLibModuleConvention.Tests.ps1`; `hook-dependency-guard-completeness.Tests.ps1`; `PreToolUsePayload.Contract.Tests.ps1`, all unedited |
| AC-59 | unchecked: pending integration CI | R-132: NO-TEST: pending integration CI; `ac-status` of P7-T10 lists them unchecked |
| AC-60 | unchecked: pending integration CI | R-132: NO-TEST: pending integration CI; `ac-status` of P7-T10 lists them unchecked |
| AC-61 | unchecked: pending integration CI | R-132: NO-TEST: pending integration CI; `ac-status` of P7-T10 lists them unchecked |
| AC-62 | unchecked: pending integration CI | R-132: NO-TEST: pending integration CI; `ac-status` of P7-T10 lists them unchecked |
| AC-63 | PASS (checked in P7-T10) | R-115: TEST: TI `AC-63 denies skill name <Value>`, seven rows<br>R-117: TEST: TI `AC-63 denies <Condition>`, four rows; TI `decides without reading a file`<br>R-118: TEST: TI `AC-63 denies skill name <Value>` (prefix and token); TI `emits the deny as permissionDecision deny JSON at exit 0` |
| AC-64 | PASS (checked in P7-T10) | R-119: TEST: TI `AC-64 gives no output for <Case>`, fourteen rows<br>R-120: TEST: TI `gives no output for an injected error`<br>R-121: TEST: TI `writes no state`; TI `ENV`; TI `decides without reading a file` |
| AC-65 | PASS (checked in P7-T10) | R-019: TEST: RG `keeps one PreToolUse registration in <Runtime>`; `PreToolUseDispatch.Parity.Tests.ps1` `registers exactly one PreToolUse entry, the dispatcher, in .claude/settings.json`<br>R-020: TEST: RG `registers the typed-invocation hook as the one hook of the Skill group`<br>R-021: TEST: RG `admits Skill in the Claude dispatcher matcher`; `claude-settings.Tests.ps1` `registers a single PreToolUse dispatcher entry without a timeout key`<br>R-022: TEST: RG `names the dispatcher matrix entry by the new matcher`; `HarnessParityMatrix.RepoGate.Tests.ps1`<br>R-113: TEST: RG `ships no Codex copy of the typed-invocation hook`; PY `lists <Path> in <Manifest>`, row for the hook<br>R-123: TEST: `PreToolUseDispatch.Parity.Tests.ps1` `has parity envelopes for <Leaf>` and `<Runtime> envelope <Key> yields the same per-hook and combined decisions in both modes` |
| AC-66 | PASS (checked in an earlier phase) | R-008: TEST: CC `AC-66 rejects expansion_type <Value>`, rows `mcp_prompt`, `SLASH_COMMAND`, absent<br>R-009: TEST: CC `AC-66 rejects command_name <Value>`, rows absent, `fixture-plugin:ux-approve`, `ux-approve-fixture`, `fixture-ux-approve`, `UX-APPROVE`<br>R-025: TEST: CC `matches from command_name and command_args when the prompt carries leading text`<br>R-026: TEST: CC `AC-66 rejects command_args <Case>`; CC `AC-66 accepts command_args with trailing whitespace` |
| AC-67 | PASS (checked in an earlier phase) | R-149: TEST: BH `returns exactly the eight properties as strings`<br>R-150: TEST: BH `maps <Property> from <Source>`, row `gate`<br>R-151: TEST: BH `maps <Property> from <Source>`, row `option`<br>R-152: TEST: BH `maps <Property> from <Source>`, row `repository`<br>R-153: TEST: BH `maps <Property> from <Source>`, row `workflow_slug`<br>R-155: TEST: BH `maps <Property> from <Source>`, row `session`<br>R-156: TEST: BH `maps <Property> from <Source>`, row `recorded_at` |
| AC-68 | PASS (checked in an earlier phase) | R-154: TEST: BH `maps <Property> from <Source>`, row `receipt_sha256`; BH `AC-68 returns the hash of the bytes when the file holds a receipt_sha256 field of another value` |
| AC-69 | PASS (checked in an earlier phase) | R-157: TEST: BH `AC-69 returns created_at plus the lifetime for a later stored expires_at`; BH `AC-69 returns the stored expires_at when it is earlier`; BH `renders expires_at in the seven-fraction-digit UTC form`; BH `derives the eff... |
| AC-70 | PASS (checked in an earlier phase) | R-159: TEST: BH `returns null for <Condition>`, rows `-ReceiptSha256` with an uppercase character, of 63 characters, empty `-Session`, `-WorkflowSlug` not kebab-case, `-Repository` differs<br>R-161: TEST: BH `returns null for <Condition>`, rows no file, unparseable bytes, missing field, `schema_version`, `capture_event`, `created_at` form, `expires_at` form, hash differs, `session_id`, `workflow`, `repository_sha256`, `rep...<br>R-162: TEST: BH `returns null for <Condition>`, row a byte reader that throws |
| AC-71 | PASS (checked in an earlier phase) | R-160: TEST: BH `reads only the four candidate paths in gate order`; BH `declares no clock, replay, list, or write parameter`<br>R-163: TEST: BH `returns a fixture receipt of a past year`; SI `keeps a consumed approval valid after the receipt expired` |
| AC-72 | PASS (checked in an earlier phase) | R-165: TEST: BH `returns the by-hash result from the lookup scriptblock`<br>R-166: TEST: SI `validates a fixture record through the real lookup` |
| AC-73 | PASS (checked in an earlier phase) | R-167: TEST: SI `rejects <Case> with <Code>`, three `RECEIPT_NOT_FOUND` rows<br>R-168: TEST: SI `rejects <Case> with <Code>`, two `RECEIPT_MISMATCH` rows |
| AC-74 | PASS (checked in an earlier phase) | R-169: TEST: SI `reports the approved fixture gate as valid at resumption`; SI `reports the fixture gate as invalid for another repository value` |
| AC-75 | PASS (checked in an earlier phase) | R-148: TEST: RL `AC-11 repository_sha256 equals the key segment` (equality with the function); BH `AC-75 returns the repository key as repository and as the path segment` |
| AC-76 | PASS (checked in P7-T10) | `evidence/qa-gates/generation-and-scope.*.md` (P7-T8): empty diff for the three `ux-workflow` locations<br>R-170: TEST: RL `AC-76 stores no field named <Name>`, five rows; LK passes unedited after P1-T5 (acceptance of P1-T5)<br>R-171: NO-TEST: evidence check, the empty diff recorded in `phase-gate.P1` and `generation-and-scope` |
| AC-77 | PASS (checked in P7-T10) | R-174: TEST: PC `AC-17 path classification <Name> <Runtime>`, six AC-77 rows; GC `exempts <Form>`; GX `classifies the record form <Form> as not an implementation path`<br>R-175: TEST: GC `AC-77 decides the backslash spelling of <Path> as its forward-slash spelling`; GX `classifies a backslash marker path as its forward-slash spelling` |
| AC-78 | PASS (checked in P7-T10) | R-176: TEST: PC rows for the three code files; GC `does not exempt <Condition>`, row a code file<br>R-177: TEST: PC rows for the four unknown JSON names; GC `does not exempt <Condition>`, row an unknown JSON name<br>R-178: TEST: PC rows for the four look-alike folders; GC `does not exempt <Condition>`, row a look-alike folder<br>R-179: TEST: PC rows for the three `..` paths; GC `does not exempt <Condition>`, three `..` rows<br>R-180: TEST: PC rows for the four slug variants; GC `does not exempt <Condition>`, row a slug that is not kebab-case<br>R-181: TEST: PC rows `G5-1.json`, `G1-0.json`, `G1-01.json`, `G1.json`; GC `does not exempt <Condition>`, four gate and sequence rows<br>R-182: TEST: PC row for the extra level; GC `does not exempt <Condition>`, row an extra folder level<br>R-183: TEST: PC rows for the two case variants; GC `does not exempt <Condition>`, two case rows<br>R-184: TEST: PC row for the doubled suffix; GC `does not exempt <Condition>`, rows a doubled suffix and a trailing line break |
| AC-79 | PASS (checked in P7-T10) | R-185: TEST: GC `AC-79 does not deny <Tool> of <Form> with no ready checkpoint`; GC `AC-79 denies a Write of <Path> with PREIMPLEMENTATION_GATE_BLOCKED`<br>R-186: TEST: GX `AC-79 does not classify a patch with only exempt <Marker> markers`; GX `AC-79 classifies a mixed patch as an implementation command` |
| AC-80 | PASS (checked in P7-T10) | R-187: TEST: PC `AC-17 command classification <Name> <Runtime>`, three AC-80 rows; GC, GX `AC-80 classifies <Command> as an implementation command` |
| AC-81 | PASS (checked in P7-T10) | R-188: TEST: GP `keeps the four copies of the ux-records helper byte-identical`; GP `fails the comparison for a mutated copy`; GP `keeps the helper at most 500 lines in every location`<br>R-189: TEST: GP `lists <Entry> in the <Surface> core.json pack manifest`; `test_push_down_pack_manifest_dependency_closure.py` unedited<br>R-190: TEST: GP `dot-sources the ux-records helper in the guarded form in the copy under <Root>`; GP `keeps the bundle copy of the <Surface> gate equal to its source`; GP `keeps the <Surface> gate below 700 lines`<br>R-191: TEST: `legacy-codex-hook-contracts.Tests.ps1` `parse-checks each root and bundled hook and keeps every file within 500 lines`; `enforce-orchestration-preimplementation-gate.Parity.Tests.ps1`; `enforce-orchestration-preimplement... |
| AC-82 | PASS (checked in P7-T10) | R-192: TEST: GP `states <Statement> in the helper help block`, five rows<br>R-193: TEST: GP `states <Statement> in brief copy <Copy>`; `test_brief_copies_are_byte_identical` |
| AC-83 | PASS (checked in P7-T10) | R-194: TEST: GP `names the helper in the gate files only`; CB, XB pass unedited in the P6-T18 union with the helper present |
| AC-84 | PASS (checked in an earlier phase) | R-197: TEST: CC, XC `AC-84 <Outcome> when <StateCase>`, row `-StateExists` false<br>R-198: TEST: CC, XC `uses workflow_slug of the fixture state as the store path segment`; CC, XC `reads the state through Read-UxStateDocument once`<br>R-199: TEST: CC, XC `AC-84 <Outcome> when <StateCase>`, rows null bytes, not a JSON object, another `artifact_type`, absent slug, slug `Fixture_Flow`<br>R-200: TEST: CC, XC `AC-84 <Outcome> when <StateCase>`, two rows for a seam that throws |
| AC-85 | PASS (checked in P7-T10) | R-202: TEST: CB, XB `AC-85 <Outcome> when <StateCase>`, row `-StateExists` false<br>R-203: TEST: CB, XB `AC-85 <Outcome> when <StateCase>`, rows null bytes, refused state, absent slug, slug `Fixture_Flow`<br>R-204: TEST: CB, XB `AC-85 <Outcome> when <StateCase>`, row a seam that throws; CB, XB AC-25 and AC-26 rows<br>R-205: TEST: CB, XB `reads the state once per resolved worktree in one call` |
| AC-86 | PASS (checked in P7-T10) | R-221: TEST: PM `reports <Pattern> as malformed`, six rows; PO `treats a fixture profile with <MalformedPattern> as unreadable`; CB, XB `denies an in-worktree write when the fixture profile holds <MalformedPattern>`<br>R-222: TEST: CB, XB `classifies src/../src/main/fixture.ts as src/main/fixture.ts`<br>R-223: TEST: PM runs every row with `-ForEach` over both copies; PY `AC-41 has one hash for <Twin> in every location` |

## Criteria of `user-story.md`

The user-story criteria carry no identifier in the file; `US-nn` is the number in document order. Each is judged through the spec criteria that state the same behavior.

| Criterion | Text | Spec criteria | Status |
| --- | --- | --- | --- |
| US-01 | On Claude, an owner-typed `/ux-approve <gate> <option>` command (a fixture `UserPromptExpansion` envelope in tests) writes one receipt ou... | AC-01 | checked earlier in this plan |
| US-02 | On Codex, the same command with the `/` or the `$` prefix (a fixture `UserPromptSubmit` envelope in tests) writes a receipt of the same s... | AC-02, AC-05 | checked earlier in this plan |
| US-03 | Text that is not the fixed form, and an envelope from an event other than the runtime's accepted capture event, writes no receipt. | AC-03, AC-04, AC-07, AC-66 | checked earlier in this plan |
| US-04 | The capture hook never blocks the owner's prompt, and its context text says whether a receipt was written and, when written, names the ga... | AC-12, AC-13, AC-14 | checked earlier in this plan |
| US-05 | A typed approval in a worktree with no active UX run writes no receipt and says why. | AC-13 | checked earlier in this plan |
| US-06 | The receipt lookup returns `Found` for a matching, unexpired receipt and otherwise returns `Missing`, `Expired`, `UnrelatedScope`, `Malfo... | AC-16 to AC-22 | checked earlier in this plan |
| US-07 | No agent statement, directive, or hash alone produces a receipt or a `Found` result (UX-07, receipt side). | AC-24, AC-73 | checked earlier in this plan |
| US-08 | A lookup by receipt hash and session returns the receipt under the field names of the upstream approval-record check (`gate`, `option`, `... | AC-67, AC-72 | checked earlier in this plan |
| US-09 | The returned receipt hash is computed from the stored file bytes, the returned expiry is never later than the creation time plus the rece... | AC-68, AC-69 | checked earlier in this plan |
| US-10 | The preimplementation gate on Claude and on Codex treats `.dev/ux/application-profile.json` and the approval record and approval manifest... | AC-77, AC-78, AC-79, AC-81 | checked in P7-T10 |
| US-11 | The `.dev/ux/` classification gives no approval authority and does not exempt `git add` or `git commit`; the hook help and the execution-... | AC-80, AC-82 | checked in P7-T10 |
| US-12 | Before G3 is approved, a write to a declared preview or production path is denied on Claude and on Codex; after G3 and before G4 a previe... | AC-25, AC-26 | checked in P7-T10 |
| US-13 | A call that extends from a preview path into a production path before G4 is denied, and the deny text lists the production path (UX-06). | AC-27 | checked in P7-T10 |
| US-14 | Claude `Write`, `Edit`, and `NotebookEdit`, Codex `apply_patch`, `Edit`, and `Write`, and Bash write commands with a visible target are c... | AC-32, AC-34, AC-35, AC-36 | checked in P7-T10 |
| US-15 | A visible agent write to the receipt store is denied at all times. | AC-38 | checked in P7-T10 |
| US-16 | With no `ux-state.json` present and no receipt-store target, ordinary non-UX workflows are unaffected: the boundary hook emits nothing. | AC-29 | checked in P7-T10 |
| US-17 | An unreadable or invalid `ux-state.json` denies preview and production writes and names the file. | AC-30 | checked in P7-T10 |
| US-18 | Uncovered paths are documented in the `ux-approve` skill and the hook help, separately from the covered tools, with the stated contract t... | AC-40, AC-51 | checked in P7-T10 |
| US-19 | A `ux-approve` command skill ships with model invocation disabled on Claude, generated from its harness source; hooks, library, and skill... | AC-42, AC-44, AC-47, AC-48 | checked in P7-T10 |
| US-20 | The hook help, the skill text, and the execution-environment brief state that the receipt prevents fabrication by assertion, is not crypt... | AC-50, AC-52 | checked in P7-T10 |
| US-21 | Every simulated approval in tests is a labeled fixture, and no test creates a file or reads a real user profile. | AC-54, AC-55 | checked in P7-T10 |
| US-22 | Each new PowerShell production file has at least 85% line coverage in the local gate, and new files stay within the 500/700/800 line tiers. | AC-56, AC-57 | checked in P7-T10 |
| US-23 | The new hook suites pass in the Linux hook-suite job and the Windows PowerShell shard jobs, with coverage confirmed by the aggregator (pe... | AC-59 to AC-62 | unchecked: pending integration CI |

## Inventory rows with no test (policy-only and evidence-only rows)

| Row | Requirement | Reason |
| --- | --- | --- |
| R-127 | `## Upstream Contracts Consumed`, AC-53: the eleven Phase 0 items, `BLOCKED` when absent | NO-TEST: evidence check `contract-verification` of P0-T7; a unit test cannot compare the tree with the spec text |
| R-128 | `## Constraints & Risks`, AC-54, AC-55: labeled fixtures, no file, no real profile, no leak | NO-TEST: evidence check `isolation-and-size` of P7-T9 (`Invoke-PoshQCLeakScan` and the fixture search) |
| R-129 | AC-56: 85% line coverage for each new PowerShell production file, none excluded | NO-TEST: evidence check `coverage-delta` of P7-T7 |
| R-132 | AC-59 to AC-62: integration CI results | NO-TEST: pending integration CI; `ac-status` of P7-T10 lists them unchecked |
| R-133 | `## Inputs / Outputs`: no configuration key and no settings key | NO-TEST: evidence check `generation-and-scope` of P7-T8 (changed-file list), beside the `ENV` cases of R-042 |
| R-135 | DD-13: live-session verification record, unverified until run | NO-TEST: manual by design; isolated subagents run the default branch's hook copies, so no task can observe a live session, and the record carries `Result: UNVERIFIED` and gates nothing |
| R-136 | `## Behavior` steps 5 and 6, Enforcement Limits: the coordinator calls the lookups, passes the DD-14 scriptblock, and honors the result | NO-TEST: policy only; another child's agent behavior, and no code of this feature decides it |
| R-137 | Enforcement Limits: editing `ux-state.json` alone can open a boundary | NO-TEST: disclosed limit (DD-9); the statement is tested by R-106 |
| R-138 | Enforcement Limits: same-session receipt forgery by a direct store write | NO-TEST: disclosed limit; the statement is tested by R-114 |
| R-139 | Enforcement Limits: Bash targets not visible in command text | NO-TEST: disclosed limit; the recognized forms are tested by R-108 and the list by R-107 |
| R-140 | Enforcement Limits: MCP tools, subprocesses, a human edit, Copilot | NO-TEST: outside the hook surface; the list is tested by R-107 |
| R-141 | Enforcement Limits, DD-2: scheduled task or `/loop` origin; no payload field proves a human typed the command | NO-TEST: undocumented runtime behavior; no fixture can represent it |
| R-142 | Enforcement Limits, DD-13: a `Skill` envelope without `tool_input.skill`; a Codex model-initiated skill use | NO-TEST: disclosed limit; the no-output result is tested by R-119 |
| R-143 | Enforcement Limits: isolated subagents run the default branch's hook copies | NO-TEST: runtime fact of the brief; the branch behavior is proven by the Pester suites |
| R-144 | DD-2: availability of `UserPromptExpansion` at the pinned version | NO-TEST: unverified until the owner runs check 1 of the record |
| R-145 | `## Proposed File Inventory`: the `large` batch-budget route before the first production edit | NO-TEST: orchestrator checkpoint state, outside this plan's file set |
| R-147 | `## Proposed File Inventory`: the promotion record under `.dev/potential/promoted/` is committed by the promotion step and edited by no task | NO-TEST: evidence check `generation-and-scope` of P7-T8 (the record is in the changed-file list and inside the inventory; no task names the path) |
| R-171 | DD-14, DD-16, CD-1, AC-76: no file of the `ux-workflow` library or its copies is edited | NO-TEST: evidence check, the empty diff recorded in `phase-gate.P1` and `generation-and-scope` |
| R-173 | DD-14 disclosed limit: a record validates only in the worktree root and profile of the approval | NO-TEST: disclosed limit; the null result for another key is tested by R-161 |
| R-196 | DD-15 limitation: staging `.dev/ux/` records needs a ready checkpoint or a bookkeeping root; accepted widening for a nested or outside path with the record tail | NO-TEST: disclosed limitation; the classification itself is tested by R-187, and the absolute-spelling rows of R-174 show the unanchored start |
| R-225 | DD-16 disclosed limit: on a file system that ignores case a path in another case is not matched | NO-TEST: disclosed limit; the case-sensitive rule is tested by R-220 |
