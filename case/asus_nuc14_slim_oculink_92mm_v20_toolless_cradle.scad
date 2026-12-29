// ASUS NUC 14 Pro Slim (NUC14RVK) - Custom Bottom Case Extension v20 (Toolless Slip-Fit + Port Cutouts)
// Kombinasi v16 + v19 sesuai foto IMG_3634 & IMG_3635:
// - Outer flange overhang (+2.2 mm -> 121.4 x 116.4 mm) dengan kurva rounded fillet (R = 3.2 mm)
//   agar dinding rabbet tetap tebal (2.2 mm) dan kuat memeluk NUC (117 x 112 mm) TANPA BAUT.
// - Coakan rabbet dalam (117.35 x 112.35 mm, dalam 4.5 mm) untuk duduk slip-fit.
// - Bibir rabbet + flange dipotong khusus di jalur port depan (-Y) & belakang (+Y),
//   sementara ke-4 sudut dan sisi kiri-kanan tetap utuh mengunci bodi NUC.

$fn = 64;

chassis_w = 117.0;
chassis_d = 112.0;
corner_r = 9.0;
wall = 2.2;
tol = 0.35;

flange_overhang = 2.2;   // Pelebaran luar agar dinding rabbet tebal 2.2 mm (memeluk NUC tanpa baut)
seat_depth = 4.5;        // Kedalaman NUC masuk ke rabbet
fillet_h = 3.2;          // Kurva rounded mulus di bawah flange

fan_frame = 92.0;
fan_hole_pitch = 82.5;
fan_bore = 88.0;
fan_bay_h = 26.0;

foot_h = 6.0;
foot_dia = 14.0;

routing_h = 13.0;
floor_t = 2.4;

pwm_slot_x = 34.0;
pwm_slot_w = 12.0;
pwm_slot_h = 5.5;

oculink_slot_x = 8.0;
oculink_slot_w = 34.0;
oculink_slot_h = 7.5;

// Lebar jendela port di bibir atas (menyisakan pelukan sudut kiri-kanan ~16-18 mm per sisi)
front_port_window_w = 78.0;   // Depan (-Y): Power + 2x USB-A + USB-C (IMG_3635)
rear_port_window_w = 94.0;    // Belakang (+Y): 2x HDMI + USB + LAN + TB + DC-IN + Louver (IMG_3634)

module rounded_rect(w, d, r) {
    hull() {
        for (sx = [-1, 1], sy = [-1, 1]) {
            translate([sx * (w/2 - r), sy * (d/2 - r), 0])
                circle(r = r);
        }
    }
}

module nuc14_v20_toolless_cradle() {
    total_h = floor_t + fan_bay_h + routing_h;   // 41.4 mm
    rabbet_bottom_z = total_h - seat_depth;      // 36.9 mm
    fillet_start_z = rabbet_bottom_z - fillet_h; // 33.7 mm
    inner_cavity_w = chassis_w - 2*wall + tol;
    inner_cavity_d = chassis_d - 2*wall + tol;

