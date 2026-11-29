# Graphite Glass for Omarchy

A complete frosted-glass desktop for [Omarchy](https://omarchy.org): a graphite glass theme,
a Dynamic-Island style notch bar with a side panel, notification banners and a blurred
lock screen. Everything follows the current Omarchy theme.

![Graphite Glass desktop](screenshots/desktop.webp)

## Install everything

```bash
curl -fsSL https://raw.githubusercontent.com/Kashif-Kamran/omarchy-graphite-glass/main/install.sh | bash
```

Or only some parts: `... | bash -s -- --theme`, `--notch`, `--lock` (combine as you like).
The script only calls Omarchy's own installers (`omarchy theme install`,
`omarchy plugin add`), so you can update each part later with `omarchy plugin update`.
Read [install.sh](install.sh) before you run it.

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
omarchy plugin enable omarchy.bar
omarchy plugin enable omarchy.notifications
omarchy plugin enable omarchy.osd
omarchy plugin enable omarchy.lock
omarchy plugin remove kashif.notch --yes
omarchy plugin remove kashif.notifications --yes
omarchy plugin remove kashif.lock --yes
omarchy theme set tokyo-night   # or any other theme
```

Then remove the `Graphite Glass theme` lines from `~/.config/hypr/hyprland.lua` and the
`kashif.notch` lines from `~/.config/hypr/bindings.lua`, and run `hyprctl reload`.

## License

MIT, see [LICENSE](LICENSE).
