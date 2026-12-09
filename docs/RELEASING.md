# Branches and releases

| Name | Role |
| --- | --- |
| `main` | Integrates the current release line through checked PRs. |
| `0.1.5-fix/report-path-a13f` | One contributor's work branch for a PR into `0.1.5-dev`. |
| `0.1.5-dev` | Shared development branch targeting `v0.1.5`. |
| `0.1.5` | Protected release branch first created at the frozen `0.1.5-dev` commit, then kept at the published commit. |
| `0.1` | Protected maintenance branch for a supported `0.1.x` line. |
| `v0.1.5` | Tag for the exact published commit. |

## Choose the version number

Use [Semantic Versioning](https://semver.org/spec/v2.0.0.html). For this plugin, compatibility includes the documented install and update procedures, existing plugin settings, and supported LibreNMS and PHP versions.

| Component | When to increment | Example |
| --- | --- | --- |
| Major (first) | Change the supported operating environment or another documented interface incompatibly in a stable release line. Publish `v1.0.0` when the first stable contract is ready. | A higher minimum PHP version or a required migration of existing settings takes `v1.4.3` to `v2.0.0`. |
| Minor (second) | Add or improve functionality while keeping existing supported installations and settings compatible, or announce a deprecation. | A compatible report-display option takes `v0.2.1` to `v0.3.0`. |
| Patch (third) | Fix incorrect behavior in existing functionality while keeping installations and settings compatible. | Fix a report-rendering error in `v0.2.0` to release `v0.2.1`. |

While the major version is `0`, this project also uses a minor bump for a planned incompatible change and documents the migration in the release notes. The move from `v0.1.4` to the proposed `v0.2.0` layout is one example. Compare the candidate with the published release it supersedes. For a maintenance patch, compare with the latest release in that series. Choose the highest applicable bump across all included changes, and reset the lower components to `0` when increasing a higher component.

Use `MAJOR.MINOR.PATCH` for the release branch and the version prefix on `-dev` and `-fix/<task-id>` branches. Use `MAJOR.MINOR` for a maintenance branch and `vMAJOR.MINOR.PATCH` for a release tag. Use numeric components without leading zeros. For example, `0.1.5-dev` targets `v0.1.5`, and the next patch uses `0.1.6-dev`.

## GitHub rulesets and branch cleanup

The repository has [automatic deletion of eligible PR head branches](https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository/configuring-pull-request-merges/managing-the-automatic-deletion-of-branches) enabled. The head is the source branch of the PR.

| Target | Rules and cleanup |
| --- | --- |
| `main` | [Requires a PR and passing PHP 8.2 and 8.4 compatibility checks against the current base](https://github.com/NightowlKr/librenms-plugin-goaccess/rules/29136008). The ruleset blocks deletion and force pushes. |
| `0.1.5` and `0.1` | The [numeric ruleset](https://github.com/NightowlKr/librenms-plugin-goaccess/rules/29128098) blocks deletion of release and maintenance branches. |
| `0.1.5-fix/report-path-a13f` | Eligible for automatic deletion after its PR into `0.1.5-dev` merges. |
| `0.1.5-dev` | Serves as the base of work PRs. The maintainer checks open PRs and retires it after publication. |

Use the protected numeric release branch as the head of the release PR. Merging a PR whose head is `0.1.5-dev` would make that development branch eligible for automatic deletion.

## Open a development branch

Designate a maintainer who can approve and merge PRs. The maintainer creates `MAJOR.MINOR.PATCH-dev` on GitHub from the agreed base commit. Use GitHub's [Create a reference](https://docs.github.com/en/rest/git/refs#create-a-reference) endpoint to reserve a new name atomically. If creation conflicts or its outcome is uncertain, check the remote branch and coordinate with its owner.

This example opens `0.2.0-dev` from a reviewed `main` tip. For an older supported line, start from its maintenance branch or the corresponding published tag.

```sh
(
  set -eu
  repo=NightowlKr/librenms-plugin-goaccess
  branch=0.2.0-dev
  base_sha=$(gh api --method GET "repos/$repo/git/ref/heads/main" --jq '.object.sha')
  gh api --method POST "repos/$repo/git/refs" \
    -f "ref=refs/heads/$branch" -f "sha=$base_sha" --jq '.ref'
)
```

## Contribute to a version

1. Fetch the upstream development branch. Give each writer a separate worktree or checkout and a unique task identifier. With `origin` pointing to the project, use `git fetch origin --prune` and `git switch -c 0.1.5-fix/report-path-a13f --no-track origin/0.1.5-dev` for a `0.1.5` fix.
2. Before publishing, fetch the latest `0.1.5-dev`, review the diff, and check for an existing PR on the same task or a remote branch with the intended name. Coordinate with the existing PR owner, or choose a fresh name for distinct work.
3. Push the work branch and open a PR **into `0.1.5-dev`**. The maintainer reviews and merges it. GitHub can then delete the eligible work branch.

## Publish and roll over

1. **Freeze the candidate.** Pause merges into `0.1.5-dev` and record the verified candidate SHA. Confirm the numeric branch name is covered by the deletion rule, then create `0.1.5` at that SHA. Keep the development branch available for any open work and for recovery if the candidate needs changes.
2. **Merge and verify.** Open a PR from `0.1.5` into `main` for a current-line release, or into the supported maintenance branch for an older line. Use a merge commit to preserve the candidate history. Record the exact resulting commit and verify CI on it. Review the release diff if the destination advanced during verification. Fast-forward `0.1.5` to the verified merge commit so the retained branch and the release tag point to the same revision.
3. **Publish and prepare the next version.** Tag that commit as `v0.1.5` and publish **v0.1.5 - Summary of key changes** as the GitHub Release. Keep the protected `0.1.5` branch at the published commit. Start `0.1.6-dev` from the released commit, or bring that commit into the next development branch if work already started. Resolve or retarget open PRs before retiring `0.1.5-dev`.

When continuing to support an older line, use a protected numeric maintenance branch such as `0.1` as its release destination. Forward-port applicable fixes to the active line in a separate PR.

## Release checklist

- Choose the next tag using the [version criteria](#choose-the-version-number).
- Confirm the version shown in [GoAccess Settings](../app/Plugins/GoAccess/resources/views/settings.blade.php) matches the planned tag.
- Confirm that the numeric release branch has an active deletion rule before merging its release PR.
- Confirm PHP and browser checks passed for the exact commit to be tagged. For a layout change, verify an existing-install migration and rollback and describe both in the release notes.
- Check whether the proposed tag or GitHub Release already exists. The designated release owner creates the tag on the verified commit and publishes the matching GitHub Release. Preserve existing published tags. Keep the latest release designation on the current line when publishing an older-line patch.

Use the [README](../README.md) for operator-facing installation and rollback instructions. For agent coordination, follow [AGENTS.md](../AGENTS.md).
