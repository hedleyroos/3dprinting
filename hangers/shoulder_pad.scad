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
//     skirts. The outer end is closed, with well-rounded corners.
//   * Strut walls: where the strut leaves the arm, a deeper wall on each
//     side of the slot holds the strut front and back, so that the pad
//     sits square.
//   * Glue channel: a shallow recess along the top of the slot. The slot
//     is tight, and the channel keeps the glue from being wiped off.
//   Glue alone holds the pad on. The jacket presses it onto the arm.
//
// PRINTING
//   Standing on the neck end, no supports, PLA. The wings then bend
//   within the layers, not across them. Every face along the arm is
//   vertical. What faces down is the end of the slot (a flat bridge
//   as wide as the slot, between the skirts), the sloped start of the
//   strut walls and the 45° chamfer at the bed. The skirts and the
//   strut walls are short and thicken into the body, so they are not
//   thin free walls and need no column.
// ORCA: printer="Qidi Q2 0.4 nozzle @Q2 0.4" process="0.20mm Standard @Qidi Q2"
// ORCA: filament="SUNLU PLA+ 2.0 @Q2 0.4" brim_type=outer_only brim_width=8
// ORCA: wall_loops=2 sparse_infill_density=8% sparse_infill_pattern=gyroid arrange=0
//
// PARTS
//   plate    — n_pads pads in print orientation (`make pads`)
//   fit      — three short slices of the pad at the strut, with
//              different slot widths, marked by 1, 2 or 3 grooves on the crown (`make fit`)
//   assembly — both pads in colour on a phantom hanger
//   clash    — intersection of a pad with the largest arm and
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
// Neck corner to the outside of the bent tip, along the arm (the user's tape reading)
arm_run = 205;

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
// Rounding of the outer end's edges
end_r = 5;
// Rounding of the outer end's corners, seen from above
corner_r = 14;

/* [Slot] */
// Slot width (the 7.9 mm slot tried on the hanger was about 0.5 mm too wide)
slot_w = 7.4;
// Width of the glue channel in the top of the slot
glue_w = 3;
// Depth of the glue channel
glue_d = 0.4;
// The glue channel starts this far from the pad's neck end
glue_from = 5;
// Wall beside the slot at its mouth
skirt_t = 3.2;
// Bottom of the skirts (h)
skirt_bot = -9;
// 45° lead-in at the slot mouth
lead_in = 0.8;

/* [Strut walls] */
// Full depth from here to ... (from the neck corner; the strut is at about 161)
strut_from = 152;
// ... here
strut_to = 184;
// Bottom of the strut walls (h)
strut_bot = -20;
// Thickness of each wall
strut_t = 3.2;
// Space between the walls (7.9 fitted over the strut in the first fit test)
strut_slot = 7.9;

/* [Fit test] */
// Length of each slice
fit_l = 25;
// Slot width of the slices with 1, 2 and 3 grooves
fit_slots = [7.4, 7.55, 7.7];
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
strut_at = 161;    // neck corner to the strut (photo, scaled to arm_run)
bar_z = -118;      // trouser bar below the neck corners (photo)

// ------------------------------------------------------------
// Derived values
// ------------------------------------------------------------
pad_l   = arm_run - neck_gap + tip_slack + cap;  // pad length = print height
half_w  = pad_w / 2;
crown_R = (half_w * half_w + crown_drop * crown_drop) / (2 * crown_drop);
pitch   = roof - skirt_bot + plate_gap;          // pad spacing on the plate
fit_pitch = roof - strut_bot + plate_gap;        // slice spacing (strut walls on the bed)
neck_x  = hanger_w / 2 - arm_run * cos(slope);   // neck corner from the hanger's middle

function crown_h(y) = roof - crown_R + sqrt(crown_R * crown_R - y * y);
// Y offset of part i of n, so that the row is centred on the bed.
function row_y(i, n, step) = (i - (n - 1) / 2) * step;
function row_len(n, step) = (n - 1) * step + roof - strut_bot + 2 * brim;

// ------------------------------------------------------------
// Checks
// ------------------------------------------------------------
assert(pad_l <= max_h, str("pad is ", pad_l, " tall, over ", max_h));
assert(row_len(n_pads, pitch) <= bed && pad_w + 2 * brim <= bed,
       str(n_pads, " pads with brims need ", row_len(n_pads, pitch), " mm of a ", bed, " mm bed"));
