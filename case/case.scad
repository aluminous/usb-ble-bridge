// Case for the YD-ESP32-S3 / "AI-S3" ESP32-S3 dev board (headers soldered, pins down).
// Single file, no libraries. See README.md for sources, what to measure, and print settings.
//
// Coordinate system (board frame, used everywhere below):
//   Look at the TOP of the board with the two USB-C ports at the bottom.
//   x = 0 at the left long edge (the 3V3 header column), x grows to the right.
//   y = 0 at the USB-end edge of the PCB, y grows toward the module/antenna.
//   z = 0 at the UNDERSIDE of the PCB, z grows up (component side).
//   Left port = "USB" (native ESP32-S3 USB), right port = "UART"/"COM" (CH343).

/* [Output] */
// What to render. base / lid / fit_test are placed in print orientation.
part = "assembly"; // [assembly, base, lid, fit_test, board]
// Which button layout. The purple AI-S3 has RST and BOOT side by side; the YD board has them stacked.
board_variant = "AI-S3"; // [AI-S3, YD]
// Lift of the lid in the assembly view (0 = closed).
explode = 14;
// Show the board mock-up and ghost USB plugs in the assembly view.
show_board = true;

/* ============================================================================
   BOARD DIMENSIONS - MEASURED FROM SOURCE
   [S1] vcc-gnd/YD-ESP32-S3, "5-public-YD-ESP32-S3-Hardware info/ESP32-S3-Metric.pdf",
        printed dimension labels.
   [S2] same PDF, coordinates read from the vector footprint/silkscreen data (+-0.1 mm).
   [S3] Espressif ESP32-S3-WROOM-1 datasheet: module 18 x 25.5 x 3.1 mm.
   [S4] Worldsemi WS2812B datasheet: 5.0 x 5.0 x 1.6 mm.
   Still verify with calipers: the AI-S3 is a different PCB layout from the YD.
   ========================================================================== */

// [S1] PCB width. Measure: across the two long edges.
pcb_w = 27.94;
// [S1] PCB length. Measure: USB-end edge to module-end edge of the PCB (not the module).
pcb_l = 57.15;
// [S1] USB-end PCB edge to the tip of the module antenna (module overhangs the PCB ~6.2 mm).
board_total_l = 63.39;
// [S1] Header column centres from the left edge (25.40 mm apart). Measure: pin-to-pin across
//      the board (outside-to-outside of two pins minus one pin width), and pin to PCB edge.
hdr_row_x = [1.27, 26.67];
// [S1] Centre of the header pin nearest the USB end, from the USB-end PCB edge.
hdr_first_y = 1.91;
hdr_pitch = 2.54;
hdr_count = 22;
// [S2] Centres of the two USB-C receptacles from the left edge (YD footprint; the AI-S3
//      photo agrees within ~0.3 mm). Measure: left PCB edge to the middle of each port.
usb_x = [7.99, 19.95];
// [S2] Module (metal can + antenna PCB) left edge x, width, and the y of its edge nearest USB.
mod_x0 = 5.03;
mod_w = 18.0;
mod_y0 = 37.90;
// [S3] Module height above the PCB top. Measure: PCB top to top of the metal can.
mod_h = 3.1;
// [S2] WS2812 RGB LED centre (YD footprint; AI-S3 photo gives 8.9, 18.4).
//      Measure: left PCB edge and USB-end PCB edge to the middle of the 5x5 LED.
led_xy = [8.82, 18.41];
// [S4] LED body size and height above the PCB.
led_size = 5.0;
led_h = 1.6;
// [S2] YD-ESP32-S3 button centres (stacked layout). Only used when board_variant = "YD".
btn_yd_rst = [19.13, 33.53];
btn_yd_boot = [19.13, 28.27];

/* ============================================================================
   BOARD DIMENSIONS - ESTIMATED, VERIFY BEFORE PRINTING
   ========================================================================== */

