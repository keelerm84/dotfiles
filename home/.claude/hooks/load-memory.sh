#!/usr/bin/env bash
# SessionStart hook: inject global and project MEMORY.md into Claude's context.
#
# Global memory is ~/.claude/MEMORY.md. Project memory is MEMORY.md at the
# repo root: the bare root for bare-clone worktrees (shared across all of the
# repo's worktrees), the working-tree root otherwise. The global markers are
# always printed, even with no file, so a missing marker means the hook didn't run.

cwd=$(jq -r '.cwd // empty' 2>/dev/null)
cd "${cwd:-$PWD}" 2>/dev/null || true

global="$HOME/.claude/MEMORY.md"
echo "===== BEGIN GLOBAL MEMORY ($global) ====="
[ -f "$global" ] && cat "$global" || echo "(none yet)"
echo "===== END GLOBAL MEMORY ====="

if common=$(git rev-parse --path-format=absolute --git-common-dir 2>/dev/null); then
    if [ "$(git --git-dir="$common" rev-parse --is-bare-repository)" = true ]; then
        root=$common
    else
        root=$(git rev-parse --show-toplevel)
    fi
    project="$root/MEMORY.md"
    if [ -f "$project" ]; then
        echo
        echo "===== BEGIN PROJECT MEMORY ($project) ====="
        cat "$project"
        echo "===== END PROJECT MEMORY ====="
    fi
fi

exit 0
