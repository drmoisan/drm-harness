# Code Review: UX skills and agents (#1328)

**Review Date:** 2027-01-02 (UTC)
**Reviewer:** feature-review agent
**Feature Folder:** `.dev/active/1328-ux-skills-and-agents`
**Base Branch:** `epic/ux-gated-workflow-integration` (merge base `128a6b99208422720a4fca8f44d0ac510fab9cb9`)
**Head Branch:** `feature/ux-skills-and-agents-1328` at `93046839de58e1340dbcc6d9c4ee3b7fbef8380c`
**Review Type:** First review

---

## Executive Summary

The branch adds the coordinating and phase skills of the gated UX workflow, three agents with model routing on Claude and Codex, and a Claude hook that limits what the three agents may write. Production code is small: one hook of 241 lines, one TypeScript write-scope area, and family-list additions in three languages. The skills are instructions, and their correctness depends on the merged library of #1326 and #1327. This review therefore executed the described approval procedure against that library and found the text and the functions in agreement.

**Top 3 risks:**
1. Rule U4 reads literal text. `ux-designer` has a Bash entry, and several literal spellings of a protected path pass the rule (F1). A forged approval record still fails its check, because no receipt exists; a changed run state could open the write boundary.
2. The coordinator writes the run state, which the write boundary trusts. The skill states this under `## Enforcement Boundaries`.
3. On Codex, the reviewer restriction is policy only. The skills state this.

**PR readiness recommendation:** **Ready** for the merge into the integration branch. Five criteria are pending integration CI.

---

## Findings Table

| Severity | File | Location | Finding | Recommendation | Rationale | Evidence |
|---|---|---|---|---|---|---|
| Minor | `.claude/hooks/enforce-ux-agent-write-scope.ps1` | `Get-UxAgentWriteScopeCommandDecision`; `.NOTES` | F1. A command that spells a protected path without the full literal text is not denied: a directory change followed by `ux-state.json` or `approvals/G1-1.json`, `git -C .dev/ux/w checkout approvals/G1-1.json`, a glob or a brace list in the file name, and a backslash before a character of a name. The help block names only variables and run-time paths as out of scope. | In a follow-up, deny a UX agent command that names `ux-state.json` or an `approvals/` segment at all, or allow `ux-designer` only the capture command, which its agent text already requires. Until then, name these spellings in the help block. | The spec limits U4 to a path that the command holds as a literal, so the rule meets its criterion. The receipt requirement stops a forged approval. The store rule of the write-boundary hook also applies to these agents. | Appendix B of `policy-audit.2027-01-02T08-31.md` |
| Minor | `scripts/harness-generation/sources/agents/ux-reviewer.json` | frontmatter key `memory` | F2. `memory: project` gives the agent a memory folder under `.claude/agent-memory/ux-reviewer/`, and rule U2 denies every write there. The agent is told to keep notes that it cannot store. | Decide in the wave-3 child: remove the key from `ux-reviewer`, or state that its memory is read only. Do not widen U2 without that decision. | Both the key and the rule are spec requirements, so the code follows the spec. The effect is a refused call and no loss of protection. | Dispatcher call in Appendix B |
| Info | `.claude/hooks/enforce-ux-agent-write-scope.ps1` | `Resolve-UxAgentWriteScopeTarget` | F3. A store path written through the root link of the process file system is not recognized as the receipt store for a file tool of `ux-designer` or `ux-brief-facilitator`. | No change required. | The help block states that resolution is lexical and follows no link. `ux-reviewer` is not affected, because U2 is an allowlist. | Appendix B |
| Info | `.claude/hooks/enforce-ux-agent-write-scope.ps1` | `Get-UxAgentWriteScopeFindingsDecision` | F4. The repository root is the payload working directory. When that is a subfolder, or the root of another worktree, a reviewer write with a correct absolute path is denied. | Keep the agent at the worktree root. Consider resolving the root from the path if the end-to-end run of wave 3 meets the case. | The direction is fail closed. | Appendix B |
| Info | `evidence/qa-gates/final-qc.jest-extension.2027-01-02T08-21.md` | command line | F5. The final Jest run wrote its coverage report to the scratch folder, as a JSON summary only, so no TypeScript lcov file existed below the worktree. | Write the lcov report of the final run to its canonical location in later children. | The recorded figures equal the JSON summary, which this review read. | `coverage/lcov.info` of the selection run of this review |

