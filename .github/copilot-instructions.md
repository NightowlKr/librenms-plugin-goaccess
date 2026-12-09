# Repository instructions

Read the root `AGENTS.md` before editing. For branch, version, tag, or release work, also read `docs/RELEASING.md`.

The designated maintainer creates `dev-MAJOR.MINOR`. Each contributor uses a separate worktree or checkout and a unique `dev-0.2.local/<task-id>` branch, renames it to `dev-0.2.fix/<task-id>` at publication, and opens a PR into `dev-0.2`. Use `release/MAJOR.MINOR` as the head of the PR into `main` to keep the development branch available until publication. Keep one promotion PR per series open at a time. Follow the release guide before retiring the development branch, and preserve numeric maintenance branches such as `0.2`.
