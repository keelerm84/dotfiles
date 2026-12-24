#!/usr/bin/env bash
# Register the hooks in this directory in ~/.claude/settings.json.
#
# settings.json isn't tracked because Claude Code rewrites it, so each machine
# merges the hooks in with this script. Safe to rerun: existing settings are
# kept and a hook that is already registered isn't added twice.
set -euo pipefail

settings="$HOME/.claude/settings.json"
[ -f "$settings" ] || echo '{}' > "$settings"

tmp=$(mktemp)
jq --arg cmd "~/.claude/hooks/load-memory.sh" '
    if any(.hooks.SessionStart[]?.hooks[]?; .command == $cmd) then .
    else .hooks.SessionStart += [{hooks: [{type: "command", command: $cmd}]}]
    end
' "$settings" > "$tmp"
mv "$tmp" "$settings"
echo "SessionStart hook registered in $settings"
