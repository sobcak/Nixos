---
name: nixos-workflow
description: >-
  Manage Oliver's NixOS flake, Home Manager (`home.nix`), Niri/Waybar/Kitty/Rofi
  and Claude/Antigravity dotfiles, and mutable config links in `/home/oliver/Nixos`.
  Use when editing NixOS configuration, adding packages, changing dotfiles under
  `/home/oliver/Nixos/dotfiles/`, or troubleshooting read-only `/nix/store`
  (`EROFS`) issues.
---

# NixOS & Dotfiles Workflow (`/home/oliver/Nixos`)

## Key Paths
- **Flake**: `/home/oliver/Nixos/flake.nix` (hosts: `olinux`, `olinux-desktop`)
- **Shared System Config**: `/home/oliver/Nixos/modules/common.nix`
- **User / Home Manager**: `/home/oliver/Nixos/home.nix`
- **Dotfiles**: `/home/oliver/Nixos/dotfiles/`
- **Shared AI behaviors**: `/home/oliver/Nixos/dotfiles/ai/general-behaviors.md`
- **Claude Code dotfiles**: `/home/oliver/Nixos/dotfiles/claude/` (live links in `~/.claude/`)
- **Antigravity plugin**: `/home/oliver/Nixos/dotfiles/antigravity/plugins/cursor-workflow/`
- **Live plugin symlink**: `~/.gemini/config/plugins/cursor-workflow`

## Critical NixOS Rules

0. **Everything git-tracked across devices (`olinux` + `olinux-desktop`)**:
   - Every system, Home Manager, and dotfile configuration MUST live under `/home/oliver/Nixos/` (tracked by git, wired via `home.nix`, `modules/`, or `hosts/`) — never as untracked ad-hoc edits in `~/.config`.
   - When adding new files under `dotfiles/` or `modules/`, verify they are not ignored and are tracked in git so changes sync across devices.
   - Only exclude secrets, runtime session/profile data, per-output mutable state (`monitor.kdl`, `we-layerd/config.toml`, `current-theme.*`), and `vendor/**/*.deb`.

1. **Where to add packages**:
   - User apps/CLI tools -> `home.packages` in `/home/oliver/Nixos/home.nix`.
   - System daemons/PAM/udev/session wrappers -> `/home/oliver/Nixos/modules/common.nix`.

2. **Mutable vs read-only dotfiles (`EROFS` prevention)**:
   - Plain `xdg.configFile."foo".source = ./dotfiles/foo;` creates a read-only symlink into `/nix/store`.
   - If an app or AI writes to config at runtime, keep writable copies/symlinks via `home.activation`.
   - Keep Claude Code (`~/.claude/{CLAUDE.md,rules,skills,agents,hooks,settings.json}`) and Antigravity (`~/.gemini/config/plugins/cursor-workflow`) linked via `home.activation`, not via `xdg.configFile`.

3. **Apply / verify (User-run only)**:
   - Never run `nixos-rebuild`, `nix-switch`, or system/HM `nix build` autonomously — leave rebuilding to the user:
   ```bash
   nix switch --no-update
   # or full update:
   nix switch
   ```
