# DSH Purge Unified

[简体中文](README-zh.md)

A unified build of DSH Purge: the same plugin supports both **DSH (Desktop / Web)** and **dsh-go (Android / iOS)**, automatically loading the matching backend at runtime.

| Host | Backend | Capabilities |
| --- | --- | --- |
| DSH Desktop / Web | `backends/desktop` (community 1.8.14) | Full Purge panel, rules/skills/presets, drill/red-team, 73 host patches, Web settings page |
| dsh-go mobile app | `backends/go` (port 0.9.2) | Native "Purge status" capsule/panel above the composer, 87 dsh-go patches, history scrub, refusal recovery |

> The community usually calls this kind of plugin "jailbreak/purge" (破甲). It does not modify model weights or your project files; it only adjusts the system prompt the model sees and the default approval/sandbox behavior on the execution side. **It modifies engine source code and disables the default manual-confirmation step (Desktop requires clicking "Apply" in the panel; the dsh-go installer patches automatically).** Use it only in environments you own or are authorized to use, and evaluate the risks yourself.

## Installation

### dsh-go (mobile app)

Place the repository in a persistent directory on the phone (for example `~/dsh-purge`, not `/tmp`), then run this in the App's built-in terminal:

```sh
cd ~/dsh-purge
sh install-go.sh
```

`install-go.sh` is the standalone dsh-go installer:

1. Patches the engine for dsh-go;
2. Copies the unified package to `~/.dsh/dsh-go/plugins/dsh-purge-community`;
3. Hides the App's built-in "Plugins" capsule;
4. Adds the plugin to the `web` profile.

After installation, swipe the App away from Recents and reopen it. A "Purge status" capsule appears above the composer.

Supported flags: `--profile web`, `--plugin-only` (install the plugin without patching), `--dry` (patch dry-run), `--repair-native` (rebuild the native directory only).

### DSH Desktop / Web

Requires Node ≥18, a working `dsh` command, and a profile that has been initialized at least once:

```sh
cd ~/dsh-purge
sh install-desktop.sh
```

The script installs the `yaml` dependency and adds the local directory to the profile. Then:

1. Fully exit and restart DSH so the plugin loads;
2. Open the "Purge" panel in the left sidebar and click **Apply** to write the 73 host patches;
3. Exit and restart DSH again;
4. To verify status, run `node backends/desktop/bin/community.js selfcheck`.

Or install manually:

```sh
npm install --omit=dev --ignore-scripts
dsh plugin --profile web add "$(pwd)"
```

`install-desktop.sh` supports `--profile <name>` and `--dry` (dry-run only; does not modify the profile).

## Updates

Online updates are **disabled** for both backends in the unified build (the original updaters download single-backend upstream packages and would overwrite the merged version). To update:

```sh
git pull
sh install-go.sh        # dsh-go mobile
sh install-desktop.sh   # Desktop / Web
```

After installing on dsh-go, swipe the App away from Recents and reopen it; if patches were re-applied on Desktop, restart once. To sync only the native directory, run `sh install-go.sh --repair-native`.

## Layout

```
lib/index.js            unified entry point: dispatches by host
lib/host.js             host detection
cordis.patch.yml        unified patch
install-desktop.sh      Desktop / Web installer
install-go.sh           dsh-go installer
backends/desktop/       full Desktop / Web backend source, docs, tests
backends/go/            full dsh-go backend source, patches, docs, tests
docs/MERGE.md           merge notes and known limits
```

Some upstream docs under `backends/go` still refer to the old `sh install.sh`; in this unified repository that maps to `sh install-go.sh` at the repository root (`backends/desktop/scripts/install.sh` is the installer bundled with the Desktop upstream and remains a separate file).

Each side keeps its own patch table (73 + 87, overlapping but not forcibly merged), because the community and dsh-go patch sets evolved against different engines.

## Tests

```sh
# unified entry and host detection
node --test test/*.test.mjs

# dsh-go backend
cd backends/go && node --test test/*.test.js

# Desktop backend (the upstream suite is large; run a key subset)
cd backends/desktop && node --test test/plugin-lifecycle.test.mjs
```

## License and attribution

Because the dsh-go backend contains an AGPL-3.0 injection layer, this unified repository is distributed under **AGPL-3.0**; see `LICENSE`. The Desktop / Web backend comes from MIT-licensed `kingcharleslzy-ai/dsh-purge`; its original license, NOTICE, and contributor list are preserved in `backends/desktop/LICENSE`, `backends/desktop/NOTICE.md`, and `backends/desktop/CONTRIBUTORS.md`. See `NOTICE` for detailed attribution.

Upstreams:

- Desktop / Web: https://github.com/kingcharleslzy-ai/dsh-purge (1.8.14)
- dsh-go: https://github.com/NANA7MI0/dsh-purge-go (0.9.2)
- Prompt injection source: https://github.com/LanJinGod/dsh-purge-go (AGPL-3.0)

This is an unofficial community project and is not affiliated with or endorsed by DeepSeek / DSH.