// [photo, +-0.4] AI-S3 button centres (side by side, RST left, BOOT right), scaled from the
//   AI-S3 photo using the header pins. Measure: left PCB edge to the middle of each black
//   actuator, and USB-end PCB edge to the actuator middles.
btn_ai_rst = [16.90, 30.41];
btn_ai_boot = [21.90, 30.41];
// [est] Height of the tactile switch top (actuator) above the PCB top. 3x4 mm SMD switches come
//   as 2.0 or 2.5 mm; 2.5 is the safe default (a too-low value would hold BOOT down all the time).
//   Measure: PCB top to top of the BOOT actuator.
btn_h = 2.5;
// [est] PCB thickness. Measure at a board edge.
pcb_t = 1.6;
// [est] USB-C receptacle width and height above the PCB (common top-mount 16-pin part).
//   Measure: width of the metal shell, and PCB top to the top of the shell.
usb_w = 8.94;
usb_h = 3.26;
// [est, photo] How far the receptacle front sticks out past the PCB edge (0 = flush).
//   The YD silkscreen ends at the edge; the AI-S3 photo suggests ~0.5-0.8 mm.
usb_overhang = 0.6;
// [est] Receptacle depth along y (mock-up only).
usb_len = 7.35;
// [est] Header plastic spacer height (standard 2.54 mm header: 2.5).
//   Measure: PCB underside to the bottom of the black plastic strip.
hdr_spacer_h = 2.5;
hdr_spacer_w = 2.5;
// [est] Pin length below the plastic spacer (standard header: 6.0).
//   Measure: bottom of plastic strip to pin tip.
hdr_pin_below = 6.0;
// [est] Pin + solder height above the PCB top (short end of a standard header: ~1.4 + solder).
hdr_pin_above = 2.0;
// [user value] USB-C plug overmold (the plastic grip) width and height. Measure your two cables.
plug_w = 12.5;
plug_h = 6.5;

/* [Fit and print] */
// Gap between PCB outline and inner walls (per side).
board_clr = 0.3;
// Extra gap around each plug overmold (per side).
plug_clr = 0.4;
// Gap between lid skirt and base lip (per side). Lower = tighter.
fit_clr = 0.2;
// Snap ridge height on the base lip (0 = plain friction fit).
snap_d = 0.4;
// Clearance between pin tips and the floor.
pin_clr = 1.0;
// Air above the module can.
top_clr = 0.6;
wall = 2.6;
floor_t = 1.6;
lid_t = 1.6;
// Lid skirt thickness (the base lip is wall - skirt_t - fit_clr thick).
skirt_t = 1.2;
// Height of the lid/base overlap.
lip_h = 3.0;
corner_r = 3.0;
// Under-board support posts (x, y). Keep them away from the USB shell legs under the board.
post_xy = [[13.97, 3.5], [13.97, 30.0], [9.0, 48.0], [19.0, 48.0]];
post_d = 3.0;
// Lid pressers that hold the board down: [x, y, z of the surface they rest on above z=0].
presser_list = [[9.0, 46.0, pcb_t + mod_h], [19.0, 46.0, pcb_t + mod_h], [13.97, 3.5, pcb_t]];
// The USB-end presser sits in a ~3.3 mm gap between the two receptacles: keep it at 2.0 or less.
presser_d = 2.0;
// Gap left between presser tips and the board (0 = touching).
presser_gap = 0.1;

/* [BOOT flexure button] */
tongue_w = 4.6;
tongue_len = 12.0;
// Thickness of the flexing tongue (lid is lid_t thick elsewhere).
tongue_t = 1.0;
// Slot width around the tongue.
slot_w = 0.7;
// How far the tongue continues past the button centre.
tongue_tip = 2.5;
nub_d = 2.4;
// Air between the nub and the BOOT actuator when not pressed.
btn_gap = 0.3;

/* [RST pinhole and LED window] */
rst_hole_d = 1.3;
rst_tube_od = 2.8;
// "hole" = open hole above the LED; "thin" = closed skin of led_skin mm (use light filament).
led_window = "hole"; // [hole, thin]
led_skin = 0.6;
led_hole_d = 4.2;
led_tube_od = 5.8;
led_tube_gap = 0.4;
// Engrave "USB" / "PWR" on the lid above the ports.
labels = true;
label_depth = 0.4;

