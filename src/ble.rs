//! Bluetooth side: a Bluetooth Low Energy keyboard for one host.
//!
//! The bridge remembers a single host. While it remembers none, anyone may
//! pair with it; once it does, only that host is let in.

use std::sync::atomic::{AtomicBool, Ordering};
use std::sync::Arc;

use esp32_nimble::enums::{AuthReq, SecurityIOCap};
use esp32_nimble::hid::*;
use esp32_nimble::utilities::mutex::Mutex;
use esp32_nimble::{BLEAdvertisementData, BLECharacteristic, BLEDevice, BLEHIDDevice, BLEServer};

use crate::{post, Event};

/// Name shown when a host scans. Too long to share the 31-byte
/// advertisement with the keyboard markers, so it travels in the scan
/// response (see `start`).
pub const NAME: &str = "BLE Keyboard Bridge";

/// Set while the button has opened pairing for a new host.
static PAIRING_OPEN: AtomicBool = AtomicBool::new(false);

const KEYBOARD_ID: u8 = 1;
/// Bluetooth "appearance" value for a keyboard.
const APPEARANCE_KEYBOARD: u16 = 0x03C1;

// Link timing asked of the host, in units of 1.25 ms: 7.5 to 15 ms between
// exchanges, answering every one of them, link lost after 4 s of silence.
const INTERVAL_MIN: u16 = 6;
const INTERVAL_MAX: u16 = 12;
const LATENCY: u16 = 0;
const TIMEOUT: u16 = 400;

/// A standard keyboard: 8 modifier bits, a reserved byte and six key codes
/// in, five lock lights out. The input part is byte-for-byte what a USB
/// keyboard sends in boot protocol.
const REPORT_MAP: &[u8] = hid!(
    (USAGE_PAGE, 0x01), // Generic Desktop
    (USAGE, 0x06),      // Keyboard
    (COLLECTION, 0x01), // Application
    (REPORT_ID, KEYBOARD_ID),
    // Modifier keys, one bit each
    (USAGE_PAGE, 0x07),
    (USAGE_MINIMUM, 0xE0),
    (USAGE_MAXIMUM, 0xE7),
    (LOGICAL_MINIMUM, 0x00),
    (LOGICAL_MAXIMUM, 0x01),
    (REPORT_SIZE, 0x01),
    (REPORT_COUNT, 0x08),
    (HIDINPUT, 0x02),
    // Reserved byte
    (REPORT_COUNT, 0x01),
    (REPORT_SIZE, 0x08),
    (HIDINPUT, 0x01),
    // Lock lights, plus padding to a full byte
    (REPORT_COUNT, 0x05),
    (REPORT_SIZE, 0x01),
    (USAGE_PAGE, 0x08),
    (USAGE_MINIMUM, 0x01),
    (USAGE_MAXIMUM, 0x05),
    (HIDOUTPUT, 0x02),
    (REPORT_COUNT, 0x01),
    (REPORT_SIZE, 0x03),
    (HIDOUTPUT, 0x01),
    // Six key codes
    (REPORT_COUNT, 0x06),
    (REPORT_SIZE, 0x08),
    (LOGICAL_MINIMUM, 0x00),
    (LOGICAL_MAXIMUM, 0xFF),
    (USAGE_PAGE, 0x07),
    (USAGE_MINIMUM, 0x00),
    (USAGE_MAXIMUM, 0xFF),
    (HIDINPUT, 0x00),
    (END_COLLECTION),
);

pub struct Ble {
    device: &'static mut BLEDevice,
    input: Arc<Mutex<BLECharacteristic>>,
}

