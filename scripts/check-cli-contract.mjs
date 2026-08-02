#!/usr/bin/env node

import assert from 'node:assert/strict';
import { spawnSync } from 'node:child_process';
import { readFile, readdir } from 'node:fs/promises';
import { join } from 'node:path';

const skillsRoot = new URL('../skills/', import.meta.url);
const skillNames = (await readdir(skillsRoot, { withFileTypes: true }))
  .filter((entry) => entry.isDirectory())
  .map((entry) => entry.name)
  .sort();

const files = new Map();
files.set('README.md', await readFile(new URL('../README.md', import.meta.url), 'utf8'));
for (const skillName of skillNames) {
  const skillDir = new URL(`${skillName}/`, skillsRoot);
  files.set(
    join('skills', skillName, 'SKILL.md'),
    await readFile(new URL('SKILL.md', skillDir), 'utf8'),
  );
  const examplesDir = new URL('examples/', skillDir);
  try {
    for (const entry of await readdir(examplesDir, { withFileTypes: true })) {
      if (entry.isFile()) {
        files.set(
          join('skills', skillName, 'examples', entry.name),
          await readFile(new URL(entry.name, examplesDir), 'utf8'),
        );
      }
    }
  } catch (error) {
    if (error?.code !== 'ENOENT') throw error;
  }
}

const retiredCommands = [
  /\bmakefx (?:generate|derive|refine|batch)\b/u,
  /\bmakefx video (?:derive|refine)\b/u,
  /\bmakefx audio (?:speech|dialogue|music|sfx) batch\b/u,
  /\bmakefx assets set-active\b/u,
  /\bmakefx assets(?:\s+--|\s*$)/mu,
  /\bmakefx spaces --id\b/u,
  /\bmakefx listen\b/u,
];

for (const [path, content] of files) {
  for (const pattern of retiredCommands) {
    assert.doesNotMatch(content, pattern, `${path} advertises a retired CLI command`);
  }
}

const requiredBySkill = {
  'makefx-images': ['makefx image generate', 'makefx image regenerate', 'makefx variants activate'],
  'makefx-video': ['makefx video generate', 'makefx video regenerate'],
  'makefx-audio': ['makefx audio speech generate', 'makefx audio speech regenerate'],
  'makefx-space-access': ['makefx spaces show', 'makefx assets list'],
};

for (const [skillName, commands] of Object.entries(requiredBySkill)) {
  const path = join('skills', skillName, 'SKILL.md');
  const content = files.get(path);
  assert.ok(content?.includes('https://makefx.app/.well-known/makefx-cli-contract.json'), `${path} must link the CLI contract`);
  for (const command of commands) {
    assert.ok(content.includes(command), `${path} must document ${command}`);
  }
}

if (process.argv.includes('--check-executable')) {
  const commands = [...new Set(Object.values(requiredBySkill).flat())];
  const helpByNoun = new Map();
  for (const command of commands) {
    const noun = command.split(' ')[1];
    let help = helpByNoun.get(noun);
    if (!help) {
      const result = spawnSync('makefx', [noun, '--help'], { encoding: 'utf8' });
      assert.equal(result.status, 0, `${noun} help failed: ${result.stderr}`);
      help = result.stdout;
      helpByNoun.set(noun, help);
    }
    assert.match(help, new RegExp(`\\b${command.replaceAll(' ', '\\s+')}\\b`, 'u'), `${command} is absent from installed CLI help`);
  }
}

console.log(`MakeFX skill CLI contract passed (${files.size} files checked).`);
