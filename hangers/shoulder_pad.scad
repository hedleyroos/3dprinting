// ============================================================
// shoulder_pad.scad — a wide shoulder pad that drops over each
// arm of an existing plastic hanger, so that a jacket hangs on
// 48 mm instead of on an 8 mm rod.
// Standalone, no external dependencies.
//
// Design record: hangers/PLAN.md.
//
// WHAT IT IS
//   One part, used twice per hanger. It is symmetric front to back,
//   so the same pad fits the left and the right arm.
//   * Section: a curved crown, a rounded outer edge, and an underside
//     that slopes straight in to two SKIRTS beside a slot. The section
//     is constant along the arm.
//   * Slot: open at the bottom, with a half-round top that sits on the
//     arm. The hanger's strut and its bent tip pass down between the
//     skirts. The outer end is closed and rounded.
//   * Pins: two holes run front to back through both skirts, just
//     below the arm. A piece of 1.75 mm filament goes through each and
//     is cut flush, so the pad stays on if the glue lets go of the
//     hanger (it may be polypropylene).
//
// PRINTING
//   Standing on the neck end, no supports, PLA. The wings then bend
//   within the layers, not across them. Every face along the arm is
//   vertical. What faces down is the end of the slot (a flat bridge
//   as wide as the slot, between the skirts), the tops of the pin
//   holes and the 45° chamfer at the bed. The skirts thicken into the
//   body straight away, so they are not thin free walls and need no
//   column.
// ORCA: printer="Qidi Q2 0.4 nozzle @Q2 0.4" process="0.20mm Standard @Qidi Q2"
// ORCA: filament="SUNLU PLA+ 2.0 @Q2 0.4" brim_type=outer_only brim_width=8
// ORCA: wall_loops=2 sparse_infill_density=8% sparse_infill_pattern=gyroid
//
// PARTS
//   plate    — n_pads pads in print orientation (`make pads`)
//   fit      — three short slices with different slot clearances,
//              marked by 1, 2 or 3 grooves on the crown (`make fit`)
//   assembly — both pads in colour on a phantom hanger
//   clash    — intersection of a pad with the largest arm, its pins and
//              a block below the arm (its path as the pad drops on, the
//              strut and the bent tip); must be empty
//
// COORDINATES
//   Section: y is front to back, h is up from the TOP OF THE ARM.
//   Print orientation: X = y, Y = h, Z = along the arm from the pad's
//   neck end, bed at Z = 0. Distances "from the neck corner" start
//   where the top of the arm meets the hook's stem. Units: mm.
// ============================================================

/* [Part] */
part = "plate";  // [plate, fit, assembly, clash]
// Pads on the plate
n_pads = 2;

/* [Hanger arm] */
// Largest arm width, front to back (measured 7.5-7.7)
arm_w = 7.7;
// Largest arm height, top to bottom (measured 9.6-9.8)
arm_h = 9.8;
// Neck corner to the outside of the bent tip, along the arm (photo estimate; a tape reading replaces it)
arm_run = 212;
// The strut and the bent tip are always further than this from the neck corner
strut_from = 150;

/* [Pad] */
// Front-to-back width
pad_w = 48;
// Material above the arm at the centre
roof = 4;
// How far the curved top falls from the centre to the edge
crown_drop = 6;
// Height of the outer edge
edge_h = 5;
// Rounding of the outer edge
edge_r = 3;
// The pad starts this far from the neck corner
neck_gap = 8;
// Free space past the tip
tip_slack = 2;
// Closed end after the free space
cap = 3;
// Rounding of the outer end
end_r = 5;

/* [Slot] */
// Clearance per side between the largest arm and the slot (0.1 chosen in the fit test)
slot_clear = 0.1;
// Wall beside the slot at its mouth
skirt_t = 3.2;
// Bottom of the skirts (h)
skirt_bot = -14;
// 45° lead-in at the slot mouth
lead_in = 0.8;

/* [Pins] */
// Hole for a piece of 1.75 mm filament
pin_hole_d = 2.1;
// Filament diameter
pin_d = 1.75;
// Gap between the bottom of the largest arm and the top of the hole
pin_gap = 0.15;
// Hole positions, from the pad's neck end
pin_z = [30, 120];

/* [Fit test] */
// Length of each slice
fit_l = 25;
// slot_clear of the slices with 1, 2 and 3 grooves
fit_clear = [0.1, 0.2, 0.35];
// Pin hole to the slice's upper end
fit_pin = 5;
// Width of a marking groove
groove_w = 1.2;
// Depth of a marking groove
groove_d = 0.6;
// Spacing of the marking grooves
groove_pitch = 4;

/* [Print] */
// Chamfer at the bed, all round and in the slot
bed_chamfer = 0.4;
// Free space between parts on the plate, for the brims
plate_gap = 20;
// Brim width, as on the ORCA line
brim = 8;

/* [Quality] */
$fa = 1;   // Minimum angle — 1° gives max 360 facets per full circle
$fs = 0.4; // Minimum facet edge length (mm) — matched to a 0.4 mm nozzle

