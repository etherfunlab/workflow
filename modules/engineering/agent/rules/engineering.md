# Engineering rules

- **Schema comes from migration files; interfaces come from code.** Do not maintain copies of either in documentation; link to the source.
- **Reuse an interface before adding one.** Before adding an endpoint or interface, search for an existing one that does the job. When it is unclear whether logic belongs in frontend middleware or behind a backend endpoint, ask the user before writing it.
- **Read live state from releases, not branches.** Check the deploy or release list to know what is running, and decide the rollback path before deploying.
- **Compare regressions by the set of failing test names, not by the count.** An equal count can hide a new regression offset by a flaky test that happened to pass; run the same command on a baseline checked out in a separate worktree.
- **Contract before handler.** Declare the interface contract (schema, DTO, route) before implementing it. Generated API documentation is an artifact, not the source of truth.
- **Foreign keys are decided at table creation.** A column that references another table gets its foreign key in the migration that creates it. Nullability and ON DELETE are one decision: a nullable reference takes SET NULL, a NOT NULL reference can only CASCADE. Index every FK column. A fact the parent id already determines is not stored again.
