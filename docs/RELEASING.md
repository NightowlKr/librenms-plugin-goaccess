# Branches and releases

| Name | Role |
| --- | --- |
| `main` | Integrates the current release line. |
| `dev-0.2` | Shared integration branch for the `0.2.x` development series. |
| `dev-0.2.local/report-path-a13f` | One contributor's local work branch. |
| `dev-0.2.fix/report-path-a13f` | The published branch for that contributor's PR to `dev-0.2`. |
| `release/0.2` | Temporary branch used to promote one frozen candidate from the `0.2.x` series to `main`. |
| `0.2` | Maintenance branch for a supported `0.2.x` line. |
| `v0.2.0`, `v0.2.10` | Tags for exact release commits, with three unpadded version components. |

## Choose the version number

Use [Semantic Versioning](https://semver.org/spec/v2.0.0.html). For this plugin, compatibility includes the documented install and update procedures, existing plugin settings, and supported LibreNMS and PHP versions.

| Component | When to increment | Example |
| --- | --- | --- |
| Major (first) | For a stable release line, make an incompatible change to the supported interface, configuration, or deployment contract. Publish `v1.0.0` when the first stable contract is ready. | A stable release requires administrators to migrate existing settings, so `v1.4.3` becomes `v2.0.0`. |
| Minor (second) | Add functionality that works with existing supported installations and settings, or announce a deprecation. | A compatible report-display option takes `v0.2.1` to `v0.3.0`. |
| Patch (third) | Correct a bug while keeping existing supported installations and settings compatible. | Fix a report-rendering error in `v0.2.0` to release `v0.2.1`. |

While the major version is `0`, this project also uses a minor bump for a planned incompatible change and documents the migration in the release notes. The move from `v0.1.4` to the proposed `v0.2.0` layout is one example. Compare the candidate with the published release it supersedes. For a maintenance patch, compare with the latest release in that series. Choose the highest applicable bump across all included changes, and reset the lower components to `0` when increasing a higher component.

Use `MAJOR.MINOR` for the series branch names (`dev-0.2`, `release/0.2`, and `0.2`). Use `vMAJOR.MINOR.PATCH` for the release tag (`v0.2.0` or `v0.2.10`), without leading zeros. The numeric branch deletion protection matches `0.2`. A branch named `0.2.0` falls outside that rule.

## Branch cleanup after merge

The repository has [automatic deletion of eligible PR head branches](https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository/configuring-pull-request-merges/managing-the-automatic-deletion-of-branches) enabled. The head is the source branch of the PR.

| Branch | Cleanup in this workflow |
| --- | --- |
| `dev-0.2.fix/report-path-a13f` | Eligible for automatic deletion when its PR into `dev-0.2` merges. |
| `release/0.2` | Eligible for automatic deletion when its PR into `main` merges. |
| `dev-0.2` | Receives contributor PRs as their base. The release owner retires it after publication and review of open PRs. |
| `0.2` | Covered by the [deletion protection ruleset](https://github.com/NightowlKr/librenms-plugin-goaccess/rules/29128098) for numeric maintenance branches. |

Use `release/MAJOR.MINOR` as the head of every promotion PR into `main`. A direct `dev-0.2` to `main` PR would make `dev-0.2` eligible for deletion as soon as the PR merges, before the tag and Release are published.

## Open a development series

Designate a maintainer who can approve and merge PRs. The maintainer creates the shared `dev-MAJOR.MINOR` branch on GitHub from the agreed base commit. Use GitHub's [Create a reference](https://docs.github.com/en/rest/git/refs#create-a-reference) endpoint to claim a new name atomically. If creation conflicts or its outcome is uncertain, check the remote branch and coordinate with its owner. Keep fixes for a retired series on its maintenance branch.

This example opens `dev-0.2` from a reviewed `main` tip. The release owner can also supply another agreed commit as the base.

```sh
(
  set -eu
  repo=NightowlKr/librenms-plugin-goaccess
  branch=dev-0.2
  base_sha=$(gh api --method GET "repos/$repo/git/ref/heads/main" --jq '.object.sha')
  gh api --method POST "repos/$repo/git/refs" \
    -f "ref=refs/heads/$branch" -f "sha=$base_sha" --jq '.ref'
)
```

## Contribute to the series

1. Fetch the upstream development branch and start from its current commit. Use a separate worktree or checkout and a unique task identifier for each writer. With `origin` pointing to the project, a contributor can use `git fetch origin --prune` and `git switch -c dev-0.2.local/report-path-a13f --no-track origin/dev-0.2`. Keep the `.local/` branch in the local checkout.
2. Before publishing, fetch the latest `dev-0.2`, review the diff against it, and check for an existing PR on the same task and for an existing remote branch with the intended name. Coordinate with an existing PR owner or use a new unique suffix if the branch name is taken.
3. Rename the current local branch with `git branch -m dev-0.2.fix/report-path-a13f`. Publish it explicitly with `git push --set-upstream origin HEAD:refs/heads/dev-0.2.fix/report-path-a13f` and open a PR **into `dev-0.2`**. The maintainer reviews and merges the PR. GitHub can then clean up the `.fix/` branch.

## Publish and roll over

1. **Freeze the candidate.** The maintainer decides which changes are ready, pauses series merges, and records the candidate SHA on `dev-0.2`. Create `release/0.2` from that SHA and merge its PR into `main`. Verify CI on the exact merged commit. Keep one promotion PR per series open at a time. For a later patch on the active series, create a fresh `release/0.2` from its own candidate after the preceding release is complete and the previous branch has been deleted. If the name is still in use, review the existing branch and PR before proceeding.
2. **Publish from the verified commit.** When moving to the next series, create `dev-0.3` from that verified `main` commit. Tag the same commit as `v0.2.0` and publish the matching GitHub Release. Choose the actual three-component version for each release, including later patches in the same series.
3. **Retire the previous series.** After publication, resolve or retarget any open PRs aimed at `dev-0.2`. If `0.2.x` remains supported, create or synchronize the protected `0.2` maintenance branch with the released history, preserving any newer maintenance commits. Delete `dev-0.2` when its active development is finished and the release is confirmed.

For later patches to a retired series, open fix PRs against its numeric maintenance branch, tag the verified maintenance commit, and forward-port applicable fixes to the active line in a separate PR.

## Release checklist

- Choose the next tag using the [version criteria](#choose-the-version-number).
- Confirm the version shown in [GoAccess Settings](../app/Plugins/GoAccess/resources/views/settings.blade.php) matches the planned tag.
- Confirm PHP and browser checks passed for the exact commit to be tagged. For a layout change, verify an existing-install migration and rollback and describe both in the release notes.
- Check whether the proposed tag or GitHub Release already exists. The designated release owner creates the tag on the verified commit and publishes the matching GitHub Release. Preserve existing published tags. Keep the latest release designation on the current line when publishing an older-line patch.

Use the [README](../README.md) for operator-facing installation and rollback instructions. For agent coordination, follow [AGENTS.md](../AGENTS.md).
