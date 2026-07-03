# Make Effects Skills

**Claude Code skills for the [Make Effects](https://makefx.app) (`makefx`) CLI** —
produce consistent images, video, and audio from the command line, and teach
agents to do it well.

Make Effects is an AI media workspace. The `makefx` CLI drives the hosted Space:
start generation jobs, refine and derive assets, track variants and lineage, and
download completed media. These skills encode
the *practices* that keep results consistent — building characters before
pictures, naming references, and changing one thing at a time.

## Skills

| Skill | Use it for |
|-|-|
| [`makefx-images`](skills/makefx-images/SKILL.md) | Characters, scenes, references, multi-reference composition, editing, consistency |
| [`makefx-video`](skills/makefx-video/SKILL.md) | Keyframes-first workflow, references, cinematography prompts, short clips |
| [`makefx-audio`](skills/makefx-audio/SKILL.md) | Speech, dialogue, music, and SFX production |
| [`makefx-space-access`](skills/makefx-space-access/SKILL.md) | Inspect private Space links, recover from `/login` redirects, and use CLI/session-state auth correctly |

## One Idea Behind All Three

Treat the model like a crew you brief in writing, not a slot machine:

1. **Lock identity once in a reference asset** — a character sheet for images,
   keyframes for video, a fixed voice for audio. Reuse it everywhere.
2. **Name every reference explicitly** — tell the model what each input is *for*.
3. **Change one variable per turn** — and verify before the next step.
4. **Use visible primitives only** — generate, refine, derive, batch, upload,
   active variant, ratings, refs, and lineage. Do not invent style, rotation,
   production, or composition workflows that the CLI does not expose.

## Prerequisites

```bash
npm install -g makefx
makefx login
makefx init --space YOUR_SPACE_ID   # or: makefx spaces create "My Space" --init
```

## Use In Codex

Install one or more skill folders from this GitHub repo. With Codex's
`skill-installer` helper, ask:

```text
Install Codex skills from repo krasnoperov/makefx-skills:
skills/makefx-images
skills/makefx-video
skills/makefx-audio
skills/makefx-space-access
```

Or install directly:

```bash
python3 ~/.codex/skills/.system/skill-installer/scripts/install-skill-from-github.py \
  --repo krasnoperov/makefx-skills \
  --path skills/makefx-images skills/makefx-video skills/makefx-audio skills/makefx-space-access
```

For only authenticated Space inspection, install just:

```bash
python3 ~/.codex/skills/.system/skill-installer/scripts/install-skill-from-github.py \
  --repo krasnoperov/makefx-skills \
  --path skills/makefx-space-access
```

Restart Codex after installing so the new skill metadata is loaded. Once
installed, dropping a `makefx.app/spaces/...` link should trigger
`makefx-space-access` and make the agent use the CLI first.

## Use In Claude Code

These are Claude Code skills. Install the plugin, then invoke a skill by name in
your conversation (for example, "use makefx-images to build a consistent
character").

```bash
/plugin install makefx-skills
```

## Further Reading

The practices here are distilled from the Make Effects documentation:

- Media playbooks (`docs/playbooks/`) — the prose behind each skill.
- Model & parameter selection reference (`docs/model-and-parameter-selection.md`).
- CLI media production cookbook (`docs/cli-media-production-cookbook.md`).

Primary external references are cited in each `SKILL.md`.

## License

MIT — see [LICENSE](LICENSE).
