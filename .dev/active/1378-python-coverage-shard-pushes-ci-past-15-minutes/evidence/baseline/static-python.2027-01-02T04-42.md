Timestamp: 2027-01-02T04-42
Command: sh SCRATCH/issue-1378-py-static.sh
EXIT_CODE: 0
Output Summary:
- poetry run black --check . : exit 0; 1087 files would be left unchanged; 0 findings.
- poetry run ruff check --no-fix : exit 0; "All checks passed!"; 0 findings.
- poetry run pyright : exit 0; 0 errors, 0 warnings, 0 informations.
- actionlint 1.7.12 from the local devcontainer image (docker run --rm -i --network none --entrypoint actionlint, options -no-color -, .github/workflows/_quality-checks.yml on standard input) : exit 0; no output; 0 findings.
