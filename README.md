# usb-ble-bridge

Plug a wired USB keyboard into an ESP32-S3 board and the board shows up as a
Bluetooth Low Energy keyboard named `BLE Keyboard Bridge`.

It was written so that a keyboard without Bluetooth Low Energy can be used
with [vkm](https://github.com/aluminous/vkm), but it is an ordinary Bluetooth
keyboard and pairs with any computer or phone.

> Status: works on a YD-ESP32-S3 board paired directly with a computer. Not yet
> tried through vkm.

## What it does

- Reads the keyboard over USB in "boot protocol": modifiers plus up to six
  keys at once, which every USB keyboard supports.
- Sends the same report over Bluetooth, and passes Caps/Num/Scroll Lock
  lights back to the keyboard.
- Remembers one host. Only that host can reconnect.

Not handled yet: media keys, volume knobs, more than six keys at once, mice.

## Hardware

Set up for the YD-ESP32-S3 and its copies (such as the purple "AI-S3"
board): an ESP32-S3-WROOM-1 with two USB-C ports.

| Port | Used for |
|---|---|
| "UART" / "COM" (right, CH343 chip) | Power, flashing, log output |
| "USB" (left) | The keyboard |

Two pairs of solder pads on the board matter. Each is closed with a blob of
solder:

| Pads | Why |
|---|---|
| `USB-OTG` | Lets 5 V out of the USB port to power the keyboard. Without it the keyboard gets no power. |
| `RGB` | Connects the RGB light to GPIO48. Without it the light stays dark; the bridge works anyway. |

The button and the light are set in [`src/board.rs`](src/board.rs):

| Setting | Value | Meaning |
|---|---|---|
| `BUTTON_PIN` | 0 | The BOOT button |
| `LED_PIN` | 48 | The RGB light (a WS2812) |
| `LED_COLOUR` | dim cyan | Colour of the light when on |

## Using it

The light is off unless there is something to say:

| Light | Meaning |
|---|---|
| Short blink every second | Open for pairing |
| One flash | A host just connected or disconnected |

**Pairing:** hold the button for two seconds. The bridge disconnects its
host and is open for pairing for two minutes. The old host is only forgotten
once a new one has paired; if none does, the old host simply reconnects. A new
board has no host and is always open. Pairing needs no code.

**With vkm:** open pairing on the bridge, then on vkm run `device scan` and
`device pair <n>` for the entry named `BLE Keyboard Bridge`.

## Building

This is Rust on top of Espressif's ESP-IDF, which supplies the USB host stack
and the Bluetooth stack. The build runs in a container, so none of that is
installed on the computer. The container is run by
[gvx](https://github.com/gfire-sigs/gvx) (`rungvx`); the script looks for it on
the `PATH`, then in `~/dev/gvx-playground/gvx/bin`, or takes it from `RUNGVX`.

```bash
tools/gvx-build.sh
```

The first run pulls Espressif's Rust image (about 1 GB) and downloads ESP-IDF;
later runs take well under a minute. The result is in `out/`:

| File | What it is |
|---|---|
| `usb-ble-bridge.bin` | Bootloader, partition table and firmware in one image; flash at address 0 |
| `usb-ble-bridge.elf` | The firmware with symbols, for `espflash` and debugging |

`tools/gvx-build.sh sh` opens a shell in the same environment, and
`tools/gvx-build.sh cargo clippy` (or any other command) runs there.

### Flashing

Flashing needs the board's serial port, which the container does not have.
Connect the board by its UART port and use either:

- **A browser:** open <https://espressif.github.io/esptool-js/> in Chrome,
  connect, and flash `out/usb-ble-bridge.bin` at address `0x0`.
- **espflash on the computer** (`cargo install espflash`):

  ```bash
  espflash flash --monitor out/usb-ble-bridge.elf
  ```

### Building without the container

Install the toolchain once with `cargo install espup ldproxy espflash` and
`espup install`, load `~/export-esp.sh` in each terminal, then
`cargo build --release`.

## Layout

| File | Role |
|---|---|
| `src/main.rs` | The one loop that handles every event, the button and the light |
| `src/usb.rs` | USB host: finds the keyboard, reads keys, sets lock lights |
| `src/ble.rs` | Bluetooth keyboard: report layout, pairing, link timing |
| `src/board.rs` | Pin numbers |
| `src/bindings.h` | C headers that Rust bindings are generated for |
| `sdkconfig.defaults` | ESP-IDF settings |
| `tools/` | Container build scripts |
| `case/` | A printable case for the board (OpenSCAD); see [case/README.md](case/README.md) |

## License

MIT, see [LICENSE](LICENSE).
