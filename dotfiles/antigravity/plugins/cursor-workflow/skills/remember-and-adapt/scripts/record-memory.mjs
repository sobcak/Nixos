#!/usr/bin/env node
// Append a project decision or general behaviour to the appropriate memory file.

import fs from "node:fs";
import path from "node:path";

const GENERAL_FILE = "/home/oliver/Nixos/dotfiles/cursor/general-behaviors.md";

function ensureProjectCursor(projectRoot) {
  const decisionsDir = path.join(projectRoot, ".cursor", "decisions");
  const rulesDir = path.join(projectRoot, ".cursor", "rules");
  const skillsDir = path.join(projectRoot, ".cursor", "skills");
  fs.mkdirSync(decisionsDir, { recursive: true });
  fs.mkdirSync(rulesDir, { recursive: true });
  fs.mkdirSync(skillsDir, { recursive: true });

  const decisionsFile = path.join(decisionsDir, "DECISIONS.md");
  if (!fs.existsSync(decisionsFile)) {
    fs.writeFileSync(
      decisionsFile,
      `# Project Decisions: ${path.basename(projectRoot)}\n\n` +
        `> Auto-maintained. Project-specific decisions live here; general behaviours live in \`/home/oliver/Nixos/dotfiles/cursor/general-behaviors.md\`.\n\n` +
        `## Stack & Environment\n` +
        `- **Project Root**: \`${projectRoot}\`\n\n` +
        `## Commands (Build / Run / Verify)\n\n` +
        `## Architecture & Conventions\n\n` +
        `## Decision Log\n`,
      "utf8"
    );
  }

  const ruleFile = path.join(rulesDir, "project-decisions.mdc");
  if (!fs.existsSync(ruleFile)) {
    fs.writeFileSync(
      ruleFile,
      `---\n` +
        `description: Project-specific decisions and adaptive memory for this repository\n` +
        `alwaysApply: true\n` +
        `---\n\n` +
        `# Project Decisions & Workflow Memory\n\n` +
        `1. Read \`.cursor/decisions/DECISIONS.md\` before searching the codebase.\n` +
        `2. Record new project-specific decisions in \`.cursor/decisions/DECISIONS.md\`.\n` +
        `3. Record new cross-project behaviors in \`/home/oliver/Nixos/dotfiles/cursor/general-behaviors.md\`.\n`,
      "utf8"
    );
  }

  const geminiFile = path.join(projectRoot, "GEMINI.md");
  if (!fs.existsSync(geminiFile)) {
    fs.writeFileSync(
      geminiFile,
      "Read `.cursor/decisions/DECISIONS.md` before exploring or changing code.\nFollow `/home/oliver/Nixos/dotfiles/cursor/general-behaviors.md` for cross-project habits.\n",
      "utf8"
    );
  }

  return decisionsFile;
}

const args = process.argv.slice(2);
let projectPath = null;
let isGeneral = false;
const noteParts = [];

for (let i = 0; i < args.length; i++) {
  if (args[i] === "--project" && args[i + 1]) {
    projectPath = path.resolve(args[++i]);
  } else if (args[i] === "--general") {
    isGeneral = true;
  } else {
    noteParts.push(args[i]);
  }
}

const text = noteParts.join(" ").trim();
if (!text || (!projectPath && !isGeneral)) {
  console.error("Usage: record-memory.mjs [--general] [--project <path>] '<note>'");
  process.exit(1);
}

const today = new Date().toISOString().slice(0, 10);
const line = `- \`${today}\`: ${text}\n`;

if (isGeneral) {
  const existing = fs.existsSync(GENERAL_FILE)
    ? fs.readFileSync(GENERAL_FILE, "utf8")
    : "# General Behaviours\n\n## 5. Learned General Behaviours Log\n";
  fs.writeFileSync(GENERAL_FILE, existing.trimEnd() + "\n" + line, "utf8");
  console.log(`Updated ${GENERAL_FILE}`);
}

if (projectPath) {
  const decisionsFile = ensureProjectCursor(projectPath);
  const existing = fs.readFileSync(decisionsFile, "utf8");
  fs.writeFileSync(decisionsFile, existing.trimEnd() + "\n" + line, "utf8");
  console.log(`Updated ${decisionsFile}`);
}
