//! Board wiring: the two pins this firmware uses, and nothing else.
//!
//! Set for the YD-ESP32-S3 and its copies (such as the "AI-S3"): two USB-C
//! ports, a BOOT button, and one addressable RGB light. The USB host port
//! needs no entry: on the ESP32-S3 it is always GPIO19 (D-) and GPIO20 (D+).

use core::ptr;
use core::sync::atomic::{AtomicBool, AtomicPtr, Ordering};

use esp_idf_svc::sys;
use esp_idf_svc::sys::led::*;

/// Pairing button, wired between the pin and ground (pressed = low).
/// GPIO0 is the BOOT button.
pub const BUTTON_PIN: i32 = 0;

/// Data pin of the RGB light (a WS2812). On this board it only reaches the
/// light once the solder pads marked "RGB" are bridged.
pub const LED_PIN: i32 = 48;
/// Colour of the light when on, as (red, green, blue) out of 255. Kept dim:
/// these lights are very bright.
pub const LED_COLOUR: (u32, u32, u32) = (0, 6, 6);

static LIGHT: AtomicPtr<led_strip_t> = AtomicPtr::new(ptr::null_mut());
static LIT: AtomicBool = AtomicBool::new(false);

pub fn init() {
    unsafe {
        sys::gpio_reset_pin(BUTTON_PIN);
        sys::gpio_set_direction(BUTTON_PIN, sys::gpio_mode_t_GPIO_MODE_INPUT);
        sys::gpio_set_pull_mode(BUTTON_PIN, sys::gpio_pull_mode_t_GPIO_PULLUP_ONLY);

        // Everything left at zero is the driver's default (WS2812 timing,
        // green-red-blue byte order).
        let strip = led_strip_config_t {
            strip_gpio_num: LED_PIN,
            max_leds: 1,
            ..Default::default()
        };
        let rmt = led_strip_rmt_config_t::default();
        let mut handle: led_strip_handle_t = ptr::null_mut();
        if led_strip_new_rmt_device(&strip, &rmt, &mut handle) == 0 {
            led_strip_clear(handle);
            LIGHT.store(handle, Ordering::Release);
        } else {
            log::warn!("board: could not start the light");
        }
    }
}

pub fn button_pressed() -> bool {
    unsafe { sys::gpio_get_level(BUTTON_PIN) == 0 }
}

pub fn set_led(on: bool) {
    let handle = LIGHT.load(Ordering::Acquire);
    // The light keeps its colour by itself; only changes are sent.
    if handle.is_null() || LIT.swap(on, Ordering::Relaxed) == on {
        return;
    }
    unsafe {
        if on {
            let (red, green, blue) = LED_COLOUR;
            led_strip_set_pixel(handle, 0, red, green, blue);
            led_strip_refresh(handle);
        } else {
            led_strip_clear(handle);
        }
    }
}
