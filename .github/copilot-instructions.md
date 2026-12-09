# Repository instructions

Read the root `AGENTS.md` before editing. For branch, version, tag, or release work, also read `docs/RELEASING.md`.

The designated maintainer creates `MAJOR.MINOR.PATCH-dev` for the target version. Each contributor uses a separate worktree or checkout and a unique `MAJOR.MINOR.PATCH-fix/<task-id>` branch, then opens a PR into the matching `-dev` branch. Create a protected numeric release branch such as `0.2.0` from the frozen candidate for the release PR. `main` requires a PR and passing PHP 8.2 and 8.4 compatibility checks. Preserve numeric release and maintenance branches and follow the release guide before retiring development branches.