    difference() {
        union() {
            // Badan utama hingga awal kurva rounded
            linear_extrude(height = fillet_start_z + 0.05)
                rounded_rect(chassis_w, chassis_d, corner_r);

            // Kurva rounded mulus (16 segmen) ke flange luar
            steps = 16;
            for (i = [0 : steps - 1]) {
                t0 = i / steps;
                t1 = (i + 1) / steps;
                e0 = 1 - cos(t0 * 90);
                e1 = 1 - cos(t1 * 90);
                z0 = fillet_start_z + fillet_h * sin(t0 * 90);
                z1 = fillet_start_z + fillet_h * sin(t1 * 90);
                hull() {
                    translate([0, 0, z0])
                        linear_extrude(height = 0.02)
                            rounded_rect(chassis_w + 2*flange_overhang*e0, chassis_d + 2*flange_overhang*e0, corner_r + flange_overhang*e0);
                    translate([0, 0, z1])
                        linear_extrude(height = 0.02)
                            rounded_rect(chassis_w + 2*flange_overhang*e1, chassis_d + 2*flange_overhang*e1, corner_r + flange_overhang*e1);
                }
            }

            // Bibir luar pelindung rabbet (121.4 x 116.4 mm)
            translate([0, 0, rabbet_bottom_z])
                linear_extrude(height = seat_depth)
                    rounded_rect(chassis_w + 2*flange_overhang, chassis_d + 2*flange_overhang, corner_r + flange_overhang);

            // 4 kaki pijakan bawah
            for (sx = [-1, 1], sy = [-1, 1]) {
                translate([sx * (chassis_w/2 - 12), sy * (chassis_d/2 - 12), -foot_h])
                    cylinder(h = foot_h + 0.1, d = foot_dia);
            }
        }

        // Rongga dalam utama
        translate([0, 0, floor_t])
            linear_extrude(height = rabbet_bottom_z - floor_t + 0.2)
                rounded_rect(inner_cavity_w, inner_cavity_d, max(1.0, corner_r - wall));

        // Coakan rabbet dalam tempat NUC masuk tanpa baut (117.35 x 112.35 mm)
        translate([0, 0, rabbet_bottom_z])
            linear_extrude(height = seat_depth + 0.5)
                rounded_rect(chassis_w + tol, chassis_d + tol, corner_r);

        // Jendela port depan (-Y, IMG_3635): memotong rabbet & flange di jalur port depan, menyisakan pelukan sudut
        translate([0, -chassis_d/2 - flange_overhang, rabbet_bottom_z + seat_depth/2])
            cube([front_port_window_w, (wall + flange_overhang) * 4, seat_depth + 1.0], center = true);

        // Jendela port belakang (+Y, IMG_3634): memotong rabbet & flange di jalur port & louver belakang
        translate([0, chassis_d/2 + flange_overhang, rabbet_bottom_z + seat_depth/2])
            cube([rear_port_window_w, (wall + flange_overhang) * 4, seat_depth + 1.0], center = true);

        // Bore Ø88mm + 4 lubang baut kipas tembus penuh
        translate([0, 0, -foot_h - 0.2])
            cylinder(h = floor_t + foot_h + 0.5, d = fan_bore);

        for (sx = [-1, 1], sy = [-1, 1]) {
            translate([sx * fan_hole_pitch/2, sy * fan_hole_pitch/2, -foot_h - 0.2])
                cylinder(h = floor_t + foot_h + 0.5, d = 4.4);
        }

        // Slot OCuLink di depan (-Y), tepat di bawah rabbet
        translate([oculink_slot_x, -chassis_d/2 - flange_overhang, rabbet_bottom_z - 1.4 - oculink_slot_h/2])
            cube([oculink_slot_w, (wall + flange_overhang) * 4, oculink_slot_h], center = true);

        // Slot PWM di belakang (+Y), tepat di bawah rabbet
        translate([pwm_slot_x, chassis_d/2 + flange_overhang, rabbet_bottom_z - 1.9 - pwm_slot_h/2])
            cube([pwm_slot_w, (wall + flange_overhang) * 4, pwm_slot_h], center = true);

        // Slot ventilasi samping (kiri & kanan) di bawah kurva rounded
        for (sx = [-1, 1], y_off = [-32 : 8 : 32]) {
            translate([sx * (chassis_w/2 + flange_overhang), y_off, fillet_start_z - 2.6])
                cube([(wall + flange_overhang) * 3, 4.0, 4.2], center = true);
        }
    }

    // Rail penopang kipas 92mm
    for (sx = [-1, 1]) {
        translate([sx * (fan_frame/2 + 2.0), 0, floor_t])
            cube([3.0, fan_frame, 4.0], center = true);
    }
}

nuc14_v20_toolless_cradle();
