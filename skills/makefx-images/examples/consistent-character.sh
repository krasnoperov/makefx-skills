#!/bin/bash
# Consistent Character Pipeline (Make Effects)
#
# Problem: text-to-image makes a different face every time.
# Solution: build a reusable reference, then derive every scene from it.
#
# Key techniques:
# 1. Generate one strong seed image.
# 2. Build a multi-view reference (rotation) from the seed.
# 3. Reuse the reference variant ID in every later scene.
# 4. Name each reference's role in the prompt.
# 5. Change one thing per turn when refining.
#
# Prereqs: `makefx login` and a bound space (`makefx init --space <id>`).

set -e
mkdir -p characters keyframes

# 1. Seed image of the character
makefx generate \
  "A felt-craft robot explorer with a small brown backpack, friendly rounded \
   design, soft studio lighting, plain white background" \
  --name "Robot Explorer" --type character \
  -o characters/robot-seed.png

# NOTE: capture the variant ID from `makefx assets show` (or the generate output).
# Replace ROBOT_VARIANT_ID below with the seed variant's ID, then build a
# turnaround rotation from it in the app or via the rotation flow so each view
# references the last — that is your character sheet.

ROBOT_VARIANT_ID="REPLACE_WITH_SEED_VARIANT_ID"
BACKGROUND_VARIANT_ID="REPLACE_WITH_BACKGROUND_VARIANT_ID"

# 2. A background to place the character into
makefx generate \
  "A painterly town market at warm morning light, depth and soft shadows" \
  --name "Market Background" --type scene --aspect 16:9 \
  -o keyframes/market-bg.png

# 3. Compose: character + background, roles named, identity preserved
makefx derive \
  --refs "$ROBOT_VARIANT_ID","$BACKGROUND_VARIANT_ID" \
  --name "Robot In Market" --type scene --aspect 16:9 \
  "Place the robot from the first reference into the market from the second \
   reference. Keep the robot's exact design, proportions, and colors. \
   Medium shot, cinematic composition." \
  -o keyframes/robot-market.png

# 4. Refine one thing only, preserving the rest
makefx refine \
  --variant ROBOT_MARKET_VARIANT_ID \
  "Add a few hanging shop signs in the background. Keep the robot, camera angle, \
   lighting, and color palette unchanged." \
  -o keyframes/robot-market-v2.png

echo "Done. Inspect lineage with: makefx assets show <asset-id> --json"
