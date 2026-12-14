//! USB host side: finds a keyboard on the USB port and reads its keys.
//!
//! This sits on Espressif's C host stack and its HID class driver. The
//! keyboard is put into "boot protocol", where every keyboard sends the
//! same 8-byte report: modifiers, a reserved byte, and up to six keys.

use core::ffi::c_void;
use core::ptr;

use esp_idf_svc::sys::hid::*;
use esp_idf_svc::sys::{esp, EspError};

use crate::{post, Event};

/// Length of a boot-protocol keyboard report.
pub const REPORT_LEN: usize = 8;

/// Starts the USB host stack and the HID driver. Keyboards that are plugged
/// in from now on arrive as [`Event::UsbInterface`].
pub fn start() -> anyhow::Result<()> {
    let host = usb_host_config_t {
        skip_phy_setup: false,
        intr_flags: esp_idf_svc::sys::ESP_INTR_FLAG_LEVEL1 as _,
        ..Default::default()
    };
    esp!(unsafe { usb_host_install(&host) })?;

    // The host stack does its work inside this call.
    std::thread::Builder::new()
        .name("usb-host".into())
        .stack_size(4096)
        .spawn(|| loop {
            let mut flags = 0u32;
            unsafe { usb_host_lib_handle_events(u32::MAX, &mut flags) };
        })?;

    let driver = hid_host_driver_config_t {
        create_background_task: true,
        task_priority: 5,
        stack_size: 4096,
        core_id: 0,
        callback: Some(on_device),
        callback_arg: ptr::null_mut(),
    };
    esp!(unsafe { hid_host_install(&driver) })?;
    Ok(())
}

/// One HID interface of a newly plugged-in device. A keyboard often has
/// several (keys, media keys, vendor extras); each arrives separately.
unsafe extern "C" fn on_device(handle: hid_host_device_handle_t, event: hid_host_driver_event_t, _arg: *mut c_void) {
    if event == hid_host_driver_event_t_HID_HOST_DRIVER_EVENT_CONNECTED {
        // Talking to the device is not allowed from inside this callback,
        // so the main loop does it (see `attach`).
        post(Event::UsbInterface(handle as usize));
    }
}

/// Takes the interface into use if it is a keyboard. Returns whether it was.
pub fn attach(handle: usize) -> Result<bool, EspError> {
    let handle = handle as hid_host_device_handle_t;
    let mut params = hid_host_dev_params_t::default();
    esp!(unsafe { hid_host_device_get_params(handle, &mut params) })?;
    let boot_keyboard = params.sub_class as u32 == hid_subclass_t_HID_SUBCLASS_BOOT_INTERFACE as u32
        && params.proto as u32 == hid_protocol_t_HID_PROTOCOL_KEYBOARD as u32;
    if !boot_keyboard {
        return Ok(false);
    }

    let config = hid_host_device_config_t {
        callback: Some(on_interface),
        callback_arg: ptr::null_mut(),
    };
    unsafe {
        esp!(hid_host_device_open(handle, &config))?;
        esp!(hid_class_request_set_protocol(handle, hid_report_protocol_t_HID_REPORT_PROTOCOL_BOOT))?;
        // Report only on change. Some keyboards refuse this; it is optional.
        let _ = hid_class_request_set_idle(handle, 0, 0);
        esp!(hid_host_device_start(handle))?;
    }
    Ok(true)
}

unsafe extern "C" fn on_interface(handle: hid_host_device_handle_t, event: hid_host_interface_event_t, _arg: *mut c_void) {
    #[allow(non_upper_case_globals)]
    match event {
        hid_host_interface_event_t_HID_HOST_INTERFACE_EVENT_INPUT_REPORT => {
            let mut data = [0u8; 64];
            let mut len = 0usize;
            let read = hid_host_device_get_raw_input_report_data(handle, data.as_mut_ptr(), data.len(), &mut len);
            if read == 0 && len >= REPORT_LEN {
                let mut report = [0u8; REPORT_LEN];
                report.copy_from_slice(&data[..REPORT_LEN]);
                post(Event::Keys(report));
            }
        }
        hid_host_interface_event_t_HID_HOST_INTERFACE_EVENT_DISCONNECTED => {
            hid_host_device_close(handle);
            post(Event::KeyboardGone);
        }
        hid_host_interface_event_t_HID_HOST_INTERFACE_EVENT_TRANSFER_ERROR => {
            log::warn!("usb: transfer error");
        }
        _ => {}
    }
}

/// Sets the keyboard's lock lights (bit 0 Num Lock, 1 Caps Lock, 2 Scroll Lock).
pub fn set_leds(handle: usize, leds: u8) {
    let mut leds = leds;
    let result = esp!(unsafe {
        hid_class_request_set_report(
            handle as hid_host_device_handle_t,
            hid_report_type_t_HID_REPORT_TYPE_OUTPUT as u8,
            0,
            &mut leds,
            1,
        )
    });
    if let Err(e) = result {
        log::warn!("usb: could not set the lock lights: {e}");
    }
}
