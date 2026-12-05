#!/usr/bin/env bats
# Agent-memory dirt tests for the cleanup-worktrees dirt classifier and the memory clearing
# verification (issue #1273, decision D-5).
#
# classify_dirt_entry returns AGENT_MEMORY for an entry strictly below .claude/agent-memory/,
# decided by path alone. classify_worktree_dirt emits MEMORY_ONLY when every entry is agent
# memory; in mixed dirt each memory entry counts toward the unique tally, so the aggregate
# is HAS_UNIQUE and a plain clear never deletes a note.
#
# Every git call goes through the checked-in stub (CLEANUP_WT_GIT_BIN plus
# CLEANUP_WT_STUB_SCENARIO). No temporary files; no scratch git repositories. Every fixture
# is checked in.

setup() {
    REPO_ROOT="$(cd "${BATS_TEST_DIRNAME}/../.." && pwd)"
    ELIB="${REPO_ROOT}/.claude/skills/cleanup-merged-worktrees/scripts/cleanup_worktrees_enumerate_lib.sh"
    LIB="${REPO_ROOT}/.claude/skills/cleanup-merged-worktrees/scripts/cleanup_worktrees_lib.sh"
    DIRTLIB="${REPO_ROOT}/.claude/skills/cleanup-merged-worktrees/scripts/cleanup_worktrees_dirt_lib.sh"
    ALIB="${REPO_ROOT}/.claude/skills/cleanup-merged-worktrees/scripts/cleanup_worktrees_actions_lib.sh"
    MEMLIB="${REPO_ROOT}/.claude/skills/cleanup-merged-worktrees/scripts/cleanup_worktrees_memory_lib.sh"
    STUB="${REPO_ROOT}/tests/fixtures/cleanup_worktrees/stub-bin/git"
    SCEN="${REPO_ROOT}/tests/fixtures/cleanup_worktrees/scenarios"
    WT="/repo-wt/dirt"
    chmod +x "${STUB}" 2>/dev/null || true
}

entry() { # entry <xy> <path> -> classify_dirt_entry with no git call expected
    run env CLEANUP_WT_GIT_BIN="${STUB}" CLEANUP_WT_STUB_SCENARIO="${SCEN}/dirt_agent_memory_only" \
        bash -c "source '${ELIB}'; source '${LIB}'; source '${DIRTLIB}'; classify_dirt_entry '${WT}' '$1' '$2' ''"
}

dirt_log() { # dirt_log <scenario> -> classify_worktree_dirt, keeping the stub argv log
    run env CLEANUP_WT_GIT_BIN="${STUB}" CLEANUP_WT_STUB_SCENARIO="${SCEN}/$1" \
        bash -c "source '${ELIB}'; source '${LIB}'; source '${DIRTLIB}'; classify_worktree_dirt '${WT}'"
}

@test "classify_dirt_entry: a path strictly below .claude/agent-memory/ is AGENT_MEMORY with no git read" {
    entry '??' '.claude/agent-memory/example-agent/lesson.md'
    [ "$status" -eq 0 ]
    [ "$output" = 'AGENT_MEMORY|' ]
}

@test "classify_dirt_entry: the bare root, a sibling root, a nested root, and a case variant are not AGENT_MEMORY" {
    local path
    for path in '.claude/agent-memory/' '.claude/agent-memoryx/a.md' 'x/.claude/agent-memory/a.md' '.Claude/agent-memory/a.md'; do
        entry '??' "$path"
        [ "$status" -eq 0 ]
        [[ "$output" != AGENT_MEMORY* ]]
    done
}

@test "classify_dirt_entry: a C-quoted memory path stays UNIQUE" {
    entry '??' '".claude/agent-memory/a b\tc.md"'
    [ "$status" -eq 0 ]
    [ "$output" = 'UNIQUE|' ]
}

@test "dirt_agent_memory_only: every entry is AGENT_MEMORY and the aggregate is MEMORY_ONLY" {
    dirt_log dirt_agent_memory_only
    [ "$status" -eq 0 ]
    [[ "$output" == *'DIRTFILE|/repo-wt/dirt|AGENT_MEMORY||??|.claude/agent-memory/example-agent/lesson.md'* ]]
    [[ "$output" == *'DIRTFILE|/repo-wt/dirt|AGENT_MEMORY|| M|.claude/agent-memory/example-agent/MEMORY.md'* ]]
    [ "$(printf '%s\n' "$output" | grep -c '^DIRTSUM|')" -eq 1 ]
    [[ "$output" == *'DIRTSUM|/repo-wt/dirt|MEMORY_ONLY|'* ]]
    [[ "$output" != *'ALL_DISPOSABLE'* ]]
    [[ "$output" != *'HAS_UNIQUE'* ]]
    # The verdict is a path authorization: no content probe names a memory path.
    [ "$(printf '%s\n' "$output" | grep '^stub-git: ' | grep -c 'agent-memory')" -eq 0 ]
}

