# Preflight Fixes (round two)

Timestamp: 2026-12-31T00-30
Plan: .dev/active/1007-discovery-malformed-root-grant-refuses-all-root-calls/plan.2026-12-30T18-59.md

## Fixes

1. [P2-T1] | literal formatting (wrap tolerance) | The docblock tokens `selected grant is decoded strictly` and `prune expired grants` are now required to appear unwrapped on a single line, so the line-oriented `git grep -c` in [P4-T5] cannot return zero for text that is present but wrapped. The asserted tokens are unchanged.
2. [P3-T2] | literal formatting (wrap tolerance) | The `.DESCRIPTION` token `stages then publishes without replacement` is now required to appear unwrapped on a single line, for the same reason. The asserted token is unchanged.

## Round-one defects re-checked

- [P3-T1]: the test 'defaults to a non-replacing File.Move and a CreateNew stage' pins the `-MoveNoReplace` and `-CreateNew` defaults through the parameter AST without invoking them. Resolved.
- [P2-T2]: the `failRemoveWith` toggle and the test "propagates a non-authority remove error out of consumeRootGrant" prove that the prune catch is limited to `DiscoveryAuthorityError`. Resolved.

## Validation

- MCP `validate_orchestration_artifacts` (plan): ok.
- Branch-current Python CLI `scripts.dev_tools.validate_orchestration_artifacts plan`: exit 0.