/* [Hidden] */
eps = 0.01;
bed = 270;         // Qidi Q2 bed, square
max_h = 250;       // tallest pad (the Q2 prints 256)
// Phantom hanger, for the assembly view only
slope = 27;        // arm slope (photo)
hanger_w = 425;    // tip to tip (measured)
strut_at = 180;    // neck corner to the strut (measured)
bar_z = -118;      // trouser bar below the neck corners (photo)

// ------------------------------------------------------------
// Derived values
// ------------------------------------------------------------
pad_l   = arm_run - neck_gap + tip_slack + cap;  // pad length = print height
half_w  = pad_w / 2;
crown_R = (half_w * half_w + crown_drop * crown_drop) / (2 * crown_drop);
pin_h   = -(arm_h + pin_gap + pin_hole_d / 2);   // hole centre
sect_h  = roof - skirt_bot;                      // section height
pitch   = sect_h + plate_gap;                    // part spacing on the plate
neck_x  = hanger_w / 2 - arm_run * cos(slope);   // neck corner from the hanger's middle

function slot_w(c) = arm_w + 2 * c;
function crown_h(y) = roof - crown_R + sqrt(crown_R * crown_R - y * y);
// Y offset of part i of n, so that the row is centred on the bed.
function row_y(i, n) = (i - (n - 1) / 2) * pitch - (roof + skirt_bot) / 2;
function row_len(n) = n * sect_h + (n - 1) * plate_gap + 2 * brim;

// ------------------------------------------------------------
// Checks
// ------------------------------------------------------------
assert(pad_l <= max_h, str("pad is ", pad_l, " tall, over ", max_h));
assert(row_len(n_pads) <= bed && pad_w + 2 * brim <= bed,
       str(n_pads, " pads with brims need ", row_len(n_pads), " mm of a ", bed, " mm bed"));
assert(row_len(len(fit_clear)) <= bed, "fit slices with brims do not fit the bed");
assert(plate_gap >= 20 && plate_gap > 2 * brim, "brims of neighbouring parts would touch");
assert(max(pin_z) + neck_gap < strut_from,
       str("a pin is ", max(pin_z) + neck_gap, " from the neck corner; the strut can start at ", strut_from));
assert(min(pin_z) > pin_hole_d, "pin hole too close to the neck end");
assert(pin_h - pin_hole_d / 2 - skirt_bot >= 1.5, "too little skirt below the pin holes");
assert(roof - groove_d >= 2.4, "roof too thin under the marking grooves");
assert(slot_w(max(fit_clear)) / 2 + skirt_t < half_w, "skirts wider than the pad");
assert(cap >= 2, "closed end too thin");

echo(str("shoulder pad: ", pad_w, " x ", sect_h, " x ", pad_l, " mm, slot ", slot_w(slot_clear),
         " wide; pins ", [for (p = pin_z) p + neck_gap], " from the neck corner; plate ",
         pad_w + 2 * brim, " x ", row_len(n_pads), " with brims"));

// ------------------------------------------------------------
// Modules: the pad, in print orientation
// ------------------------------------------------------------

// Outline of the section, without the slot. Convex, which the hull in
// body() needs. c = slot clearance (the skirts follow the slot).
module outline(c) {
    foot = slot_w(c) / 2 + skirt_t;
    n = ceil(pad_w / 0.8);
    offset(r = edge_r) offset(r = -edge_r)
        polygon(concat(
            [for (i = [0 : n]) let (y = -half_w + pad_w * i / n) [y, crown_h(y)]],
            [[half_w, crown_h(half_w) - edge_h], [foot, skirt_bot],
             [-foot, skirt_bot], [-half_w, crown_h(half_w) - edge_h]]));
}

// A thin slice of the outline, moved in by `inset`, its top at z.
module outline_slice(c, inset, z) {
    translate([0, 0, z - eps]) linear_extrude(eps) offset(r = -inset) outline(c);
}

// The solid pad of length l: chamfered at the bed, and at the outer
// end either rounded (r > 0) or cut square.
module body(c, l, r) {
    hull() {
        linear_extrude(eps) offset(r = -bed_chamfer) outline(c);
        outline_slice(c, 0, bed_chamfer + eps);
        if (r > 0)
            for (a = [0 : 5 : 90]) outline_slice(c, r * (1 - cos(a)), l - r + r * sin(a));
        else
            outline_slice(c, 0, l);
    }
}

// The slot's two convex pieces: the parallel slot with its half-round
// top at h = 0, and the lead-in at the mouth. The round is drawn
// AROUND its circle (vertex at the top), so facets never narrow it.
module slot_channel(c) {
    r = slot_w(c) / 2;
    n = 4 * ceil(2 * PI * r / $fs / 4);
    hull() {
        translate([0, -r]) circle(r = r / cos(180 / n), $fn = n);
        translate([-r, skirt_bot - 1]) square([2 * r, 1]);
    }
}
module slot_mouth(c) {
    r = slot_w(c) / 2;
    polygon([[-r, skirt_bot + lead_in], [r, skirt_bot + lead_in],
             [r + lead_in + 1, skirt_bot - 1], [-r - lead_in - 1, skirt_bot - 1]]);
}

