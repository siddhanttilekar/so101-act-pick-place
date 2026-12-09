# Machine-specific settings. Edit these for your setup, then `source` is done by the other scripts.
# Find ports with `lerobot-find-port`; list cameras with `lerobot-find-cameras opencv`.
FOLLOWER_PORT=/dev/ttyACM0
LEADER_PORT=/dev/ttyACM1
HF_USER="${HF_USER:-$(python -c 'from huggingface_hub import whoami; print(whoami()["name"])')}"
TASK="Pick up the black cube and put it in the bin"

# Wrist camera: plain USB webcam (stable by-id path).
WRIST=/dev/v4l/by-id/usb-Generic_USB_HD_Camera_200910120001-video-index0
# Overview camera: RealSense D415 used as a plain V4L2 camera. Use the RGB interface (:1.3).
# The by-id "...video-index0" link can point at the DEPTH stream, so use by-path with ":1.3".
TOP=/dev/v4l/by-path/pci-0000:00:14.0-usb-0:2.2:1.3-video-index0

CAMERAS="{ wrist: {type: opencv, index_or_path: ${WRIST}, width: 640, height: 480, fps: 30, warmup_s: 5}, top: {type: opencv, index_or_path: ${TOP}, width: 640, height: 480, fps: 15, warmup_s: 5}}"
