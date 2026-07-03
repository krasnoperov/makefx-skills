#!/bin/bash
# Keyframe → Shot Pipeline (Make Effects)
#
# Build a locked image keyframe, animate it into a shot, then refine the clip.
#
# Prereqs: `makefx login` and a bound space (`makefx init --space <id>`).

set -e
mkdir -p keyframes video/episode-01

# 1. Build the keyframe as an image (identity + composition locked here)
makefx generate \
  "Hero centered in a town market at morning, cinematic composition, depth" \
  --name "Shot 001 Keyframe" --type scene --aspect 16:9 \
  -o keyframes/shot-001.png

# Capture the keyframe variant ID (from `makefx assets show`) and set it here:
KEYFRAME_VARIANT_ID="REPLACE_WITH_KEYFRAME_VARIANT_ID"

# 2. Animate the keyframe
makefx video derive \
  --refs "$KEYFRAME_VARIANT_ID" \
  --model veo-3.1 \
  --name "Episode 01 Shot 001" --type animation \
  --duration 8 --resolution 1080p --tier fast --aspect 16:9 \
  "Slow dolly-in, subtle crowd movement in the background, keep the hero \
   centered and sharp. Warm morning light. Ambient market murmur." \
  -o video/episode-01/shot-001.mp4

# 3. Refine one aspect, preserving the rest
makefx video refine \
  --variant SHOT_001_VIDEO_VARIANT_ID \
  --model veo-3.1 \
  "Smooth out the camera movement and reduce background motion" \
  -o video/episode-01/shot-001b.mp4

echo "Done. Video clips written to video/episode-01/"
