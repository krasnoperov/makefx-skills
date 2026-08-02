#!/bin/bash
# Podcast Audio Pipeline (Make Effects)
#
# Combine the audio primitives into a podcast: intro narration, a conversation,
# and a short music sting. Cover art / video promo use the image and video skills.
#
# Prereqs: `makefx login` and a bound space (`makefx init --space <id>`).
# Keep `Speaker:` names stable across dialogue files so voices stay consistent.

set -e
mkdir -p podcast scripts

# 1. Intro narration (single voice)
makefx audio speech generate \
  "A calm host intro: Welcome back to the forge, where we talk shop about \
   building games." \
  --voice VOICE_ID --name "Podcast Intro Narration" -o podcast/intro.wav

# 2. Multi-speaker conversation from a script file (Speaker: line per line)
makefx audio dialogue generate \
  --input scripts/podcast-conversation.txt \
  --dialogue-voices HOST_VOICE_ID,GUEST_VOICE_ID \
  --name "Podcast Conversation" -o podcast/conversation.wav

# 3. A short music sting
makefx audio music generate \
  "A 12-second upbeat synth podcast sting, bright and clean, no vocals" \
  --model eleven-music --name "Podcast Sting" -o podcast/sting.wav

# 4. A transition effect. Generate additional named candidates deliberately.
makefx audio sfx generate \
  "A short UI transition whoosh, clean and modern" \
  --name "Transition Whoosh" -o podcast/transition-whoosh.wav

echo "Done. Assemble in your editor; inspect with: makefx assets list --json"
