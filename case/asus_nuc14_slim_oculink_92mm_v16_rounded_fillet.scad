// ASUS NUC 14 Pro Slim (NUC14RVK) - Custom Bottom Case Extension v16 (Smooth Curved Fillet Rim)
// Perbaikan dari v15:
// - Mengganti transisi patah/chamfer bawah flange dengan kurva fillet mulus (rounded cove, R = 3.2 mm)
//   di sekeliling 360° bibir atas sehingga lebih kuat menahan beban & bebas sudut konsentrasi tegangan.
// - Bibir rabbet atas tetap utuh 360°, tanpa baffle OCuLink, PWM di +Y, OCuLink di -Y.

$fn = 64;

chassis_w = 117.0;
chassis_d = 112.0;
corner_r = 9.0;
wall = 2.2;
tol = 0.35;

flange_overhang = 2.2;
seat_depth = 5.0;
fillet_h = 3.2;          // Tinggi kurva fillet melengkung mulus di bawah flange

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

module nuc14_v16_rounded_fillet() {
    total_h = floor_t + fan_bay_h + routing_h; // 41.4 mm
    rabbet_bottom_z = total_h - seat_depth;    // 36.4 mm
    fillet_start_z = rabbet_bottom_z - fillet_h; // 33.2 mm
    inner_cavity_w = chassis_w - 2*wall + tol;
    inner_cavity_d = chassis_d - 2*wall + tol;

    difference() {
        union() {
            // Dinding utama dari lantai hingga awal kurva fillet
            linear_extrude(height = fillet_start_z + 0.05)
                rounded_rect(chassis_w, chassis_d, corner_r);

            // Transisi kurva rounded (quarter-ellipse / circular fillet) 16 segmen mulus
            steps = 16;
            for (i = [0 : steps - 1]) {
                t0 = i / steps;
                t1 = (i + 1) / steps;
                // Kurva halus dari vertikal (tangent vertikal di bawah) melengkung ke luar ke bibir flange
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

            // Bibir flange atas utuh 360 derajat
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

        // Bore Ø88mm + 4 lubang baut kipas tembus penuh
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

        // Slot ventilasi samping (kiri & kanan) di bawah kurva fillet agar tidak memotong lengkungan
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

nuc14_v16_rounded_fillet();
