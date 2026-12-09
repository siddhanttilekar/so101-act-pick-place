# SO-101 pick-and-place with imitation learning (ACT)

A complete imitation-learning pipeline on a low-cost SO-ARM101 robot arm, running on a laptop: teleoperate, record demonstrations, train a policy, and let it pick up a cube and drop it in a bowl by itself.

**In short:** 50 teleoperated demonstrations (23,855 frames, two cameras) → an ACT policy (51.7 M parameters) trained in 2 h 15 min on an RTX 4050 laptop GPU (6 GB) → the arm picks up the cube and puts it in the bowl on its own when the cube is at a position seen in training.

## Demo

<!-- Add the phone video here: drag the .mp4 into the GitHub editor, or link it, e.g. [Watch the full run](YOUR_LINK) -->

Robot's own cameras during a policy run (left: overview camera, right: wrist camera):

![Policy run seen by the robot's two cameras](media/policy_rollout_robot_cameras.gif)

[Full quality video](media/policy_rollout_robot_cameras.mp4)

## Hardware

- SO-ARM101 Pro kit: one **leader** arm (moved by hand) and one **follower** arm, Feetech STS3215 servos
- **Wrist camera:** USB webcam mounted on the follower
- **Overview camera:** Intel RealSense D415, used as a normal colour camera
- Laptop: Ubuntu 22.04, RTX 4050 (6 GB), 16 GB RAM
- Software: [Hugging Face LeRobot](https://github.com/huggingface/lerobot) 0.7.1, Python 3.12, PyTorch 2.14 (CUDA 12.6)

## Pipeline

1. **Calibrate** both arms (`lerobot-calibrate`) so leader and follower positions match.
2. **Teleoperate**: the follower copies the leader (`lerobot-teleoperate`).
3. **Record** demonstrations with both cameras: `scripts/record.sh` (task: *pick up the black cube and put it in the bowl*).
4. **Train** an ACT policy: `scripts/train.sh` (40,000 steps, batch size 4, about 6.7 passes over the data).
5. **Run** the policy on the arm: `scripts/rollout.sh`, or `scripts/rollout_record.sh` to record each attempt.

## Model

ACT (Action Chunking with Transformers), trained **from scratch on my own 50 demonstrations**, except the image encoder, which is a ResNet-18 pre-trained on ImageNet.
It takes the two camera images and the six joint positions, and predicts the next 100 actions (about 3 seconds) at once, which gives smooth motion.

| | |
|---|---|
| Parameters | 51.7 M |
| Demonstrations | 50 episodes, 23,855 frames at 30 Hz |
| Training | 40,000 steps, batch size 4, ~6.7 epochs, 2 h 15 min |
| Loss | 15.5 at step 50, 0.83 at 4k, 0.17 at 20k, 0.113 at 40k |
| GPU memory | about 2.2 GB |

![Training loss](docs/training_loss.png)

The exact training settings are in [training/train_config.json](training/train_config.json), the per-50-step loss in [training/loss_log.csv](training/loss_log.csv), and the dataset description in [training/dataset_info.json](training/dataset_info.json).
The model and dataset themselves are on Hugging Face under `siddhanttilekar` (currently private), because they are too large for GitHub.

## Results

In informal tests, the arm picked up the cube and put it in the bowl in 3 to 4 attempts in a row when the cube was at a position used in training. The control loop ran at 29.7 Hz with no missed deadlines.

This is **not a benchmark**. I have not measured a success rate over many trials yet.

**Limitations (what does not work yet):**
- It fails or becomes unreliable when the cube is at a position that was not in the training data.
- It is sensitive to where the overview camera stands. A shifted view changes the result.
- Only one task and one object.

## Problems I solved on real hardware

Details in [docs/lessons.md](docs/lessons.md):
- The laptop froze during the first PyTorch import: RAM was full and swap was off. Fixed with a 16 GB swap file and a memory guard.
- The RealSense D415 ran at USB 2 speed and failed to stream through its own library. Using it as a plain V4L2 camera worked.
- The camera device path changed between sessions, and one stable-looking path pointed at the depth stream. Fixed with a path tied to the USB interface.
- The camera needed more than the default 1 second to deliver its first frame (`warmup_s`).
- Fitting ACT training into 6 GB of GPU memory.

## Timeline

- **22 Nov 2026:** set up LeRobot, calibrated both arms, tested teleoperation and cameras, recorded 50 episodes, trained the policy.
- **9 Dec 2026:** tested the policy on the robot.

## Reproduce

```bash
# 1. install LeRobot (see its docs), activate the environment
# 2. edit ports and camera paths
nano scripts/config.sh
# 3. record, train, run
./scripts/record.sh so101-pick-place-50 50
./scripts/train.sh <your-user>/<dataset-id> act_so101_pick
./scripts/rollout.sh outputs/train/act_so101_pick/checkpoints/last/pretrained_model
```

Keep a hand near the follower's power supply during the first runs.

## Next steps

- Measure the success rate over many trials and several cube positions.
- Add corrections with human-in-the-loop data collection (DAgger) where it fails.
- Voice commands for the arm, using Whisper.

## Credits

Built with [Hugging Face LeRobot](https://github.com/huggingface/lerobot). The SO-101 arm design is from the LeRobot / TheRobotStudio open-source project.
