---
name: generate-project-skill
description: >-
  Generate or update a Claude Code skill scoped only to the current project
  (`<project-root>/.claude/skills/<skill-name>/SKILL.md`). Use when the user
  asks to generate a skill only for this project, says "Project Skill", or wants
  a repo-specific workflow captured as a project skill.
---

# Generate Skill Only For This Project

Creates or updates a project-only skill strictly inside `<project-root>/.claude/skills/<skill-name>/SKILL.md`.
Never write project-only skills to the global `~/.claude/skills/` directory.

## Workflow

1. **Determine `<project-root>`**:
   - Use the active repository root (where `.git` or `.ai/DECISIONS.md` lives, or the workspace folder).
2. **Gather project context cheaply**:
   - Read `<project-root>/.ai/DECISIONS.md` if it exists (create it if missing).
   - Check key files only as needed to ground exact paths and commands.
3. **Parse request and write project skill**:
   - Scaffold with:
     ```bash
     node /home/oliver/Nixos/dotfiles/claude/skills/generate-project-skill/scripts/parse-project-skill.mjs "<project-root>" "<skill-string-or-intent>"
     ```
   - Or write `<project-root>/.claude/skills/<skill-name>/SKILL.md` directly.
4. **Record in project decisions**:
   - Ensure `<project-root>/.ai/DECISIONS.md` logs the new project skill and when to use it.
