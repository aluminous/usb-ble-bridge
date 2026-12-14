# Case for the YD-ESP32-S3 / AI-S3 board

A two-part printed box (base + snap-on lid) for the ESP32-S3 dev board that runs the bridge. It is made for the purple "AI-S3" clone of the VCC-GND YD-ESP32-S3, with the pin headers soldered pins-down.

- The header pins hang into a closed cavity under the board, so nothing on the desk can short them.
- One shared opening at the USB end takes both plugs: "USB" (left, native USB, keyboard) and "PWR" (right, the CH343 "UART"/"COM" port, power).
- BOOT is pressed through a flexing tongue in the lid. RST sits under a 1.3 mm pinhole with a guide tube.
- The RGB LED shows through a hole with a short light tube. A closed thin skin is an option.
- Nothing metal. There are no screw bosses or thick blocks near the antenna end.

Outside size with the default values: about 33.7 x 69.8 x 19.6 mm (W x L x H).

## Files

- `case.scad`: the whole model in one file, with no libraries. Set `part` at the top:
  - `assembly`: base, lifted lid, a board mock-up, and orange ghost plugs. Use it to check the design, not to print.
  - `base`: placed for printing.
  - `lid`: placed for printing, upside down.
  - `fit_test`: a short slice of the base (outline, header slots, posts, USB end wall) plus a 0.8 mm top template. Print this first.
  - `board`: the board mock-up on its own.
- Set `board_variant` to `"AI-S3"` (the default) or `"YD"`. The two boards place RST and BOOT differently (see below).

All three printable parts render in OpenSCAD 2021.01 as single closed solids (the fit test as two). That checks the geometry, not the fit: **no part has been printed**, and several board dimensions are estimates (see below). When rendering, the console prints the outside size, and a warning if the plug width is set wider than the port spacing.

![The case, lid lifted, with the board and two plugs](assembly.png)

## Coordinates

Look at the top of the board with the USB ports at the bottom. In the model:

- x runs from the left PCB edge (the 3V3 header column) toward the right.
- y runs from the USB-end PCB edge toward the antenna.
- z = 0 is the underside of the PCB.

All dimensions below use this frame.

## Dimensions and where they come from

Sources:

