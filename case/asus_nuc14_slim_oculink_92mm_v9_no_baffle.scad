// ASUS NUC 14 Pro Slim (NUC14RVK) - Custom Bottom Case Extension v9 (No Baffle)
// Perubahan dari v8:
// - Menghapus baffle penyekat OCuLink sepenuhnya agar tidak berpotensi menjepit atau
//   membatasi radius tekuk kabel ribbon OCuLink.
// - Mempertahankan:
//   * Outer retention flange + coakan rabbet atas (toolless, tanpa baut chassis)
//   * Fan 92mm bay 26mm (82.5x82.5mm, bore Ø88mm) + 4 kaki pijakan 6mm
//   * Jalur kabel PWM di belakang (+Y, x = +34 mm)
//   * Slot keluar kabel ribbon OCuLink di depan (-Y, x = +8 mm)

$fn = 48;

chassis_w = 117.0;
chassis_d = 112.0;
corner_r = 9.0;
wall = 2.2;
tol = 0.35;

flange_overhang = 2.2;
seat_depth = 5.0;

fan_frame = 92.0;
fan_hole_pitch = 82.5;
fan_bore = 88.0;
fan_bay_h = 26.0;

foot_h = 6.0;
foot_dia = 14.0;

routing_h = 10.0;
floor_t = 2.4;

// --- Posisi Kabel ---
pwm_slot_x = 34.0;       // Belakang (+Y)
pwm_slot_w = 12.0;
pwm_slot_h = 6.0;

oculink_slot_x = 8.0;    // Depan (-Y), sejajar M.2 2242
oculink_slot_w = 34.0;
oculink_slot_h = 12.0;

module rounded_rect(w, d, r) {
    hull() {
        for (sx = [-1, 1], sy = [-1, 1]) {
            translate([sx * (w/2 - r), sy * (d/2 - r), 0])
                circle(r = r);
        }
    }
}

module nuc14_v9_case() {
    total_h = floor_t + fan_bay_h + routing_h;
    inner_cavity_w = chassis_w - 2*wall + tol;
    inner_cavity_d = chassis_d - 2*wall + tol;

    difference() {
        union() {
            linear_extrude(height = total_h - seat_depth)
                rounded_rect(chassis_w, chassis_d, corner_r);

            translate([0, 0, total_h - seat_depth])
                linear_extrude(height = seat_depth)
                    rounded_rect(chassis_w + 2*flange_overhang, chassis_d + 2*flange_overhang, corner_r + flange_overhang);

            for (sx = [-1, 1], sy = [-1, 1]) {
                translate([sx * (chassis_w/2 - 12), sy * (chassis_d/2 - 12), -foot_h])
                    cylinder(h = foot_h + 0.1, d = foot_dia);
            }
        }

        translate([0, 0, floor_t])
            linear_extrude(height = total_h - seat_depth - floor_t + 0.2)
                rounded_rect(inner_cavity_w, inner_cavity_d, max(1.0, corner_r - wall));

        translate([0, 0, total_h - seat_depth])
            linear_extrude(height = seat_depth + 0.5)
                rounded_rect(chassis_w + tol, chassis_d + tol, corner_r);

        translate([0, 0, -foot_h - 0.2])
            cylinder(h = floor_t + foot_h + 0.5, d = fan_bore);

        for (sx = [-1, 1], sy = [-1, 1]) {
            translate([sx * fan_hole_pitch/2, sy * fan_hole_pitch/2, -foot_h - 0.2])
                cylinder(h = floor_t + foot_h + 0.5, d = 4.4);
        }

        // Jalur PWM di Belakang (+Y)
        translate([pwm_slot_x, chassis_d/2 + flange_overhang, total_h - seat_depth - 2.0])
            cube([pwm_slot_w, (wall + flange_overhang) * 4, pwm_slot_h], center = true);

        // Jalur kabel OCuLink di Depan (-Y) dekat M.2 2242
        translate([oculink_slot_x, -chassis_d/2 - flange_overhang, total_h - seat_depth/2])
            cube([oculink_slot_w, (wall + flange_overhang) * 4, oculink_slot_h], center = true);

        // Slot ventilasi samping (kiri & kanan)
        for (sx = [-1, 1], y_off = [-32 : 8 : 32]) {
            translate([sx * (chassis_w/2 + flange_overhang), y_off, floor_t + fan_bay_h + routing_h/2])
                cube([(wall + flange_overhang) * 3, 4.0, 5.5], center = true);
        }
    }

    // Rail penopang fan 92mm di luar rotor (tanpa baffle OCuLink)
    for (sx = [-1, 1]) {
        translate([sx * (fan_frame/2 + 2.0), 0, floor_t])
            cube([3.0, fan_frame, 4.0], center = true);
    }
}

nuc14_v9_case();
