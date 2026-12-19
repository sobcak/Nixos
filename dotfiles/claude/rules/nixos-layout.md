---
paths:
  - "**/Nixos/**"
  - "**/*.nix"
  - "**/dotfiles/**"
  - "**/.ai/DECISIONS.md"
  - "**/general-behaviors.md"
---

# Local NixOS & Dotfiles Architecture

- **Anchor:** NixOS flake and dotfiles live under `/home/oliver/Nixos` (hosts: `olinux`, `olinux-desktop`).
- **Separation:**
  - Global Claude Code config: `/home/oliver/Nixos/dotfiles/claude/` (symlinked into `~/.claude/` via `home.activation`).
  - Global Antigravity plugin: `/home/oliver/Nixos/dotfiles/antigravity/plugins/cursor-workflow/` (symlinked at `~/.gemini/config/plugins/cursor-workflow`).
  - Shared cross-project behaviors: `/home/oliver/Nixos/dotfiles/ai/general-behaviors.md`.
  - Project memory: `<workspace>/.ai/DECISIONS.md` (with `CLAUDE.md` and `GEMINI.md` pointers).
- **Writable links (`EROFS` prevention):** Never manage runtime-writable agent directories (`~/.claude/{CLAUDE.md,rules,skills,agents,hooks,settings.json}`, `~/.gemini/config/plugins/`) as read-only `/nix/store` links; wire them in `home.activation`.
- **Cross-device Git tracking:** Keep all NixOS, Home Manager, and dotfile configs git-tracked under `~/Nixos` (wired via `home.nix`/`modules/`/`hosts/`), never as untracked `~/.config` edits, so changes sync across devices.
- **Rebuilds:** Never run `nixos-rebuild`, `nix-switch`, or system/HM `nix build` autonomously — leave rebuilding to the user.
- **Scope:** Prefer smallest correct change; document structural choices in `.ai/DECISIONS.md`.