$fn = 40;
eps = 0.01;

/* ============================================================================
   DERIVED VALUES
   ========================================================================== */
btn_rst = board_variant == "YD" ? btn_yd_rst : btn_ai_rst;
btn_boot = board_variant == "YD" ? btn_yd_boot : btn_ai_boot;
hdr_last_y = hdr_first_y + (hdr_count - 1) * hdr_pitch;

usb_cz = pcb_t + usb_h / 2;
plug_bot = usb_cz - plug_h / 2 - plug_clr;
plug_top = usb_cz + plug_h / 2 + plug_clr;
plug_half = plug_w / 2 + plug_clr;
usb_pitch = usb_x[1] - usb_x[0];
// One shared opening when there is no room for a printable divider between the plugs.
usb_combined = usb_pitch - 2 * plug_half < 1.2;
usb_open_x = usb_combined
    ? [[usb_x[0] - plug_half, usb_x[1] + plug_half]]
    : [[usb_x[0] - plug_half, usb_x[0] + plug_half], [usb_x[1] - plug_half, usb_x[1] + plug_half]];

z_floor = -(hdr_spacer_h + hdr_pin_below + pin_clr);      // floor top
z_bot = z_floor - floor_t;                                  // case bottom
z_ceil = max(pcb_t + mod_h + top_clr, plug_top, pcb_t + btn_h + btn_gap + 1.0,
             pcb_t + hdr_pin_above + 0.5);                  // lid underside
z_top = z_ceil + lid_t;                                     // case top

in_x0 = -board_clr;
in_x1 = pcb_w + board_clr;
in_y0 = -usb_overhang - board_clr;
in_y1 = board_total_l + board_clr;
out_x0 = in_x0 - wall;
out_x1 = in_x1 + wall;
out_y0 = in_y0 - wall;
out_y1 = in_y1 + wall;
lip_in = skirt_t + fit_clr;                                 // lip inset from outer face
lip_x0 = out_x0 + lip_in;
lip_x1 = out_x1 - lip_in;
snap_zc = z_ceil - lip_h / 2;
snap_y = [8, 50];
skirt_gap = 0.2;

// BOOT tongue: root toward the USB end, free end just past the button.
tongue_y1 = btn_boot[1] + tongue_tip;
tongue_y0 = tongue_y1 - tongue_len;
tongue_x0 = btn_boot[0] - tongue_w / 2;
tongue_x1 = btn_boot[0] + tongue_w / 2;

echo(str("Case outside: ", out_x1 - out_x0, " x ", out_y1 - out_y0, " x ", z_top - z_bot, " mm"));
echo(str("Lid underside ", z_ceil, " mm above PCB underside; floor ", -z_floor, " mm below it"));
if (plug_w > usb_pitch)
    echo(str("WARNING: plug_w ", plug_w, " mm is wider than the port spacing ", usb_pitch,
             " mm. Two such plugs touch each other no matter what the case does."));
assert(tongue_x1 + slot_w < in_x1, "BOOT tongue runs into the side wall");

/* ============================================================================
   HELPERS
   ========================================================================== */
module rrect(x0, y0, x1, y1, h, r) {
    rr = max(min(r, (x1 - x0) / 2 - eps, (y1 - y0) / 2 - eps), 0.2);
    hull() for (x = [x0 + rr, x1 - rr], y = [y0 + rr, y1 - rr])
        translate([x, y, 0]) cylinder(r = rr, h = h);
}

// Prism along y with a cross-section given as [x, z] points.
module prism_y(pts, y0, y1) {
    translate([0, y0, 0]) rotate([-90, 0, 0])
        linear_extrude(height = y1 - y0) polygon([for (p = pts) [p[0], -p[1]]]);
}

module box_xyz(x0, y0, z0, x1, y1, z1) {
    translate([x0, y0, z0]) cube([x1 - x0, y1 - y0, z1 - z0]);
}

