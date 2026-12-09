# Branches and releases

| Name | Role |
| --- | --- |
| `main` | Integrates the current release line. |
| `docs/install-guide`, `fix/report-path` | Short-lived branches for individual changes. |
| `dev-0.2.0` | Optional work branch for changes that need to be tested together before one release. |
| `0.2` | Maintenance branch for a supported `0.2.x` line. |
| `v0.2.0`, `v0.2.10` | Tags for exact release commits, with three unpadded version components. |

GitHub automatically deletes eligible PR head branches after merge. A [deletion protection ruleset](https://github.com/NightowlKr/librenms-plugin-goaccess/rules/29128098) covers branch names made from two numeric components, including future names such as `0.3` and `0.10`. Temporary names such as `dev-0.3.0` are eligible for cleanup. Keep a release series branch for as long as that series is supported.

## Choose the release commit

1. **Individual change.** Open a PR from the work branch to the branch it changes. Use `main` for the current line, or the applicable maintenance branch for an older line.
2. **Current release batch.** If the release uses a maintenance branch, merge the `dev-MAJOR.MINOR.PATCH` PR into that branch, then use a PR to bring the batch into `main`. Use the `main` commit that passes CI as the release commit. Before preparing another patch on the maintenance branch, make sure it contains the released content.
3. **Older release line.** Use the supported maintenance branch as the base for the fix and its PR. Tag the verified commit on that branch. Bring the fix to `main` in a separate PR if it still applies.

## Release checklist

- Confirm the version shown in [GoAccess Settings](../app/Plugins/GoAccess/resources/views/settings.blade.php) matches the planned tag.
- Confirm PHP and browser checks passed for the exact commit to be tagged. For a layout change, verify an existing-install migration and rollback and describe both in the release notes.
- Check whether the proposed tag or GitHub Release already exists. The designated release owner creates the tag on the verified commit and publishes the matching GitHub Release. Preserve existing published tags. Keep the latest release designation on the current line when publishing an older-line patch.

Use the [README](../README.md) for operator-facing installation and rollback instructions. For agent coordination, follow [AGENTS.md](../AGENTS.md).
