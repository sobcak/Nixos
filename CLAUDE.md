# NixOS System Configuration (`/home/oliver/Nixos`)

Read `.ai/DECISIONS.md` before exploring or changing files, and follow `/home/oliver/Nixos/dotfiles/ai/general-behaviors.md` for cross-project habits.

## Key Paths
- `flake.nix` — flake inputs & hosts (`olinux`, `olinux-desktop`)
- `modules/common.nix` — shared system config (services, hardware, system packages, `nix-switch`)
- `home.nix` — Home Manager user config, packages, dotfiles, and writable activation links
- `dotfiles/` — git-tracked dotfiles (`claude/`, `antigravity/`, `ai/`, `niri/`, `waybar/`, `kitty/`, `alacritty/`, `rofi/`, `zen/`, etc.)

## Hard Rules
- Keep all NixOS, Home Manager, and dotfile configs git-tracked under `~/Nixos` and wired via Nix/Home Manager — never leave untracked edits in `~/.config`.
- Use `home.activation` writable links/copies for runtime-writable configs (`~/.claude/`, `~/.gemini/config/plugins/`, active themes, Zen mods) to prevent `EROFS`.
- Never run NixOS rebuilds (`nixos-rebuild`, `nix-switch`, `nix build` of system/HM generations) yourself — leave rebuilding to the user.
- Update `.ai/DECISIONS.md` after structural NixOS or workflow changes.
