#!/bin/sh

set -eu

fail()
{
    printf 'ERROR: %s\n' "$*" >&2
    exit 1
}

script_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd -P)
repo_root=$(CDPATH= cd -- "$script_dir/.." && pwd -P)
plugin_source="$repo_root/app/Plugins/GoAccess"
librenms_root=${LIBRENMS_ROOT:-/opt/librenms}
plugin_parent="$librenms_root/app/Plugins"
plugin_link="$plugin_parent/GoAccess"

[ -f "$plugin_source/Menu.php" ] || fail "Plugin source is missing: $plugin_source"
[ -f "$plugin_source/Page.php" ] || fail "Plugin source is incomplete: $plugin_source"
[ -d "$plugin_parent" ] || fail "LibreNMS plugin directory does not exist: $plugin_parent"

expected_target=$(readlink -f -- "$plugin_source")

if [ -L "$plugin_link" ]; then
    current_target=$(readlink -f -- "$plugin_link" 2>/dev/null || true)
    if [ "$current_target" = "$expected_target" ]; then
        printf 'GoAccess plugin link is already correct: %s -> %s\n' "$plugin_link" "$expected_target"
        exit 0
    fi

    fail "Refusing to replace an existing symlink: $plugin_link -> ${current_target:-unresolved}"
fi

if [ -e "$plugin_link" ]; then
    fail "Refusing to replace an existing file or directory: $plugin_link"
fi

ln -sT -- "$plugin_source" "$plugin_link"
printf 'Installed GoAccess plugin link: %s -> %s\n' "$plugin_link" "$expected_target"
