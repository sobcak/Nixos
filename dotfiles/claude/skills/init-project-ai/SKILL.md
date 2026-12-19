---
name: init-project-ai
description: >-
  Initialize or refresh shared AI project memory (`.ai/DECISIONS.md`,
  `CLAUDE.md`, `GEMINI.md`, and `.claude/{rules,skills}`). Use when starting
  work in a project that lacks `.ai/DECISIONS.md` or when the user asks to set
  up AI/Claude memory files for a project.
---

# Initialize Project AI Directory

Sets up `<project-root>/.ai/DECISIONS.md`, `<project-root>/.claude/`, and lightweight `CLAUDE.md` + `GEMINI.md` pointers so both Claude Code and Antigravity share the same project memory.

## Directory Structure Created

```text
<project-root>/
├── CLAUDE.md
├── GEMINI.md
├── .ai/
│   └── DECISIONS.md
└── .claude/
    ├── rules/
    └── skills/
```

## Workflow

1. Ensure `<project-root>/.ai/DECISIONS.md` exists (migrate from legacy `.cursor/decisions/DECISIONS.md` if present).
2. Ensure `<project-root>/.claude/rules/` and `<project-root>/.claude/skills/` exist.
3. Ensure `<project-root>/CLAUDE.md` exists and instructs reading `.ai/DECISIONS.md` and `/home/oliver/Nixos/dotfiles/ai/general-behaviors.md`.
4. Ensure `<project-root>/GEMINI.md` exists with the same two-line pointer so Antigravity stays in sync.
5. Populate `<project-root>/.ai/DECISIONS.md` with actual stack, entrypoints, and run/build/verify commands.
