# Task check P2-T2

Timestamp: 2027-01-02T07-44
Command: Pester suite launcher over enforce-ux-agent-write-scope.Tests.ps1, hook-dependency-failure.Claude.Tests.ps1, test-name-uniqueness.Tests.ps1, and enforcement-hooks-no-python-invocation.Tests.ps1
EXIT_CODE: 1
Output Summary: 84 tests of the new suite pass and 2 fail, both the registration case that the plan names as red until [P2-T3]: `registers enforce-ux-agent-write-scope.ps1 exactly once in .claude/hooks/pretooluse-dispatch.json` and the same case for the bundle registry. The other three suites pass (306, 46, and 5).

- Every named case of the plan exists. Further cases cover backslash, dot-segment, and repeated-slash spellings, a record of another worktree, look-alike paths that stay allowed, quoted and folder spellings in a command, an empty profile, an invalid envelope, the entry point, and both import failures.
- First run: the case for an empty `tool_input` object failed because the shared reader throws for it. The hook now denies such a call under U6, and a case holds that.
