# EasyCLIProxyAPI Sync for Omarchy

An Omarchy bar widget and theme-set integration that make **Omarchy Current** the selected custom theme in EasyCLIProxyAPI. The theme follows the active Omarchy palette, light/dark mode and current wallpaper.

## What it does

- Installs `theme/easycliproxyapi.json.tpl` as an Omarchy user template.
- Generates `~/.local/opt/EasyCLIProxyAPI/themes/omarchy-current/theme.json` whenever Omarchy applies a theme.
- Copies the current still wallpaper into the theme's `assets/` directory. No symlinks or remote assets are used.
- Coordinates accent, primary buttons, switches and sidebar colors. A small contrast-normalization step adjusts muted text and button fills when a palette needs it.
- Starts a wallpaper watcher so `omarchy theme bg next` and `omarchy theme bg set` update the copied asset too.
- Selects `omarchy-current` in EasyCLIProxyAPI's `theme-selection.json`, preserving the remembered theme for the other appearance.

EasyCLIProxyAPI does not watch custom theme files. After a sync, open its theme selector and click **Reload**. The plugin cannot perform that in-app click.

## Requirements

- Omarchy with the user template and `theme-set` hook system.
- EasyCLIProxyAPI portable installation at `~/.local/opt/EasyCLIProxyAPI`.
- Python 3 and `inotify-tools` (`inotifywait`).
- A current PNG, JPEG, WebP or AVIF wallpaper no larger than 8 MiB. Videos are not supported by the EasyCLIProxyAPI theme contract.

Set `EASYCLIPROXYAPI_DIR` before running `install.sh` if the application is in another portable directory. The plugin's QML service uses the default directory unless that environment variable is available to the Omarchy shell.

## Install

Review the source first. Omarchy plugins run unsandboxed as your user.

```bash
omarchy plugin add https://github.com/dvogeldev/omarchy-easycliproxyapi-sync.git --enable
```

The enabled bar widget provides status and manual synchronization. Run the installer once to generate the theme, select **Omarchy Current**, and activate the persistent theme and wallpaper hooks:

```bash
~/.config/omarchy/plugins/dvogeldev.easycliproxyapi-sync/install.sh
```

The button opens a status popup. Right-click it or use **Sync and select theme** to synchronize manually. The manifest also declares an optional QML service for IPC; the bar widget does not depend on that service being enabled separately.

For a local checkout:

```bash
omarchy plugin validate /path/to/omarchy-easycliproxyapi-sync
/path/to/omarchy-easycliproxyapi-sync/install.sh
```

## Files changed

The installer writes only these integration files:

```text
~/.config/omarchy/themed/easycliproxyapi.json.tpl
~/.config/omarchy/hooks/theme-set.d/easycliproxyapi-omarchy-sync
~/.config/omarchy/lib/easycliproxyapi-omarchy-sync.py
~/.config/omarchy/lib/easycliproxyapi-omarchy-watch.py
~/.config/autostart/easycliproxyapi-omarchy-sync.desktop
~/.local/opt/EasyCLIProxyAPI/themes/omarchy-current/theme.json
~/.local/opt/EasyCLIProxyAPI/themes/omarchy-current/assets/backdrop.webp
~/.local/opt/EasyCLIProxyAPI/theme-selection.json
```

It does not modify EasyCLIProxyAPI source, `config.toml`, core configuration or other application preferences. Re-running the installer replaces only this integration's files. The sync helper refuses to replace a custom theme folder whose manifest has a different ID.

## Remove

Disable the plugin and remove its integration files:

```bash
omarchy plugin disable dvogeldev.easycliproxyapi-sync
omarchy plugin remove dvogeldev.easycliproxyapi-sync --yes

pkill -f '^python3 .*/easycliproxyapi-omarchy-watch.py$' || true
rm -f ~/.config/omarchy/themed/easycliproxyapi.json.tpl \
  ~/.config/omarchy/hooks/theme-set.d/easycliproxyapi-omarchy-sync \
  ~/.config/omarchy/lib/easycliproxyapi-omarchy-sync.py \
  ~/.config/omarchy/lib/easycliproxyapi-omarchy-watch.py \
  ~/.config/autostart/easycliproxyapi-omarchy-sync.desktop
```

The generated theme remains available until you delete `~/.local/opt/EasyCLIProxyAPI/themes/omarchy-current`. Select another theme in EasyCLIProxyAPI before deleting it. Removal does not restore your previous theme selection automatically.

## Troubleshooting

- **Theme not visible:** check `themes/omarchy-current/theme.json`, clear the theme search, and choose **All themes** or **Custom**.
- **Colors did not change:** click **Reload** in EasyCLIProxyAPI after the Omarchy switch finishes.
- **Wallpaper is hidden:** the template intentionally places translucent gradients above it. Reduce their alpha values in the template if you want a clearer image.
- **Sync failed:** inspect `~/.local/state/omarchy/theme-set.log` and `~/.local/state/easycliproxyapi-omarchy-watch.log`.
- **Video wallpaper:** choose a still image before syncing; the previous valid generated theme is left intact on failure.

## Development and verification

```bash
omarchy plugin validate .
python3 -m unittest discover -s tests -v
bash -n install.sh hooks/theme-set
```

The tests use temporary directories and do not change the live Omarchy or EasyCLIProxyAPI configuration.

## Security and privacy

The plugin executes local scripts as your user and writes the files listed above. It has no network client, telemetry, package installation or privilege escalation. The only network operation is the initial Git clone performed by `omarchy plugin add`.

## License

MIT. See [LICENSE](LICENSE).