// USB plug openings through the USB-end wall.
module usb_cut(ztop) {
    for (o = usb_open_x)
        box_xyz(o[0], out_y0 - 1, plug_bot, o[1], in_y0 + eps, ztop);
}

/* ============================================================================
   BASE
   ========================================================================== */
module base() {
    difference() {
        union() {
            translate([0, 0, z_bot])
                rrect(out_x0, out_y0, out_x1, out_y1, z_ceil - lip_h - z_bot, corner_r);
            translate([0, 0, z_ceil - lip_h - eps])
                rrect(lip_x0, out_y0 + lip_in, lip_x1, out_y1 - lip_in, lip_h + eps, corner_r - lip_in);
            if (snap_d > 0) {
                prism_y([[lip_x0 + eps, snap_zc - snap_d], [lip_x0 - snap_d, snap_zc],
                         [lip_x0 + eps, snap_zc + snap_d]], snap_y[0], snap_y[1]);
                prism_y([[lip_x1 - eps, snap_zc - snap_d], [lip_x1 + snap_d, snap_zc],
                         [lip_x1 - eps, snap_zc + snap_d]], snap_y[0], snap_y[1]);
            }
        }
        box_xyz(in_x0, in_y0, z_floor, in_x1, in_y1, z_ceil + 1);
        usb_cut(plug_top >= z_ceil - eps ? z_ceil + 1 : plug_top);
    }
    // Posts the PCB underside rests on (tops at z = 0).
    for (p = post_xy)
        translate([p[0], p[1], z_floor - eps]) cylinder(d = post_d, h = -z_floor + eps);
    // End stops behind the PCB at the module end, outside the antenna's x range.
    stop_y0 = pcb_l + board_clr;
    box_xyz(in_x0 - eps, stop_y0, z_floor - eps, mod_x0 - 1.0, stop_y0 + 2.0, pcb_t + 1.0);
    box_xyz(mod_x0 + mod_w + 1.0, stop_y0, z_floor - eps, in_x1 + eps, stop_y0 + 2.0, pcb_t + 1.0);
    // End stops at the USB-end corners (only needed when the ports stick out past the PCB).
    if (usb_overhang > 0.05) {
        lx = usb_open_x[0][0];
        rx = usb_open_x[len(usb_open_x) - 1][1];
        if (lx - in_x0 > 0.5)
            box_xyz(in_x0 - eps, in_y0 - eps, z_floor - eps, lx, -board_clr, pcb_t + 0.5);
        if (in_x1 - rx > 0.5)
            box_xyz(rx, in_y0 - eps, z_floor - eps, in_x1 + eps, -board_clr, pcb_t + 0.5);
    }
}

/* ============================================================================
   LID (modelled in place; flipped for printing)
   ========================================================================== */
