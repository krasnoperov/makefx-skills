#!/bin/bash
# Keyframe to Shot Pipeline (Make Effects 1.6+)
# Prereqs: `makefx login` and a bound Space (`makefx init --space <id>`).

set -e
mkdir -p keyframes video/episode-01

makefx image generate \
  "Hero centered in a town market at morning, cinematic composition, depth" \
  --name "Shot 001 Keyframe" --type scene --aspect 16:9 \
  -o keyframes/shot-001.png

KEYFRAME_VARIANT_REF="REPLACE_WITH_KEYFRAME_VARIANT_REF"

makefx video generate \
  "Slow dolly-in, subtle crowd movement, keep the hero centered and sharp. \
   Warm morning light. Ambient market murmur." \
  --first-frame "$KEYFRAME_VARIANT_REF" \
  --name "Episode 01 Shot 001" --type animation \
  --duration 8 --resolution 1080p --tier fast \
  -o video/episode-01/shot-001.mp4

SHOT_VARIANT_REF="REPLACE_WITH_SHOT_VARIANT_REF"

makefx video regenerate "$SHOT_VARIANT_REF" \
  "Smooth the camera movement. Keep framing, character motion, lighting, and audio unchanged." \
  --wait

RESULT_VARIANT_REF="REPLACE_WITH_REGENERATED_VARIANT_REF"
makefx assets download "$RESULT_VARIANT_REF" -o video/episode-01/shot-001b.mp4

echo "Done. Inspect with: makefx variants show $RESULT_VARIANT_REF --json"
