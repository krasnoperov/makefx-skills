---
name: makefx-video
description: Generate and regenerate video clips with the Make Effects (makefx) CLI, keeping characters and scenes consistent across shots. Use when animating keyframes into video, directing camera movement with cinematography prompts, or turning image references into short clips.
---

# Make Effects: Video Production

Use the current noun-verb CLI contract. Build controlled image keyframes first
when identity or composition must remain stable, then animate them.

Before running a cached command, check `makefx --version` and the
[machine-readable CLI contract](https://makefx.app/.well-known/makefx-cli-contract.json).
Upgrade with the matching `packageManagerUpgradeCommands` entry when the
installed version is too old.

## Core Primitives

```bash
makefx video generate "<prompt>" --name "<name>" --type animation -o <file>
makefx video generate "<prompt>" --first-frame <variant-ref> --name "<name>" --type animation -o <file>
makefx video regenerate <variant-ref> "<changes>" --wait
makefx variants show <variant-ref> --wait 300 --json
makefx assets download <variant-ref> -o <file>
```

Use `--first-frame` and optional `--last-frame` for a bounded shot, or typed
`--image-refs`, `--video-refs`, and `--audio-refs` for compatible reference
models. Read live model capabilities with `makefx models list --media video
--available` and `makefx models show <model>`.

## Prerequisites

```bash
npm install -g makefx
makefx --version
makefx login
makefx init --space YOUR_SPACE_ID
```

## Keyframes First, Then Animate

Text-to-video from a cold prompt is the least controllable path. Generate the
keyframe as an image, then use its exact Variant reference. Reference images are
the main control for consistent characters, objects, and styles across shots.[^gcloud]

```bash
makefx video generate \
  "Slow dolly-in, subtle crowd movement, keep the hero centered" \
  --first-frame KEYFRAME_VARIANT_REF \
  --name "Episode 01 Shot 001" --type animation \
  --duration 8 --resolution 1080p --tier fast \
  -o video/episode-01/shot-001.mp4
```

Keep every shot anchored to keyframes that share the same approved character
and style references.

## Direct The Shot

Use **Cinematography + Subject + Action + Context + Style** in real film
vocabulary.[^deepmind][^gcloud]

- Camera movement: dolly, tracking, crane, steadicam, POV, slow pan.
- Composition: wide, medium, close-up, low angle, two-shot.
- Lens/focus: shallow depth of field, wide-angle, macro, deep focus.
- Lighting/grade: golden hour, rim light, harsh fluorescent, muted teal.

Match the number of action beats to the duration. Describe dialogue, ambience,
and effects explicitly when the chosen model supports generated audio.

## Revise One Thing At A Time

```bash
makefx video regenerate SHOT_VARIANT_REF \
  "Smooth the dolly movement. Keep framing, character motion, lighting, and audio unchanged." \
  --wait
makefx assets download RESULT_VARIANT_REF -o video/episode-01/shot-001b.mp4
```

Regeneration creates a sibling Variant and activates it on success unless
`--no-activate` is supplied. Retry a failed unchanged attempt with
`makefx variants retry <variant-ref>`.

See `examples/keyframe-to-shot.sh` for a complete pipeline.

## Sources

[^deepmind]: Google DeepMind. "How to create effective prompts with Veo 3." https://deepmind.google/models/veo/prompt-guide/
[^gcloud]: Google Cloud (2025). "Ultimate prompting guide for Veo 3.1." https://cloud.google.com/blog/products/ai-machine-learning/ultimate-prompting-guide-for-veo-3-1
