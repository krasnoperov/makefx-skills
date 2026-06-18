---
name: makefx-video
description: Generate and refine video clips with the Make Effects (makefx) CLI, keeping characters and style consistent across shots. Use when animating keyframes into video, producing shots for a timeline, directing camera movement with cinematography prompts, or exporting a production for a renderer. Best results come from building image keyframes first, then animating them.
allowed-tools: Bash
---

# Make Effects: Video Production

CLI: `makefx video <generate|refine|derive> [options]`. Video clips are short;
the biggest quality lever is upstream — build your keyframes as images first,
then animate them.

## Core Primitives

```bash
makefx video generate "<prompt>" --name "<name>" --type animation -o <file>
makefx video refine  --variant <id> "<prompt>" -o <file>
makefx video derive  --refs <id_or_file,...> --name "<name>" "<prompt>" -o <file>
```

`video derive --refs` accepts completed **image** variant IDs (your keyframes),
completed video variants, or local image files. `video` has no `batch`.

## When To Use

- Animate a locked keyframe into a clip.
- Keep one character recognisable across many shots.
- Direct a specific camera move.
- Produce shots with timeline metadata and export for a renderer.

## Prerequisites

```bash
npm install -g makefx
makefx login
makefx init --space YOUR_SPACE_ID
```

## Keyframes First, Then Animate

Text-to-video from a cold prompt is the least controllable path. Generate the
keyframe as an image (see the `makefx-images` skill), then animate it. Google's
Veo guidance is explicit that reference images are the way to "maintain
consistent characters, objects, and styles across multiple shots."[^gcloud] Pin
identity in the keyframe and Veo only has to solve the motion.

```bash
# 1. Build a locked keyframe with the image tools, then:
makefx video derive \
  --refs KEYFRAME_VARIANT_ID \
  --name "Episode 01 Shot 001" --type animation \
  --production-id episode-01 --shot-id shot-001 \
  --scene-label "Market" --timeline-start-ms 0 --duration-ms 8000 \
  "Slow dolly-in, subtle crowd movement, keep the hero centered" \
  -o video/episode-01/shot-001.mp4
```

Keep every shot derived from keyframes that share one character sheet — that is
how a character stays consistent across a sequence.

## Direct The Shot

Use **Cinematography + Subject + Action + Context + Style**, ~100–200 words, in
real film vocabulary. If you omit the shot type and camera move, the model
defaults to the most common framing it saw in training.[^deepmind][^gcloud]

- **Camera movement:** dolly, tracking, crane, steadicam, POV, slow pan.
- **Composition:** wide, medium, close-up, low angle, two-shot.
- **Lens/focus:** shallow depth of field, wide-angle, macro, deep focus.
- **Lighting/grade:** golden hour, rim light, harsh fluorescent, muted teal.

Use **positive framing** ("a desolate plain with no roads," not "no roads") and
describe the audio you want to hear — Veo can score synchronized sound, but only
when you ask (see the `makefx-audio` skill).

## Clip Length And Models

Clips are short (4, 6, or 8 seconds). Note that a referenced clip, or anything
above the base resolution, is produced at the longer 8-second length — plan your
beats accordingly. Veo runs in three tiers (a default `generate` model plus
faster, cheaper `fast`/`lite` variants); tier and resolution are server-side
defaults today rather than CLI flags. Match the number of action beats to the
clip length you will actually get.

## Hand Off To A Renderer

Attach production metadata at generation time, then export the whole production
as renderer-ready scene arguments:

```bash
makefx productions export --production-id episode-01 -o handoff/episode-01.scenes.args
# structured form:
makefx productions export --production-id episode-01 --json -o handoff/episode-01.scenes.json
```

Export downloads media through your authenticated session and emits sorted
`--scene '<startMs>|<label>|<path>'` arguments. Keep variant IDs in your
shotlist as the source of truth, not local filenames.

See `examples/keyframe-to-shot.sh` for a complete working pipeline.

## Sources

[^deepmind]: Google DeepMind. "How to create effective prompts with Veo 3." https://deepmind.google/models/veo/prompt-guide/
[^gcloud]: Google Cloud (2025). "Ultimate prompting guide for Veo 3.1." https://cloud.google.com/blog/products/ai-machine-learning/ultimate-prompting-guide-for-veo-3-1
