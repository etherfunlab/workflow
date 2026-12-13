#!/usr/bin/env bash
# agents-sync.sh [<repo>]: keep the per-agent copies in step with their sources.
# Reads the agents from <repo>/.workflow.lock. With claude-code and antigravity
# both there, every .claude/rules/*.md gets a copy in .agents/rules/ with
# Antigravity's frontmatter. The source is .claude/rules/; a copy is rewritten or
# removed here and never edited by hand. A file in .agents/rules/ without the
# generated line is someone's own rule and is left alone.
# With project-scope skills and agents that read different directories, the one
# real skills directory is linked from the other. A link or directory that is
# not what it expects is reported and left alone.
# Always exits 0: it runs from a hook and from pre-push, and must not block either.
set -uo pipefail

repo="${1:-$(git rev-parse --show-toplevel 2>/dev/null)}"
[ -n "$repo" ] && [ -f "$repo/.workflow.lock" ] || exit 0
command -v jq >/dev/null 2>&1 || exit 0
agents=$(jq -r '(.agents // [.agent // empty])[]?' "$repo/.workflow.lock" 2>/dev/null) || exit 0
has() { printf '%s\n' "$agents" | grep -qx -- "$1"; }

# render <source> <name>: the Antigravity copy on stdout; exit 3 when the paths cannot be written as globs.
render() {
  perl -CSD -e '
    my ($file, $name) = @ARGV;
    open my $fh, "<:encoding(UTF-8)", $file or exit 1;
    local $/; my $text = <$fh>;
    my ($fm, $body) = $text =~ /\A---\n(.*?)\n---\n(.*)\z/s ? ($1, $2) : ("", $text);
    my @globs;
    if ($fm =~ /^paths:[ \t]*\[(.*)\][ \t]*$/m) {
      my $list = $1;   # the inner match below resets $1
      push @globs, defined $1 ? $1 : defined $2 ? $2 : $3 while $list =~ /"([^"]*)"|\x27([^\x27]*)\x27|([^,\s][^,]*)/g;
    } elsif ($fm =~ /^paths:[ \t]*(\S.*?)[ \t]*$/m) {
      push @globs, $1;
    } elsif ($fm =~ /^paths:[ \t]*\n((?:[ \t]+-[ \t]+.*(?:\n|\z))+)/m) {
      push @globs, $1 =~ /^[ \t]+-[ \t]+(.*?)[ \t]*$/mg;
    }
    s/\A(["\x27])(.*)\1\z/$2/s for @globs;
    exit 3 if grep { /,/ } @globs;
    my ($desc) = $body =~ /^#[ \t]+(.+?)[ \t]*$/m;
    ($desc = $name) =~ s/\.md\z// unless defined $desc;
    $desc =~ s/(["\\])/\\$1/g;
    $body =~ s/\A\n+//;
    print "---\n";
    print @globs ? "trigger: glob\nglobs: \"" . join(", ", @globs) . "\"\n" : "trigger: always_on\n";
    print "description: \"$desc\"\n---\n";
    print "<!-- Generated from .claude/rules/$name by agents-sync.sh. Edit that file, not this one. -->\n\n$body";
  ' "$1" "$2"
}

# is_generated <file>: true when the first line after its frontmatter is the generated line.
is_generated() {
  perl -e '
    open my $fh, "<", $ARGV[0] or exit 1; local $/; my $t = <$fh>;
    $t =~ s/\A---\n.*?\n---\n//s;
    exit($t =~ /\A<!-- Generated from \.claude\/rules\/\S+ by agents-sync\.sh\./ ? 0 : 1);
  ' "$1"
}

if has claude-code && has antigravity; then
  src="$repo/.claude/rules"; dst="$repo/.agents/rules"; new="$dst/.agents-sync.$$"
  for f in "$src"/*.md; do
    [ -f "$f" ] || continue
    name=$(basename "$f")
    if [ -e "$dst/$name" ] && ! is_generated "$dst/$name"; then
      echo "[agents] .agents/rules/$name is not a generated copy; left as it is" >&2
      continue
    fi
    mkdir -p "$dst"
    render "$f" "$name" > "$new"; rc=$?
    if [ "$rc" -eq 3 ]; then
      echo "[agents] .claude/rules/$name: a glob with a comma cannot be written in globs; no copy written" >&2
    elif [ "$rc" -eq 0 ] && ! cmp -s "$new" "$dst/$name"; then
      mv "$new" "$dst/$name"
      echo "[agents] wrote .agents/rules/$name"
    fi
    rm -f "$new"
  done
  for f in "$dst"/*.md; do
    [ -f "$f" ] || continue
    name=$(basename "$f")
    if [ ! -e "$src/$name" ] && is_generated "$f"; then
      rm -f "$f"
      echo "[agents] removed .agents/rules/$name"
    fi
  done
fi

# Project skills: one real directory; the directory of every other agent in use
# is a relative link to it. grok reads both directories and needs neither made.
if [ "$(jq -r '.skills_scope // empty' "$repo/.workflow.lock" 2>/dev/null)" = project ]; then
  want_claude=no; want_agents=no
  while IFS= read -r a; do
    case "$a" in
      "") ;;
      claude-code) want_claude=yes ;;
      grok) ;;
      *) want_agents=yes ;;   # codex, antigravity, deepseek-harness, and any agent the table does not list
    esac
  done <<EOF_AGENTS
$agents
EOF_AGENTS
  if [ "$want_claude" = yes ] && [ "$want_agents" = yes ]; then
    real=""; n=0
    for d in .claude/skills .agents/skills; do
      if [ -d "$repo/$d" ] && [ ! -L "$repo/$d" ]; then real=$d; n=$((n+1)); fi
    done
    if [ "$n" -eq 2 ]; then
      echo "[agents] two real skills directories (.claude/skills, .agents/skills); move one into the other, then run this again" >&2
    elif [ "$n" -eq 1 ]; then
      if [ "$real" = .claude/skills ]; then link=.agents/skills; else link=.claude/skills; fi
      target="../$real"
      if [ -L "$repo/$link" ]; then
        at=$(readlink "$repo/$link")
        [ "$at" = "$target" ] || echo "[agents] $link points at $at, expected $target; left as it is" >&2
      elif [ -e "$repo/$link" ]; then
        echo "[agents] $link exists and is not a directory or a link; left as it is" >&2
      else
        mkdir -p "$(dirname "$repo/$link")" && ln -s "$target" "$repo/$link" && echo "[agents] linked $link -> $target"
      fi
    fi
  fi
fi
exit 0
