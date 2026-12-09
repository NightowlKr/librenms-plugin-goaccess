#!/bin/sh

set -eu

fail()
{
    printf 'ERROR: %s\n' "$*" >&2
    exit 1
}

script_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd -P)
repo_root=$(CDPATH= cd -- "$script_dir/.." && pwd -P)

git -C "$repo_root" rev-parse --is-inside-work-tree >/dev/null 2>&1 \
    || fail "Not a Git checkout: $repo_root"

changes=$(git -C "$repo_root" status --porcelain=v1 --untracked-files=all)
[ -z "$changes" ] || fail "Local changes are present. Review and preserve them before updating."

branch=$(git -C "$repo_root" symbolic-ref --quiet --short HEAD 2>/dev/null || true)
[ -n "$branch" ] || fail "Detached HEAD detected. Check out a reviewed branch before using this updater."

upstream=$(git -C "$repo_root" rev-parse --abbrev-ref --symbolic-full-name '@{upstream}' 2>/dev/null || true)
[ -n "$upstream" ] || fail "Branch '$branch' has no configured upstream."

remote=$(git -C "$repo_root" config --get "branch.$branch.remote" || true)
[ -n "$remote" ] && [ "$remote" != "." ] || fail "Branch '$branch' does not track a remote repository."

LIBRENMS_ROOT=${LIBRENMS_ROOT:-/opt/librenms} "$repo_root/scripts/install.sh"
git -C "$repo_root" fetch --prune --tags "$remote"
git -C "$repo_root" merge --ff-only "$upstream"

LIBRENMS_ROOT=${LIBRENMS_ROOT:-/opt/librenms} "$repo_root/scripts/install.sh"
printf 'Updated GoAccess plugin on branch %s at %s\n' "$branch" "$(git -C "$repo_root" rev-parse --short HEAD)"