module lid() {
    led_top = pcb_t + led_h;
    rst_top = pcb_t + btn_h;
    difference() {
        union() {
            translate([0, 0, z_ceil])
                rrect(out_x0, out_y0, out_x1, out_y1, lid_t, corner_r);
            // Skirt that covers the base lip from outside.
            translate([0, 0, z_ceil - lip_h + skirt_gap])
                difference() {
                    rrect(out_x0, out_y0, out_x1, out_y1, lip_h - skirt_gap + eps, corner_r);
                    translate([0, 0, -1])
                        rrect(lip_x0 - fit_clr, out_y0 + skirt_t, lip_x1 + fit_clr, out_y1 - skirt_t,
                              lip_h + 2, corner_r - skirt_t);
                }
            // Pressers that keep the board on its posts.
            for (p = presser_list)
                translate([p[0], p[1], p[2] + presser_gap])
                    cylinder(d = presser_d, h = z_ceil - p[2] - presser_gap + eps);
            // RST guide tube.
            translate([btn_rst[0], btn_rst[1], rst_top + 0.5])
                cylinder(d = rst_tube_od, h = z_ceil - rst_top - 0.5 + eps);
            // LED light tube.
            translate([led_xy[0], led_xy[1], led_top + led_tube_gap])
                cylinder(d = led_tube_od, h = z_ceil - led_top - led_tube_gap + eps);
        }
        // Snap grooves.
        if (snap_d > 0) {
            g = 0.15;
            prism_y([[lip_x0, snap_zc - snap_d - g], [lip_x0 - snap_d - g, snap_zc],
                     [lip_x0, snap_zc + snap_d + g]], snap_y[0] - 1, snap_y[1] + 1);
            prism_y([[lip_x1, snap_zc - snap_d - g], [lip_x1 + snap_d + g, snap_zc],
                     [lip_x1, snap_zc + snap_d + g]], snap_y[0] - 1, snap_y[1] + 1);
        }
        // Plug openings in the skirt.
        usb_cut(plug_top);
        // RST pinhole.
        translate([btn_rst[0], btn_rst[1], rst_top])
            cylinder(d = rst_hole_d, h = z_top - rst_top + 1, $fn = 24);
        // LED window.
        translate([led_xy[0], led_xy[1], led_top])
            cylinder(d = led_hole_d,
                     h = (led_window == "thin" ? z_top - led_skin : z_top + 1) - led_top);
        // BOOT tongue: U-shaped slot through the lid...
        difference() {
            box_xyz(tongue_x0 - slot_w, tongue_y0, z_ceil - 1, tongue_x1 + slot_w, tongue_y1 + slot_w, z_top + 1);
            box_xyz(tongue_x0, tongue_y0 - 1, z_ceil - 2, tongue_x1, tongue_y1, z_top + 2);
        }
        // ...and thinned from the inside so it flexes (top surface stays flat on the bed).
        box_xyz(tongue_x0 - slot_w, tongue_y0 - 1.0, z_ceil - eps, tongue_x1 + slot_w, tongue_y1 + slot_w,
                z_top - tongue_t);
        // Labels.
        if (labels)
            for (i = [0, 1])
                translate([usb_x[i], 7.0, z_top - label_depth])
                    linear_extrude(height = label_depth + 1)
                        text(i == 0 ? "USB" : "PWR", size = 3.2, halign = "center", valign = "center");
    }
    // Plunger nub under the free end of the tongue.
    nub_z0 = pcb_t + btn_h + btn_gap;
    translate([btn_boot[0], btn_boot[1], nub_z0])
        cylinder(d = nub_d, h = z_top - tongue_t - nub_z0 + eps);
}

/* ============================================================================
   FIT TEST
   A short ring of the base from just under the header spacers to just above the PCB, with a thin
   floor slotted for the header pins, plus the full-height USB end wall. Prints quickly and checks
   board outline, header rows, post height and plug openings. Pins stick out below it: hold it in
   your hand or set it on a box edge.
   Next to it: a 0.8 mm top template that sits on the header solder joints and shows where the
   LED, RST and BOOT holes of the lid land.
   ========================================================================== */
fit_floor_t = 1.0;
z_s0 = -hdr_spacer_h - fit_floor_t;

module fit_frame() {
    intersection() {
        base();
        union() {
            box_xyz(out_x0 - 1, out_y0 - 1, z_s0, out_x1 + 1, out_y1 + 1, pcb_t + 1.0);
            box_xyz(out_x0 - 1, out_y0 - 1, z_s0, out_x1 + 1, in_y0 + 0.5, z_ceil);
        }
    }
    // Open floor: a strip under each header row plus a cross bar under each post.
    translate([0, 0, z_s0]) difference() {
        union() {
            for (x = hdr_row_x)
                box_xyz(x - 3.0, hdr_first_y - 2.0, 0, x + 3.0, hdr_last_y + 2.0, fit_floor_t);
            for (p = post_xy)
                box_xyz(in_x0 - eps, p[1] - 1.5, 0, in_x1 + eps, p[1] + 1.5, fit_floor_t);
        }
        for (x = hdr_row_x)
            box_xyz(x - 0.8, hdr_first_y - 1.0, -1, x + 0.8, hdr_last_y + 1.0, fit_floor_t + 1);
    }
}

