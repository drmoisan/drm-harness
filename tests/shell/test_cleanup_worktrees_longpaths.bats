#!/usr/bin/env bats
# Long-path option tests for the removal calls of
# .claude/skills/cleanup-merged-worktrees/scripts/cleanup_worktrees_actions_lib.sh
# (issue #1298). Each test drives one removal function through the checked-in git stub
# and asserts, on the stub's argv log, that git receives -c core.longpaths=true and no
# force flag. The option itself acts only on Windows; these tests verify the argument
# form, not the removal of an over-long path. No temporary files; no git repositories.

setup() {
    REPO_ROOT="$(cd "${BATS_TEST_DIRNAME}/../.." && pwd)"
    SCRIPTS="${REPO_ROOT}/.claude/skills/cleanup-merged-worktrees/scripts"
    STUB="${REPO_ROOT}/tests/fixtures/cleanup_worktrees/stub-bin/git"
    SCEN="${REPO_ROOT}/tests/fixtures/cleanup_worktrees/scenarios"
    chmod +x "${STUB}" 2>/dev/null || true
}

runin() { # runin <scenario> <invocation> -> run an invocation with every library sourced
    run env CLEANUP_WT_GIT_BIN="${STUB}" CLEANUP_WT_STUB_SCENARIO="${SCEN}/$1" \
        bash -c "cd '${SCRIPTS}' && source ./cleanup_worktrees_enumerate_lib.sh && source ./cleanup_worktrees_lib.sh && source ./cleanup_worktrees_dirt_lib.sh && source ./cleanup_worktrees_report_records_lib.sh && source ./cleanup_worktrees_actions_lib.sh && source ./cleanup_worktrees_detached_lib.sh && $2"
}

assert_removal() { # assert_removal <path> -> exactly one removal call, with the option and no force flag
    local calls
    calls="$(printf '%s\n' "$output" | grep '^stub-git: .*worktree remove' || true)"
    [ "$calls" = "stub-git: -c core.longpaths=true worktree remove $1" ] || {
        printf 'observed removal calls: %s\n' "$calls" >&2
        return 1
    }
    [[ "$output" == *"ACTION|worktree-remove|$1|OK"* ]]
}

@test "remove_worktree_safe passes core.longpaths" {
    runin merged_with_worktree "remove_worktree_safe /repo-wt/feat"
    [ "$status" -eq 0 ]
    assert_removal /repo-wt/feat
}

@test "cleanup_consolidation_on_abort passes core.longpaths" {
    runin preexisting_consolidation_branch cleanup_consolidation_on_abort
    [ "$status" -eq 0 ]
    assert_removal /repo/main-wt/documentationandmemories
}

@test "remove_detached_worktree passes core.longpaths" {
    runin detached_merged "remove_detached_worktree /repo-wt/det det00001 detached"
    [ "$status" -eq 0 ]
    assert_removal /repo-wt/det
}
