#!/bin/bash
# Keyframe → Shot Pipeline (Make Effects)
#
# Build a locked image keyframe, animate it into a shot with timeline metadata,
# then export the production for a renderer.
#
# Prereqs: `makefx login` and a bound space (`makefx init --space <id>`).

set -e
mkdir -p keyframes video/episode-01 handoff

# 1. Build the keyframe as an image (identity + composition locked here)
makefx generate \
  "Hero centered in a town market at morning, cinematic composition, depth" \
  --name "Shot 001 Keyframe" --type scene --aspect 16:9 \
  -o keyframes/shot-001.png

# Capture the keyframe variant ID (from `makefx assets show`) and set it here:
KEYFRAME_VARIANT_ID="REPLACE_WITH_KEYFRAME_VARIANT_ID"

# 2. Animate the keyframe with production metadata
makefx video derive \
  --refs "$KEYFRAME_VARIANT_ID" \
  --name "Episode 01 Shot 001" --type animation \
  --production-id episode-01 --shot-id shot-001 \
  --scene-label "Market" --timeline-start-ms 0 --duration-ms 8000 \
  "Slow dolly-in, subtle crowd movement in the background, keep the hero \
   centered and sharp. Warm morning light. Ambient market murmur." \
  -o video/episode-01/shot-001.mp4

# 3. Refine one aspect, preserving the rest
makefx video refine \
  --variant SHOT_001_VIDEO_VARIANT_ID \
  --production-id episode-01 --shot-id shot-001b \
  --scene-label "Market" --timeline-start-ms 0 --duration-ms 8000 \
  "Smooth out the camera movement and reduce background motion" \
  -o video/episode-01/shot-001b.mp4

# 4. Export the production for a renderer
makefx productions export --production-id episode-01 -o handoff/episode-01.scenes.args

echo "Done. Scene args written to handoff/episode-01.scenes.args"
