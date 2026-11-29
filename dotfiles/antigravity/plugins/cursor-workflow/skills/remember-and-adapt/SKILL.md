---
name: remember-and-adapt
description: >-
  Record project-specific decisions in `<project>/.cursor/decisions/DECISIONS.md`
  and general cross-project behaviours in `/home/oliver/Nixos/dotfiles/cursor/general-behaviors.md`,
  and adapt skills to accelerate future work. Use proactively when a decision,
  correction, user preference, or repeatable workflow emerges, or when the user
  says "remember this", "write this down", or "remember and adapt".
---

# Remember & Adapt Workflow

## Routing Rules

- **Project-specific decision** -> `<project-root>/.cursor/decisions/DECISIONS.md`
- **General cross-project behavior** -> `/home/oliver/Nixos/dotfiles/cursor/general-behaviors.md`
- **Reusable global workflow** -> `/home/oliver/Nixos/dotfiles/antigravity/plugins/cursor-workflow/skills/<skill-name>/SKILL.md`
- **Reusable project-only workflow** -> `<project-root>/.agents/skills/<skill-name>/SKILL.md`

## Workflow

1. Ensure `<project-root>/.cursor/decisions/DECISIONS.md` and `<project-root>/.cursor/rules/project-decisions.mdc` exist.
2. Ensure `<project-root>/GEMINI.md` points to `.cursor/decisions/DECISIONS.md` and `/home/oliver/Nixos/dotfiles/cursor/general-behaviors.md`.
3. Write concise, high-signal notes with exact paths, commands, or rules.
4. Use helper script:
   ```bash
   node /home/oliver/Nixos/dotfiles/antigravity/plugins/cursor-workflow/skills/remember-and-adapt/scripts/record-memory.mjs --project "<project-root>" "<decision text>"
   node /home/oliver/Nixos/dotfiles/antigravity/plugins/cursor-workflow/skills/remember-and-adapt/scripts/record-memory.mjs --general "<behaviour text>"
   ```
5. If a skill missed a step, update its `SKILL.md` immediately.
