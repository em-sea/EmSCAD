/*
- Script Name: EmSCAD Enamel Pin Panel
- Description: Parametric pin panel with optional pin and clip cutouts to connect panels and provide spacing in shadow boxes. Print grid at 50% sparse infill density, 0-1 bottom shell layers, no top layers, and 5+ wall loops (enough to span frame).
- Repository: https://github.com/em-sea/EmSCAD/
- Copyright (C) 2026 em-sea
- SPDX-License-Identifier: GPL-3.0-or-later
*/

/* [Select Shapes] */
generate_panel = true;
generate_connectors = true;

/* [Panel Config (sizes in mm)] */
// Outer panel width
panel_x = 137.5; // 0.1
// Outer panel length
panel_y = 176.5; // 0.1
// Outer panel thickness
panel_max_z = 10; // 0.1
// Thickness of the pin backing layer
panel_min_z = 1; // 0.1
// Width of the panel support frame
panel_frame = 5; // 0.1
panel_rounding = 1; // 0.1

/* [Pin Options (sizes in mm)] */
// Enable or disable pin and clip cutouts
use_connectors = true;
pin_core_width = 2.6; // 0.01
pin_sides = 120; // [3:1:120]
pin_min_z = 15; // 0.01
pin_inset = 0.18; // 0.01

/* [Futzing] */
// Increases the cutout diameter
pin_clearance = 0.2; // 0.01
// Reduces clip thickness and height, bounded by frame size
clip_clearance = 0.1; // 0.01
// Used for some minimum shape dimension
nozzle_size = 0.6; // 0.01

/* [Hidden] */
EPSILON = 0.02;
$fn = 120;

pin_length = max(pin_min_z, panel_max_z);

module PlaceTransformed(pos, rot) {
    translate(pos)
        rotate(rot)
            children();
}

module Round2D(rad) {
    if (rad > 0) {
        offset(r = rad)
            offset(r = -rad)
                children();
    } else {
        children();
    }
}

module RoundedCube(width, length, height, rad) {
    safe_width = max(nozzle_size, width - rad * 2);
    safe_length = max(nozzle_size, length - rad * 2);
    safe_height = max(nozzle_size, height);
    linear_extrude(height = safe_height, center = false) {
        offset(r = max(0, rad)) {
            square([safe_width, safe_length], center = true);
        }
    }
}

module CreateBoard() {
    pocket_x = panel_x - 2 * panel_frame;
    pocket_y = panel_y - 2 * panel_frame;
    pocket_z = max(nozzle_size, panel_max_z - panel_min_z + EPSILON);
    difference() {
        color("Navy")
            RoundedCube(panel_x, panel_y, panel_max_z, panel_rounding);
        color("SteelBlue")
            translate([0, 0, panel_min_z])
                RoundedCube(pocket_x, pocket_y, pocket_z, panel_rounding);
    }
}

module CreatePin(cutout = false) {
    clear = cutout ? max(0, pin_clearance) : 0;
    core_radius = max(nozzle_size / 2, (pin_core_width / 2) / cos(180 / max(3, pin_sides)));
    hole_diameter = max(nozzle_size, (core_radius + clear) * 2);
    pin_height = max(nozzle_size, pin_length);
    stop_height = max(nozzle_size, pin_length - panel_max_z - pin_inset);

    rotate([-90, 0, 0]) {
        translate([0, 0, EPSILON])
            color("Gold")
                cylinder(h = pin_height, d = hole_diameter, $fn = pin_sides, center = true);
        if (!cutout) {
            color("Goldenrod")
                translate([0, 0, -pin_length / 2])
                    cylinder(
                        h = stop_height,
                        d = hole_diameter * 2,
                        $fn = pin_sides,
                        center = false
                    );
        }
    }
}

module CreateClip(cutout = false) {
    base_thick = min(panel_frame, panel_max_z) / 2;
    max_clear = max(0, base_thick / 2 - nozzle_size);
    clear = cutout ? 0 : min(max(0, clip_clearance), max_clear);
    thickness = max(nozzle_size, base_thick - clear * 2);
    rounding = cutout ? 0 : thickness / 4;
    clip_x = max(nozzle_size, panel_frame * 2);
    clip_y = max(nozzle_size, panel_frame);
    clip_z = max(nozzle_size, panel_max_z / 2 - clear * 2);
    inner_x = max(0, clip_x - thickness * 2);
    inner_y = max(0, clip_y - thickness);

    color("Teal")
        translate([-clip_x / 2, -clip_y / 2, -clip_z / 2])
            linear_extrude(height = clip_z)
                Round2D(rounding)
                    polygon([
                        [0, 0],
                        [clip_x, 0],
                        [clip_x, clip_y],
                        [clip_x - thickness, clip_y],
                        [clip_x - thickness, thickness],
                        [thickness, thickness],
                        [thickness, clip_y],
                        [0, clip_y]
                    ]);
}

module PlaceItems(items) {
    for (item = items) {
        PlaceTransformed(item[0], item[1])
            children();
    }
}

module CreatePins(cutout = false) {
    half_x = panel_x / 2;
    half_y = panel_y / 2;
    quarter_x = half_x / 2;
    quarter_y = half_y / 2;
    top_corner_offset = pin_core_width * 1.5;
    top_corner_x = half_x - top_corner_offset;
    top_corner_y = half_y - top_corner_offset;
    top_z = panel_max_z * 0.75;
    inset_z = panel_max_z - pin_inset - pin_length / 2;

    clips = [
        for (sx = [-1, 1], offset_y = [0, -quarter_y, quarter_y])
            [[sx * half_x, offset_y, top_z], [-90, 0, 0]],
        for (sy = [-1, 1], offset_x = [0, -quarter_x, quarter_x])
            [[offset_x, sy * half_y, top_z], [-90, 0, 90]]
    ];

    pins = [
        for (sx = [-1, 1])
            [[sx * top_corner_x, top_corner_y, inset_z], [90, 0, 0]]
    ];

    PlaceItems(clips)
        CreateClip(cutout);

    PlaceItems(pins)
        CreatePin(cutout);
}

// Do The Things
if (generate_panel) {
    difference() {
        CreateBoard();
        if (use_connectors) {
            color("Crimson")
                CreatePins(true);
        }
    }

    if ($preview && use_connectors) {
        color("LightGrey", alpha = 0.45)
            CreatePins(false);
    }
}

if (generate_connectors) {
    translate([-panel_frame * 2.5, -panel_y / 2 - panel_frame, panel_max_z / 4])
        CreateClip();
    translate([pin_core_width * 3, -panel_y / 2 - panel_frame, pin_length / 2])
        rotate([90, 0, 0])
            CreatePin();
}

echo(str("Panel: ", panel_x, " x ", panel_y, " x ", panel_max_z, " mm | Pin length: ", pin_length, " mm"));
