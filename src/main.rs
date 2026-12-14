//! usb-ble-bridge: plug a wired keyboard into an ESP32-S3 and it shows up
//! as a Bluetooth Low Energy keyboard.
//!
//! Everything that happens (USB, Bluetooth, the button) is turned into an
//! [`Event`] and handled in one loop in `main`.

mod ble;
mod board;
mod usb;

use std::sync::mpsc::{self, RecvTimeoutError, Sender};
use std::sync::OnceLock;
use std::time::{Duration, Instant};

/// How long the button must be held to open pairing for a new host.
const HOLD_TO_PAIR: Duration = Duration::from_secs(2);
/// How long pairing then stays open if no new host pairs.
const PAIRING_WINDOW: Duration = Duration::from_secs(120);
/// Length of the single flash that marks a host connecting or leaving.
const FLASH: Duration = Duration::from_millis(400);

pub enum Event {
    /// A HID interface appeared on the USB port (the driver's handle).
    UsbInterface(usize),
    /// The keyboard was unplugged.
    KeyboardGone,
    /// The keyboard's state changed: modifiers, reserved, six key codes.
    Keys([u8; usb::REPORT_LEN]),
    /// The host set the lock lights.
    Leds(u8),
    HostConnected,
    HostDisconnected,
}

static EVENTS: OnceLock<Sender<Event>> = OnceLock::new();

/// Hands an event to the main loop. Callable from any task.
pub fn post(event: Event) {
    if let Some(events) = EVENTS.get() {
        let _ = events.send(event);
    }
}

fn main() -> anyhow::Result<()> {
    esp_idf_svc::sys::link_patches();
    esp_idf_svc::log::EspLogger::initialize_default();

    let (sender, events) = mpsc::channel();
    let _ = EVENTS.set(sender);

    board::init();
    let mut ble = ble::Ble::start()?;
    usb::start()?;
    log::info!("ready: Bluetooth name \"{}\"", ble::NAME);

    let started = Instant::now();
    let mut keyboard: Option<usize> = None;
    let mut leds = 0u8;
    let mut linked = false;
    let mut flash_until = started;
    let mut pairing_until: Option<Instant> = None;
    let mut pressed_since: Option<Instant> = None;
    let mut hold_handled = false;

    loop {
        match events.recv_timeout(Duration::from_millis(20)) {
            Ok(Event::Keys(report)) => ble.send_keys(&report),
            Ok(Event::UsbInterface(handle)) => match usb::attach(handle) {
                Ok(true) => {
                    log::info!("usb: keyboard attached");
                    keyboard = Some(handle);
                    usb::set_leds(handle, leds);
                }
                Ok(false) => log::info!("usb: ignoring an interface that is not a keyboard"),
                Err(e) => log::warn!("usb: could not start the keyboard: {e}"),
            },
            Ok(Event::KeyboardGone) => {
                log::info!("usb: keyboard unplugged");
                keyboard = None;
                // Nothing can release the keys that were down, so do it here.
                ble.send_keys(&[0; usb::REPORT_LEN]);
            }
            Ok(Event::Leds(value)) => {
                leds = value;
                if let Some(handle) = keyboard {
                    usb::set_leds(handle, leds);
                }
            }
            Ok(Event::HostConnected) => {
                linked = true;
                flash_until = Instant::now() + FLASH;
            }
            Ok(Event::HostDisconnected) => {
                linked = false;
                flash_until = Instant::now() + FLASH;
            }
            Err(RecvTimeoutError::Timeout) => {}
            Err(RecvTimeoutError::Disconnected) => unreachable!("the sender lives in a static"),
        }

        // Button: holding it opens pairing for a new host. The current host
        // is only forgotten once a new one has paired.
        if board::button_pressed() {
            let since = *pressed_since.get_or_insert_with(Instant::now);
            if !hold_handled && since.elapsed() >= HOLD_TO_PAIR {
                hold_handled = true;
                log::info!("button held: open for pairing");
                ble.open_pairing();
                pairing_until = Some(Instant::now() + PAIRING_WINDOW);
            }
        } else {
            pressed_since = None;
            hold_handled = false;
        }
        if pairing_until.is_some_and(|end| Instant::now() >= end) {
            log::info!("pairing closed: no new host paired");
            ble.close_pairing();
            pairing_until = None;
        }

        let pairing = !linked && ble.pairing_open();
        let flashing = Instant::now() < flash_until;
        board::set_led(light(started.elapsed().as_millis() as u64, pairing, flashing));
    }
}

/// The status light at `ms` since start. It is off unless there is something
/// to say:
/// - blinking: open for pairing (button held, or no host remembered)
/// - one flash: a host just connected or disconnected
fn light(ms: u64, pairing: bool, flashing: bool) -> bool {
    if pairing {
        ms % 1000 < 150
    } else {
        flashing
    }
}
