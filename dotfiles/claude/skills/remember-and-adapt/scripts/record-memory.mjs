#!/usr/bin/env node
// Append a project decision or general behaviour to the shared AI memory files.

import fs from "node:fs";
import path from "node:path";

const GENERAL_FILE = "/home/oliver/Nixos/dotfiles/ai/general-behaviors.md";

function ensureProjectAi(projectRoot) {
  const aiDir = path.join(projectRoot, ".ai");
  const claudeRulesDir = path.join(projectRoot, ".claude", "rules");
  const claudeSkillsDir = path.join(projectRoot, ".claude", "skills");
  fs.mkdirSync(aiDir, { recursive: true });
  fs.mkdirSync(claudeRulesDir, { recursive: true });
  fs.mkdirSync(claudeSkillsDir, { recursive: true });

  const decisionsFile = path.join(aiDir, "DECISIONS.md");
  if (!fs.existsSync(decisionsFile)) {
    fs.writeFileSync(
      decisionsFile,
      `# Project Decisions: ${path.basename(projectRoot)}\n\n` +
        `> Auto-maintained. Project-specific decisions live here; general behaviours live in \`${GENERAL_FILE}\`.\n\n` +
        `## Stack & Environment\n` +
        `- **Project Root**: \`${projectRoot}\`\n\n` +
        `## Commands (Build / Run / Verify)\n\n` +
        `## Architecture & Conventions\n\n` +
        `## Decision Log\n`,
      "utf8"
    );
  }

  const pointerText =
    `Read \`.ai/DECISIONS.md\` before exploring or changing code.\n` +
    `Follow \`${GENERAL_FILE}\` for cross-project habits.\n`;

  for (const pointerName of ["CLAUDE.md", "GEMINI.md"]) {
    const pointerFile = path.join(projectRoot, pointerName);
    if (!fs.existsSync(pointerFile)) {
      fs.writeFileSync(pointerFile, pointerText, "utf8");
    }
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
    : "# General AI Agent Behaviours\n\n## Learned General Behaviours Log\n";
  fs.writeFileSync(GENERAL_FILE, existing.trimEnd() + "\n" + line, "utf8");
  console.log(`Updated ${GENERAL_FILE}`);
}

if (projectPath) {
  const decisionsFile = ensureProjectAi(projectPath);
  const existing = fs.readFileSync(decisionsFile, "utf8");
  fs.writeFileSync(decisionsFile, existing.trimEnd() + "\n" + line, "utf8");
  console.log(`Updated ${decisionsFile}`);
}
