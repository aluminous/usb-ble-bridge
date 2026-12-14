#!/bin/sh
# Runs inside the build container (see gvx-build.sh): builds the firmware
# and leaves a single flashable image in out/.
set -e
. /home/esp/export-esp.sh
cargo build --release
ELF=target/xtensa-esp32s3-espidf/release/usb-ble-bridge
mkdir -p out
cp "$ELF" out/usb-ble-bridge.elf
# Bootloader, partition table and firmware merged; flash at address 0.
espflash save-image --chip esp32s3 --merge "$ELF" out/usb-ble-bridge.bin
ls -l out
