---
name: makefx-images
description: Generate, refine, and combine images with the Make Effects (makefx) CLI while keeping characters and scenes consistent. Use when creating game art images, building reusable reference assets, composing multiple references into a scene, comparing candidates, or editing an existing image without redrawing it.
allowed-tools: Bash
---

# Make Effects: Image Production

CLI: `makefx <command> [args] [options]`. The hosted app is the source of truth;
local files are handoff artifacts. Every result is tracked as an asset variant
with prompt, provider metadata, and lineage.

## Core Primitives

Four operations compose into any image workflow:

```bash
makefx generate "<prompt>" --name "<name>" --type <type> -o <file>     # Text → Image
makefx refine  --variant <id> "<prompt>" -o <file>                     # Edit an existing variant
makefx derive  --refs <id_or_file,...> --name "<name>" "<prompt>" -o <file>  # Combine references → new image
makefx batch   "<prompt>" --name "<name>" --count <2-8> --mode <explore|set> --output-dir <dir>
makefx generate --follow <variant_id> -o <file>                         # Resume/download long jobs
```

`--refs` accepts website variant IDs or local image files (local files are
uploaded as visible reference assets first). `--type` is one of `character`,
`scene`, `item`, `animation` (default `character`). `--aspect <ratio>` is
optional. `--model <pro|flash>` and `--size <1K|2K|4K>` select image quality and
output size when supported by the chosen model.

## When To Use

- Generate images from text.
- Build a character you can reuse across many images (consistency).
- Compose a character + prop + background into one scene.
- Explore several candidates, then rate/star/set the active variant.
- Edit a finished image without losing everything else.

## Prerequisites

```bash
npm install -g makefx
makefx login
makefx init --space YOUR_SPACE_ID   # or: makefx spaces create "My Space" --init
```

## The One Rule: Consistency Is An Input Problem

You get a consistent character by building a reference and reusing it — not by
re-rolling the same prompt. Google DeepMind's own guidance: "Upload clear
reference images, and assign a distinct name to each character or object in your
prompt so the model can follow along."[^deepmind]

### Build A Character Before A Picture

1. Generate one strong seed image of the character.
2. Refine or derive a small character sheet manually: front, three-quarter, side,
   back, expressions, props. Each result is just another variant with lineage.
3. Reuse the best completed variant IDs as `--refs` inputs in later scenes.

Practical limits: clean references ≥1024px, three to six angles, and roughly six
references max for faces before identity drifts.[^laozhang] Do not hunt for a
"seed" — deterministic seeds are not exposed; reuse references instead.[^rundiffusion]

### Name Every Reference's Role

When composing, tell the model what each input is *for*: "Use the first
reference for the character, the second for the background." Make Effects sends
references in order, so structured prompts work:

```bash
makefx derive \
  --refs CHARACTER_VARIANT_ID,BACKGROUND_VARIANT_ID \
  --name "Hero In Market" --type scene \
  "Place the character from the first reference into the market from the second. \
   Keep the character's design, proportions, and colors exact. Cinematic 16:9." \
  --aspect 16:9 -o keyframes/hero-market.png
```

Up to 14 references are accepted by the Pro model. Flash is faster, but supports
only one reference, so use it for quick single-reference iterations.

### Change One Variable Per Turn

To edit, say what changes *and* what stays. Everything unmentioned carries
forward — silence is a consistency tool.[^picard]

```bash
makefx refine --variant BACKGROUND_VARIANT_ID \
  "Add hanging shop signs and more foreground depth. Keep the same camera angle, \
   lighting, and color palette." \
  -o images/market-v2.png
```

## Prompt Skeleton For Scenes

Write **Subject + Action + Location + Composition + Style** as concrete
description, not keywords.[^deepmind][^gcloud] Three rules:

- **Positive framing** — "empty street," not "no cars."
- **Real camera vocabulary** — "low angle," "85mm lens," "shallow depth of field,"
  "golden hour backlighting."
- **Precise materials** — "navy blue tweed," not "jacket."

For on-image text, quote the exact words and name the typeface.

## Model Selection

Image generation defaults to the **Pro** model (`gemini-3-pro-image-preview`):
higher quality, up to 14 references, the right choice for composition and final
assets. A faster **Flash** model (`gemini-2.5-flash-image`) exists for quick
single-reference iteration but accepts only one reference.

Use CLI controls directly:

```bash
makefx generate "A soft console-themed asset factory" \
  --name "Factory Style" --type scene --model pro --size 1K --aspect 16:9 \
  -o images/factory-style.png
```

## Batch For Options

When the next step needs candidates to choose between:

```bash
makefx batch "Four explorations for a rainy alley establishing shot" \
  --name "Rainy Alley" --type scene --count 4 --mode set \
  --output-dir keyframes/rainy-alley
```

`--mode explore` makes many variants of one asset; `--mode set` makes many
assets.

## Inspect, Choose, And Download

```bash
makefx assets                              # list assets
makefx assets show ASSET_ID --json         # variants + lineage
makefx assets download VARIANT_ID -o references/source.png
makefx variants star VARIANT_ID
makefx variants rate VARIANT_ID approved
makefx assets set-active ASSET_ID VARIANT_ID
```

If a long generation outlives the CLI wait, rerun the printed `--follow` command
to download the completed variant:

```bash
makefx generate --follow VARIANT_ID -o images/result.png
```

See `examples/consistent-character.sh` for a complete working pipeline.

## Sources

[^deepmind]: Google DeepMind. "How to create effective image prompts with Nano Banana." https://deepmind.google/models/gemini-image/prompt-guide/
[^gcloud]: Google Cloud (2025). "Ultimate prompting guide for Nano Banana." https://cloud.google.com/blog/products/ai-machine-learning/ultimate-prompting-guide-for-nano-banana
[^picard]: Picard, Laurent (2025). "Generating Consistent Imagery with Gemini." Towards Data Science. https://towardsdatascience.com/generating-consistent-imagery-with-gemini/
[^laozhang]: LaoZhang AI. "Nano Banana Pro Face Consistency Guide." https://blog.laozhang.ai/en/posts/nano-banana-pro-face-consistency-guide
[^rundiffusion]: RunDiffusion. "Consistent Character Campaign Images With Nano Banana 2." https://www.rundiffusion.com/nano-banana-2-consistent-character-images
[^chatsmith]: ChatSmith. "Consistent Characters in AI Images with Nano Banana." https://chatsmith.io/blogs/ai-guide/using-gemini-nano-banana-consistent-characters-ai-images-00037
