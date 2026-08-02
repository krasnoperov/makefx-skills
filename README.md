# Make Effects Skills

Agent skills for the [Make Effects](https://makefx.app) (`makefx`) CLI: create
consistent media, inspect private Spaces, and preserve Asset, Variant, Recipe,
Reference, and Lineage records.

Commands follow the current noun-verb contract. The machine-readable version,
minimum supported release, upgrade command, current paths, and retired Space
message replacements are published at:

<https://makefx.app/.well-known/makefx-cli-contract.json>

## Skills

| Skill | Use it for |
|-|-|
| [`makefx-images`](skills/makefx-images/SKILL.md) | Image generation, multi-reference composition, sibling revisions, and consistency |
| [`makefx-video`](skills/makefx-video/SKILL.md) | Keyframes-first video generation, cinematography, and sibling revisions |
| [`makefx-audio`](skills/makefx-audio/SKILL.md) | Speech, dialogue, music, SFX, and voice consistency |
| [`makefx-space-access`](skills/makefx-space-access/SKILL.md) | Authenticated Space inspection and `/login` recovery |

## Shared Rules

1. Run `makefx --version` before relying on cached instructions.
2. Use exact completed Variant references as creative inputs.
3. Name every reference's role in the prompt.
4. Change one variable per regeneration and state what stays unchanged.
5. Inspect and activate the chosen Variant explicitly.

## Prerequisites

```bash
npm install -g makefx
makefx --version
makefx login
makefx init --space YOUR_SPACE_ID
```

## Use In Codex

Ask the `skill-installer` helper to install these paths from
`krasnoperov/makefx-skills`, or run:

```bash
python3 ~/.codex/skills/.system/skill-installer/scripts/install-skill-from-github.py \
  --repo krasnoperov/makefx-skills \
  --path skills/makefx-images skills/makefx-video skills/makefx-audio skills/makefx-space-access
```

Restart Codex after installation so skill metadata reloads.

## Validate Contract Drift

```bash
node scripts/check-cli-contract.mjs
```

The guard rejects removed generation aliases and requires every skill to link
to the authoritative CLI contract.

## Use In Claude Code

```bash
/plugin install makefx-skills
```

## Further Reading

- [CLI reference](https://makefx.app/docs/cli.md)
- [Image playbook](https://makefx.app/docs/image-playbook.md)
- [Video playbook](https://makefx.app/docs/video-playbook.md)
- [Audio playbook](https://makefx.app/docs/audio-playbook.md)

## License

MIT — see [LICENSE](LICENSE).
