# Repository instructions

Read [the release guide](docs/RELEASING.md) before working on branches, version numbers, tags, or releases.

## Branches and releases

- The designated maintainer [creates `MAJOR.MINOR.PATCH-dev`](docs/RELEASING.md#open-a-development-branch) for the target version, such as `0.2.0-dev`. Start work from that branch with a unique name such as `0.2.0-fix/report-path-a13f`.
- Check the upstream development branch and existing PRs before publishing. Open the work PR into the matching `-dev` branch. Eligible work branches are automatically deleted at merge.
- Use the [version criteria](docs/RELEASING.md#choose-the-version-number) to recommend a bump. During `0.x`, describe incompatible changes and the migration in the release notes.
- Create the protected numeric release branch, such as `0.2.0`, from the frozen development commit. Use it as the head of the release PR into `main` or into the supported maintenance branch for an older series. Follow the [rollover sequence](docs/RELEASING.md#publish-and-roll-over) and tag the exact verified commit.
- Follow the [repository rules](docs/RELEASING.md#github-rulesets-and-branch-cleanup). `main` requires a PR and passing compatibility checks on PHP 8.2 and 8.4. Preserve numeric release branches such as `0.2.0` and numeric maintenance branches such as `0.2`.
- Treat publishing releases, changing tags or repository settings, and deploying to production as separate actions that require an explicit request.

## Shared work

- Check the current branch and worktree status before editing. Check for an existing branch or PR before opening another for the same change.
- When several agents work in parallel, give each writer a unique task suffix and a separate checkout or worktree. Preserve existing changes. Reviewers can work read-only. The designated maintainer integrates approved PRs into the shared branch for the target version.
- Pass these instructions and the assigned file scope to any delegated agent. The PR owner integrates changes and reports the branch, commit, and verification results. One designated maintainer or agent handles the release tag and publication.
