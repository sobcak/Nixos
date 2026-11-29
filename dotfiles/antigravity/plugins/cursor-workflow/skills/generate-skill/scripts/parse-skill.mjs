#!/usr/bin/env node
// Parse a shorthand or natural-language string and scaffold a global Antigravity skill.

import fs from "node:fs";
import path from "node:path";

const SKILLS_ROOT = "/home/oliver/Nixos/dotfiles/antigravity/plugins/cursor-workflow/skills";
const BEHAVIORS_FILE = "/home/oliver/Nixos/dotfiles/cursor/general-behaviors.md";
const STOP_WORDS = new Set(["the", "a", "an", "to", "for", "and", "in", "with", "from", "on"]);

function slugify(text) {
  const parts = text
    .toLowerCase()
    .replace(/[^a-z0-9]+/g, "-")
    .replace(/^-+|-+$/g, "")
    .split("-")
    .filter((p) => p && !STOP_WORDS.has(p));
  return parts.slice(0, 4).join("-").slice(0, 64) || "custom-skill";
}

function titleCase(slug) {
  return slug
    .split("-")
    .map((w) => w.charAt(0).toUpperCase() + w.slice(1))
    .join(" ");
}

function parseInput(raw) {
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
  const whenClause = trigger || `the user asks for ${name.replace(/-/g, " ")} or related workflows`;
  const description = `${summary}. Use when ${whenClause}.`.slice(0, 1024);

  return { name, title, description, steps };
}

const raw = process.argv.slice(2).join(" ").trim();
if (!raw) {
  console.error("Usage: parse-skill.mjs '<skill string specification>'");
  process.exit(1);
}

const parsed = parseInput(raw);
const skillDir = path.join(SKILLS_ROOT, parsed.name);
fs.mkdirSync(skillDir, { recursive: true });
const skillFile = path.join(skillDir, "SKILL.md");

const stepsMd = parsed.steps.map((s, i) => `${i + 1}. ${s}`).join("\n");
const content = `---
name: ${parsed.name}
description: >-
  ${parsed.description}
---

# ${parsed.title}

## Workflow

${stepsMd}
`;

fs.writeFileSync(skillFile, content, "utf8");

if (fs.existsSync(BEHAVIORS_FILE)) {
  const today = new Date().toISOString().slice(0, 10);
  const existing = fs.readFileSync(BEHAVIORS_FILE, "utf8");
  const marker = `\`${parsed.name}\``;
  if (!existing.includes(marker)) {
    const logLine = `- \`${today}\`: Generated Antigravity global skill \`${parsed.name}\` (${parsed.description})\n`;
    fs.writeFileSync(BEHAVIORS_FILE, existing.trimEnd() + "\n" + logLine, "utf8");
  }
}

console.log(skillFile);
