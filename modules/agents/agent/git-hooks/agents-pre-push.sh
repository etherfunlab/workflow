#!/usr/bin/env bash
# Run the sync and commit what is out of step. git fixed the refs to push before
# this hook ran, so an in-hook commit is not part of this push: stop and ask for
# a re-run. The commit holds generated copies and skills links only. A copy
# whose source has uncommitted changes waits for that source: committed now, it
# would be pushed ahead of the file it is generated from.
# When nothing can be committed, say so and let the push go on.
set -uo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
repo="$(git rev-parse --show-toplevel 2>/dev/null)" || exit 0
[ -f "$repo/.workflow.lock" ] || exit 0
"$here/agents-sync.sh" "$repo"

gen='<!-- Generated from \.claude/rules/[^ ]+ by agents-sync\.sh\.'
dirty() { [ -n "$(git -C "$repo" status --porcelain -- "$1" 2>/dev/null)" ]; }
paths=()
while IFS= read -r -d '' entry; do
  f=${entry:3}
  if [ -f "$repo/$f" ]; then grep -qE "$gen" "$repo/$f" || continue
  else git -C "$repo" show "HEAD:$f" 2>/dev/null | grep -qE "$gen" || continue
  fi
  src=".claude/rules/$(basename "$f")"
  if dirty "$src"; then
    echo "[pre-push] $src has uncommitted changes; its copy $f is not committed yet."
    continue
  fi
  paths+=("$f")
done < <(git -C "$repo" status --porcelain -z --untracked-files=all --no-renames -- .agents/rules 2>/dev/null)
for l in .agents/skills .claude/skills; do
  if [ -L "$repo/$l" ] && dirty "$l"; then paths+=("$l"); fi
done
[ "${#paths[@]}" -gt 0 ] || exit 0

if git -C "$repo" add -A -- "${paths[@]}" && git -C "$repo" commit -q -m "chore: sync agent rule files" -- "${paths[@]}"; then   # pathspec: leave other staged work out
  echo "[pre-push] committed the synced agent files; run git push again to include them."
  exit 1
fi
echo "[pre-push] could not commit the synced agent files; pushing without them."
exit 0