module top_template() {
    t = 0.8;
    len_y = mod_y0 - 1.5;
    difference() {
        box_xyz(-0.5, 0, 0, pcb_w + 0.5, len_y, t);
        for (x = hdr_row_x, i = [0 : hdr_count - 1])
            if (hdr_first_y + i * hdr_pitch < len_y - 1.2)
                translate([x, hdr_first_y + i * hdr_pitch, -1]) cylinder(d = 2.0, h = t + 2, $fn = 20);
        translate([led_xy[0], led_xy[1], -1]) cylinder(d = led_hole_d, h = t + 2);
        translate([btn_rst[0], btn_rst[1], -1]) cylinder(d = 2.0, h = t + 2, $fn = 20);
        translate([btn_boot[0], btn_boot[1], -1]) cylinder(d = nub_d, h = t + 2, $fn = 20);
        // Notch marks the USB end.
        translate([pcb_w / 2, 0, -1]) cylinder(d = 3, h = t + 2);
    }
}

/* ============================================================================
   BOARD MOCK-UP (for the assembly view only)
   ========================================================================== */
module board_mock() {
    color("purple") cube([pcb_w, pcb_l, pcb_t]);
    // Module: metal can (approx. 18 mm long) then the thin antenna part.
    color("silver") box_xyz(mod_x0, mod_y0, pcb_t, mod_x0 + mod_w, mod_y0 + 18, pcb_t + mod_h);
    color("dimgray") box_xyz(mod_x0, mod_y0 + 18, pcb_t, mod_x0 + mod_w, board_total_l, pcb_t + 0.8);
    for (x = usb_x)
        color("lightgray") box_xyz(x - usb_w / 2, -usb_overhang, pcb_t, x + usb_w / 2,
                                   -usb_overhang + usb_len, pcb_t + usb_h);
    for (x = hdr_row_x) {
        color("black") box_xyz(x - hdr_spacer_w / 2, hdr_first_y - hdr_pitch / 2, -hdr_spacer_h,
                               x + hdr_spacer_w / 2, hdr_last_y + hdr_pitch / 2, 0);
        for (i = [0 : hdr_count - 1])
            color("gold") translate([x - 0.32, hdr_first_y + i * hdr_pitch - 0.32, -hdr_spacer_h - hdr_pin_below])
                cube([0.64, 0.64, hdr_spacer_h + hdr_pin_below + pcb_t + hdr_pin_above]);
    }
    color("white") translate([led_xy[0] - led_size / 2, led_xy[1] - led_size / 2, pcb_t])
        cube([led_size, led_size, led_h]);
    for (b = [btn_rst, btn_boot]) {
        bw = board_variant == "YD" ? [4, 3] : [3, 4];
        color("beige") translate([b[0] - bw[0] / 2, b[1] - bw[1] / 2, pcb_t]) cube([bw[0], bw[1], btn_h - 0.5]);
        color("black") translate([b[0], b[1], pcb_t]) cylinder(d = 1.6, h = btn_h);
    }
}

module plug_ghosts() {
    for (x = usb_x)
        color("orange", 0.35) box_xyz(x - plug_w / 2, -usb_overhang - 25, usb_cz - plug_h / 2,
                                      x + plug_w / 2, -usb_overhang, usb_cz + plug_h / 2);
}

/* ============================================================================
   PART SELECTOR
   ========================================================================== */
if (part == "base") {
    translate([0, 0, -z_bot]) base();
} else if (part == "lid") {
    translate([0, 0, z_top]) rotate([180, 0, 0]) lid();
} else if (part == "fit_test") {
    translate([0, 0, -z_s0]) fit_frame();
    translate([out_x1 + 6, 0, 0]) top_template();
} else if (part == "board") {
    board_mock();
} else {
    color("steelblue") base();
    color("lightsteelblue", 0.6) translate([0, 0, explode]) lid();
    if (show_board) { board_mock(); plug_ghosts(); }
}
