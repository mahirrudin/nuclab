// ASUS NUC 14 Pro Slim (NUC14RVK) - Custom Bottom Case Extension v19 (Segmented Rabbet Rim)
// Perbaikan dari v18:
// - Rabbet seat (3.5 mm) DIKEMBALIKAN, tetapi dipotong/bersegmen mengikuti keepout port depan (-Y) & belakang (+Y).
// - Tetap flush 117.0 x 112.0 mm (tanpa overhang), tanpa baffle OCuLink.
// - Sudut & sisi kiri-kanan tetap punya bibir rabbet penahan agar NUC terkunci & tidak geser.

$fn = 64;

chassis_w = 117.0;
chassis_d = 112.0;
corner_r = 9.0;
wall = 2.2;
tol = 0.35;

seat_depth = 3.5;        // Tinggi bibir rabbet yang dipotong di area port
fan_frame = 92.0;
fan_hole_pitch = 82.5;
fan_bore = 88.0;
fan_bay_h = 26.0;

foot_h = 6.0;
foot_dia = 14.0;

routing_h = 11.0;
floor_t = 2.4;

pwm_slot_x = 34.0;
pwm_slot_w = 12.0;
pwm_slot_h = 5.0;

oculink_slot_x = 8.0;
oculink_slot_w = 34.0;
oculink_slot_h = 7.0;

module rounded_rect(w, d, r) {
    hull() {
        for (sx = [-1, 1], sy = [-1, 1]) {
            translate([sx * (w/2 - r), sy * (d/2 - r), 0])
                circle(r = r);
        }
    }
}

module nuc14_v19_segmented_rabbet() {
    total_h = floor_t + fan_bay_h + routing_h; // 39.4 mm
    rabbet_z0 = total_h - seat_depth;          // 35.9 mm
    inner_cavity_w = chassis_w - 2*wall + tol;
    inner_cavity_d = chassis_d - 2*wall + tol;

    difference() {
        union() {
            // Badan utama + bibir rabbet flush 117.0 x 112.0 mm
            linear_extrude(height = total_h)
                rounded_rect(chassis_w, chassis_d, corner_r);

            // 4 kaki pijakan bawah
            for (sx = [-1, 1], sy = [-1, 1]) {
                translate([sx * (chassis_w/2 - 12), sy * (chassis_d/2 - 12), -foot_h])
                    cylinder(h = foot_h + 0.1, d = foot_dia);
            }
        }

        // Rongga dalam (di bawah rabbet)
        translate([0, 0, floor_t])
            linear_extrude(height = rabbet_z0 - floor_t + 0.2)
                rounded_rect(inner_cavity_w, inner_cavity_d, max(1.0, corner_r - wall));

        // Coakan rabbet duduk NUC (3.5 mm)
        translate([0, 0, rabbet_z0])
            linear_extrude(height = seat_depth + 0.5)
                rounded_rect(chassis_w + tol, chassis_d + tol, corner_r);

        // --- Potongan Rabbet Depan (-Y, IMG_3635): Power + 2x USB-A 10G + USB-C 20G ---
        for (x_off = [-34, -14, 6, 26], w_cut = [12, 16, 16, 13]) {
            translate([x_off, -chassis_d/2, rabbet_z0 + seat_depth/2])
                cube([15.0, wall * 4, seat_depth + 1.0], center = true);
        }

        // --- Potongan Rabbet Belakang (+Y, IMG_3634): HDMI + USB-A + 2.5G LAN + TB + DC-IN ---
        for (x_off = [-40, -22, -4, 14, 30, 44]) {
            translate([x_off, chassis_d/2, rabbet_z0 + seat_depth/2])
                cube([14.0, wall * 4, seat_depth + 1.0], center = true);
        }

        // Bore Ø88mm + 4 lubang baut kipas tembus penuh
        translate([0, 0, -foot_h - 0.2])
            cylinder(h = floor_t + foot_h + 0.5, d = fan_bore);

        for (sx = [-1, 1], sy = [-1, 1]) {
            translate([sx * fan_hole_pitch/2, sy * fan_hole_pitch/2, -foot_h - 0.2])
                cylinder(h = floor_t + foot_h + 0.5, d = 4.4);
        }

        // Slot OCuLink (-Y) & PWM (+Y) di bawah rabbet
        translate([oculink_slot_x, -chassis_d/2, rabbet_z0 - 5.4])
            cube([oculink_slot_w, wall * 3.0, oculink_slot_h], center = true);

        translate([pwm_slot_x, chassis_d/2, rabbet_z0 - 5.4])
            cube([pwm_slot_w, wall * 3.0, pwm_slot_h], center = true);

        // Slot ventilasi samping (kiri & kanan)
        for (sx = [-1, 1], y_off = [-36 : 8 : 36]) {
            translate([sx * (chassis_w/2), y_off, rabbet_z0 - 4.6])
                cube([wall * 3.0, 4.5, 4.2], center = true);
        }
    }

    // Rail penopang kipas 92mm
    for (sx = [-1, 1]) {
        translate([sx * (fan_frame/2 + 2.0), 0, floor_t])
            cube([3.0, fan_frame, 4.0], center = true);
    }
}

nuc14_v19_segmented_rabbet();
