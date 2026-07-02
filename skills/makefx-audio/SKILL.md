---
name: makefx-audio
description: Produce narration, dialogue, music, and sound effects with the Make Effects (makefx) CLI. Use when generating voiceover or host narration, multi-speaker character dialogue, music beds and stings, or discrete sound effects — including for podcasts and social promos. Choose the right audio mode and keep voices consistent across a production.
allowed-tools: Bash
---

# Make Effects: Audio Production

CLI: `makefx audio <speech|dialogue|music|sfx> <generate|batch> [options]`. Audio
uses explicit **modes** — picking the wrong one is the most common reason audio
comes out flat. Audio commands do not accept `--refs`, `derive`, or `refine`.

## Modes

```bash
makefx audio speech   generate "<text>" --name "<name>" -o <file>      # single-voice narration
makefx audio dialogue generate --input <script.txt> --name "<name>" -o <file>  # multi-speaker
makefx audio music    generate "<prompt>" --name "<name>" -o <file>    # beds, cues, stings
makefx audio sfx      generate "<prompt>" --name "<name>" -o <file>    # discrete effects
makefx audio <mode>   batch    "<prompt>" --name "<name>" --count <2-8> --output-dir <dir>
makefx audio <mode>   generate --follow <variant_id> -o <file>         # resume/download long jobs
```

`speech` and `dialogue` accept `--input <file>` instead of an inline string.
`speech` uses `--voice <voice_id>`; `dialogue` uses
`--dialogue-voices <voice_id,voice_id>`. `music` accepts
`--provider <elevenlabs|lyria>`.

## When To Use

- Narration or voiceover (`speech`).
- Character conversations / multi-speaker scenes (`dialogue`).
- Music beds, cues, stings (`music`).
- Sound effects (`sfx`).
- Podcast audio and social promos (combine the above).

## Prerequisites

```bash
npm install -g makefx
makefx login
makefx init --space YOUR_SPACE_ID
```

## Voice Is The Reference Asset

For spoken audio, the **voice** is what identity is for images: choose it once
and reuse it so a character or host sounds the same across a whole production.
Treat a chosen voice like a locked character sheet.

```bash
makefx audio voices
makefx audio speech generate \
  "Welcome to Make Effects, where commands become candy clouds." \
  --voice VOICE_ID --name "Promo Narration" -o audio/promo-narration.wav
```

For `dialogue`, write scripts one `Speaker: line` per line and keep speaker
names stable across files so each character keeps one voice:

```text
Host: Welcome back to the forge.
Blacksmith: Took you long enough. Grab a hammer.
Host: Easy — I only just put my coffee down.
```

When you write a line, write the **delivery** too — state who speaks, their tone,
and pacing rather than leaving it to chance.[^veo3]

## Music: Brief It Like A Supervisor

Describe genre and era, tempo, key instruments, and a dynamic arc — and keep the
brief internally consistent. Be specific, don't over-complicate, and never ask
for contradictions like music that is both "fast and slow."[^lyria]

```bash
makefx audio music batch \
  "Three 20-second low-intensity fantasy workshop beds, warm strings and soft \
   hand percussion, no vocals, gentle and unobtrusive" \
  --name "Workshop Music Bed" --count 3 --output-dir audio/music-beds
```

Use `batch` when the next step needs several candidates.

## SFX: Tie Sound To The Action

Describe the sound concretely, and when it accompanies video, tie it to a
visible action.[^veo3] State what should stay silent, too.

```bash
makefx audio sfx generate \
  "A crisp inventory item pickup sound effect, short and bright" \
  --name "Item Pickup SFX" -o audio/item-pickup.wav
```

## Modes At A Glance

| Need | Mode |
|-|-|
| Narration / voiceover | `speech` (one voice, reused) |
| Multi-speaker scene | `dialogue` (stable `Speaker:` names) |
| Bed, cue, sting | `music` (genre/era/tempo/instruments/dynamics) |
| Discrete effect | `sfx` (concrete, tied to on-screen action) |

## Looking Ahead: Audio With Video In One Step

Google's Veo can generate synchronized dialogue, SFX, and ambience *with* the
video — but only when the prompt describes the audio layer explicitly.[^veo3] The
mode-based discipline here carries over directly to that prompt grammar; see the
`makefx-video` skill.

See `examples/podcast.sh` for a complete working pipeline.

If a long generation outlives the CLI wait, rerun the printed `--follow` command
to download the completed variant:

```bash
makefx audio speech generate --follow VARIANT_ID -o audio/result.wav
```

## Sources

[^veo3]: Veo3AI (2026). "Veo 3 Native Audio Prompt Guide." https://www.veo3ai.io/blog/veo-3-native-audio-prompt-guide-2026
[^lyria]: Google DeepMind. "How to create effective prompts with Lyria." https://deepmind.google/models/lyria/prompt-guide/
