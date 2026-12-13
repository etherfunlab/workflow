#!/usr/bin/env bash
# Claude Code PostToolUse(Write|Edit): run the sync when a rule source, a skills
# directory or the lock was written. Anything else returns at once.
set -uo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
f=$(jq -r '.tool_input.file_path // empty' 2>/dev/null) || exit 0
[ -z "$f" ] && exit 0
repo="${CLAUDE_PROJECT_DIR:-$(git rev-parse --show-toplevel 2>/dev/null)}"
[ -z "$repo" ] && exit 0
case "$f" in
  "$repo"/.claude/rules/*|"$repo"/.claude/skills/*|"$repo"/.agents/skills/*|"$repo"/.workflow.lock)
    "$here/agents-sync.sh" "$repo" >/dev/null 2>&1 ;;
esac
exit 0
