---
name: makefx-audio
description: Produce and revise narration, dialogue, music, and sound effects with the Make Effects (makefx) CLI. Use for voiceover, multi-speaker dialogue, music beds and stings, or discrete sound effects while keeping voices consistent.
---

# Make Effects: Audio Production

Use the current noun-verb CLI contract and select the correct typed audio mode.
Before running a cached command, check `makefx --version` and the
[machine-readable CLI contract](https://makefx.app/.well-known/makefx-cli-contract.json).

## Modes

```bash
makefx audio voices --json
makefx audio speech generate "<text>" --voice <voice-id> --name "<name>" -o <file>
makefx audio dialogue generate --input <script.txt> --dialogue-voices <id,id> --name "<name>" -o <file>
makefx audio music generate "<prompt>" --model <model> --name "<name>" -o <file>
makefx audio sfx generate "<prompt>" --name "<name>" -o <file>
makefx audio <speech|dialogue|music|sfx> regenerate <variant-ref> "<changes>" --wait
```

Use `makefx models list --media audio --available` and `makefx models show
<model>` for current model and capability choices. The current CLI has no audio
batch alias; create deliberate candidates and compare their Variant references.

## Prerequisites

```bash
npm install -g makefx
makefx --version
makefx login
makefx init --space YOUR_SPACE_ID
```

## Voice Is The Reference Asset

Choose a voice once and reuse its public voice ID across a production:

```bash
makefx audio voices --json
makefx audio speech generate \
  "Welcome to Make Effects, where commands become finished media." \
  --voice VOICE_ID --name "Promo Narration" -o audio/promo-narration.wav
```

For dialogue, write one `Speaker: line` per line, keep speaker order stable, and
map that order to `--dialogue-voices`.

## Brief Each Mode Deliberately

- Speech: write the words, voice, tone, pacing, and emphasis.
- Dialogue: keep speaker names stable and describe delivery in each line.
- Music: describe genre, era, tempo, instruments, and dynamic arc.[^lyria]
- SFX: describe the concrete source, action, duration, and desired silence.

```bash
makefx audio music generate \
  "A 20-second low-intensity fantasy workshop bed, warm strings, soft hand percussion, no vocals" \
  --model eleven-music --name "Workshop Music Bed" -o audio/music-bed.mp3

makefx audio sfx generate \
  "A crisp inventory item pickup, short and bright" \
  --name "Item Pickup SFX" -o audio/item-pickup.wav
```

## Regenerate And Download

Use regeneration for a sibling result and retry only for an unchanged failed
attempt:

```bash
makefx audio speech regenerate NARRATION_VARIANT_REF \
  "Softer delivery with a short pause after the first sentence" --wait
makefx assets download RESULT_VARIANT_REF -o audio/promo-narration-v2.wav
makefx variants retry FAILED_VARIANT_REF
```

See `examples/podcast.sh` for a complete working pipeline.

## Sources

[^lyria]: Google DeepMind. "How to create effective prompts with Lyria." https://deepmind.google/models/lyria/prompt-guide/