assert(row_len(len(fit_slots), fit_pitch) <= bed, "fit slices with brims do not fit the bed");
assert(plate_gap >= 20 && plate_gap > 2 * brim, "brims of neighbouring parts would touch");
assert(skirt_bot + lead_in <= -arm_h / 2 - 2, "skirts too short to stop the pad from rolling on the arm");
assert(roof - groove_d - glue_d >= 2.4, "roof too thin between a marking groove and the glue channel");
assert(plate_gap - (skirt_bot - strut_bot) >= 5, "the strut walls come too close to the next pad");
assert(max(concat([slot_w], fit_slots)) <= strut_slot, "the slot is wider than the space between the strut walls");
assert(strut_to - neck_gap + 1.1 * (skirt_bot - strut_bot) <= pad_l - cap, "the strut walls run into the closed end");
assert(corner_r >= end_r && half_w - corner_r > slot_w / 2 + 2, "the end's corners are too round for the slot");
assert(slot_w / 2 + skirt_t < half_w, "skirts wider than the pad");
assert(cap >= 2, "closed end too thin");

echo(str("shoulder pad: ", pad_w, " x ", roof - strut_bot, " x ", pad_l, " mm, slot ", slot_w,
         " wide; plate ",
         pad_w + 2 * brim, " x ", row_len(n_pads, pitch), " with brims"));

// ------------------------------------------------------------
// Modules: the pad, in print orientation
// ------------------------------------------------------------

// Outline of the section, without the slot and the strut walls. Convex,
// which the hull in body() needs. w = slot width (the skirts follow it).
module outline(w) {
    foot = w / 2 + skirt_t;
    n = ceil(pad_w / 0.8);
    offset(r = edge_r) offset(r = -edge_r)
        polygon(concat(
            [for (i = [0 : n]) let (y = -half_w + pad_w * i / n) [y, crown_h(y)]],
            [[half_w, crown_h(half_w) - edge_h], [foot, skirt_bot],
             [-foot, skirt_bot], [-half_w, crown_h(half_w) - edge_h]]));
}

// How far a rounding of radius r has moved in at height z, on a part
// of height l.
function round_in(r, z, l) = let (d = max(0, z - (l - r))) r - sqrt(max(0, r * r - d * d));

// A thin slice of the outline, its top at z. Near the top of a part of
// height l it is moved in all round by end_r's rounding and made
// narrower by corner_r's.
module outline_slice(w, z, l) {
    e = round_in(end_r, z, l);
    translate([0, 0, z - eps]) linear_extrude(eps) offset(r = -e)
        scale([(half_w - round_in(corner_r, z, l) + e) / half_w, 1]) outline(w);
}

// The solid pad of height l, without the strut walls: chamfered at the
// bed, and at the top either rounded or cut square.
module body(w, l, rounded) {
    hull() {
        linear_extrude(eps) offset(r = -bed_chamfer) outline(w);
        outline_slice(w, bed_chamfer + eps, 1000);
        if (rounded)
            for (r = [corner_r, end_r], a = [0 : 5 : 90]) outline_slice(w, l - r + r * sin(a), l);
        else
            outline_slice(w, l, 1000);
    }
}

// Section of the two strut walls, overlapping the body above them and
// the slot between them.
module strut_walls_2d() {
    o = strut_slot / 2 + strut_t;
    for (m = [0, 1]) mirror([m, 0]) offset(r = 1) offset(r = -1)
        polygon([[1, strut_bot], [o, strut_bot], [o + 2, skirt_bot + 1.5], [1, skirt_bot + 1.5]]);
}

// The strut walls of a pad, sloped at both ends: the lower slope prints
// without support.
module strut_walls() {
    d = skirt_bot + 2 - strut_bot;
    z0 = strut_from - neck_gap;
    z1 = strut_to - neck_gap;
    intersection() {
        linear_extrude(pad_l) strut_walls_2d();
        rotate([90, 0, 90]) linear_extrude(pad_w, center = true)
            polygon([[strut_bot, z0], [strut_bot, z1], [strut_bot + d, z1 + 1.1 * d], [strut_bot + d, z0 - 1.1 * d]]);
    }
}

