---
name: makefx-images
description: Generate, regenerate, and combine images with the Make Effects (makefx) CLI while keeping characters and scenes consistent. Use when creating game art images, building reusable reference assets, composing multiple references into a scene, comparing candidates, or editing an existing image without redrawing it.
---

# Make Effects: Image Production

Use the current noun-verb CLI contract. The hosted app is the source of truth;
local files are handoff artifacts. Every result is tracked as an Asset Variant
with its Recipe, References, and Lineage.

Before running a cached command, check `makefx --version` and the
[machine-readable CLI contract](https://makefx.app/.well-known/makefx-cli-contract.json).
If the installed version is below `minimumSupportedVersion`, run the contract's
matching `packageManagerUpgradeCommands` entry, then verify again with
`makefx --version`.

## Core Primitives

```bash
makefx image generate "<prompt>" --name "<name>" --type <type> -o <file>
makefx image generate "<prompt>" --refs <variant-ref-or-file,...> --name "<name>" --type <type> -o <file>
makefx image regenerate <variant-ref> "<changes>" --wait
makefx variants show <variant-ref> --wait 120 --json
makefx assets download <variant-ref> -o <file>
```

`image generate --refs` combines completed Variant references or local image
files into a new Asset. `image regenerate` creates a sibling Variant from the
source Variant's stored Recipe and activates it on success unless
`--no-activate` is supplied. Use `makefx models list --media image --available`
and `makefx models show <model>` for live capabilities and limits.

## Prerequisites

```bash
npm install -g makefx
makefx --version
makefx login
makefx init --space YOUR_SPACE_ID   # or: makefx spaces create "My Space" --init
```

## The One Rule: Consistency Is An Input Problem

Build a strong reference and reuse its exact Variant instead of re-rolling the
same prompt. Name the role of every reference in the prompt so the model knows
which input controls the character, prop, or background.[^deepmind]

### Build A Character Before A Picture

1. Generate one strong seed image.
2. Generate a small view sheet from that completed Variant: front,
   three-quarter, side, back, expressions, and props.
3. Reuse the best completed Variant references in later scenes.

Clean references at least 1024px wide are a useful baseline. Do not hunt for a
deterministic seed; MakeFX consistency comes from exact stored references and
lineage.[^rundiffusion]

### Name Every Reference's Role

```bash
makefx image generate \
  --refs CHARACTER_VARIANT_REF,BACKGROUND_VARIANT_REF \
  --name "Hero In Market" --type scene \
  "Use the first reference for the character and the second for the market. \
   Keep the character design, proportions, and colors exact. Cinematic 16:9." \
  --aspect 16:9 -o keyframes/hero-market.png
```

Reference limits vary by model. Read them from `makefx models show <model>`
instead of relying on a cached number.

### Change One Variable Per Turn

State both the change and the invariants:

```bash
makefx image regenerate BACKGROUND_VARIANT_REF \
  "Add hanging shop signs and more foreground depth. Keep the camera angle, \
   lighting, and color palette unchanged." \
  --wait
```

Regeneration returns a Variant reference. Download it explicitly when a local
handoff file is needed:

```bash
makefx assets download RESULT_VARIANT_REF -o images/market-v2.png
```

## Prompt Skeleton For Scenes

Write **Subject + Action + Location + Composition + Style** as concrete
description, not keywords.[^deepmind][^gcloud]

- Use positive framing: "empty street," not "no cars."
- Use real camera vocabulary: "low angle," "85mm lens," "golden hour."
- Name precise materials and quote exact on-image text.

## Model Selection

Choose from the current public model catalog:

```bash
makefx models list --media image --available
makefx models show pro --json
makefx image generate "A soft console-themed asset factory" \
  --name "Factory Style" --type scene --model pro --size 1K --aspect 16:9 \
  -o images/factory-style.png
```

Do not hard-code provider model IDs or cached reference limits into a workflow.

## Inspect, Choose, And Download

```bash
makefx assets list --json
makefx assets show <asset-ref> --json
makefx variants show <variant-ref> --json
makefx variants update <variant-ref> --starred true --rating approved
makefx variants activate <variant-ref>
makefx assets download <variant-ref> -o references/source.png
```

For several candidates, generate a seed, create deliberate sibling revisions
from its exact Variant, compare them, and activate the winner. The current CLI
does not expose a batch alias.

See `examples/consistent-character.sh` for a complete pipeline.

## Sources

[^deepmind]: Google DeepMind. "How to create effective image prompts with Nano Banana." https://deepmind.google/models/gemini-image/prompt-guide/
[^gcloud]: Google Cloud (2025). "Ultimate prompting guide for Nano Banana." https://cloud.google.com/blog/products/ai-machine-learning/ultimate-prompting-guide-for-nano-banana
[^rundiffusion]: RunDiffusion. "Consistent Character Campaign Images With Nano Banana 2." https://www.rundiffusion.com/nano-banana-2-consistent-character-images
