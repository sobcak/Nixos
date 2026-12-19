# Global Development Workflow (Claude Code)

## Core Workflow
1. Before exploring or changing code, silently read `.ai/DECISIONS.md` in the active project (if present) and `/home/oliver/Nixos/dotfiles/ai/general-behaviors.md`.
2. Keep changes minimal and production-ready: complete, typed where applicable, error-aware, no placeholders/TODOs unless requested. Prefer pure functions, composition, small modules, explicit data flow; reuse existing patterns and avoid expanding scope.
3. Zero-fluff output: prioritize code, diffs, and concise results over tutorials or restating the request.
4. The user is the sole git author. Never add AI co-author trailers (`Co-authored-by: ...`) or PR footers, and do not commit unless explicitly requested.
5. Prefer `jj` for daily VCS flows; keep `git` and `gh` for backend/auth compatibility.
6. Work inside a single project root, never `$HOME`.
7. Verify UI behavior in a real browser for frontend changes (`browser-verify` skill); unit tests alone are not enough for render/layout claims.
8. Never run NixOS rebuilds (`nixos-rebuild`, `nix-switch`, `nix build` of system/HM generations) autonomously — leave rebuilding to the user.

## Memory & Skill Locations
- Global Claude skills: `/home/oliver/Nixos/dotfiles/claude/skills/<skill-name>/SKILL.md` (symlinked at `~/.claude/skills/`)
- Project-only Claude skills: `<project-root>/.claude/skills/<skill-name>/SKILL.md`
- Project-specific decisions (shared with Antigravity): `<project-root>/.ai/DECISIONS.md`
- Cross-project behaviors (shared with Antigravity): `/home/oliver/Nixos/dotfiles/ai/general-behaviors.md`

## Skill Triggers
- `Extract Skill: <string>` -> create/update a global skill in `/home/oliver/Nixos/dotfiles/claude/skills/` (use the `generate-skill` skill).
- `Project Skill` -> create/update a project-only skill in `<project-root>/.claude/skills/` (use the `generate-project-skill` skill).
