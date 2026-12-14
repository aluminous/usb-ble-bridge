#!/bin/sh
# Builds the firmware inside a container run by gvx (rungvx), so nothing of
# the ESP32 toolchain has to be installed on this machine.
#
#   tools/gvx-build.sh             build, result in out/
#   tools/gvx-build.sh sh          a shell in the build environment
#   tools/gvx-build.sh cargo ...   any other command
#
# The project folder is mounted at /workspace. Three named volumes keep the
# slow-to-recreate parts between runs: ESP-IDF and its tools, Cargo's build
# output, and downloaded crates. `rungvx volume rm <name>` starts one afresh.
set -e
DIR=$(cd "$(dirname "$0")/.." && pwd)
RUNGVX=${RUNGVX:-$(command -v rungvx || echo "$HOME/dev/gvx-playground/gvx/bin/rungvx")}
# Espressif's image with the Rust compiler for the ESP32-S3 (Xtensa).
IMAGE=${IMAGE:-espressif/idf-rust:esp32s3_1.95.0.0}

[ $# -eq 0 ] && set -- sh tools/in-container.sh

# Runs as root because the mounted project folder appears root-owned in the
# guest; HOME still points at the image's toolchain.
exec "$RUNGVX" run -image "$IMAGE" -u root -e HOME=/home/esp -m 8g \
  -v "$DIR:/workspace" \
  -v usb-ble-bridge-embuild:/workspace/.embuild \
  -v usb-ble-bridge-target:/workspace/target \
  -v usb-ble-bridge-cargo:/home/esp/.cargo/registry \
  -w /workspace -- "$@"
