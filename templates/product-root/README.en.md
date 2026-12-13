# product-root

From the principle: One source of truth. The engineering posture one product's repositories share is stored once, in the directory above them; a rule for one repository stays in that repository.

## What it is

A CLAUDE.md template for the directory that holds one product's repositories: KISS, one fact one source, tune down rather than chase zero, delete cleanly, default-open then ratchet the gate, plus blanks for you to fill: repository boundaries, tech stack, technologies ruled out, how changes reach production. Claude Code loads a parent directory's CLAUDE.md into every session in the repositories underneath.

## Why

These rules are the same for every repository of the product; copy them into each and one copy eventually falls behind. Repository boundaries can only be stated from one level up: which repository owns which data, and where a missing interface gets added.

## What gets installed

- `CLAUDE.md`, written to the directory above the target repository (not into it), with blanks written `TODO:` for you to fill.
- A public repository also gets the Engineering section merged into its main rule file (AGENTS.md, or CLAUDE.md when there is no AGENTS.md): people who clone it do not have your parent directory.
- **Claude Code only** reads parent directories. With another agent no parent file is written; the Engineering section goes into each repository's main rule file instead.
- Discipline shared across products (production data, public repositories, PR cadence) is in [dev-root](../dev-root/README.en.md), one level further up.

## Dependencies

None. For mirror history, adapt `mirror-rules-backup.example.sh` from the rules-files module.
