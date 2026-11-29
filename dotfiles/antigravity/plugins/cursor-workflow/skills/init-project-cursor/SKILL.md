---
name: init-project-cursor
description: >-
  Initialize or refresh the `.cursor/` directory in the current project with
  `decisions/DECISIONS.md`, `rules/project-decisions.mdc`, and `skills/`. Use
  when starting work in a project that lacks `.cursor/decisions/DECISIONS.md` or
  when the user asks to set up Cursor memory files for a project.
---

# Initialize Project Cursor Directory

Sets up `<project-root>/.cursor/` so project-specific decisions are tracked, and creates a small `GEMINI.md` pointer so Antigravity picks the memory up.

## Directory Structure Created

```text
<project-root>/.cursor/
├── decisions/
│   └── DECISIONS.md
├── rules/
│   └── project-decisions.mdc
└── skills/
```

## Workflow

1. Ensure `<project-root>/.cursor/decisions/DECISIONS.md` exists.
2. Ensure `<project-root>/.cursor/rules/project-decisions.mdc` exists and instructs reading decisions + `/home/oliver/Nixos/dotfiles/cursor/general-behaviors.md`.
3. Ensure `<project-root>/.cursor/skills/` exists.
4. Ensure `<project-root>/GEMINI.md` exists with two lines:
   - Read `.cursor/decisions/DECISIONS.md` before exploring.
   - Follow `/home/oliver/Nixos/dotfiles/cursor/general-behaviors.md` for cross-project habits.
5. Populate `<project-root>/.cursor/decisions/DECISIONS.md` with actual stack, entrypoints, and run/build/verify commands.