// The slot's convex pieces. The parallel slot has its half-round top at
// h = 0; the round is drawn AROUND its circle (vertex at the top), so
// facets never narrow it.
module slot_channel(w) {
    r = w / 2;
    n = 4 * ceil(2 * PI * r / $fs / 4);
    hull() {
        translate([0, -r]) circle(r = r / cos(180 / n), $fn = n);
        translate([-r, strut_bot - 1]) square([2 * r, 1]);
    }
}
// The lead-in at a mouth of width w at height bot.
module slot_mouth(w, bot) {
    r = w / 2;
    polygon([[-r, bot + lead_in], [r, bot + lead_in],
             [r + lead_in + 1, bot - 1], [-r - lead_in - 1, bot - 1]]);
}
// The wider space between the strut walls. It opens along the same 45°
// line as the lead-in.
module strut_channel(w) {
    r = w / 2;
    s = strut_slot / 2;
    top = skirt_bot + lead_in;
    polygon([[-r, top], [r, top], [s, top - (s - r)], [s, strut_bot - 1], [-s, strut_bot - 1], [-s, top - (s - r)]]);
}
module glue_channel(w) {
    intersection() {
        translate([0, -w / 2]) circle(r = w / 2 + glue_d);
        translate([-glue_w / 2, -2]) square([glue_w, 4]);
    }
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

// Everything cut out for the arm, the strut and the glue. The children
// are the strut walls: the lead-in at the skirts stops where they are.
module slot(w, l) {
    cut_up(l) slot_channel(w);
    cut_up(l) strut_channel(w);
    cut_up(l) slot_mouth(strut_slot, strut_bot);
    translate([0, 0, glue_from]) linear_extrude(l - glue_from) glue_channel(w);
    difference() {
        cut_up(l) slot_mouth(w, skirt_bot);
        children();
    }
}

module pad() {
    difference() {
        union() {
            body(slot_w, pad_l, true);
            strut_walls();
        }
        slot(slot_w, pad_l - cap) strut_walls();
    }
}

// Fit slice i: a slice of the pad at the strut, open at both ends,
// marked with i + 1 grooves that run the full length of the crown.
module fit_slice(i) {
    w = fit_slots[i];
    difference() {
        union() {
            body(w, fit_l, false);
            linear_extrude(fit_l) strut_walls_2d();
        }
        slot(w, fit_l + 1) translate([0, 0, -2]) linear_extrude(fit_l + 4) strut_walls_2d();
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

// An arm of width w and the largest height: round top and bottom,
// parallel sides. It contains every oval of the same size, so it is the
// hardest one to clear.
module arm(w = arm_w) {
    rotate([90, 0, 90]) linear_extrude(arm_run) hull()
        for (h = [-w / 2, w / 2 - arm_h]) translate([0, h]) circle(d = w);
}

// Everything the pad must clear, in the arm frame: the arm, and a block
// below the whole arm. The block is the arm's path as the pad drops on
// from above, and it also stands for the strut and the bent tip wherever
// they are. The slot grips the arm on purpose, so down to the skirts
// both are only as wide as the slot; below that the block has the arm's
// full width.
module obstacles() {
    w = min(arm_w, slot_w) - 2 * eps;
    arm(w);
    translate([0, -w / 2, skirt_bot - 1]) cube([arm_run, w, 1 - skirt_bot - arm_h / 2]);
    translate([0, -arm_w / 2, strut_bot - 20]) cube([arm_run, arm_w, 20 - strut_bot + skirt_bot]);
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
    for (i = [0 : n_pads - 1]) translate([0, row_y(i, n_pads, pitch), 0]) pad();
} else if (part == "fit") {
    for (i = [0 : len(fit_slots) - 1]) translate([0, row_y(i, len(fit_slots), fit_pitch), 0]) fit_slice(i);
} else if (part == "assembly") {
    color("white") phantom_hanger();
    color("steelblue") on_side(-1) to_arm() pad();
    color("darkorange") on_side(1) to_arm() pad();
} else if (part == "clash") {
    intersection() {
        to_arm() pad();
        obstacles();
    }
} else {
    assert(false, str("unknown part \"", part, "\""));
}
