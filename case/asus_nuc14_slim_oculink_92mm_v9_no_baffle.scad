// ASUS NUC 14 Pro Slim (NUC14RVK) - Custom Bottom Case Extension v15 (Seamless Closed Rim)
// Perbaikan dari v14:
// - Menghilangkan celah bayangan / seam di garis merah (sambungan flange & rabbet atas)
//   dengan transisi chamfer 45° (1.5 mm) yang menyatu mulus ke outer flange 360°.
// - Bibir rabbet atas tetap utuh 360°, tanpa baffle OCuLink, PWM di +Y, OCuLink di -Y.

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

routing_h = 13.0;
floor_t = 2.4;

pwm_slot_x = 34.0;
pwm_slot_w = 12.0;
pwm_slot_h = 5.5;

oculink_slot_x = 8.0;
oculink_slot_w = 34.0;
oculink_slot_h = 7.5;

module rounded_rect(w, d, r) {
    hull() {
        for (sx = [-1, 1], sy = [-1, 1]) {
            translate([sx * (w/2 - r), sy * (d/2 - r), 0])
                circle(r = r);
        }
    }
}

module nuc14_v15_seamless() {
    total_h = floor_t + fan_bay_h + routing_h; // 41.4 mm
    rabbet_bottom_z = total_h - seat_depth;    // 36.4 mm
    chamfer_h = 1.5;
    inner_cavity_w = chassis_w - 2*wall + tol;
    inner_cavity_d = chassis_d - 2*wall + tol;

    difference() {
        union() {
            // Dinding utama menyatu hingga rabbet_bottom_z
            linear_extrude(height = rabbet_bottom_z)
                rounded_rect(chassis_w, chassis_d, corner_r);

            // Chamfer 45 deg menyatu mulus ke outer flange (menghilangkan celah/seam visual)
            translate([0, 0, rabbet_bottom_z - chamfer_h])
                hull() {
                    linear_extrude(height = 0.05)
                        rounded_rect(chassis_w, chassis_d, corner_r);
                    translate([0, 0, chamfer_h - 0.05])
                        linear_extrude(height = 0.05)
                            rounded_rect(chassis_w + 2*flange_overhang, chassis_d + 2*flange_overhang, corner_r + flange_overhang);
                }

            // Flange atas utuh 360 derajat
            translate([0, 0, rabbet_bottom_z])
                linear_extrude(height = seat_depth)
                    rounded_rect(chassis_w + 2*flange_overhang, chassis_d + 2*flange_overhang, corner_r + flange_overhang);

            // 4 kaki pijakan bawah
            for (sx = [-1, 1], sy = [-1, 1]) {
                translate([sx * (chassis_w/2 - 12), sy * (chassis_d/2 - 12), -foot_h])
                    cylinder(h = foot_h + 0.1, d = foot_dia);
            }
        }

        // Rongga dalam menyatu hingga bawah rabbet
        translate([0, 0, floor_t])
            linear_extrude(height = rabbet_bottom_z - floor_t + 0.2)
                rounded_rect(inner_cavity_w, inner_cavity_d, max(1.0, corner_r - wall));

        // Rabbet duduk NUC 14 Pro Slim (utuh 360 derajat)
        translate([0, 0, rabbet_bottom_z])
            linear_extrude(height = seat_depth + 0.5)
                rounded_rect(chassis_w + tol, chassis_d + tol, corner_r);

        // Bore Ø88mm + 4 lubang baut kipas
        translate([0, 0, -foot_h - 0.2])
            cylinder(h = floor_t + foot_h + 0.5, d = fan_bore);

        for (sx = [-1, 1], sy = [-1, 1]) {
            translate([sx * fan_hole_pitch/2, sy * fan_hole_pitch/2, -foot_h - 0.2])
                cylinder(h = floor_t + foot_h + 0.5, d = 4.4);
        }

        // Slot PWM (+Y) & OCuLink (-Y) di bawah rabbet
        translate([pwm_slot_x, chassis_d/2 + flange_overhang, rabbet_bottom_z - 1.9 - pwm_slot_h/2])
            cube([pwm_slot_w, (wall + flange_overhang) * 4, pwm_slot_h], center = true);

        translate([oculink_slot_x, -chassis_d/2 - flange_overhang, rabbet_bottom_z - 1.4 - oculink_slot_h/2])
            cube([oculink_slot_w, (wall + flange_overhang) * 4, oculink_slot_h], center = true);

        // Slot ventilasi samping
        for (sx = [-1, 1], y_off = [-32 : 8 : 32]) {
            translate([sx * (chassis_w/2 + flange_overhang), y_off, rabbet_bottom_z - 4.5])
                cube([(wall + flange_overhang) * 3, 4.0, 4.5], center = true);
        }
    }

    // Rail penopang kipas 92mm
    for (sx = [-1, 1]) {
        translate([sx * (fan_frame/2 + 2.0), 0, floor_t])
            cube([3.0, fan_frame, 4.0], center = true);
    }
}

nuc14_v15_seamless();
