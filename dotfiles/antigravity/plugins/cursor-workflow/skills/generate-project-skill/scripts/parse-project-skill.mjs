#!/usr/bin/env node
// Scaffold a project-only Antigravity skill in <project-root>/.agents/skills/<name>/SKILL.md.

import fs from "node:fs";
import path from "node:path";

const STOP_WORDS = new Set(["the", "a", "an", "to", "for", "and", "in", "with", "this", "project", "only"]);

function slugify(text) {
  const parts = text
    .toLowerCase()
    .replace(/[^a-z0-9]+/g, "-")
    .replace(/^-+|-+$/g, "")
    .split("-")
    .filter((p) => p && !STOP_WORDS.has(p));
  return parts.slice(0, 4).join("-").slice(0, 64) || "project-workflow";
}

function titleCase(slug) {
  return slug
    .split("-")
    .map((w) => w.charAt(0).toUpperCase() + w.slice(1))
    .join(" ");
}

function parseInput(raw, projectName) {
  let text = raw.trim();
  let name = null;
  let trigger = null;

  const namedMatch = text.match(/^(?:name\s*[:=]\s*)([a-zA-Z0-9_-]+)[\s|;,:-]+([\s\S]*)$/);
  const colonMatch = text.match(/^([a-z0-9][a-z0-9_-]{1,40})\s*:\s+([\s\S]+)$/);

  if (namedMatch) {
    name = slugify(namedMatch[1]);
    text = namedMatch[2].trim();
  } else if (colonMatch) {
    name = slugify(colonMatch[1]);
    text = colonMatch[2].trim();
  }

  const whenMatch = text.match(/(?:trigger|when)\s*:\s*([^|;\n]+)/i);
  if (whenMatch) {
    trigger = whenMatch[1].trim();
  }

  let steps = text
    .split(/\s*(?:->|\||;|\n)\s*/)
    .map((s) => s.replace(/^[-*\s]+/, "").trim())
    .filter((s) => s && !/^(?:trigger|when)\s*:/i.test(s));

  if (steps.length === 0) steps = [text];
  if (!name) name = slugify(steps[0]);

  const title = titleCase(name);
  const summary = steps[0].replace(/\.$/, "");
  const whenClause = trigger || `working in ${projectName} and performing ${name.replace(/-/g, " ")}`;
  const description = `${summary} in ${projectName}. Use when ${whenClause}.`.slice(0, 1024);

  return { name, title, description, steps };
}

const projectArg = process.argv[2];
const raw = process.argv.slice(3).join(" ").trim();
if (!projectArg || !raw) {
  console.error("Usage: parse-project-skill.mjs <project-root> '<skill string specification>'");
  process.exit(1);
}

const projectRoot = path.resolve(projectArg);
const projectName = path.basename(projectRoot);
const parsed = parseInput(raw, projectName);

const skillDir = path.join(projectRoot, ".agents", "skills", parsed.name);
fs.mkdirSync(skillDir, { recursive: true });
const skillFile = path.join(skillDir, "SKILL.md");

const stepsMd = parsed.steps.map((s, i) => `${i + 1}. ${s}`).join("\n");
const content = `---
name: ${parsed.name}
description: >-
  ${parsed.description}
---

# ${parsed.title} (${projectName})

## Project Scope
- **Project Root**: \`${projectRoot}\`
- **Scope**: Project-only (\`.agents/skills/${parsed.name}/SKILL.md\`)

## Workflow

${stepsMd}
`;

fs.writeFileSync(skillFile, content, "utf8");

const decisionsDir = path.join(projectRoot, ".cursor", "decisions");
fs.mkdirSync(decisionsDir, { recursive: true });
const decisionsFile = path.join(decisionsDir, "DECISIONS.md");
const today = new Date().toISOString().slice(0, 10);
const entry = `- \`${today}\`: Created project skill \`${parsed.name}\` (\`.agents/skills/${parsed.name}/SKILL.md\`) — ${parsed.description}\n`;

if (fs.existsSync(decisionsFile)) {
  const existing = fs.readFileSync(decisionsFile, "utf8");
  if (!existing.includes(`\`${parsed.name}\``)) {
    fs.writeFileSync(decisionsFile, existing.trimEnd() + "\n" + entry, "utf8");
  }
} else {
  fs.writeFileSync(
    decisionsFile,
    `# Project Decisions: ${projectName}\n\n## Decision Log\n${entry}`,
    "utf8"
  );
}

console.log(skillFile);
