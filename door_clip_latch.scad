// ============================================================
// Door Clip Latch
//
// Snap latch for the top edge of a door that is hinged at the
// bottom and lies OVER the front of its frame. Two parts, each
// on a 40 mm base with two countersunk screws:
//   - the CLIP, a springy C-ring, screws up into the underside
//     of the top of the opening, inside, with its mouth facing out;
//   - the STRIKER screws to the back of the door. Its head snaps
//     into the clip when the door closes.
// The ring's axis is vertical, so the door can sit a little high
// or low, and the small arc of a closing door doesn't bind.
//
// The idea is from "Door Clip Latch wall mount" by Nick Esselman
// on Printables. The geometry here is new. There the clip faces
// the door; here it hangs from the top, because an overlay door
// leaves no room between its back and the front of the frame.
//
// Standalone: no external dependencies.
//
// COORDINATES: the origin is the centre of the C-ring. X runs along
// the width of the door and +Y points out, toward the door. Parts
// print on z = 0. In part = "both", z = 0 is the underside of the
// top of the opening, and the latch hangs below it.
//
// All units: millimeters.
//
// STRENGTH: both parts are flat profiles, so the arms bend and the
// striker head is pulled inside the layers, never across them. By
// calculation (PLA, E = 3000 MPa), 0.7 mm of grip takes about 32 N
// (3 kg) to open and strains the arms about 0.8 %. For a softer or
// firmer latch change grip, 0.5 to 0.9. When shut, the arms are not
// bent, so they don't lose their spring over time.
//
// SCREWS: countersunk chipboard screws, 90 degree heads. All the
// wood is 15.2 mm thick.
//   - Clip: 5 x 30 mm, head 9.72 mm. Its base is 18 mm thick, so
//     they go 12.4 mm into the top. Drill 3 mm pilot holes.
//   - Striker: 4 x 16 mm, head 7.75 mm. They go 10 mm into the door.
//     Drill 2 mm pilot holes. Its holes are too small for the
//     5 x 30 mm screws, which would come out of the front.
//
// FITTING: snap the parts together. Screw the striker to the door
// with its top edge striker_drop (6 mm) below the top of the
// opening: the head rises about 3 mm as the door swings. Close the door, mark the clip's holes, and screw it up.
//
// PRINTING: PLA, as laid out, no supports. Solid, so that the arms
// are all perimeter.
//
// ORCA: printer="Qidi Q2 0.4 nozzle @Q2 0.4" process="0.20mm Standard @Qidi Q2"
// ORCA: filament="SUNLU PLA+ 2.0 @Q2 0.4" brim_type=no_brim layer_height=0.2
// ORCA: wall_loops=4 sparse_infill_density=100%
// ============================================================

/* [Part] */
// exploded: both parts on the bed. both: latched, as fitted.
part = "exploded";   // [exploded, both, clip, striker]

/* [Base] */
base_l       = 40;    // Length of both bases, along the door's width
screw_x      = 13.5;  // Screw holes, from the centre
screw_d      = 5.5;   // Clip: hole for a 5 mm screw
screw_head_d = 10.5;  // Clip: countersunk head, 90 degrees
str_screw_d  = 4.5;   // Striker: hole for a 4 mm screw
str_head_d   = 8.25;  // Striker: countersunk head, 90 degrees
tab_depth    = 13;    // Clip base, front to back
plate_t      = 6;     // Striker base thickness

/* [Clip] */
ring_d       = 26;    // C-ring, to the middle of the arm
arm_t        = 3;     // Arm thickness
clip_h       = 18;    // Ring height
clip_base_h  = 18;    // Base thickness, under the screw heads
mouth_angle  = 50;    // Half-angle of the mouth, to the middle of the bead
root_angle   = 38;    // Half-angle of the ring that is joined to the base
bead_r       = 2.4;   // Rounded arm tips

/* [Striker] */
grip         = 0.7;   // How far each arm must spring open
striker_h    = 14;    // Height of plate and head
neck_w       = 9;     // Neck behind the head
nose_w       = 6;     // Front of the head
lead_angle   = 33;    // Nose taper, from the closing direction
seat_gap     = 0.1;   // Gap between beads and head when latched
plate_gap    = 2;     // Gap between beads and plate when latched
striker_drop = 6;     // Top of the opening to the top of the striker

/* [Quality] */
$fa = 1;     // Minimum angle per facet
$fs = 0.4;   // Minimum facet length (mm), matched to the 0.4 mm nozzle

/* [Hidden] */
BED   = 270;   // Qidi Q2
MAX_Z = 256;
GAP   = 5;     // Between the parts on the bed
EPS   = 0.01;
HEAD_R = 1;    // Rounding of the head's corners

// ============================================================
// DERIVED
// ============================================================
ring_r    = ring_d / 2;
ring_in   = ring_r - arm_t / 2;
ring_out  = ring_r + arm_t / 2;

bead_x    = ring_r * sin(mouth_angle);
bead_y    = ring_r * cos(mouth_angle);
mouth_w   = 2 * (bead_x - bead_r);
head_w    = mouth_w + 2 * grip;

tab_front = -ring_out * cos(root_angle);
tab_back  = tab_front - tab_depth;
tab_mid   = (tab_front + tab_back) / 2;

