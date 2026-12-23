#!/usr/bin/env node
import { cpSync, lstatSync, mkdirSync, rmSync } from "node:fs";
import { homedir } from "node:os";
import { dirname, join, resolve } from "node:path";
import { fileURLToPath } from "node:url";

const pkgRoot = resolve(dirname(fileURLToPath(import.meta.url)), "..");
const src = join(pkgRoot, "skills", "b-rex");
const dest = process.env.BREX_SKILL_DIR || join(homedir(), ".agents", "skills", "b-rex");

try {
  const st = lstatSync(dest);
  if (st.isSymbolicLink()) {
    console.log(`Skipping: ${dest} is a symlink (dev checkout).`);
    process.exit(0);
  }
  rmSync(dest, { recursive: true, force: true });
} catch {}

mkdirSync(dirname(dest), { recursive: true });
cpSync(src, dest, { recursive: true });
console.log(`Installed b-rex skill to ${dest}`);
console.log("Open any Rex tab at your repo root and tell your agent: start b-rex");
