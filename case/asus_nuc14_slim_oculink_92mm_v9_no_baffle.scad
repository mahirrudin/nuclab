// ASUS NUC 14 Pro Slim (NUC14RVK) - Custom Bottom Case Extension v14 (Closed Top Rim)
// Perbaikan dari v9:
// - Bibir rabbet & outer flange atas kini TERSAMBUNG PENUH 360° (closed bridge di atas slot OCuLink).
// - Slot ribbon OCuLink (-Y, x = +8 mm) dan slot PWM (+Y, x = +34 mm) diturunkan ke zona routing
//   tepat di bawah bibir rabbet sehingga bibir atas tidak terputus dan lebih kokoh menahan NUC.
// - Tetap tanpa baffle OCuLink (sesuai keputusan sebelumnya).

$fn = 64;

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

routing_h = 13.0;       // Dinaikkan 3mm agar ada jembatan atas yang kuat di atas slot OCuLink
floor_t = 2.4;

// --- Posisi Kabel (di bawah bibir rabbet agar rim atas tersambung penuh) ---
pwm_slot_x = 34.0;       // Belakang (+Y)
pwm_slot_w = 12.0;
pwm_slot_h = 5.5;

oculink_slot_x = 8.0;    // Depan (-Y), sejajar M.2 2242, tanpa baffle
oculink_slot_w = 34.0;
oculink_slot_h = 7.5;    // Cukup lega untuk kabel pita OCuLink & konektor, menyisakan bridge atas utuh

module rounded_rect(w, d, r) {
    hull() {
        for (sx = [-1, 1], sy = [-1, 1]) {
            translate([sx * (w/2 - r), sy * (d/2 - r), 0])
                circle(r = r);
        }
    }
}

module nuc14_v14_closed_rim() {
    total_h = floor_t + fan_bay_h + routing_h; // 41.4 mm
    rabbet_bottom_z = total_h - seat_depth;    // 36.4 mm
    inner_cavity_w = chassis_w - 2*wall + tol;
    inner_cavity_d = chassis_d - 2*wall + tol;

    difference() {
        union() {
            linear_extrude(height = rabbet_bottom_z)
                rounded_rect(chassis_w, chassis_d, corner_r);

            translate([0, 0, rabbet_bottom_z])
                linear_extrude(height = seat_depth)
                    rounded_rect(chassis_w + 2*flange_overhang, chassis_d + 2*flange_overhang, corner_r + flange_overhang);

            for (sx = [-1, 1], sy = [-1, 1]) {
                translate([sx * (chassis_w/2 - 12), sy * (chassis_d/2 - 12), -foot_h])
                    cylinder(h = foot_h + 0.1, d = foot_dia);
            }
        }

        translate([0, 0, floor_t])
            linear_extrude(height = rabbet_bottom_z - floor_t + 0.2)
                rounded_rect(inner_cavity_w, inner_cavity_d, max(1.0, corner_r - wall));

        // Coakan rabbet atas utuh 360 derajat
        translate([0, 0, rabbet_bottom_z])
            linear_extrude(height = seat_depth + 0.5)
                rounded_rect(chassis_w + tol, chassis_d + tol, corner_r);

        // Lubang airflow 92mm (Ø88mm)
        translate([0, 0, -foot_h - 0.2])
            cylinder(h = floor_t + foot_h + 0.5, d = fan_bore);

        // 4 Lubang baut fan 92mm (82.5 x 82.5 mm)
        for (sx = [-1, 1], sy = [-1, 1]) {
            translate([sx * fan_hole_pitch/2, sy * fan_hole_pitch/2, -foot_h - 0.2])
                cylinder(h = floor_t + foot_h + 0.5, d = 4.4);
        }

        // Jalur PWM di Belakang (+Y), berada di bawah rabbet (Z = 29.0 .. 34.5 mm)
        translate([pwm_slot_x, chassis_d/2 + flange_overhang, rabbet_bottom_z - 1.9 - pwm_slot_h/2])
            cube([pwm_slot_w, (wall + flange_overhang) * 4, pwm_slot_h], center = true);

        // Jalur kabel OCuLink di Depan (-Y), berada di bawah rabbet (Z = 27.5 .. 35.0 mm)
        // Menyisakan bridge dinding atas 1.4mm + seluruh rabbet 5.0mm (total 6.4mm) utuh di atasnya!
        translate([oculink_slot_x, -chassis_d/2 - flange_overhang, rabbet_bottom_z - 1.4 - oculink_slot_h/2])
            cube([oculink_slot_w, (wall + flange_overhang) * 4, oculink_slot_h], center = true);

        // Slot ventilasi samping (kiri & kanan) di zona routing bawah rabbet
        for (sx = [-1, 1], y_off = [-32 : 8 : 32]) {
            translate([sx * (chassis_w/2 + flange_overhang), y_off, rabbet_bottom_z - 4.5])
                cube([(wall + flange_overhang) * 3, 4.0, 4.5], center = true);
        }
    }

    // Rail penopang fan 92mm di luar rotor
    for (sx = [-1, 1]) {
        translate([sx * (fan_frame/2 + 2.0), 0, floor_t])
            cube([3.0, fan_frame, 4.0], center = true);
    }
}

nuc14_v14_closed_rim();
