# Make Effects Skills

**Claude Code skills for the [Make Effects](https://makefx.app) (`makefx`) CLI** —
produce consistent images, video, and audio from the command line, and teach
agents to do it well.

Make Effects is an AI media production workspace. The `makefx` CLI drives the
hosted production graph: start generation jobs, refine and derive assets, track
variants and lineage, and export production handoff data. These skills encode
the *practices* that keep results consistent — building characters before
pictures, naming references, and changing one thing at a time.

## Skills

| Skill | Use it for |
|-|-|
| [`makefx-images`](skills/makefx-images/SKILL.md) | Characters, style references, scenes, multi-reference composition, editing, consistency |
| [`makefx-video`](skills/makefx-video/SKILL.md) | Keyframes-first workflow, references, cinematography prompts, production handoff |
| [`makefx-audio`](skills/makefx-audio/SKILL.md) | Speech, dialogue, music, and SFX production |
| [`makefx-space-access`](skills/makefx-space-access/SKILL.md) | Inspect private Space links, recover from `/login` redirects, and use CLI/session-state auth correctly |

## One Idea Behind All Three

Treat the model like a crew you brief in writing, not a slot machine:

1. **Lock identity once in a reference asset** — a character sheet for images,
   keyframes for video, a fixed voice for audio. Reuse it everywhere.
2. **Name every reference explicitly** — tell the model what each input is *for*.
3. **Change one variable per turn** — and verify before the next step.

## Prerequisites

```bash
npm install -g makefx
makefx login
makefx init --space YOUR_SPACE_ID   # or: makefx spaces create "My Space" --init
```

## Use In Codex

Install the skill you need from this GitHub repo path. For Space links and auth
redirects, install:

```text
repo: krasnoperov/makefx-skills
path: skills/makefx-space-access
```

In Codex sessions with the `skill-installer` helper available, ask Codex to
install that repo/path, then restart Codex so the new skill metadata is loaded.
Once installed, dropping a `makefx.app/spaces/...` link should trigger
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

- Media production playbooks (`docs/playbooks/`) — the prose behind each skill.
- Model & parameter selection reference (`docs/model-and-parameter-selection.md`).
- CLI media production cookbook (`docs/cli-media-production-cookbook.md`).

Primary external references are cited in each `SKILL.md`.

## License

MIT — see [LICENSE](LICENSE).
