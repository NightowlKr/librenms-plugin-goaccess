# Repository instructions

Read the root `AGENTS.md` before editing. For branch, version, tag, or release work, also read `docs/RELEASING.md`.

The designated maintainer creates `dev-MAJOR.MINOR`. Each contributor uses a separate worktree or checkout and a unique `dev-0.2.local/<task-id>` branch, renames it to `dev-0.2.fix/<task-id>` at publication, and opens a PR into `dev-0.2`. Promote releases through `release/MAJOR.MINOR.PATCH` and follow the release guide before retiring the old development branch. Preserve numeric maintenance branches such as `0.2`.