No file-size Warning: the largest covered file in the diff has 541 logical lines.

---

## Implementation Audit

### The hook

- Order of evaluation is correct. A dependency failure is decided first, a call of another agent leaves before the tool input is read, and U3 precedes U2, so a protected target gets the more specific reason.
- U3 resolves the target, and U2 judges the path as written. This combination denies `review/../approvals/` and does not accept an irregular spelling of the findings path.
- The store root comes from `Get-UxApprovalReceiptStoreRoot`; a failure to derive it denies the call.
- Each tool is read through its own path key, so an additional key in the payload cannot replace the real target.
- An error during evaluation gives a denial. Without the `catch`, the hook would end without a decision and the call would run.
- A dependency failure denies the calls of every agent. This is the convention of the harness and the text of the spec. The two imported modules are in the same pack as the hook.

### The skills

- The approval procedure is executable as written. The run-state template is valid, the named parameters exist, and the order of the steps matches the checks of the library.
- `gate_opened_at` is set before the owner is asked, and the lookup receives it as `-NotBefore`. A receipt typed for earlier material is therefore reported as `Replayed`.
- The recorded `approved_at` is the receipt instant, which the record check accepts.
- `### Revise` matches the function: a tag reopens its gate and the later gates, and an unlisted path is a correction.
- The limits are stated where they apply: no cryptographic authentication, no commit step, Codex policy only, no Copilot agents, no Codex evidence library before #1330.

### Agents, routing, and generation

- `ux-reviewer` has `Read`, `Grep`, `Glob`, and one write entry. `ux-designer` has one Bash entry for the capture command. No agent can reach `ux-approve`, and no agent preloads it.
- The family lists agree in the three routing configurations, Python, PowerShell, and TypeScript.
- `expandWriteScopeLiterals` removes repeated literals. No existing rule produced a repeated literal, so existing results are unchanged, and the order is kept.

---

## Test Quality Audit

| Aspect | Assessment |
|---|---|
| Hook suite | Covers each rule with allow and deny rows, look-alike paths, both dependency failures, the guard failure with exit 2, and the entry tail. The variable-held row fixes the stated limit. Rows for the spellings of F1 are absent |
| Contract suite | Reads headings, labels, and named tokens, and not sentences, in all four copies. It fails when a token stands under another heading. It proves structure; the semantic agreement was checked by the procedure run of this review |
| Routing tests | Each family at each band and the elevated C3 case, in Python and PowerShell; an accepted and a rejected receipt in TypeScript |
| Changed assertions | The order assertion of #1327 was made more specific, and no assertion was weakened |

### Typed Python review

The two production changes add names to existing typed collections. The new tests are fully annotated; `Any` occurs only in casts of parsed JSON. No suppression was added.

---

## Security / Correctness Checks

| Check | Result |
|---|---|
| Secrets or credentials | None in the diff |
| Process start or command construction | None; commands are read as text |
| Approval forgery by assertion | A record without a matching receipt fails `Test-UxApprovalRecord`; the reviewer cannot write a record or run a shell |
| Replay | A used hash and a receipt older than the gate opening are refused |
| Fail-closed behavior | Confirmed for a missing module, a missing guard, a resolver error, and an evaluation error |
| Absolute local paths in committed text | None added |

---

## Research Log

No external source was needed. The behavior of the library was read from `.claude/lib/ux-workflow/` and `.claude/lib/ux-approval/` at the reviewed head.

---

## Verdict

No blocking finding. F1 and F2 are recommended for a follow-up in the epic; F3 to F5 need no change on this branch. The branch is ready for the merge into the integration branch.
