#!/usr/bin/env bash
# agents-sync.sh [<repo>]: keep the per-agent copies in step with their sources.
# Reads the agents from <repo>/.workflow.lock.
#
# Rules: with claude-code and antigravity both listed, every .md under
# .claude/rules/ gets a copy in .agents/rules/ with Antigravity's frontmatter.
# The source is .claude/rules/; a copy is rewritten or removed here and never
# edited by hand. A file in .agents/rules/ that is not this script's copy of
# that source is someone's own rule: it is reported and left alone.
#
# Skills: with project-scope skills and agents that read different directories,
# the one real skills directory is linked from the other. A link or directory
# that is not what it expects is reported and left alone.
#
# stdout: one line per change. stderr: one line per thing left alone.
# Always exits 0: it runs from a hook and from pre-push, and must not block either.
set -uo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
. "$here/agents-lib.sh"

repo="${1:-$(git rev-parse --show-toplevel 2>/dev/null)}"
[ -n "$repo" ] || exit 0
agents=$(agents_list "$repo") || exit 0
has() { printf '%s\n' "$agents" | grep -qx -- "$1"; }

# render <source file> <path under .claude/rules>: the Antigravity copy on stdout.
# Exit 3: a glob still holds a comma, which globs: cannot carry.
# Exit 4: the source has a paths key this cannot read; writing the rule without
#         its scope would load it everywhere, so no copy is written.
render() {
  perl -CSD - "$1" "$2" <<'PERL'
use strict; use warnings;
my ($file, $rel) = @ARGV; utf8::decode($rel);
open my $fh, "<:encoding(UTF-8)", $file or exit 1;
local $/; my $text = <$fh>; $text = "" unless defined $text;
$text =~ s/\A\x{FEFF}//; $text =~ s/\r\n/\n/g;
my ($fm, $body) = $text =~ /\A---[ \t]*\n(?:(.*?)\n)?---[ \t]*(?:\n|\z)(.*)\z/s ? ($1, $2) : (undef, $text);
$fm = "" unless defined $fm;

# Drop a YAML comment: a # at the start or after whitespace, outside quotes.
sub uncomment {
  my $s = shift; my ($out, $q) = ("", "");
  for my $i (0 .. length($s) - 1) {
    my $c = substr($s, $i, 1);
    if ($q) { $q = "" if $c eq $q }
    elsif ($c eq '"' or $c eq "'") { $q = $c }
    elsif ($c eq "#" and ($i == 0 or substr($s, $i - 1, 1) =~ /\s/)) { last }
    $out .= $c;
  }
  $out =~ s/\s+\z//;
  return $out;
}
sub unquote { my $s = shift; $s =~ s/\A\s+|\s+\z//g; $s =~ s/\A(["'])(.*)\1\z/$2/s; return $s }
# Split on commas that are outside quotes and outside braces.
sub split_top {
  my $s = shift; my @out; my ($cur, $q, $depth) = ("", "", 0);
  for my $c (split //, $s) {
    if ($q) { $q = "" if $c eq $q; $cur .= $c; next }
    if ($c eq '"' or $c eq "'") { $q = $c; $cur .= $c; next }
    $depth++ if $c eq "{";
    $depth-- if $c eq "}" and $depth > 0;
    if ($c eq "," and $depth == 0) { push @out, $cur; $cur = ""; next }
    $cur .= $c;
  }
  push @out, $cur;
  return grep { length } map { unquote($_) } @out;
}
# {a,b} alternation becomes one glob per alternative.
sub expand {
  my $g = shift;
  if ($g =~ /\A(.*?)\{([^{}]*,[^{}]*)\}(.*)\z/s) {
    my ($pre, $alts, $post) = ($1, $2, $3);
    return map { expand("$pre$_$post") } split /,/, $alts, -1;
  }
  return ($g);
}

my (@globs, $has_paths);
my @lines = split /\n/, $fm;
for my $i (0 .. $#lines) {
  next unless $lines[$i] =~ /\A(?:paths|"paths"|'paths')[ \t]*:(.*)\z/;
  $has_paths = 1;
  my $v = uncomment($1); $v =~ s/\A\s+//;
  if ($v =~ /\A\[/) {                       # inline list, possibly over several lines
    my $j = $i;
    while ($v !~ /\]\z/ and $j < $#lines) { $j++; $v .= " " . uncomment($lines[$j]) }
    $v =~ s/\A\[//; $v =~ s/\]\z//;
    @globs = split_top($v);
  } elsif (length $v) {                     # one glob, or a comma-separated string
    @globs = split_top(unquote($v));
  } else {                                  # block list
    for my $j ($i + 1 .. $#lines) {
      next if $lines[$j] =~ /\A\s*(?:#.*)?\z/;
      last unless $lines[$j] =~ /\A[ \t]*-[ \t]+(.*)\z/;
      push @globs, unquote(uncomment($1));
    }
  }
  last;
}
my %seen; @globs = grep { length and !$seen{$_}++ } map { expand($_) } @globs;
exit 4 if $has_paths and !@globs;
exit 3 if grep { /,/ } @globs;

(my $scan = $body) =~ s/^(```|~~~).*?^\1[^\n]*$//msg;   # a # line inside a code fence is not a title
my ($desc) = $scan =~ /^#[ \t]+(.+?)[ \t]*$/m;
unless (defined $desc) { ($desc = $rel) =~ s/\.md\z// }
s/(["\\])/\\$1/g for $desc, @globs;
$body =~ s/\A\n+//;
print "---\n";
print @globs ? "trigger: glob\nglobs: \"" . join(", ", @globs) . "\"\n" : "trigger: always_on\n";
print "description: \"$desc\"\n---\n";
print "<!-- Generated from .claude/rules/$rel by agents-sync.sh. Edit that file, not this one. -->\n\n$body";
PERL
}

if has claude-code && has antigravity; then
  src="$repo/.claude/rules"; dst="$repo/.agents/rules"
  while IFS= read -r -d '' f; do
    rel=${f#"$src"/}; name=${rel//\//-}; copy="$dst/$name"; owned=no
    if [ -L "$copy" ]; then
      echo "[agents] .agents/rules/$name is not a generated copy of .claude/rules/$rel; left as it is" >&2
      continue
    elif [ -e "$copy" ]; then
      if [ "$(agents_generated_source "$name" < "$copy")" = "$rel" ]; then owned=yes
      else
        echo "[agents] .agents/rules/$name is not a generated copy of .claude/rules/$rel; left as it is" >&2
        continue
      fi
    fi
    if ! mkdir -p "$dst" 2>/dev/null; then
      echo "[agents] cannot create .agents/rules; no copies written" >&2
      break
    fi
    new="$dst/.agents-sync.$$"
    render "$f" "$rel" > "$new"; rc=$?
    if [ "$rc" -eq 0 ]; then
      if ! cmp -s "$new" "$copy" && mv "$new" "$copy"; then echo "[agents] wrote .agents/rules/$name"; fi
    else
      case "$rc" in
        3) echo "[agents] .claude/rules/$rel: a glob with a comma cannot be written in globs; no copy written" >&2 ;;
        4) echo "[agents] .claude/rules/$rel: could not read its paths; no copy written" >&2 ;;
        *) echo "[agents] .claude/rules/$rel: could not be read; no copy written" >&2 ;;
      esac
      # A copy left from when the source did convert would keep the old rule alive.
      if [ "$owned" = yes ] && rm -f "$copy"; then echo "[agents] removed .agents/rules/$name"; fi
    fi
    rm -f "$new"
  done < <([ -d "$src" ] && find "$src" -type f -name '*.md' -print0 | sort -z)   # no directory left: every copy below is an orphan
  for c in "$dst"/*.md; do
    [ -f "$c" ] && [ ! -L "$c" ] || continue
    name=$(basename "$c")
    s=$(agents_generated_source "$name" < "$c") || continue
    if [ ! -f "$src/$s" ] && rm -f "$c"; then echo "[agents] removed .agents/rules/$name"; fi
  done
fi

plan=$(agents_skills_plan "$repo" "$agents")
case "$plan" in
  two)
    echo "[agents] two real skills directories (.claude/skills, .agents/skills); move one into the other, then run this again" >&2 ;;
  none)
    for l in .claude/skills .agents/skills; do
      if [ -L "$repo/$l" ]; then echo "[agents] $l is a link to $(readlink "$repo/$l"), which is not a skills directory; left as it is" >&2; fi
    done ;;
  "link "*)
    set -- $plan; link=$2; target=$3
    if [ -L "$repo/$link" ]; then
      at=$(readlink "$repo/$link")
      [ "$at" = "$target" ] || echo "[agents] $link points at $at, expected $target; left as it is" >&2
    elif [ -e "$repo/$link" ]; then
      echo "[agents] $link exists and is not a directory or a link; left as it is" >&2
    elif mkdir -p "$(dirname "$repo/$link")" 2>/dev/null && ln -s "$target" "$repo/$link"; then
      echo "[agents] linked $link -> $target"
    else
      echo "[agents] could not create the link $link" >&2
    fi ;;
esac
exit 0
