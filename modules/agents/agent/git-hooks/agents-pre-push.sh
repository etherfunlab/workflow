#!/usr/bin/env bash
# Run the sync and commit what is out of step. git fixed the refs to push before
# this hook ran, so an in-hook commit is not part of this push: stop and ask for
# a re-run.
# The commit holds this module's own files only: generated rule copies and the
# skills link the lock calls for. A copy waits for its source, and the link for
# its target: committed while those have uncommitted changes, they would be
# pushed ahead of what they depend on.
# When nothing can be committed, say so and let the push go on.
set -uo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
. "$here/agents-lib.sh"
repo="$(git rev-parse --show-toplevel 2>/dev/null)" || exit 0
agents=$(agents_list "$repo") || exit 0
"$here/agents-sync.sh" "$repo"
git -C "$repo" rev-parse -q --verify HEAD >/dev/null 2>&1 || exit 0   # no commit yet: nothing to be out of step with

g() { git -C "$repo" --literal-pathspecs "$@"; }   # a file name is never a pattern here
changed() { [ -n "$(g status --porcelain --untracked-files=all --ignored -- "$1" 2>/dev/null)" ]; }

paths=()
while IFS= read -r -d '' entry; do
  f=${entry:3}; name=${f#.agents/rules/}
  case "$name" in */*) continue ;; esac
  if [ -L "$repo/$f" ]; then continue
  elif [ -f "$repo/$f" ]; then src=$(agents_generated_source "$name" < "$repo/$f") || continue
  elif [ ! -e "$repo/$f" ]; then src=$(g show "HEAD:$f" 2>/dev/null | agents_generated_source "$name") || continue
  else continue
  fi
  if changed ".claude/rules/$src"; then
    echo "[pre-push] .claude/rules/$src has uncommitted changes; its copy $f is not committed yet."
    continue
  fi
  paths+=("$f")
done < <(g status --porcelain -z --untracked-files=all --no-renames -- .agents/rules 2>/dev/null)

plan=$(agents_skills_plan "$repo" "$agents")
case "$plan" in
  "link "*)
    set -- $plan; link=$2; target=$3; real=${target#../}
    if [ -L "$repo/$link" ] && [ "$(readlink "$repo/$link")" = "$target" ] && changed "$link"; then
      if changed "$real"; then
        echo "[pre-push] $real has uncommitted changes; the link $link is not committed yet."
      else
        paths+=("$link")
      fi
    fi ;;
esac
[ "${#paths[@]}" -gt 0 ] || exit 0

if g add -A -- "${paths[@]}" && g commit -q -m "chore: sync agent rule files" -- "${paths[@]}"; then   # pathspec: leave other staged work out
  echo "[pre-push] committed the synced agent files; run git push again to include them."
  exit 1
fi
g reset -q -- "${paths[@]}" 2>/dev/null   # leave nothing of ours staged
echo "[pre-push] could not commit the synced agent files; pushing without them."
exit 0
