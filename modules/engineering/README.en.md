# engineering

From the principles: Code is king, One source of truth, Watch the interfaces.

## What it is

Six engineering rules, written into the main rule file (AGENTS.md, or CLAUDE.md when there is no AGENTS.md) so the agent reads them every session. The posture one product's repositories share (KISS, one fact one source, delete cleanly and the rest) is in the [product-root](../../templates/product-root/README.en.md) template.

## Why

An agent writes code fast, so it can just as fast add interfaces nobody asked for, copy the schema into documentation, and judge what is live from a branch. These rules cover the places where an agent will not hold back on its own: look for something to reuse first, keep the source of schema and interfaces in code, and judge live state from what is actually running.

## The rules

- **Schema comes from migration files; interfaces come from code** (from Code is king). Documentation does not keep copies of either; it links to the source.
- **Look for an interface to reuse before adding one** (from Watch the interfaces). When it is unclear whether logic belongs in frontend middleware or behind a backend endpoint, ask before writing it.
- **Read live state from releases, not branches.** The deploy or release list tells you what is running. Decide the rollback path before deploying.
- **Compare regressions by the set of failing test names, not the count.** An equal count can hide a new regression offset by a flaky test that happened to pass. Check the baseline out in a separate worktree and run the same command.
- **Contract before handler** (from Code is king). Declare the interface contract (schema, DTO, route) before implementing it; generated API documentation is an artifact, not the source of truth.
- **Foreign keys are decided at table creation** (from One source of truth). A column that references another table gets its foreign key in the migration that creates it; nullability and ON DELETE are one decision: nullable takes SET NULL, NOT NULL can only CASCADE. Index every FK column. A fact the parent id already determines is not stored again.

The full rules are in [`agent/rules/engineering.md`](agent/rules/engineering.md).

## What gets installed

A `## Engineering` section in the main rule file (AGENTS.md, or CLAUDE.md when there is no AGENTS.md). Where your repo already has a rule with the same meaning, ADOPT skips that one; where a rule conflicts with yours, ADOPT shows both side by side and you choose.

## Dependencies

None.
