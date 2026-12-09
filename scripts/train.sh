#!/usr/bin/env bash
# Train an ACT policy on a recorded dataset (fits a 6 GB laptop GPU with batch size 4).
# Usage: ./scripts/train.sh <full_dataset_repo_id> <run_name>
set -euo pipefail
source "$(dirname "$0")/config.sh"
DATASET="${1:?full dataset id, e.g. user/so101-pick-place-50_YYYYMMDD_HHMMSS}"
RUN="${2:-act_so101_pick}"

lerobot-train \
  --dataset.repo_id="$DATASET" \
  --policy.type=act --policy.device=cuda \
  --output_dir="outputs/train/${RUN}" --job_name="$RUN" \
  --steps=40000 --batch_size=4 --num_workers=2 --save_freq=5000 --log_freq=50 \
  --policy.repo_id="${HF_USER}/${RUN}" --policy.private=true \
  2>&1 | tee "train_${RUN}.log"
