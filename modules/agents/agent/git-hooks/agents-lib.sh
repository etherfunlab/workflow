# Shared by agents-sync.sh and agents-pre-push.sh.

# agents_list <repo>: the agents the lock names, one per line. Fails when there
# is no lock, no jq, or no agent in it; the callers then do nothing.
agents_list() {
  [ -f "$1/.workflow.lock" ] || return 1
  command -v jq >/dev/null 2>&1 || return 1
  local out
  out=$(jq -r '(.agents // [.agent // empty])[]? | strings' "$1/.workflow.lock" 2>/dev/null) || return 1
  [ -n "$out" ] || return 1
  printf '%s\n' "$out"
}

# agents_generated_source <copy name> < content: when the first text after the
# frontmatter is the generated line and that line names the source this copy
# belongs to, print the source's path under .claude/rules/. Antigravity reads
# .agents/rules/ one level deep, so the copy of a/b.md is a-b.md.
# A file that merely quotes the line, or carries another file's line, fails.
agents_generated_source() {
  perl -e '
    my $name = shift; local $/; my $t = <STDIN>; $t = "" unless defined $t;
    $t =~ s/\A\xEF\xBB\xBF//; $t =~ s/\r\n/\n/g;
    $t =~ s/\A---[ \t]*\n(?:.*?\n)?---[ \t]*\n//s;
    $t =~ s/\A\n+//;
    exit 1 unless $t =~ /\A<!-- Generated from \.claude\/rules\/(.+) by agents-sync\.sh\. Edit that file, not this one\. -->\n/;
    my $src = $1; (my $flat = $src) =~ s{/}{-}g;
    exit 1 unless $flat eq $name;
    print $src;
  ' "$1"
}

# agents_skills_plan <repo> <agents>: what the project skills directories should
# look like. Prints "link <link> <target>" when one real directory exists and
# the other should link to it, "two" when both are real, "none" when neither
# is, and nothing when the lock does not call for a link: skills at user scope,
# or agents that read the same directory. grok reads both and asks for neither.
agents_skills_plan() {
  local repo=$1 a d want_claude=no want_agents=no real="" n=0
  [ "$(jq -r '.skills_scope // empty' "$repo/.workflow.lock" 2>/dev/null)" = project ] || return 0
  while IFS= read -r a; do
    case "$a" in
      "") ;;
      claude-code) want_claude=yes ;;
      grok) ;;
      *) want_agents=yes ;;   # codex, antigravity, deepseek-harness, and any agent the table does not list
    esac
  done <<EOF_AGENTS
$2
EOF_AGENTS
  [ "$want_claude" = yes ] && [ "$want_agents" = yes ] || return 0
  for d in .claude/skills .agents/skills; do
    if [ -d "$repo/$d" ] && [ ! -L "$repo/$d" ]; then real=$d; n=$((n+1)); fi
  done
  case "$n" in
    2) echo two ;;
    1) if [ "$real" = .claude/skills ]; then echo "link .agents/skills ../.claude/skills"
       else echo "link .claude/skills ../.agents/skills"; fi ;;
    *) echo none ;;
  esac
}
