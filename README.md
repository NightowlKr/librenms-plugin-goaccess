# librenms-plugin-goaccess

A standalone LibreNMS Plugin v2 for displaying a private, static GoAccess HTML report inside LibreNMS. No LibreNMS core changes, database migrations, or fork branch changes are required.

The current source tree mirrors LibreNMS's plugin location under `app/Plugins/GoAccess`. The checkout lives at `/opt/librenms-plugins/librenms-plugin-goaccess` while LibreNMS sees only the plugin directory through `/opt/librenms/app/Plugins/GoAccess`.

## Published release history

v0.1.4 enables **Settings → File Options → Export as JSON** by adding `allow-downloads` to the report iframe. GoAccess's original export code creates a local `data:` download; it does not call a server endpoint. Browser tests execute the real `downloadJSON()` method from GoAccess 1.9.4 and the newer pinned source, then verify the downloaded filename and parsed JSON contents. Parent DOM access and network requests remain blocked.

v0.1.3 fixes PANELS label links opening a login page inside the report. A `srcdoc` frame inherits its parent URL as the base for relative links, so native `#panel` navigation can reload the authenticated LibreNMS route inside the sandbox. Fragment-only links now scroll within the report without changing its URL. GoAccess toggle handlers continue to run normally; no additional iframe privileges are granted. Browser regression tests cover real menu templates and Hogan engines from GoAccess 1.9.4 and the newer pinned source.

v0.1.2 fixes reports stuck at `No authentication provided.`: GoAccess displays this status before initializing its static dashboard. Its bundled Hogan template compiler uses `new Function()`, which requires CSP `unsafe-eval`. This is now allowed only in the report's sandboxed, opaque-origin iframe. Network connections and access to the parent LibreNMS page remain blocked. A real Chromium test compiles a template with the official GoAccess Hogan engine, verifies its rendered output, and checks parent DOM and network isolation.

v0.1.1 fixes the `Missing view` fallback on settings and report pages: Hook authorization now injects `Illuminate\Contracts\Auth\Authenticatable`, as in ExamplePlugin, so Laravel supplies the signed-in user instead of constructing an empty `App\Models\User`. Regression tests now exercise authorization through the actual container and `PluginManager::call()`.

## Repository layout

```text
librenms-plugin-goaccess/
├── app/Plugins/GoAccess/   # LibreNMS Plugin v2 source
├── scripts/                # safe install and fast-forward update helpers
├── tests/
├── .gitignore
└── README.md
```

PHP namespaces remain `App\Plugins\GoAccess`; only the repository-relative source path changes. Generated reports, GoAccess persistent databases and logs are runtime data, not source. Keep them outside the checkout, preferably under `/var/lib/goaccess`, and do not force-add them to Git. Common HTML, DB, SQLite and log files are ignored as a second line of defense.

## Features

- **Plugins → GoAccess**: report access for authenticated `admin` and `global-read` users.
- **Plugins → Plugin Admin → GoAccess Settings**: administrator-only HTML path configuration using LibreNMS's existing plugin settings database.
- Default: `/opt/librenms/app/Plugins/GoAccess/nginx-access.html`.
- Absolute Linux path validation, canonical target validation, readable regular HTML files only, and a 20 MiB read limit.
- HTML runs in an escaped `srcdoc` iframe with `sandbox="allow-scripts allow-downloads"`, without same-origin access. A restrictive CSP is inserted before the report content.

## Requirements and compatibility

Linux, PHP 8.2+, LibreNMS Plugin v2, and a self-contained static GoAccess HTML report. JavaScript and CSS must be embedded in the report. WebSocket/live reports and external assets are intentionally unsupported in v0.1.0.