@test "dirt_agent_memory_mixed: a memory note beside a disposable entry keeps the aggregate HAS_UNIQUE" {
    dirt_log dirt_agent_memory_mixed
    [ "$status" -eq 0 ]
    [[ "$output" == *'DIRTFILE|/repo-wt/dirt|AGENT_MEMORY||??|.claude/agent-memory/example-agent/lesson.md'* ]]
    [[ "$output" == *'DIRTFILE|/repo-wt/dirt|DISPOSABLE_SESSION_ARTIFACT||??|artifacts/pr_context.summary.txt'* ]]
    [[ "$output" == *'DIRTSUM|/repo-wt/dirt|HAS_UNIQUE|'* ]]
    [[ "$output" != *'ALL_DISPOSABLE'* ]]
    [[ "$output" != *'MEMORY_ONLY'* ]]
}

@test "dirt_agent_memory_mixed: a plain clear refuses and runs no reset or clean" {
    run env CLEANUP_WT_GIT_BIN="${STUB}" CLEANUP_WT_STUB_SCENARIO="${SCEN}/dirt_agent_memory_mixed" \
        bash -c "source '${ELIB}'; source '${LIB}'; source '${DIRTLIB}'; clear_disposable_dirt '${WT}'"
    [ "$status" -eq 1 ]
    [[ "$output" == *'ACTION|dirt-clear|/repo-wt/dirt|REFUSED-UNIQUE'* ]]
    [[ "$output" != *'reset --hard'* ]]
    [[ "$output" != *'clean -fd'* ]]
}

# --- verified clearing of memory-only dirt (spec AC-20) ------------------------------
# The worktree and the memory homes are checked-in fixture directories under
# tests/fixtures/cleanup_worktrees/agent_memory/; the stub replays the status listing and
# answers reset and clean with exit 0, so nothing on disk changes.

memory_clear() { # memory_clear <home-dir-name> -> clear_disposable_dirt with the memory library
    local am="tests/fixtures/cleanup_worktrees/agent_memory"
    run env CLEANUP_WT_GIT_BIN="${STUB}" CLEANUP_WT_STUB_SCENARIO="${REPO_ROOT}/${am}/stub" \
        CLEANUP_WT_CONSOLIDATION_PATH="${am}/$1" \
        bash -c "cd '${REPO_ROOT}' && source '${ELIB}' && source '${LIB}' && source '${ALIB}' && source '${DIRTLIB}' && source '${MEMLIB}' && clear_disposable_dirt '${am}/wt'"
}

@test "clear_agent_memory_dirt: notes verified at the memory home are cleared with reset then clean" {
    memory_clear home-verified
    [ "$status" -eq 0 ]
    [[ "$output" == *'ACTION|dirt-clear|tests/fixtures/cleanup_worktrees/agent_memory/wt|OK'* ]]
    reset_pos="$(printf '%s\n' "$output" | grep -n 'reset --hard' | head -n 1 | cut -d: -f1)"
    clean_pos="$(printf '%s\n' "$output" | grep -n 'clean -fd' | head -n 1 | cut -d: -f1)"
    [ -n "$reset_pos" ]
    [ -n "$clean_pos" ]
    [ "$reset_pos" -lt "$clean_pos" ]
    [[ "$output" != *'--force'* ]]
}

@test "clear_agent_memory_dirt: a changed note, a missing index line, and an absent memory home refuse without reset or clean" {
    local home
    # A note whose bytes differ, an index that lacks the source line, and an absent memory home.
    for home in home-changed home-index-missing home-absent; do
        memory_clear "$home"
        [ "$status" -eq 1 ]
        [[ "$output" == *'ACTION|dirt-clear|tests/fixtures/cleanup_worktrees/agent_memory/wt|REFUSED-UNIQUE'* ]]
        [[ "$output" != *'reset --hard'* ]]
        [[ "$output" != *'clean -fd'* ]]
        [[ "$output" != *'|OK'* ]]
    done
}

@test "clear_agent_memory_dirt: a record that is not AGENT_MEMORY refuses" {
    local am="tests/fixtures/cleanup_worktrees/agent_memory"
    run env CLEANUP_WT_CONSOLIDATION_PATH="${am}/home-verified" \
        bash -c "cd '${REPO_ROOT}' && source '${ELIB}' && source '${LIB}' && source '${ALIB}' && source '${MEMLIB}' && clear_agent_memory_dirt '${am}/wt' 'DIRTFILE|${am}/wt|UNIQUE||??|notes.md'"
    [ "$status" -eq 1 ]
    [[ "$output" == *'REFUSED-UNIQUE'* ]]
    # An empty record set verifies nothing and refuses as well.
    run env CLEANUP_WT_CONSOLIDATION_PATH="${am}/home-verified" \
        bash -c "cd '${REPO_ROOT}' && source '${ELIB}' && source '${LIB}' && source '${ALIB}' && source '${MEMLIB}' && clear_agent_memory_dirt '${am}/wt' ''"
    [ "$status" -eq 1 ]
    [[ "$output" == *'REFUSED-UNIQUE'* ]]
}

@test "cleanup_worktrees_memory_lib.sh defines functions only and runs no work at source time" {
    run bash -c "source '${MEMLIB}'"
    [ "$status" -eq 0 ]
    [ -z "$output" ]
}
