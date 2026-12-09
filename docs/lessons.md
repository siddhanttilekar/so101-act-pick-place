# Lessons from running LeRobot on real hardware

Problems I hit while setting up an SO-ARM101 with LeRobot on a laptop, and what fixed them.

## 1. System froze on the first PyTorch import
- **Symptom:** the whole machine froze for 1 to 2 minutes when running `lerobot-info`, and the VS Code server was killed.
- **Cause:** Chrome used about 14 GB of 16 GB RAM, and swap was disabled. Importing PyTorch with CUDA pushed memory over the limit.
- **Fix:** 16 GB swap file (permanent in `/etc/fstab`), `vm.swappiness=10`, `earlyoom`, and closing browser tabs before heavy jobs.

## 2. RealSense D415 would not stream through its own library
- **Symptom:** "warmup failed" and no frames at any frame rate.
- **Cause:** the camera was on USB 2.1 (480 Mbit/s), shared with other devices. The cable or port did not give USB 3.
- **Fix:** use the colour stream as a normal V4L2 camera (`type: opencv`). This needs only a colour image, which is all the policy uses.

## 3. Camera device paths changed between sessions
- **Symptom:** the camera opened fine one day and failed the next.
- **Cause:** the D415 exposes several video nodes. The `by-id` link `...video-index0` can point at the depth stream or the colour stream, depending on how it enumerates.
- **Fix:** use `/dev/v4l/by-path/...:1.3-video-index0`, which names the colour interface explicitly. Re-check it if you change USB ports.

## 4. Camera startup timeout
- **Symptom:** `TimeoutError: Timed out waiting for frame ... after 1000 ms`.
- **Cause:** the camera takes about 1.1 to 1.3 s to deliver the first frame over USB 2, and the default wait is 1 s.
- **Fix:** `warmup_s: 5` on each camera.

## 5. Training on a 6 GB GPU
- Batch size 4 used about 2.2 GB. Two training processes at once ran out of memory, so run only one.
- Save checkpoints often (`--save_freq=5000`) so a crash does not lose hours of work.

## 6. Data and camera consistency
- The policy only saw one camera view during training. Moving the overview camera between recording and testing changes how well it works, so fix the camera and compare against a reference frame.
