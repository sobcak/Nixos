---
name: init-project-ai
description: >-
  Initialize or refresh shared AI project memory (`.ai/DECISIONS.md`,
  `CLAUDE.md`, `GEMINI.md`, and `.claude/{rules,skills}`). Use when starting
  work in a project that lacks `.ai/DECISIONS.md` or when the user asks to set
  up AI memory files for a project.
---

# Initialize Project AI Directory

Sets up `<project-root>/.ai/DECISIONS.md` and lightweight `GEMINI.md` + `CLAUDE.md` pointers so Antigravity and Claude Code share the same project memory.

## Directory Structure Created

```text
<project-root>/
├── CLAUDE.md
├── GEMINI.md
├── .ai/
│   └── DECISIONS.md
└── .agents/
    └── skills/
```

## Workflow

1. Ensure `<project-root>/.ai/DECISIONS.md` exists (migrate from legacy `.cursor/decisions/DECISIONS.md` if present).
2. Ensure `<project-root>/GEMINI.md` and `<project-root>/CLAUDE.md` exist with pointers to `.ai/DECISIONS.md` and `/home/oliver/Nixos/dotfiles/ai/general-behaviors.md`.
3. Populate `<project-root>/.ai/DECISIONS.md` with actual stack, entrypoints, and run/build/verify commands.
