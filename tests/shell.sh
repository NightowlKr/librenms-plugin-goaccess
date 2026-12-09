#!/bin/sh

set -eu

fail()
{
    printf 'FAIL: %s\n' "$*" >&2
    exit 1
}

script_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd -P)
repo_root=$(CDPATH= cd -- "$script_dir/.." && pwd -P)
temporary=$(mktemp -d)
trap 'rm -rf -- "$temporary"' EXIT HUP INT TERM

librenms_root="$temporary/librenms"
plugin_link="$librenms_root/app/Plugins/GoAccess"
expected_target=$(readlink -f -- "$repo_root/app/Plugins/GoAccess")
mkdir -p "$librenms_root/app/Plugins"

LIBRENMS_ROOT="$librenms_root" "$repo_root/scripts/install.sh"
[ -L "$plugin_link" ] || fail "Installer did not create a symlink"
[ "$(readlink -f -- "$plugin_link")" = "$expected_target" ] || fail "Installer created the wrong target"

LIBRENMS_ROOT="$librenms_root" "$repo_root/scripts/install.sh" >/dev/null

rm -- "$plugin_link"
mkdir "$plugin_link"
if LIBRENMS_ROOT="$librenms_root" "$repo_root/scripts/install.sh" >/dev/null 2>&1; then
    fail "Installer replaced an existing directory"
fi

rmdir "$plugin_link"
mkdir "$temporary/other"
ln -sT -- "$temporary/other" "$plugin_link"
if LIBRENMS_ROOT="$librenms_root" "$repo_root/scripts/install.sh" >/dev/null 2>&1; then
    fail "Installer replaced a different symlink"
fi

printf 'PASS: installer creates only the expected symlink and preserves existing paths.\n'
