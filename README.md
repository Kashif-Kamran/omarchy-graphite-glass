# Graphite Glass for Omarchy

A complete frosted-glass desktop for [Omarchy](https://omarchy.org): a graphite glass theme,
a Dynamic-Island style notch bar with a side panel, notification banners and a blurred
lock screen. Everything follows the current Omarchy theme.

![Graphite Glass desktop](screenshots/desktop.webp)

## Install

```bash
curl -fsSL https://raw.githubusercontent.com/Kashif-Kamran/omarchy-graphite-glass/main/install.sh | bash
```

A checklist asks what to set up (Space toggles, Enter confirms):

| Part | What you get |
|---|---|
| `theme` | Graphite Glass: rounded translucent windows, glass borders, blur, 9 wallpapers |
| `notch` | Notch bar with launcher, control centre, side panel and notification banners |
| `lock` | Glass lock screen |
| `hypr` | My Hyprland setup: shortcuts, look and feel, input (your monitor setup is left alone) |
| `shell` | My Omarchy bar layout, menu and hooks (adds `notch` and `lock`, which it uses) |
| `terminals` | My foot, kitty, ghostty, alacritty, btop and starship configs |

**Run it again any time.** It remembers what you picked, ticks the same parts, and
updates them. Tick something new to add it; untick an installed part to remove it. It
shows the plan (install / update / remove) and asks before doing anything.

Both scripts are safe to run any number of times, also after an interrupted or failed
run: what's already done is skipped or updated, what's missing is installed (or removed),
and each part runs on its own, so one failure (say, no network) doesn't stop the rest.
Run the script again to retry what failed.

Skip the checklist with `bash -s -- theme notch` (pick parts), `--all`, or `--yes` (reuse
your last choice). The script only uses Omarchy's own installers for the theme and
plugins, and keeps a copy of every config file it replaces. Read [install.sh](install.sh)
before you run it.

## What's inside

| Part | Repo | What it does |
|---|---|---|
| Theme | [omarchy-graphite-glass-theme](https://github.com/Kashif-Kamran/omarchy-graphite-glass-theme) | Graphite glass colours, glass-edge borders, blur, translucent bar and 9 wallpapers |
| Bar | [omarchy-notch](https://github.com/Kashif-Kamran/omarchy-notch) | Notch with launcher, menus, control centre, OSD and a `SUPER + A` side panel |
| Notifications | [omarchy-notch-notifications](https://github.com/Kashif-Kamran/omarchy-notch-notifications) | Banners in the notch and a 50-item history |
| Lock screen | [omarchy-glass-lock](https://github.com/Kashif-Kamran/omarchy-glass-lock) | Clock and password over your blurred wallpaper, with fingerprint unlock |

Each repo also installs on its own; see its README.

## Screenshots

| App launcher (`SUPER + SPACE`) | Omarchy menu (`SUPER + ALT + SPACE`) |
|---|---|
| ![Launcher](screenshots/launch.webp) | ![Omarchy menu](screenshots/menu.webp) |
| **System menu (`SUPER + ESCAPE`)** | **Side panel (`SUPER + A`)** |
| ![System menu](screenshots/system.webp) | ![Side panel](screenshots/side.webp) |

## The parts

Each part is its own repo, so Omarchy's installers (`omarchy theme install`,
`omarchy plugin add`) work with it directly:

| Part | Repo |
|---|---|
| Theme | [omarchy-graphite-glass-theme](https://github.com/Kashif-Kamran/omarchy-graphite-glass-theme) |
| Notch bar | [omarchy-notch](https://github.com/Kashif-Kamran/omarchy-notch) |
| Notifications | [omarchy-notch-notifications](https://github.com/Kashif-Kamran/omarchy-notch-notifications) |
| Lock screen | [omarchy-glass-lock](https://github.com/Kashif-Kamran/omarchy-glass-lock) |

## My dotfiles

[`dotfiles/`](dotfiles) holds the rest of my Omarchy setup. It's for reference: the
installer doesn't touch it.

| Folder | Lives at | What's in it |
|---|---|---|
| [`hypr/`](dotfiles/hypr) | `~/.config/hypr` | Shortcuts (`bindings.lua`, listed in its [README](dotfiles/hypr/README.md)), look'n'feel, input, monitors, autostart, shaders |
| [`omarchy/`](dotfiles/omarchy) | `~/.config/omarchy` | Bar layout and idle (`shell.json`), menu extensions, hooks, branding |
| `foot/` `kitty/` `ghostty/` `alacritty/` | `~/.config/<name>` | Terminals |
| `btop/` `starship.toml` | `~/.config/` | System monitor, prompt |

On my machine these paths are symlinks into this repo, so I edit in one place. The
exception is `shell.json`/`shell.toml`: Omarchy replaces them when it saves, so copy
them in before committing:

```bash
cp ~/.config/omarchy/shell.{json,toml} dotfiles/omarchy/
```

## Uninstall

```bash
bash ~/.local/share/omarchy-graphite-glass/uninstall.sh
# or: curl -fsSL https://raw.githubusercontent.com/Kashif-Kamran/omarchy-graphite-glass/main/uninstall.sh | bash
```

Removes everything the installer added: the theme and its wallpapers, the plugins, the
lines it put in `hyprland.lua`, `bindings.lua` and `foot.ini`, and the config files it
synced. Files it replaced get your own version back; files it created are deleted. Omarchy's
bar, notifications, OSD and lock screen come back, and the theme switches to Tokyo Night
(`FALLBACK_THEME=<name>` picks another). `uninstall.sh notch lock` removes only some parts.

## License

MIT, see [LICENSE](LICENSE).
