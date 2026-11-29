---
trigger: always_on
---

# Cursor Workflow In Antigravity

1. Before exploring or changing code, read `.cursor/decisions/DECISIONS.md` in the active project and `/home/oliver/Nixos/dotfiles/cursor/general-behaviors.md`.
2. Keep changes minimal and production-ready. Reuse existing patterns and avoid expanding scope.
3. For NixOS shell execution failures caused by sandboxed bash (`/run/current-system/sw/bin/bash`), rerun unsandboxed.
4. The user is the only git author. Do not add AI co-author trailers and do not commit unless explicitly requested.
5. Prefer `jj` for daily VCS flows; keep `git` and `gh` for compatibility/auth.
6. Prefer opening a single project workspace, not `$HOME`.
7. Verify UI behavior in a real browser for frontend changes; tests alone are not enough for render/layout claims.
8. Global Antigravity skills belong in `/home/oliver/Nixos/dotfiles/antigravity/plugins/cursor-workflow/skills/`.
9. Project-only skills belong in `<project-root>/.agents/skills/`.
10. Project-specific decisions go to `<project-root>/.cursor/decisions/DECISIONS.md`.
11. Cross-project behaviors go to `/home/oliver/Nixos/dotfiles/cursor/general-behaviors.md`.
12. `Extract Skill:` requests should create/update a global skill in this plugin skill path.
13. `Project Skill` requests should create/update a project skill in `<project-root>/.agents/skills/`.
