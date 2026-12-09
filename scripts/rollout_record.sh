#!/usr/bin/env bash
# Run the policy for N attempts and record both camera views of each attempt (for evaluation / clips).
# Usage: ./scripts/rollout_record.sh <policy_path_or_hub_id> <num_episodes>
set -euo pipefail
source "$(dirname "$0")/config.sh"
POLICY="${1:?policy path or hub id}"
EPISODES="${2:-5}"

lerobot-rollout \
  --strategy.type=episodic \
  --policy.path="$POLICY" \
  --robot.type=so101_follower --robot.port="$FOLLOWER_PORT" --robot.id=my_follower \
  --robot.max_relative_target=10 \
  --robot.cameras="$CAMERAS" \
  --dataset.repo_id="${HF_USER}/rollout_eval_pick" \
  --dataset.num_episodes="$EPISODES" --dataset.episode_time_s=30 --dataset.reset_time_s=15 \
  --dataset.single_task="$TASK" --dataset.private=true
