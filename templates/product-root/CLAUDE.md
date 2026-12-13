# Rules for the repositories of one product

This file sits in the directory that holds one product's repositories (TODO: name the directory and its repositories). Claude Code loads it for every repository underneath. It holds the engineering posture and the boundaries these repositories share; a rule for one repository lives in that repository, and posture shared across products lives in the dev-root file further up. This directory is usually not a git repository: mirror this file into one with a hook for history (the rules-files module ships an example script), and never edit the mirror.

## Engineering

- **KISS.** Three similar blocks of code beat one premature abstraction. No extension points for requirements that do not exist yet, and no defensive checks against trusted internal code.
- **One fact, one authoritative source.** Every fact (a value, a state, a condition) lives in one place; everything else derives from it through a view, a computation or a join. Prefer one more derived query over one more redundant column. This holds across repositories too: two repositories storing the same fact means one of them is eventually wrong.
- **Tuning lowers the error rate; it does not chase zero.** Driving errors to zero fits the noise of the current corpus and breaks on the next one. A metric that held level is not a to-do.
- **Delete cleanly; the history goes in the commit message.** Removed code, config or documentation leaves no tombstone where it used to be: no "X is deprecated, don't use it", no commented-out old code, no "removed in version N". Why it was removed goes in the commit message. Records of change are not tombstones: release notes and changelogs still state removals, migrations and runbooks keep their preconditions, and a published statement that turned out wrong is still corrected explicitly. The one exception: something that was actually added back after removal keeps one line, "Do not re-add X: reason Y".
- **Default-open, then ratchet the gate.** Open capabilities first to learn the real ceiling and actual usage, and instrument that phase so it leaves a baseline. Tightening raises a threshold — a condition, a tier, a cooldown, a cost — and never removes the capability. Do not tighten before a tested fallback exists.

## Repository boundaries

TODO: one line per repository: what it is, its licence and visibility, and which data it owns.

- Each kind of domain data has one owning repository. The others call its interface; they never read or write its tables directly, and a missing endpoint is added to the owner, not improvised in the caller.
- TODO: the question that decides where new logic goes when two repositories could hold it (for example: who produces this fact, or could outside users of the open-source repository use it).

## Tech stack

| Layer | Technology | Notes |
|---|---|---|
| TODO: | TODO: | TODO: |

## Do not use

TODO: technologies ruled out for this product, one line each with the reason.

## Production

TODO: how a change reaches users (canary or not, how configuration ships, where staging traffic comes from) and where the deploy configuration lives.
