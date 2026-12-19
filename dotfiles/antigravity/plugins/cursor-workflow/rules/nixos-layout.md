---
trigger: model_decision
---

# Local NixOS & Dotfiles Architecture

- **Anchor:** NixOS flake and dotfiles live under `/home/oliver/Nixos` (hosts: `olinux`, `olinux-desktop`).
- **Separation:**
  - Global Antigravity plugin: `/home/oliver/Nixos/dotfiles/antigravity/plugins/cursor-workflow/` (symlinked at `~/.gemini/config/plugins/cursor-workflow`).
  - Global Claude Code config: `/home/oliver/Nixos/dotfiles/claude/` (symlinked into `~/.claude/` via `home.activation`).
  - Shared cross-project behaviors: `/home/oliver/Nixos/dotfiles/ai/general-behaviors.md`.
  - Project memory: `<workspace>/.ai/DECISIONS.md` (with `CLAUDE.md` and `GEMINI.md` pointers).
- **Writable links (`EROFS` prevention):** Never manage runtime-writable agent directories as read-only `/nix/store` links; wire them in `home.activation`.
- **Cross-device Git tracking:** Keep all NixOS, Home Manager, and dotfile configs git-tracked under `~/Nixos` (wired via `home.nix`/`modules/`/`hosts/`), never as untracked `~/.config` edits, so changes sync across devices.
- **Rebuilds:** Never run `nixos-rebuild`, `nix-switch`, or system/HM `nix build` autonomously — leave rebuilding to the user.
- **Scope:** Prefer smallest correct change; document structural choices in `.ai/DECISIONS.md`.