// The head's back flanks run at 45 degrees along x + y = flank, seat_gap off the beads.
flank     = bead_x + bead_y - sqrt(2) * (bead_r + seat_gap);
head_x    = head_w / 2 - HEAD_R;
head_y    = flank - sqrt(2) * HEAD_R - head_x;
nose_x    = nose_w / 2 - HEAD_R;
nose_y    = head_y - (head_x - nose_x) / tan(lead_angle);

plate_y   = bead_y + bead_r + plate_gap;   // Plate face; the back of the door is at plate_y + plate_t

csk       = (screw_head_d - screw_d) / 2;    // Countersink depth, clip
str_csk   = (str_head_d - str_screw_d) / 2;  // Countersink depth, striker

exploded_y = plate_y + plate_t - nose_y + HEAD_R + GAP + bead_y + bead_r - tab_back;

echo(str("mouth ", mouth_w, ", head ", head_w, ", depth behind the door ", plate_y + plate_t - tab_back,
         ", clip screws ", plate_y + plate_t - tab_mid, " behind the door"));

// ============================================================
// CHECKS
// ============================================================
assert(base_l <= BED && exploded_y <= BED && max(clip_h, clip_base_h, striker_h) <= MAX_Z, "Too big for the Qidi Q2.");
assert(part == "exploded" || part == "both" || part == "clip" || part == "striker", str("Unknown part: ", part));
assert(mouth_w > neck_w + 2, "The neck needs at least 1 mm each side in the mouth.");
assert(head_w / 2 + 1 < ring_in && nose_y - HEAD_R - 1 > -ring_in, "The head doesn't fit inside the ring.");
assert(screw_x + screw_head_d / 2 <= base_l / 2 && screw_head_d < tab_depth && str_head_d < striker_h,
       "The screw heads don't fit on the base.");
assert(norm([screw_x, tab_mid]) - screw_head_d / 2 > ring_out + 1, "The screw heads are too close to the ring.");
assert(csk <= clip_base_h - 2 && str_csk <= plate_t - 2, "Less than 2 mm left under the screw heads.");

// ============================================================
// MODULES
// ============================================================

// Rounds the inside corners of a 2D shape.
module fillet(r) { offset(r = -r) offset(r = r) children(); }

module ring_2d() {
    difference() {
        circle(r = ring_out);
        circle(r = ring_in);
        far = 2 * ring_out;
        polygon([[0, 0], [far * tan(mouth_angle), far], [-far * tan(mouth_angle), far]]);
    }
    for (s = [-1, 1]) translate([s * bead_x, bead_y]) circle(r = bead_r);
}

// Base of the clip, hollowed for the ring.
module base_2d() {
    difference() {
        translate([0, tab_mid]) offset(r = 1) square([base_l - 2, tab_depth - 2], center = true);
        circle(r = ring_in);
    }
}

// Print orientation: the face that goes against the top of the opening is on the bed.
module clip() {
    difference() {
        union() {
            linear_extrude(clip_h, convexity = 6) fillet(0.8) { ring_2d(); base_2d(); }
            linear_extrude(clip_base_h, convexity = 6) base_2d();
        }
        for (s = [-1, 1]) translate([s * screw_x, tab_mid, 0]) {
            translate([0, 0, -EPS]) cylinder(d = screw_d, h = clip_base_h + 2 * EPS);
            translate([0, 0, clip_base_h - csk]) cylinder(d1 = screw_d, d2 = screw_head_d, h = csk + EPS);
        }
    }
}

module head_2d() {
    hull() {
        for (s = [-1, 1]) {
            translate([s * head_x, head_y]) circle(r = HEAD_R);
            translate([s * nose_x, nose_y]) circle(r = HEAD_R);
        }
        translate([-neck_w / 2, head_y]) square([neck_w, flank - neck_w / 2 - head_y]);
    }
    translate([-neck_w / 2, head_y]) square([neck_w, plate_y - head_y + 1]);
}

// A circle with a 45 degree roof, cut off just above the circle: prints on its side without drooping.
module teardrop_2d(r) {
    top = 1.1 * r;
    circle(r = r);
    polygon([[-r * cos(45), r * sin(45)], [r * cos(45), r * sin(45)],
             [r * sqrt(2) - top, top], [top - r * sqrt(2), top]]);
}

module striker() {
    difference() {
        linear_extrude(striker_h, convexity = 6) fillet(2) {
            head_2d();
            translate([0, plate_y + plate_t / 2]) offset(r = 1) square([base_l - 2, plate_t - 2], center = true);
        }
        // Screws go in from the head side, into the door.
        for (s = [-1, 1]) translate([s * screw_x, plate_y, striker_h / 2]) rotate([90, 0, 0]) {
            translate([0, 0, -plate_t - EPS]) linear_extrude(plate_t + 2 * EPS) teardrop_2d(str_screw_d / 2);
            hull() {
                translate([0, 0, -str_csk]) linear_extrude(EPS) teardrop_2d(str_screw_d / 2);
                linear_extrude(EPS) teardrop_2d(str_head_d / 2);
            }
        }
    }
}

// ============================================================
// RENDER
// ============================================================
if (part == "exploded") {
    translate([0, -exploded_y / 2 - tab_back, 0]) clip();
    translate([0, exploded_y / 2 - plate_y - plate_t, 0]) striker();
} else if (part == "both") {
    rotate([0, 180, 0]) clip();
    translate([0, 0, -striker_drop - striker_h]) striker();
} else if (part == "clip") {
    clip();
} else {
    striker();
}
