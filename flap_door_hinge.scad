// ============================================================
// Flap Door Hinge, for a cabinet door that folds down
//
// Made for turning a drawer into a door. The door covers the front
// edges of the cabinet, and its bottom edge is flush with the
// underside of the bottom board. The hinge goes under that joint:
//   - the DOOR leaf screws up into the door's bottom edge. The edge
//     is too narrow for a screw head next to a knuckle, so the
//     screws are beyond the ends of the knuckle row;
//   - the CABINET leaf screws up into the underside of the bottom
//     board, with short screws that stay inside it.
//
// Three parts: cabinet leaf (3 knuckles), door leaf (2) and a pin.
//
// Standalone: no external dependencies.
//
// COORDINATES, as printed: X along the door, Y = 0 at the joint
// between cabinet (-Y) and door (+Y), and the face that goes against
// the wood at z = 0. The pin's axis is at y = 0, z = leaf_t. As
// fitted, the hinge hangs upside down under the wood.
//
// All units: millimeters.
//
// SPACE: the hinge hangs 10 mm below the cabinet and reaches 30 mm
// back from the door. Keep clear of the legs. It turns from 0 (shut)
// to 180 degrees and has no stop: the door comes to rest on the
// floor, or needs a chain or a stay.
//
// SCREWS: countersunk chipboard screws, 90 degree heads.
//   - Door leaf: 5 x 30 mm, head 9.72 mm. They go 25 mm into the
//     door's edge. Drill 3 mm pilot holes, or the edge can split.
//   - Cabinet leaf: 4 x 16 mm, head 7.75 mm. They go 11 mm into the
//     15.2 mm board. Drill 2 mm pilot holes. Its holes are too small
//     for the 5 x 30 mm screws, which would come through the board.
//
// ASSEMBLY: push the pin through the knuckles along the groove, and
// glue it in the two OUTER knuckles only.
//
// PRINTING: PLA, as laid out, no supports, solid. The layers run
// along the pin and around it, and the pin lies on its flat.
//
// ORCA: printer="Qidi Q2 0.4 nozzle @Q2 0.4" process="0.20mm Standard @Qidi Q2"
// ORCA: filament="SUNLU PLA+ 2.0 @Q2 0.4" brim_type=no_brim layer_height=0.2
// ORCA: wall_loops=4 sparse_infill_density=100%
// ============================================================

/* [Part] */
// exploded: all parts on the bed. both: put together, turned by open_angle.
part = "exploded";   // [exploded, both, cabinet_leaf, door_leaf, pin]
// Only for part = "both". 0 is shut, 90 is level, 180 hangs down.
open_angle = 0;      // [0 : 5 : 180]

/* [Leaves] */
wood_t       = 15.2;  // Thickness of the door and of the cabinet's boards
door_leaf_l  = 112;   // Length of the door leaf
cab_leaf_l   = 76;    // Length of the cabinet leaf
leaf_t       = 5;     // Thickness
joint_gap    = 0.2;   // From the joint to each leaf
edge_gap     = 0.2;   // From the door leaf to the front of the door

/* [Knuckles] */
knuckle_n    = 5;     // Odd, so that the cabinet leaf has both ends
knuckle_l    = 46;    // Length of the knuckle row
knuckle_d    = 10;    // Outside diameter
pin_d        = 4.8;   // Pin
bore_d       = 5.2;   // Bore in every knuckle; a 5 mm rod fits too
knuckle_gap  = 0.4;   // Between knuckles, and around them

/* [Screws] */
screw_x1     = 31;    // Door: inner screws, from the centre
screw_x2     = 49;    // Door: outer screws, from the centre
screw_y      = 7.9;   // Door: from the joint; the middle of the edge is 7.6
cab_leaf_w   = 30;    // Cabinet: from the joint to the back edge of the leaf
cab_screw_x  = 30;    // Cabinet: outer screws, from the centre; the third is in the middle
cab_screw_y  = 13;    // Cabinet: from the joint
screw_d      = 5.5;   // Door: hole for a 5 mm screw
screw_head_d = 10.5;  // Door: countersunk head, 90 degrees
cab_screw_d  = 4.5;   // Cabinet: hole for a 4 mm screw
cab_head_d   = 8.25;  // Cabinet: countersunk head, 90 degrees

/* [Quality] */
$fa = 1;     // Minimum angle per facet
$fs = 0.4;   // Minimum facet length (mm), matched to the 0.4 mm nozzle

/* [Hidden] */
BED     = 270;   // Qidi Q2
MAX_Z   = 256;
GAP     = 5;     // Between the parts on the bed
EPS     = 0.01;
CHAMFER = 0.6;   // On the ends of the pin

// ============================================================
// DERIVED
// ============================================================
knuckle_r = knuckle_d / 2;
pitch     = (knuckle_l + knuckle_gap) / knuckle_n;
each_l    = pitch - knuckle_gap;
groove_r  = bore_d / 2 + 0.2;
pin_l     = knuckle_l - knuckle_gap;
pin_flat  = pin_d / 2 * cos(45);                    // Axis to flat: every overhang is 45 degrees or steeper
shift     = knuckle_r + GAP + pin_d / 2;            // The pin lies between the leaves
door_w    = wood_t - edge_gap;                      // Door leaf, from the joint to its outer edge
plate_y   = 2 * shift + door_w + cab_leaf_w;

