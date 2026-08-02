#!/bin/bash
# Consistent Character Pipeline (Make Effects 1.6+)
# Prereqs: `makefx login` and a bound Space (`makefx init --space <id>`).

set -e
mkdir -p characters keyframes

# 1. Create the reusable character reference.
makefx image generate \
  "A felt-craft robot explorer with a small brown backpack, friendly rounded \
   design, soft studio lighting, plain white background" \
  --name "Robot Explorer" --type character \
  -o characters/robot-seed.png

# Read the generated Variant ref from CLI output or the Asset details.
makefx assets list --query "Robot Explorer" --json
ROBOT_VARIANT_REF="REPLACE_WITH_SEED_VARIANT_REF"

# 2. Create a background reference.
makefx image generate \
  "A painterly town market at warm morning light, depth and soft shadows" \
  --name "Market Background" --type scene --aspect 16:9 \
  -o keyframes/market-bg.png
BACKGROUND_VARIANT_REF="REPLACE_WITH_BACKGROUND_VARIANT_REF"

# 3. Compose character and background, naming each role.
makefx image generate \
  --refs "$ROBOT_VARIANT_REF","$BACKGROUND_VARIANT_REF" \
  --name "Robot In Market" --type scene --aspect 16:9 \
  "Use the robot from the first reference and the market from the second. \
   Keep the robot's exact design, proportions, and colors. Medium shot." \
  -o keyframes/robot-market.png

ROBOT_MARKET_VARIANT_REF="REPLACE_WITH_ROBOT_MARKET_VARIANT_REF"

# 4. Change one thing, preserving the rest. Regenerate returns a sibling ref.
makefx image regenerate "$ROBOT_MARKET_VARIANT_REF" \
  "Add hanging shop signs. Keep the robot, camera angle, lighting, and palette unchanged." \
  --wait

RESULT_VARIANT_REF="REPLACE_WITH_REGENERATED_VARIANT_REF"
makefx assets download "$RESULT_VARIANT_REF" -o keyframes/robot-market-v2.png
makefx variants activate "$RESULT_VARIANT_REF"

echo "Done. Inspect with: makefx variants show $RESULT_VARIANT_REF --json"
