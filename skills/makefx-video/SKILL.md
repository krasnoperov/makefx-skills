---
name: makefx-video
description: Generate and refine video clips with the Make Effects (makefx) CLI, keeping characters and scenes consistent across shots. Use when animating keyframes into video, directing camera movement with cinematography prompts, or turning image references into short clips. Best results come from building image keyframes first, then animating them.
allowed-tools: Bash
---

# Make Effects: Video Production

CLI: `makefx video <generate|refine|derive> [options]`. Video clips are short;
the biggest quality lever is upstream — build your keyframes as images first,
then animate them.

## Core Primitives

```bash
makefx video generate "<prompt>" --model <veo-3.1|omni-flash> --name "<name>" --type animation -o <file>
makefx video refine  --variant <id> --model <veo-3.1|omni-flash> "<prompt>" -o <file>
makefx video derive  --refs <id_or_file,...> --model <veo-3.1|omni-flash> --name "<name>" "<prompt>" -o <file>
makefx video generate --follow <variant_id> -o <file>
```

`video derive --refs` accepts completed **image** variant IDs (your keyframes),
completed video variants, or local image files. `video` has no `batch`.
Choose the provider model explicitly with `--model veo-3.1` or
`--model omni-flash`; do not leave model choice to an agent's hidden default.
Use `--first-frame <ref>` and optional `--last-frame <ref>` only with Veo.
Use `--duration <4|6|8>`, `--resolution <720p|1080p|4k>`, and
`--tier <generate|fast|lite>` only with Veo. Omni Flash accepts prompt,
references, and aspect ratio; it rejects Veo-only flags.

## When To Use

- Animate a locked keyframe into a clip.
- Keep one character recognisable across many shots.
- Direct a specific camera move.
- Produce short clips that can be compared, chosen, and continued.

## Prerequisites

```bash
npm install -g makefx
makefx login
makefx init --space YOUR_SPACE_ID
```

## Keyframes First, Then Animate

Text-to-video from a cold prompt is the least controllable path. Generate the
keyframe as an image (see the `makefx-images` skill), then animate it. Gemini
video guidance treats reference images as the mechanism for continuity across
characters, objects, and visual treatment.[^gcloud] Pin identity in the
keyframe so the video model only has to solve the motion.

```bash
# 1. Build a locked keyframe with the image tools, then:
makefx video derive \
  --refs KEYFRAME_VARIANT_ID \
  --model veo-3.1 \
  --name "Episode 01 Shot 001" --type animation \
  --duration 8 --resolution 1080p --tier fast \
  "Slow dolly-in, subtle crowd movement, keep the hero centered" \
  -o video/episode-01/shot-001.mp4
```

Keep every shot derived from keyframes that share one character sheet — that is
how a character stays consistent across a sequence.

## Direct The Shot

Use **Cinematography + Subject + Action + Context + Visual Treatment**,
~100–200 words, in real film vocabulary. If you omit the shot type and camera
move, the model defaults to the most common framing it saw in
training.[^deepmind][^gcloud]

- **Camera movement:** dolly, tracking, crane, steadicam, POV, slow pan.
- **Composition:** wide, medium, close-up, low angle, two-shot.
- **Lens/focus:** shallow depth of field, wide-angle, macro, deep focus.
- **Lighting/grade:** golden hour, rim light, harsh fluorescent, muted teal.

Use **positive framing** ("a desolate plain with no roads," not "no roads") and
describe the audio you want to hear — Veo can score synchronized sound, but only
when you ask (see the `makefx-audio` skill).

## Clip Length And Models

Veo clips are short (4, 6, or 8 seconds). Match the number of action beats to
the clip length you request. Resolution and tier are explicit Veo CLI choices,
so prefer fast/lower-resolution passes for exploration and higher resolution for
final clips. Choose Omni Flash when you want the simpler prompt/reference/aspect
path and do not need Veo-only duration, resolution, tier, first/last-frame, or
native-audio controls.

```bash
makefx video generate \
  "A soft command-line candy factory assembling cloud marshmallows and unicorns" \
  --model veo-3.1 \
  --name "CLI Candy Factory Promo" --type animation \
  --duration 6 --resolution 1080p --tier fast --aspect 16:9 \
  -o video/cli-candy-factory.mp4
```

If a long generation outlives the CLI wait, rerun the printed `--follow` command
to download the completed variant:

```bash
makefx video generate --follow VARIANT_ID -o video/result.mp4
```

See `examples/keyframe-to-shot.sh` for a complete working pipeline.

## Sources

[^deepmind]: Google DeepMind. "How to create effective prompts with Veo 3." https://deepmind.google/models/veo/prompt-guide/
[^gcloud]: Google Cloud (2025). "Ultimate prompting guide for Veo 3.1." https://cloud.google.com/blog/products/ai-machine-learning/ultimate-prompting-guide-for-veo-3-1