impl Ble {
    /// Brings the Bluetooth keyboard up and starts announcing it.
    pub fn start() -> anyhow::Result<Self> {
        let device = BLEDevice::take();
        BLEDevice::set_device_name(NAME)?;
        // No screen and no way to confirm a code: hosts pair without one.
        device
            .security()
            .set_auth(AuthReq::Bond | AuthReq::Sc)
            .set_io_cap(SecurityIOCap::NoInputNoOutput)
            .resolve_rpa();

        let server = device.get_server();
        server.advertise_on_disconnect(true);
        server.on_connect(|server, desc| {
            let remembered = BLEDevice::take().bonded_addresses().unwrap_or_default();
            let known = remembered.iter().any(|address| *address == desc.id_address());
            // Normally only the remembered host gets in (anyone, if there is
            // none). While pairing is open it is the other way round: the
            // remembered host is kept out so that a new one can take the link.
            let welcome = if PAIRING_OPEN.load(Ordering::Relaxed) { !known } else { known || remembered.is_empty() };
            if !welcome {
                log::info!("ble: turned away {}", desc.address());
                let _ = server.disconnect(desc.conn_handle());
                return;
            }
            log::info!("ble: {} connected", desc.address());
            let _ = server.update_conn_params(desc.conn_handle(), INTERVAL_MIN, INTERVAL_MAX, LATENCY, TIMEOUT);
            post(Event::HostConnected);
        });
        server.on_disconnect(|desc, _reason| {
            log::info!("ble: {} disconnected", desc.address());
            post(Event::HostDisconnected);
        });
        server.on_authentication_complete(|_server, desc, result| match result {
            Ok(()) => {
                log::info!("ble: link to {} secured (remembered: {})", desc.address(), desc.bonded());
                // A new host has paired: only now is the old one forgotten.
                if desc.bonded() && PAIRING_OPEN.swap(false, Ordering::Relaxed) {
                    let device = BLEDevice::take();
                    for old in device.bonded_addresses().unwrap_or_default() {
                        if old != desc.id_address() {
                            let _ = device.delete_bond(&old);
                        }
                    }
                }
            }
            Err(e) => log::warn!("ble: pairing with {} failed: {:?}", desc.address(), e),
        });

        let mut hid = BLEHIDDevice::new(server);
        let input = hid.input_report(KEYBOARD_ID);
        let output = hid.output_report(KEYBOARD_ID);
        hid.manufacturer("usb-ble-bridge");
        // Vendor ID source 2 = USB; 0x1209 is the open-source ID block. The
        // library stores these numbers high byte first, hosts read them low
        // byte first, hence the swaps.
        hid.pnp(0x02, 0x1209u16.swap_bytes(), 0x0003u16.swap_bytes(), 0x0100u16.swap_bytes());
        hid.hid_info(0x00, 0x01);
        hid.report_map(REPORT_MAP);
        hid.set_battery_level(100);

        // The host sets the lock lights by writing one byte here.
        output.lock().on_write(|args| {
            if let Some(leds) = args.recv_data().first() {
                post(Event::Leds(*leds));
            }
        });

        let advertising = device.get_advertising();
        advertising.lock().scan_response(true).set_data(
            BLEAdvertisementData::new()
                .name(NAME)
                .appearance(APPEARANCE_KEYBOARD)
                .add_service_uuid(hid.hid_service().lock().uuid()),
        )?;
        advertising.lock().start()?;

        Ok(Self { device, input })
    }

    /// Sends the keyboard's current state to the host, if one is listening.
    pub fn send_keys(&self, report: &[u8; crate::usb::REPORT_LEN]) {
        self.input.lock().set_value(report).notify();
    }

    /// Whether a host is remembered. While none is, any host may pair.
    pub fn has_host(&self) -> bool {
        self.device.bonded_addresses().map(|hosts| !hosts.is_empty()).unwrap_or(false)
    }

    /// Whether a new host may pair right now: the button opened pairing, or
    /// no host is remembered.
    pub fn pairing_open(&self) -> bool {
        PAIRING_OPEN.load(Ordering::Relaxed) || !self.has_host()
    }

    /// Opens pairing for a new host. The current host is disconnected and
    /// kept out meanwhile, but stays remembered until a new one has paired.
    pub fn open_pairing(&mut self) {
        PAIRING_OPEN.store(true, Ordering::Relaxed);
        let server: &mut BLEServer = self.device.get_server();
        let links: Vec<u16> = server.connections().map(|desc| desc.conn_handle()).collect();
        for link in links {
            let _ = server.disconnect(link);
        }
        // Announcing restarts by itself when the link closes; this covers
        // the case where there was no link.
        let _ = self.device.get_advertising().lock().start();
    }

    /// Ends pairing without a new host: the remembered one is let in again.
    pub fn close_pairing(&mut self) {
        PAIRING_OPEN.store(false, Ordering::Relaxed);
    }
}
