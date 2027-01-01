Timestamp: 2027-01-01T06-03
Command: git diff --numstat --no-renames <merge base of origin/main and HEAD> and git diff -U0 <merge base> per file
EXIT_CODE: 0
Output Summary:
- Merge base: dfceb57c3.
- Total: 166 lines added, 108 removed, net +58 lines; 39344 UTF-8 bytes added, 28809 removed, net +10535 bytes.
- Included: instruction source text, which is the hand-edited `.claude` and `.agents` skills and standards, the harness generation sources of agents, rules, and skills, and `README.md`.
- Excluded: mirrors (the `.agents` copy of `execution-environment`), bundles, generated files, tests, product code, the text of hook scripts, the feature folder, and the ledger. The two bundle-only legacy C# files are excluded as bundle files.
- A byte figure counts a changed line with its line terminator. Each per-file net equals the change of the file size.

| File | Lines added | Lines removed | Net lines | Bytes added | Bytes removed | Net bytes |
|---|---|---|---|---|---|---|
| `.agents/skills/atomic-plan-contract/SKILL.md` | 3 | 2 | +1 | 2978 | 1835 | +1143 |
| `.agents/skills/atomic-plan-contract/references/standard.md` | 2 | 2 | +0 | 2098 | 1917 | +181 |
| `.agents/skills/csharp-change-budget-router/references/standard.md` | 1 | 1 | +0 | 322 | 407 | -85 |
| `.agents/skills/invoke-csharp-engineer/references/standard.md` | 1 | 1 | +0 | 535 | 534 | +1 |
| `.agents/skills/invoke-python-engineer/references/standard.md` | 1 | 1 | +0 | 548 | 554 | -6 |
| `.agents/skills/powershell-change-budget-router/references/standard.md` | 1 | 1 | +0 | 308 | 329 | -21 |
| `.agents/skills/python-change-budget-router/references/standard.md` | 2 | 2 | +0 | 774 | 786 | -12 |
| `.claude/skills/atomic-plan-contract/SKILL.md` | 12 | 52 | -40 | 5862 | 6560 | -698 |
| `.claude/skills/epic-orchestrate/SKILL.md` | 1 | 1 | +0 | 67 | 97 | -30 |
| `.claude/skills/execution-environment/SKILL.md` | 1 | 1 | +0 | 848 | 764 | +84 |
| `.claude/skills/invoke-csharp-engineer/SKILL.md` | 3 | 3 | +0 | 618 | 610 | +8 |
| `.claude/skills/invoke-powershell-engineer/SKILL.md` | 2 | 2 | +0 | 579 | 591 | -12 |
| `.claude/skills/invoke-python-engineer/SKILL.md` | 3 | 3 | +0 | 774 | 773 | +1 |
| `.claude/skills/orchestrate/SKILL.md` | 31 | 2 | +29 | 4075 | 1063 | +3012 |
| `.claude/skills/parallel-orchestrate/SKILL.md` | 1 | 1 | +0 | 67 | 97 | -30 |
| `README.md` | 1 | 1 | +0 | 467 | 409 | +58 |
| `scripts/harness-generation/sources/agents/atomic-executor.md` | 8 | 2 | +6 | 1309 | 588 | +721 |
| `scripts/harness-generation/sources/agents/csharp-typed-engineer.json` | 1 | 1 | +0 | 350 | 349 | +1 |
| `scripts/harness-generation/sources/agents/orchestrator.md` | 5 | 5 | +0 | 766 | 574 | +192 |
| `scripts/harness-generation/sources/agents/powershell-typed-engineer.json` | 1 | 1 | +0 | 386 | 392 | -6 |
| `scripts/harness-generation/sources/agents/powershell-typed-engineer.md` | 1 | 1 | +0 | 234 | 225 | +9 |
| `scripts/harness-generation/sources/agents/python-typed-engineer.json` | 1 | 1 | +0 | 377 | 383 | -6 |
| `scripts/harness-generation/sources/agents/python-typed-engineer.md` | 1 | 1 | +0 | 326 | 317 | +9 |
| `scripts/harness-generation/sources/rules/orchestrator-state.json` | 1 | 0 | +1 | 44 | 0 | +44 |
| `scripts/harness-generation/sources/rules/orchestrator-state.md` | 13 | 0 | +13 | 970 | 0 | +970 |
| `scripts/harness-generation/sources/rules/plan-acceptance-gates.json` | 1 | 1 | +0 | 460 | 417 | +43 |
| `scripts/harness-generation/sources/rules/plan-acceptance-gates.md` | 22 | 9 | +13 | 6956 | 4738 | +2218 |
| `scripts/harness-generation/sources/rules/powershell.md` | 3 | 3 | +0 | 590 | 579 | +11 |
| `scripts/harness-generation/sources/skills/csharp-change-budget-router.substitutions.json` | 16 | 1 | +15 | 1504 | 285 | +1219 |
| `scripts/harness-generation/sources/skills/feature-promotion-lifecycle.substitutions.json` | 1 | 1 | +0 | 1461 | 1462 | -1 |
| `scripts/harness-generation/sources/skills/powershell-change-budget-router.substitutions.json` | 8 | 3 | +5 | 1294 | 780 | +514 |
| `scripts/harness-generation/sources/skills/python-change-budget-router.substitutions.json` | 17 | 2 | +15 | 1397 | 394 | +1003 |
| **Total** | 166 | 108 | +58 | 39344 | 28809 | +10535 |