function knuckle_x(i) = -knuckle_l / 2 + i * pitch; // Start of knuckle i; even ones are on the cabinet leaf

// ============================================================
// CHECKS
// ============================================================
assert(door_leaf_l <= BED && plate_y <= BED && leaf_t + knuckle_r <= MAX_Z, "Too big for the Qidi Q2.");
assert(part == "exploded" || part == "both" || part == "cabinet_leaf" || part == "door_leaf" || part == "pin",
       str("Unknown part: ", part));
assert(knuckle_n % 2 == 1, "knuckle_n must be odd.");
assert(knuckle_r <= leaf_t, "The knuckles would reach into the wood.");
assert(screw_x1 - screw_head_d / 2 > knuckle_l / 2 + 1, "The inner screws are too close to the knuckles.");
assert(screw_x2 + screw_head_d / 2 + 1 < door_leaf_l / 2 && screw_x2 - screw_x1 > screw_head_d + 2, "The screws don't fit.");
assert(screw_y + screw_head_d / 2 + 1 < wood_t - edge_gap, "The screw heads are too close to the outer face.");
assert(cab_screw_x + cab_head_d / 2 + 1 < cab_leaf_l / 2 && cab_screw_y - cab_head_d / 2 > knuckle_r + knuckle_gap + 1
       && cab_screw_y + cab_head_d / 2 + 1 < cab_leaf_w, "The cabinet screws don't fit.");
assert(max(screw_head_d - screw_d, cab_head_d - cab_screw_d) / 2 <= leaf_t - 2, "Less than 2 mm left under the screw heads.");

// ============================================================
// MODULES
// ============================================================

module along_x(d, l) { rotate([0, 90, 0]) cylinder(d = d, h = l); }

// Plate, knuckles and bore of one leaf, on +Y. l is its length and w its width from the joint;
// own = 0 takes the even knuckles, 1 the odd ones.
module leaf_body(l, w, own) {
    inner = knuckle_r + knuckle_gap;
    difference() {
        union() {
            difference() {
                translate([0, (joint_gap + w) / 2, 0]) linear_extrude(leaf_t, convexity = 6)
                    offset(r = 2) square([l - 4, w - joint_gap - 4], center = true);
                // Room for the whole knuckle row; the leaf's own knuckles are added back below.
                translate([-knuckle_l / 2 - knuckle_gap, -EPS, -EPS])
                    cube([knuckle_l + 2 * knuckle_gap, inner + EPS, leaf_t + 2 * EPS]);
            }
            for (i = [own : 2 : knuckle_n - 1]) translate([knuckle_x(i), 0, 0]) {
                translate([0, 0, leaf_t]) along_x(knuckle_d, each_l);
                cube([each_l, inner + 1, leaf_t]);
            }
        }
        translate([-l / 2 - EPS, 0, leaf_t]) along_x(bore_d, l + 2 * EPS);
        // Groove beyond the knuckles, to slide the pin in from either end.
        for (x = [-l / 2 - EPS, knuckle_l / 2 + EPS]) translate([x, 0, leaf_t]) along_x(2 * groove_r, (l - knuckle_l) / 2);
    }
}

// Countersunk hole through a leaf, d wide for a head head_d wide.
module screw_hole(d, head_d) {
    csk = (head_d - d) / 2;
    translate([0, 0, -EPS]) cylinder(d = d, h = leaf_t + 2 * EPS);
    translate([0, 0, leaf_t - csk]) cylinder(d1 = d, d2 = head_d, h = csk + EPS);
}

module door_leaf() {
    difference() {
        leaf_body(door_leaf_l, door_w, 1);
        for (x = [-screw_x2, -screw_x1, screw_x1, screw_x2]) translate([x, screw_y, 0]) screw_hole(screw_d, screw_head_d);
    }
}

module cabinet_leaf() {
    mirror([0, 1, 0]) difference() {
        leaf_body(cab_leaf_l, cab_leaf_w, 0);
        for (x = [-cab_screw_x, 0, cab_screw_x]) translate([x, cab_screw_y, 0]) screw_hole(cab_screw_d, cab_head_d);
    }
}

// On its axis, flat side down.
module pin() {
    intersection() {
        rotate([0, 90, 0]) hull() {
            cylinder(d = pin_d, h = pin_l - 2 * CHAMFER, center = true);
            cylinder(d = pin_d - 2 * CHAMFER, h = pin_l, center = true);
        }
        translate([-pin_l, -pin_d, -pin_flat]) cube([2 * pin_l, 2 * pin_d, 2 * pin_d]);
    }
}

// ============================================================
// RENDER
// ============================================================
mid = (cab_leaf_w - door_w) / 2;   // Centres the plate on the bed

if (part == "exploded") {
    translate([0, mid - shift, 0]) cabinet_leaf();
    translate([0, mid + shift, 0]) door_leaf();
    translate([0, mid, pin_flat]) pin();
} else if (part == "both") {
    cabinet_leaf();
    translate([0, 0, leaf_t]) rotate([open_angle, 0, 0]) translate([0, 0, -leaf_t]) door_leaf();
    translate([0, 0, leaf_t]) pin();
} else if (part == "cabinet_leaf") {
    cabinet_leaf();
} else if (part == "door_leaf") {
    door_leaf();
} else {
    translate([0, 0, pin_flat]) pin();
}