// Cuts a convex 2D shape from below the bed up to l, opened by the
// 45° chamfer at the bed.
module cut_up(l) {
    translate([0, 0, -1]) linear_extrude(l + 1) children();
    hull() {
        translate([0, 0, -eps]) linear_extrude(eps) offset(delta = bed_chamfer) children();
        translate([0, 0, bed_chamfer]) linear_extrude(eps) children();
    }
}

module slot(c, l) {
    cut_up(l) slot_channel(c);
    cut_up(l) slot_mouth(c);
}

// A rod front to back through both skirts, at height z along the arm.
module pin(d, z) {
    translate([0, pin_h, z]) rotate([0, 90, 0]) cylinder(d = d, h = pad_w + 2, center = true);
}

module pad() {
    difference() {
        body(slot_clear, pad_l, end_r);
        slot(slot_clear, pad_l - cap);
        for (z = pin_z) pin(pin_hole_d, z);
    }
}

// Fit slice i: open at both ends, marked with i + 1 grooves that run
// the full length of the crown.
module fit_slice(i) {
    c = fit_clear[i];
    difference() {
        body(c, fit_l, 0);
        slot(c, fit_l + 1);
        pin(pin_hole_d, fit_l - fit_pin);
        for (k = [0 : i]) let (y = (k - i / 2) * groove_pitch)
            translate([y - groove_w / 2, crown_h(y) - groove_d, -1])
                cube([groove_w, groove_d + 2, fit_l + 2]);
    }
}

// ------------------------------------------------------------
// Modules: the phantom hanger. Arm frame: x along the arm from the
// neck corner, y front to back, z = h.
// ------------------------------------------------------------

// Puts print-orientation parts in the arm frame.
module to_arm() { translate([neck_gap, 0, 0]) rotate([90, 0, 90]) children(); }

// The largest arm: round top and bottom, parallel sides. It contains
// every oval of the same size, so it is the hardest one to clear.
module arm() {
    rotate([90, 0, 90]) linear_extrude(arm_run) hull()
        for (h = [-arm_w / 2, arm_w / 2 - arm_h]) translate([0, h]) circle(d = arm_w);
}

// Everything the pad must clear, in the arm frame: the arm, the pins,
// and a block below the whole arm. The block is the arm's path as the
// pad drops on from above, and it also stands for the strut and the
// bent tip wherever they are.
module obstacles() {
    arm();
    to_arm() for (z = pin_z) pin(pin_d, z);
    translate([0, -arm_w / 2, skirt_bot - 20])
        cube([arm_run, arm_w, 20 - skirt_bot - arm_h / 2]);
}

// Arm frame to the hanger, side = -1 (left) or +1 (right).
module on_side(side) {
    mirror([side < 0 ? 1 : 0, 0, 0]) translate([neck_x, 0, 0]) rotate([0, slope, 0]) children();
}

// A round rod through [x, z] points.
module rod(pts) {
    for (i = [0 : len(pts) - 2]) hull()
        for (p = [pts[i], pts[i + 1]]) translate([p[0], 0, p[1]]) sphere(d = arm_w, $fn = 32);
}

function arc(c, r, a0, a1) =
    [for (i = [0 : 24]) let (a = a0 + (a1 - a0) * i / 24) c + r * [cos(a), sin(a)]];

// Drawn from the photo; only the arms are to size.
module phantom_hanger() {
    s = [neck_x + strut_at * cos(slope), -strut_at * sin(slope) - arm_h / 2];
    for (side = [-1, 1]) {
        on_side(side) {
            arm();
            rod([[arm_run - arm_w / 2, -arm_h / 2], [arm_run - arm_w / 2, -22]]);
        }
        mirror([side < 0 ? 1 : 0, 0, 0])
            rod([s, s + [-12, -17], [s[0] - 6, bar_z], [s[0] + 10, bar_z], [s[0] + 19, bar_z + 10]]);
    }
    rod([[-s[0] + 6, bar_z], [s[0] - 6, bar_z]]);
    // The U between the arms, and the hook up from the left arm.
    rod(concat(arc([0, 0], neck_x, 180, 360), [[neck_x, 18]]));
    rod(concat([[-neck_x, 0]], arc([0, 70], neck_x, 180, 0)));
}

// ------------------------------------------------------------
// Render. The plate loops stay at the top level, so that each part
// becomes its own object in the 3MF.
// ------------------------------------------------------------
if (part == "plate") {
    for (i = [0 : n_pads - 1]) translate([0, row_y(i, n_pads), 0]) pad();
} else if (part == "fit") {
    for (i = [0 : len(fit_clear) - 1]) translate([0, row_y(i, len(fit_clear)), 0]) fit_slice(i);
} else if (part == "assembly") {
    color("white") phantom_hanger();
    color("steelblue") on_side(-1) to_arm() pad();
    color("darkorange") on_side(1) to_arm() pad();
    color("dimgray") for (side = [-1, 1]) on_side(side) to_arm() for (z = pin_z) pin(pin_d, z);
} else if (part == "clash") {
    intersection() {
        to_arm() pad();
        obstacles();
    }
} else {
    assert(false, str("unknown part \"", part, "\""));
}
