#!/usr/bin/env bash
# Record teleoperated demonstrations (leader arm drives the follower) to a LeRobot dataset.
# Usage: ./scripts/record.sh <dataset_name> <num_episodes>
set -euo pipefail
source "$(dirname "$0")/config.sh"
NAME="${1:?dataset name, e.g. so101-pick-place-50}"
EPISODES="${2:-10}"

lerobot-record \
  --robot.type=so101_follower --robot.port="$FOLLOWER_PORT" --robot.id=my_follower \
  --robot.cameras="$CAMERAS" \
  --teleop.type=so101_leader --teleop.port="$LEADER_PORT" --teleop.id=my_leader \
  --display_data=true \
  --dataset.repo_id="${HF_USER}/${NAME}" \
  --dataset.num_episodes="$EPISODES" \
  --dataset.episode_time_s=20 --dataset.reset_time_s=15 \
  --dataset.single_task="$TASK" \
  --dataset.private=true \
  --dataset.streaming_encoding=true --dataset.encoder_threads=2