The implementation follows the real `ExamplePlugin` and Hook classes at official LibreNMS commit [`d6da65b36d02c9b3ce5a63ccbc1a683ecc71100b`](https://github.com/librenms/librenms/tree/d6da65b36d02c9b3ce5a63ccbc1a683ecc71100b/app/Plugins):

| Hook | Contract used |
| --- | --- |
| `MenuEntryHook` | `authorize(Authenticatable $user): bool`, default menu view |
| `PageHook` | `authorize(Authenticatable $user): bool`, optional `data(array $settings = []): array` injected by final `handle()` |
| `SettingsHook` | `authorize(Authenticatable $user): bool`, `data(array $settings = []): array` |
| `PluginProvider` | One Hook implementation per top-level PHP file; helper code is under `Support/` |
| Plugin settings | `settings[report_path]`, `plugin.update` POST route, host CSRF and `plugin.admin` authorization |

**Settings validation behavior:** the upstream settings controller saves the `settings` array without calling a plugin validation Hook. This plugin therefore validates after saving (on the redirected settings page) and before every report read. An invalid path can remain in the database, but no report content is returned for it. No custom `validationRules()` Hook or patched controller is assumed.

## Install

Run on the LibreNMS server. These commands create a separate checkout at the operational path and link only the plugin source directory. They do not switch or modify the LibreNMS repository branch. The checkout is owned and updated by `librenms`, so a global `safe.directory` exception is not needed.

The commands below install the new layout from `main`. The [v0.1.4 release](https://github.com/NightowlKr/librenms-plugin-goaccess/releases/tag/v0.1.4) uses the original top-level `GoAccess/` directory. If you pin a revision for deployment, choose a reviewed tag or commit that contains `app/Plugins/GoAccess/`.

```sh
sudo install -d -o librenms -g librenms /opt/librenms-plugins
sudo -u librenms git clone --branch main \
  https://github.com/NightowlKr/librenms-plugin-goaccess.git \
  /opt/librenms-plugins/librenms-plugin-goaccess
```

Before linking, inspect `/opt/librenms/app/Plugins/GoAccess`. If it already exists as a directory or points somewhere else, preserve and reconcile it manually. The installer deliberately refuses to replace either case; it never uses `ln -sf`.

```sh
sudo -u librenms /opt/librenms-plugins/librenms-plugin-goaccess/scripts/install.sh

readlink -f /opt/librenms/app/Plugins/GoAccess
# expected: /opt/librenms-plugins/librenms-plugin-goaccess/app/Plugins/GoAccess
```

The equivalent link command, after confirming that the destination does not exist, is:

```sh
sudo -u librenms ln -sT \
  /opt/librenms-plugins/librenms-plugin-goaccess/app/Plugins/GoAccess \
  /opt/librenms/app/Plugins/GoAccess
```

1. Generate the GoAccess report at the default path, or preferably at a separate persistent location such as `/var/lib/goaccess/nginx-access.html`. Configure your existing GoAccess job to write it; this plugin does not run GoAccess.
2. Grant the PHP-FPM worker user read access to the file and traversal access to its parent directories. Use an appropriate shared group; do not use world-writable permissions.
3. Sign in to LibreNMS as an administrator. Open **Plugins → Plugin Admin**, enable **GoAccess** if needed, and open **Settings**.
4. Enter the absolute report path, click **Save**, and check the validation message.
5. Open **Plugins → GoAccess**. If the plugin is not discovered, consult your installation's normal PHP/opcache reload procedure. No new route needs to be registered.

LibreNMS discovers the directory symlink with its normal Plugin v2 loader. The checked `master-Operation` revision of [the LibreNMS fork](https://github.com/NightowlKr/librenms/tree/085fdd96d39501c944740ce87c65a1dd3aa0c65a/app/Plugins) has no tracked `app/Plugins/GoAccess` entry. Its `app/Plugins/.gitignore` excludes this symlink. Leave the link outside Git, and keep reports and persistent DB files under a separate runtime path.

### Migrating an existing v0.1.4 layout

Find the existing checkout from the live symlink before cloning. The original v0.1.4 instructions used `/opt/librenms-plugins/GoAccess-Plugin-for-LibreNMS`, and some installations use `/opt/librenms-plugins/GoAccess`. Run Git commands for the old checkout as its owner if it differs from `librenms`.

```sh
(
  set -eu
  link=/opt/librenms/app/Plugins/GoAccess
  test -L "$link"
  old_source=$(readlink -e -- "$link")
  old_checkout=$(sudo -u librenms git -C "$old_source" rev-parse --show-toplevel)
  printf 'Current plugin source: %s\nCurrent checkout: %s\n' "$old_source" "$old_checkout"
  sudo -u librenms git -C "$old_checkout" status --short
  sudo -u librenms git -C /opt/librenms ls-files -- app/Plugins/GoAccess
)
```

If the path is a real directory or a broken link, the target is not the expected checkout, or `ls-files` lists any entries, review the existing installation before continuing. Leave the old checkout in place so its source and local changes are available for rollback. Prepare `/opt/librenms-plugins` as shown under Install if needed, then clone the new layout:

```sh
sudo -u librenms git clone --branch main \
  https://github.com/NightowlKr/librenms-plugin-goaccess.git \
  /opt/librenms-plugins/librenms-plugin-goaccess
test -f /opt/librenms-plugins/librenms-plugin-goaccess/app/Plugins/GoAccess/Menu.php
```

If the HTML report or persisted database lives in the old checkout or under the live plugin path, pause the GoAccess writer, back up the data, and copy it to external runtime storage. Update the GoAccess job's output and database paths, restart the job, and set the new HTML path in **Plugin Admin → GoAccess Settings**. Confirm that LibreNMS can display the report from that path before switching the link. Jobs and plugin settings that already point to external storage can keep those paths.

Use a maintenance window for the link switch. This block prints the old link target for rollback, checks the new checkout, and stages the new symlink in a hidden directory outside the plugin discovery glob:

```sh
(
  set -eu
  link=/opt/librenms/app/Plugins/GoAccess
  target=/opt/librenms-plugins/librenms-plugin-goaccess/app/Plugins/GoAccess
  tracked=$(sudo -u librenms git -C /opt/librenms ls-files -- app/Plugins/GoAccess)
  test -z "$tracked"
  test -L "$link"
  test -f "$target/Menu.php"
  previous_target=$(readlink -e -- "$link")
  printf 'Previous target: %s\n' "$previous_target"

  staging=$(sudo -u librenms mktemp -d /opt/librenms/app/Plugins/.goaccess-switch.XXXXXX)
  trap 'sudo -u librenms rm -f -- "$staging/GoAccess"; sudo -u librenms rmdir -- "$staging"' EXIT
  sudo -u librenms ln -sT -- "$target" "$staging/GoAccess"
  sudo -u librenms mv -T -- "$staging/GoAccess" "$link"
  readlink -f "$link"
)
```

Keep the old checkout at its original location until you verify the plugin and report. Save the printed target if you need to roll back to the previous layout.

## Security and operational boundaries

- Configuration is restricted by LibreNMS's `plugin.admin` policy. Reports contain potentially sensitive traffic details, so ordinary per-device users are denied; access requires `global-read` or administrator privileges.
- No unauthenticated PHP endpoint, static report URL, or public asset route is installed. Keep reports outside the web server's public document root and do not create an nginx/Apache alias exposing them.
- Only administrator-configured `.html`/`.htm` files are accepted. Traversal segments, control characters, backslashes, URL/stream wrappers and non-HTML symlink targets are rejected. Checks are repeated on every view, and reads are bounded to 20 MiB.
- The iframe cannot access LibreNMS cookies, DOM, or browser storage. CSP blocks network assets, fetch/WebSocket connections, nested frames, objects, forms, and base URLs. Inline report scripts/styles and dynamic JavaScript compilation (`unsafe-eval`, required by GoAccess's Hogan engine) are allowed inside this isolated frame. LibreNMS's parent-page CSP is not modified. A stricter CSP imposed by your reverse proxy may still block report initialization; check the browser console in that case.
- This is isolation, **not HTML sanitization**. Only configure trusted GoAccess output in directories writable by trusted operators. Sandbox/CSP does not guarantee that hostile content cannot navigate its own frame. Do not point it at arbitrary uploaded HTML. No filesystem allowlist is imposed beyond the administrator-selected path.
- Symlinked plugin directories are supported. Protect the report's directories from untrusted writers; validation does not eliminate all filesystem race conditions against a local attacker who can replace directories.
- Write reports atomically (temporary file then rename) to avoid readers seeing partially written output. Report refresh is manual. Export as JSON downloads the report's panel data to the signed-in user's computer. Browser download policies can still affect saving. Popups, forms and external fonts/assets remain restricted.

## Update and rollback

Keep generated reports and persistent DB files in `/var/lib/goaccess` so source updates remain independent. `update.sh` requires a clean worktree and a branch that tracks a remote, fetches tags, and permits only a fast-forward merge. Before fetching, it reuses the correct live symlink or creates it if nothing exists at the link path. It stops if the path contains a file, directory, or symlink to a different target.

```sh
sudo -u librenms /opt/librenms-plugins/librenms-plugin-goaccess/scripts/update.sh
```

For a production release pin, fetch tags and inspect the selected revision before checkout. A detached revision requires a manual update. Roll back in place only to a reviewed revision with the same layout. To return to v0.1.4, follow the link-switch procedure above with the recorded old source as `target`. Checking out v0.1.4 in the new checkout would remove `app/Plugins/GoAccess/` and leave the live symlink dangling.

Settings are stored in the existing LibreNMS `plugins` table. Disable the plugin through Plugin Admin before uninstalling, and remove only the symlink after confirming its target.

## Verification

Given a LibreNMS checkout with Composer dependencies installed:

```sh
php tests/run.php /path/to/librenms
find app/Plugins/GoAccess tests -name '*.php' -print0 | xargs -0 -n1 php -l
for script in scripts/*.sh tests/shell.sh; do sh -n "$script" || exit; done
sh tests/shell.sh
```

The isolated harness uses real LibreNMS Hook classes and final `handle()` methods, Laravel Gate with role objects, Blade, the Plugin model, PluginManager, and an in-memory SQLite database. It checks role access, settings persistence, injected settings, invalid paths, oversized/empty files, HTML escaping and iframe policy. Linux also checks symlink target rejection. It does not modify the referenced checkout or connect to a production database.

CI runs against the pinned upstream commit on PHP 8.2 and 8.4. It also runs `tests/browser.cjs` in Chromium using the Hogan engine from GoAccess commit `0dda4e3cb0b3f38e43ec1f2e6dce18e2bbfb5956`. This reproduces static template initialization inside the report iframe; it is not a complete GoAccess dashboard or production web-server test. Before production use, confirm on your server that guests are sent to login, ordinary users see no report, global-read users can view but not configure it, administrators can save paths, and your generated GoAccess charts render correctly.

The browser checks also cover GoAccess 1.9.4 (`f79fb60df47b1c637174d61c67a207432698dce4`), using its real PANELS menu template to test toggle clicks, nested icon/label link clicks and the Overall `#` link. Fragment navigation must scroll inside the report without loading the LibreNMS login page; network connections and parent DOM access remain blocked. GWSocket connections are still outside the supported static-report feature set.

For JSON export, the browser test reads the sandbox attribute from the production Blade view and runs each upstream version's actual export function and link template against synthetic panel data. It must observe a `goaccess-<timestamp>.json` download containing the expected JSON. Run browser checks in an environment that permits the test browser to write temporary downloads.

## Release maintenance

See [Branches and releases](docs/RELEASING.md) for the branching policy and release checklist, and [AGENTS.md](AGENTS.md) for shared work instructions.

## License

GPL-3.0-or-later; see [LICENSE](LICENSE). LibreNMS declares `GPL-3.0-or-later` in its `composer.json`, and the referenced ExamplePlugin/Hook sources carry the same GPL version-or-later notice. This plugin uses the same license for compatibility. GoAccess binaries, generated reports and third-party assets are not distributed in this repository; their existing licenses remain applicable.

Copyright (c) 2026 GoAccess Plugin for LibreNMS contributors.
