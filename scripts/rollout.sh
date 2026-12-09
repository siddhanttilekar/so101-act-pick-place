#!/usr/bin/env bash
# Run the trained policy on the follower arm (no recording). Keep a hand near the power switch.
# Usage: ./scripts/rollout.sh <policy_path_or_hub_id> [duration_s]
set -euo pipefail
source "$(dirname "$0")/config.sh"
POLICY="${1:?policy path or hub id}"
DURATION="${2:-30}"

lerobot-rollout \
  --strategy.type=base \
  --policy.path="$POLICY" \
  --robot.type=so101_follower --robot.port="$FOLLOWER_PORT" --robot.id=my_follower \
  --robot.max_relative_target=10 \
  --robot.cameras="$CAMERAS" \
  --task="$TASK" --duration="$DURATION" --display_data=true
