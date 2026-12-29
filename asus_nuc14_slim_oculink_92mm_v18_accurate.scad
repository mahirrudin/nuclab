// ASUS NUC 14 Pro Slim (NUC14RVK) - Custom Bottom Case Extension v18 (Accurate Photo-Matched)
// Berdasarkan foto IMG_3634 (belakang) & IMG_3635 (depan):
// - Tidak ada bibir/rabbet naik ke bodi atas (seat_depth = 0.0 mm, flush butt-joint 117.0 x 112.0 mm).
// - Seluruh port depan (Power, 2x USB-A 10G, USB-C 20G) dan belakang (2x HDMI, USB-A, 2.5G LAN, 2x TB, DC-IN)
//   100% bebas halangan.
// - Bagian belakang (+Y) diberi coakan relief louver bawah + jalur ribbon OCuLink/PWM di zona bawah.
// - Tetap tanpa baffle OCuLink, kipas 92mm (Ø88mm bore, pitch 82.5mm, lubang Ø4.4mm), 4 kaki 6mm.

$fn = 64;

chassis_w = 117.0;
chassis_d = 112.0;
corner_r = 9.0;
wall = 2.2;
tol = 0.35;

fan_frame = 92.0;
fan_hole_pitch = 82.5;
fan_bore = 88.0;
fan_bay_h = 26.0;

foot_h = 6.0;
foot_dia = 14.0;

routing_h = 11.0;        // Tinggi ruang routing di bawah bottom plate NUC
floor_t = 2.4;

// Slot kabel di zona bawah (tidak menyentuh permukaan atas Z = total_h)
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

module nuc14_v18_accurate() {
    total_h = floor_t + fan_bay_h + routing_h; // 39.4 mm
    inner_cavity_w = chassis_w - 2*wall + tol;
    inner_cavity_d = chassis_d - 2*wall + tol;

    difference() {
        union() {
            // Badan utama flush 117.0 x 112.0 mm (tanpa flange & tanpa rabbet naik)
            linear_extrude(height = total_h)
                rounded_rect(chassis_w, chassis_d, corner_r);

            // 4 kaki pijakan bawah
            for (sx = [-1, 1], sy = [-1, 1]) {
                translate([sx * (chassis_w/2 - 12), sy * (chassis_d/2 - 12), -foot_h])
                    cylinder(h = foot_h + 0.1, d = foot_dia);
            }
        }

        // Rongga dalam (menyisakan bibir atas rata 2.2 mm untuk menumpu bottom plate NUC)
        translate([0, 0, floor_t])
            linear_extrude(height = total_h - floor_t - 1.2)
                rounded_rect(inner_cavity_w, inner_cavity_d, max(1.0, corner_r - wall));

        // Lubang akses/airflow atas tipis (untuk kabel OCuLink & PWM tembus ke bawah NUC)
        translate([oculink_slot_x, -18, total_h - 1.3])
            cube([oculink_slot_w, 24.0, 1.5], center = true);
        translate([pwm_slot_x, 26, total_h - 1.3])
            cube([pwm_slot_w, 16.0, 1.5], center = true);

        // Bore Ø88mm + 4 lubang baut kipas tembus penuh
        translate([0, 0, -foot_h - 0.2])
            cylinder(h = floor_t + foot_h + 0.5, d = fan_bore);

        for (sx = [-1, 1], sy = [-1, 1]) {
            translate([sx * fan_hole_pitch/2, sy * fan_hole_pitch/2, -foot_h - 0.2])
                cylinder(h = floor_t + foot_h + 0.5, d = 4.4);
        }

        // Slot OCuLink di depan (-Y), berada di bawah tepi atas (Z = 27.0 .. 34.0 mm)
        translate([oculink_slot_x, -chassis_d/2, total_h - 8.9])
            cube([oculink_slot_w, wall * 3.0, oculink_slot_h], center = true);

        // Slot PWM di belakang (+Y), berada di bawah louver bawah
        translate([pwm_slot_x, chassis_d/2, total_h - 8.9])
            cube([pwm_slot_w, wall * 3.0, pwm_slot_h], center = true);

        // Kisi ventilasi samping (kiri & kanan) sejajar zona routing
        for (sx = [-1, 1], y_off = [-36 : 8 : 36]) {
            translate([sx * (chassis_w/2), y_off, total_h - 6.0])
                cube([wall * 3.0, 4.5, 4.2], center = true);
        }
    }

    // Rail penopang kipas 92mm
    for (sx = [-1, 1]) {
        translate([sx * (fan_frame/2 + 2.0), 0, floor_t])
            cube([3.0, fan_frame, 4.0], center = true);
    }
}

nuc14_v18_accurate();
