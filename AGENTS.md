# Repository instructions

Read [the release guide](docs/RELEASING.md) before working on branches, version numbers, tags, or releases.

## Branches and releases

- Use a short-lived work branch and a pull request for changes. Use `dev-MAJOR.MINOR.PATCH` for a release that needs several changes tested together.
- Preserve numeric maintenance branches such as `0.2` and `0.10`. GitHub protects these from deletion and automatically deletes eligible work branches after their PRs are merged.
- Use unpadded versions such as `v0.2.0` and `v0.2.10`. Tag the exact commit that passes release verification, following the release guide.
- Treat publishing releases, changing tags or repository settings, and deploying to production as separate actions that require an explicit request.

## Shared work

- Check the current branch and worktree status before editing. Check for an existing branch or PR before opening another for the same change.
- When several agents work in parallel, assign one writer per branch and use a separate checkout or worktree for each independent writer. Preserve existing changes. Reviewers can work read-only.
- Pass these instructions and the assigned file scope to any delegated agent. The PR owner integrates changes and reports the branch, commit, and verification results. One designated maintainer or agent handles the release tag and publication.
