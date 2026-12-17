# Deviation record P2-T3

Timestamp: 2026-12-17T02-45
Command: see pester.2026-12-17T02-45.md in evidence/qa-gates
EXIT_CODE: 1
Output Summary: the final full Pester run exits 1 because of one test that needs a python or py executable on PATH; the host has only python3. The task acceptance (no new failing test relative to the baseline's recorded failures) is not met literally. The cause was shown, not assumed: the test fails identically at the merge base on this host and passes on the branch tree with a process-local PATH entry for python. No change in this branch touches the test, the hook, or any Python file. No system tool was installed, no machine configuration changed, and no test was weakened. The task is checked off with this deviation recorded and reported to the orchestrator.
