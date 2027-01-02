# Task check: P5-T1

Timestamp: 2027-01-01T14-02
Command: `pwsh -NoProfile -File SCRATCH/issue-1327-probe-skill.ps1` (calls `Get-HarnessSkillContractViolation -Name ux-approve` on `.agents/skills/ux-approve/references/standard.md` and counts the body lines of `.agents/skills/ux-approve/SKILL.md`)
EXIT_CODE: 0

Output Summary:

- Changed files: .agents/skills/ux-approve/SKILL.md, .agents/skills/ux-approve/references/standard.md (both created)
- Selection and rule: the task changes two Markdown files and no code; the acceptance is a file and format check, and no test file selects these paths before the matrix entries of P5-T2 exist. The contract suites that read the skill run in the P5-T2 and P5-T3 checks and in the phase gate.
- Result: `violations=0`; the skill body has 37 lines after the frontmatter (bound: 60); the frontmatter holds `name`, `description`, and `disable-model-invocation: true`.
