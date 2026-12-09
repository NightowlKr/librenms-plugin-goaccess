# Repository instructions

Read [the release guide](docs/RELEASING.md) before working on branches, version numbers, tags, or releases.

## Branches and releases

- The designated maintainer who can approve and merge PRs [opens the shared `dev-MAJOR.MINOR` branch](docs/RELEASING.md#open-a-development-series) on GitHub. Start series work from that branch in a uniquely named local branch such as `dev-0.2.local/report-path-a13f`.
- Before publishing, check the upstream series branch and existing PRs. Rename the local branch to `dev-0.2.fix/report-path-a13f`, push it, and open the PR into `dev-0.2`.
- Use the [version criteria](docs/RELEASING.md#choose-the-version-number) to recommend a bump. Series branch names have two numeric components, and release tags have three. During `0.x`, describe any incompatible change and its migration in the release notes.
- Use `release/MAJOR.MINOR` as the source branch of the promotion PR into `main`. Open one promotion PR at a time per series. A direct PR from `dev-MAJOR.MINOR` into `main` makes the development branch eligible for [automatic deletion at merge](docs/RELEASING.md#branch-cleanup-after-merge), before the release is published. Tag the exact verified commit with an unpadded version such as `v0.2.0`, then follow the [rollover sequence](docs/RELEASING.md#publish-and-roll-over).
- Preserve numeric maintenance branches such as `0.2` and `0.10`. GitHub protects these from deletion and automatically deletes eligible PR head branches, including the published work and promotion branches.
- Treat publishing releases, changing tags or repository settings, and deploying to production as separate actions that require an explicit request.

## Shared work

- Check the current branch and worktree status before editing. Check for an existing branch or PR before opening another for the same change.
- When several agents work in parallel, give each writer a unique task suffix and a separate checkout or worktree. Preserve existing changes. Reviewers can work read-only. The designated maintainer integrates approved PRs into the shared `dev-MAJOR.MINOR` branch.
- Pass these instructions and the assigned file scope to any delegated agent. The PR owner integrates changes and reports the branch, commit, and verification results. One designated maintainer or agent handles the release tag and publication.
