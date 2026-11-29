---
name: generate-skill
description: >-
  Generate or update a reusable global Antigravity skill by parsing an input
  string specification. Use when the user asks to generate a skill from a
  string, passes a prompt to generate-skill, or says "generate skill: ...".
  Saves the skill to
  `/home/oliver/Nixos/dotfiles/antigravity/plugins/cursor-workflow/skills/<skill-name>/SKILL.md`.
---

# Generate Skill From Parsed String

Creates or updates a global Antigravity skill in `/home/oliver/Nixos/dotfiles/antigravity/plugins/cursor-workflow/skills/<skill-name>/SKILL.md` by parsing a single input string.

## String Parsing Rules

1. **Skill Name (`name`)**:
   - If the string starts with `name:<slug>`, `<slug>: ...`, or `[<slug>]`, extract `<slug>` (lowercase letters, numbers, hyphens, max 64 chars).
   - Otherwise, infer a concise 2-4 word kebab-case action name.
2. **Trigger / Description (`description`)**:
   - If the string contains `when: ...` or `trigger: ...`, use that for the WHEN clause.
   - Otherwise, synthesize a third-person description containing both WHAT the skill does and WHEN to apply it.
3. **Verbatim Segments**:
   - Any text inside `verbatim: ...` or triple backticks in the user's string MUST be preserved character-for-character in `SKILL.md`.
4. **Workflow Steps & Commands**:
   - Split `;`, `->`, `|`, or numbered/bulleted clauses into ordered actionable steps.
   - Extract any shell commands or file paths into code blocks.

## Execution Steps

1. **Fast scaffold via parser script**:
   ```bash
   node /home/oliver/Nixos/dotfiles/antigravity/plugins/cursor-workflow/skills/generate-skill/scripts/parse-skill.mjs "<raw-string>"
   ```
2. **Refine `SKILL.md`**:
   Ensure the generated file follows this compact template:
   ```markdown
   ---
   name: <skill-name>
   description: <Third-person WHAT it does. Use when <trigger scenarios>.>
   ---

   # <Title>

   ## Workflow
   1. <Step 1 parsed from string>
   2. <Step 2 parsed from string>

   ## Constraints & Conventions
   - <Key constraints parsed from string + relevant rules from general-behaviors.md>
   ```
3. **Log adaptation**:
   Append a one-line note under `## 5. Learned General Behaviours Log` in `/home/oliver/Nixos/dotfiles/cursor/general-behaviors.md`.