- **S1**: VCC-GND's dimension drawing, `5-public-YD-ESP32-S3-Hardware info/ESP32-S3-Metric.pdf` in https://github.com/vcc-gnd/YD-ESP32-S3. These are the printed dimension labels.
- **S2**: The same PDF. It is vector output from Altium, so I read pad and silkscreen coordinates straight from the drawing data. Accuracy is about ±0.1 mm. The outline in that drawing is 57.25 mm long, but the label says 57.15, so expect up to 0.1 mm of slop in y.
- **S3**: Espressif ESP32-S3-WROOM-1 datasheet. The module is 18 x 25.5 x 3.1 mm. I took these from the datasheet as I know it and did not fetch it again. The S2 silkscreen agrees: the module is 18.0 mm wide and 25.6 mm from its USB-side edge to the antenna tip.
- **S4**: WS2812B datasheet: 5.0 x 5.0 x 1.6 mm. The 5.0 x 5.0 outline matches S2.
- **P**: Scaled from the AI-S3 photo (`AI-S3 ESP32-S3 Dev Board Pic.jpg` in https://github.com/Xylopyrographer/BitsNThings), using the header pins as the scale. Accuracy is about ±0.4 mm.

### Measured from a source

| Parameter | Value (mm) | Source | What to measure with calipers |
|---|---|---|---|
| `pcb_w` | 27.94 | S1 | PCB width, long edge to long edge |
| `pcb_l` | 57.15 | S1 | PCB length, USB-end edge to module-end edge (the PCB only, not the module) |
| `board_total_l` | 63.39 | S1 | USB-end PCB edge to the antenna tip (the module overhangs the PCB by about 6.2) |
| `hdr_row_x` | 1.27 / 26.67 (25.40 apart) | S1 | Header column centres from the left edge |
| `hdr_first_y` | 1.91 | S1 | USB-end PCB edge to the centre of the nearest header pin |
| `usb_x` | 7.99 / 19.95 | S2 (P agrees within about 0.3) | Left PCB edge to the middle of each USB-C port |
| `mod_x0`, `mod_w` | 5.03, 18.0 | S2, S3 | Left PCB edge to the module's left side; module width |
| `mod_y0` | 37.90 | S2 | USB-end PCB edge to the module's USB-side edge |
| `mod_h` | 3.1 | S3 | PCB top to the top of the metal can |
| `led_xy` | 8.82, 18.41 | S2 (P gives 8.9, 18.4) | Centre of the 5x5 LED from the left edge and from the USB-end edge |
| `led_size`, `led_h` | 5.0, 1.6 | S2, S4 | LED body size and height |
| `btn_yd_rst` / `btn_yd_boot` | (19.13, 33.53) / (19.13, 28.27) | S2 | Only used for the YD board |

The header columns are 25.40 mm apart on centre (1.0 in), with 1.27 mm from each pin centre to the board edge. Reports say this clone is wider than Espressif's own DevKitC-1. I did not check the genuine DevKitC-1 spacing, so I can't confirm that. The AI-S3 photo gives a spacing between 25.4 and 25.5.

### Estimated: measure these before printing

| Parameter | Default (mm) | Basis | What to measure |
|---|---|---|---|
| `btn_ai_rst` | 16.90, 30.41 | P | Centre of the RST actuator (the left of the two side-by-side buttons) from the left edge and from the USB-end edge |
| `btn_ai_boot` | 21.90, 30.41 | P | Centre of the BOOT actuator (the right one), measured the same way |
| `btn_h` | 2.5 | guess (3x4 mm switches come 2.0 or 2.5 tall) | PCB top to the top of the BOOT actuator |
| `pcb_t` | 1.6 | typical | PCB thickness at an edge |
| `usb_w`, `usb_h` | 8.94, 3.26 | typical top-mount USB-C | Width of the metal shell; PCB top to the top of the shell |
| `usb_overhang` | 0.6 | P suggests 0.5–0.8; the YD silkscreen ends flush | How far the port fronts stick out past the PCB edge |
| `hdr_spacer_h` | 2.5 | standard header | PCB underside to the bottom of the black plastic strip |
| `hdr_pin_below` | 6.0 | standard header | Bottom of the plastic strip to the pin tip |
| `hdr_pin_above` | 2.0 | standard header plus solder | PCB top to the top of the pin stubs and solder |
| `plug_w`, `plug_h` | 12.5, 6.5 | your figure | Width and thickness of the plastic grip on **your two cables** |

**The AI-S3 is not the same layout as the YD board.** On the YD (VCC-GND drawing), RST and BOOT are stacked along the right side. On the AI-S3, they sit side by side: RST on the left, BOOT on the right, both at about y = 30.4. The LED, USB ports, headers and module line up between the photo and the YD drawing to within the photo's accuracy. Even so, measure the button positions on your board. A wrong BOOT position means the tongue misses the button.

## Before printing: checks that matter

1. **Plug width.** The two ports are only 11.96 mm apart on centre (S2). Two plugs with 12.5 mm grips cannot sit side by side on this board at all, case or no case. Measure the grips on both cables. Their two half-widths together must be under 11.96 mm, for example 11.5 + 11.5. If they aren't, use a slimmer cable or a short right-angle adapter for one of the ports. The case has one shared opening that is `plug_w` + 0.8 mm wider than the spacing between the two ports, so it never forces the plugs together. If `plug_w` is set narrow enough, the model splits the opening in two with a divider.
2. **Button height (`btn_h`).** The BOOT nub sits `btn_gap` (0.3 mm) above the actuator top. If your switch is taller than `btn_h`, the lid holds BOOT down permanently. The board then starts in download mode, or your firmware sees the pairing button held. If it is shorter, the press only feels longer, which is harmless. Check this first.
3. **Header length.** The floor sits 1.0 mm below the pin tips, assuming 2.5 + 6.0 mm. Longer pins need a larger `hdr_pin_below`.
4. **Print `fit_test` first.** It takes roughly 15–25 minutes. Use it to check:
   - The board drops into the frame, and the header pins go through the slots. The pins stick out below the frame, so hold it or rest it on a box edge.
   - The PCB sits on the posts, with the black header strips on the slotted strips.
   - Both cables plug fully into the ports through the end-wall opening, with the grips clear of the wall.
   - Lay the top template (the separate flat piece; the notch marks the USB end) over the header solder joints. The holes should be over the LED, the RST actuator and the BOOT actuator. If one is off, change the matching parameter.

## How the board is held

The PCB rests on four 3 mm posts under its bare underside:

- one between the two USB ports, clear of the USB shell legs;
- one in the middle;
- two under the module.

In the AI-S3 back photo, the underside has only traces, header joints and the USB shell legs, with no parts. Three pins in the lid press down on the module can and on the PCB between the ports, 0.1 mm off contact (`presser_gap`). The walls locate the board sideways with 0.3 mm clearance.

Pushing a plug in shoves the board toward the antenna. Two blocks stop the PCB end there, placed outside the antenna's width. Pulling a plug out is stopped by small tabs at the USB-end corners.

I chose posts over resting the board on the header plastic. The plastic strips have the pins coming straight out of their bottom, so a rail under them would need a pin slot with sub-millimetre lips. Posts are simpler and do not depend on how the headers were seated when soldered.

## Print settings

- 0.4 mm nozzle, 0.2 mm layers, PLA or PETG. A light or natural colour helps if you switch to the thin LED window.
- **Base:** prints as placed, floor down. No supports. The USB opening is open at the top, so it needs no bridge.
- **Lid:** prints as placed, upside down with the outer top face on the bed. No supports. The BOOT tongue is 1.0 mm thick (5 layers) and starts on the bed. The "USB"/"PWR" labels are engraved 0.4 mm into the bed side.
- At least 3 perimeters, so walls and lip print solid. 15–20 % infill is fine. The walls are mostly perimeters anyway.
- If the lid is too tight, lower `snap_d` (0 gives a plain friction fit) or raise `fit_clr`. If it is too loose, do the opposite.

## Assembly

1. Plug the cables into the board first, if your cable grips are long, or after it is in the base.
2. Lower the board into the base, pins first, USB end at the opening. It should sit on the posts with the header strips free.
3. Press the lid on. The tongue goes over BOOT, and the "USB"/"PWR" labels go over the ports. The lid snaps over the ridges on the two long sides. To open it, pry at a long side.
4. Check the BOOT press. You should feel the tongue travel a little before the switch clicks, and the switch should not be pressed at rest. Reset or power-cycle with the lid on and confirm the firmware starts normally, not in download mode. RST takes a paperclip through the pinhole.
5. Optional: stick small rubber feet on the bottom.

## Known limits and risks

- The model renders cleanly, but nothing has been printed or test-fitted against a real board.
- The AI-S3 button positions and every value in the "estimated" table are not measured on a real board.
- The two cables may physically clash at the ports (see check 1 above).
- The ports are 0.6 mm proud of the PCB by default (`usb_overhang`). If yours are flush, set 0. Otherwise the board can shift up to 0.9 mm toward the USB end.
- The USB-end presser fits in a gap of about 3.3 mm between the two receptacles, with about 0.5 mm to spare on each side. If your ports sit off from the drawing, move it (`presser_list`) or drop it.
- The antenna end has a 2.6 mm plastic wall and the 1.6 mm lid over it. Plastic this thin has little effect on the antenna, but keep metal and cables away from that end.
