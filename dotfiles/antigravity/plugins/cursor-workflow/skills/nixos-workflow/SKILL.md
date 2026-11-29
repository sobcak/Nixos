---
name: nixos-workflow
description: >-
  Manage Oliver's NixOS flake, Home Manager (`home.nix`), Niri/Waybar/Kitty/Rofi
  dotfiles, and mutable config links in `/home/oliver/Nixos`. Use when editing
  NixOS configuration, adding packages, changing dotfiles under
  `/home/oliver/Nixos/dotfiles/`, or troubleshooting read-only `/nix/store`
  (`EROFS`) issues.
---

# NixOS & Dotfiles Workflow (`/home/oliver/Nixos`)

## Key Paths
- **Flake**: `/home/oliver/Nixos/flake.nix` (hosts: `olinux`, `olinux-desktop`)
- **Shared System Config**: `/home/oliver/Nixos/modules/common.nix`
- **User / Home Manager**: `/home/oliver/Nixos/home.nix`
- **Dotfiles**: `/home/oliver/Nixos/dotfiles/`
- **Antigravity plugin**: `/home/oliver/Nixos/dotfiles/antigravity/plugins/cursor-workflow/`
- **Live plugin symlink**: `~/.gemini/config/plugins/cursor-workflow`

## Critical NixOS Rules

1. **Where to add packages**:
   - User apps/CLI tools -> `home.packages` in `/home/oliver/Nixos/home.nix`.
   - System daemons/PAM/udev/session wrappers -> `/home/oliver/Nixos/modules/common.nix`.

2. **Mutable vs read-only dotfiles (`EROFS` prevention)**:
   - Plain `xdg.configFile."foo".source = ./dotfiles/foo;` creates a read-only symlink into `/nix/store`.
   - If an app or AI writes to config at runtime, keep writable copies/symlinks via `home.activation`.
   - For Antigravity plugin transfer through Nix, keep plugin source in `/home/oliver/Nixos/dotfiles/antigravity/plugins/` and create the live link in `home.activation`, not via `xdg.configFile`.

3. **Apply / verify**:
   ```bash
   sudo nixos-rebuild switch --flake /home/oliver/Nixos#olinux
   sudo nixos-rebuild switch --flake /home/oliver/Nixos#olinux-desktop
   ```
