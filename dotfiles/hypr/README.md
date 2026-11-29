# Hyprland Config

Custom layer on top of [Omarchy](https://omarchy.com) defaults.

## Keybindings

### Window Management (HJKL)

| Action | Binding                 |
| ------ | ----------------------- |
| Focus  | `SUPER + H/J/K/L`       |
| Move   | `SUPER SHIFT + H/J/K/L` |
| Resize | `SUPER CTRL + H/J/K/L`  |
| Swap   | `SUPER ALT + H/J/K/L`   |
| Close  | `SUPER + Q`             |

### Apps

| Action     | Binding           |
| ---------- | ----------------- |
| Terminal   | `SUPER + Enter`   |
| Browser    | `SUPER + B`       |
| Cheatsheet | `SUPER + I`       |
| Passwords  | `SUPER SHIFT + /` |

### Workspaces

| Action         | Binding     |
| -------------- | ----------- |
| Next workspace | `SUPER + .` |
| Prev workspace | `SUPER + ,` |

Workspaces 1–3 are always reachable. Beyond that, only occupied workspaces. No cycling.

### Special Workspaces (toggle overlay)

| App          | Binding     |
| ------------ | ----------- |
| Slack        | `SUPER + S` |
| Obsidian     | `SUPER + O` |
| Work Browser | `SUPER + W` |

### Workspace Assignments

| Workspace        | App                         |
| ---------------- | --------------------------- |
| 1 (laptop)       | Browser (personal)          |
| 10 (external)    | VS Code                     |
| special:slack    | Slack                       |
| special:obsidian | Obsidian                    |
| special:work     | Chrome (Techtrnoix profile) |

External display (`HDMI-A-1`) has a single locked workspace (10) for VS Code.
