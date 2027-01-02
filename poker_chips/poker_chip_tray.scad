// ============================================================
// poker_chip_tray.scad — two stacked trays of 300 poker chips each, with a lid.
// Standalone, no external dependencies.
//
// Design record: poker_chips/PLAN.md.
//
// WHAT IT IS
//   Five half-pipe CHANNELS side by side, each holding 60 chips
//   standing on edge. DIVIDERS split each channel into six groups
//   of 10 (n_groups), so a group of 10 can be taken out without
//   counting. One large tray instead of three small ones saves the
//   walls between them. n_groups = 2 gives the earlier 100-chip
//   tray, 75.85 long.
//   The tray stands across the depth of a tackle box, from the front
//   latch to the rear hinge. Its width follows from that depth
//   (box_depth), and the ridges take what is left over. Its two bottom
//   edges at the box's front and rear walls carry a 45° BEVEL, to
//   clear the sloped corner between the box's floor and those walls.
//   The box's short walls have the same slope; the tray ends before it.
//   So the tray's length is limited by the box's length, less the
//   slope at the near end and the space kept free at the far end.
//   * Channel: a half-cylinder of radius R = chip_d/2 + chip_clear,
//     its axis in the tray's top surface. A chip's widest point sits
//     chip_clear below the surface; its upper half stands clear above
//     it for the fingers.
//   * Ridges between channels are ridge_w wide at the top, so chips
//     in neighbouring channels are (pitch - chip_d) apart and never
//     touch.
//   * Divider: a low notch gap_l long at the base of each channel,
//     between two groups. Its top is an arc that sags like the channel:
//     notch_h above the channel bottom, meeting the channel wall
//     notch_ang up each side. It keeps the groups apart.
//   * Stack: all four walls of the BOTTOM tray rise to stack_gap above
//     its chips, and the TOP tray rests directly on them. Their outer
//     faces are flush, so the stack looks like one box. The top tray's
//     bottom edge has a small 45° chamfer (seat) all round; it drops
//     inside a low sloped RIM on top of the bottom tray's walls, so the
//     top tray centres itself and can't slide. Only the bottom tray has
//     the large bevels. To lift the top tray, fingers go in under it
//     through two half-round GRIP openings in each end wall of the
//     bottom tray, between two rows of chips. The two layers and the gap fill the box's
//     height (box_h).
//   * LID: the tackle box is carried like a suitcase, so a lid keeps the
//     chips in. It sits on the top tray as that sits on the bottom one
//     (seat and rim), flush outside. Its roof is solid and prints on the
//     bed, so its top takes the texture of the plate. Its front and
//     rear edges have the same bevel as the bottom tray, for the same
//     slopes in the tackle box's lid. lid_extra makes it higher, until
//     it fills the tackle box's lid. Inside, a RAIL above every row of
//     chips always ends stack_gap above them, so the chips can't come
//     out of their channels, however high the lid is.
//   * A 45° chamfer (lip) runs along every channel lip, for the hand
//     and for chips going in. The outer vertical corners are rounded
//     (corner_r).
//
// PRINTING
//   Printed as used: flat bottom on the bed, channels open upwards.
//   Every face of the channels and pockets faces up. Only the
//   bevels and the seat face down, at 45°, so no supports. No wall ends free (the ridges meet the end walls), so
//   no end columns are needed. PLA: the tray
//   carries no real load.
// ORCA: printer="Qidi Q2 0.4 nozzle @Q2 0.4" process="0.20mm Standard @Qidi Q2"
// ORCA: filament="SUNLU PLA+ 2.0 @Q2 0.4" brim_type=no_brim
//
// PARTS
//   bottom   — the bottom tray, with the high walls, in print orientation
//   top      — the top tray, in print orientation
//   lid      — the lid, roof down, in print orientation
//              (`make` exports these three)
//   fit      — one channel of two groups, side walls both sides:
//              tests the radius, the pockets and the divider
//              with 20 real chips (`make fit`)
//   gauge    — a thin slice of the tray at its dividers, lying flat:
//              tests the tray's width and both bevels in the box
//              (`make gauge`)
//   assembly — the whole closed stack, with 600 phantom chips in
//              colour; lid_lift raises the lid to look inside
//   clash    — every overlap between the trays and the 600 phantom
//              chips, and between the trays and the lid; must be empty
//
// COORDINATES
//   Origin at the tray's centre on the bed. X runs across the
//   channels, Y along them, Z up. Units: mm.
// ============================================================

/* [Part] */
part = "bottom";  // [bottom, top, lid, fit, gauge, assembly, clash]
// Assembly view only: how far the lid is lifted
lid_lift = 0;  // [0:5:150]

/* [Chips] */
// Chip diameter (nominal; the fit test checks it)
chip_d = 40;
// Chip thickness (measured with calipers by the user)
chip_t = 3.3;
// Radial clearance between a chip and its channel
chip_clear = 0.75;
// Chips per group (a divider between every two groups)
chips_per_group = 10;
// Free length per group, so its chips come out easily (proven by the fit test)
group_slack = 1.525;

/* [Box] */
// Inside depth of the tackle box, front latch to rear hinge (measured by the user)
box_depth = 230;
// Inside length of the box, between its short walls (measured by the user)
box_l = 315;
// Length kept free at one end of the box, for other things
box_free = 60;
// What the slope at a short wall takes off the flat floor
box_slope = 11;
// Height the stack may fill, floor to closed lid (given by the user)
box_h = 85.6;
// Clearance between the tray and the box wall, front and rear
box_clear = 1;
// 45° bevel on the tray's bottom edges at the front and rear walls (height = width)
bevel = 11;

/* [Tray] */
// Groups along each channel
n_groups = 6;
// Channels across the tray
n_channels = 5;
// Outer side walls, at the top surface
side_w = 4;
// End walls
end_w = 3.4;
// Floor under the channel bottoms, at its thinnest line (counts twice in the stack's height)
floor_t = 2.4;

/* [Divider] */
// Length of a divider (notch) along the channel
gap_l = 6;
// Height of the notch above the channel bottom
notch_h = 8;
// Where the notch meets the channel wall, in degrees up from the bottom
notch_ang = 75;

/* [Stack] */
// Gap between the bottom tray's chips and the top tray's underside
stack_gap = 0.8;
// 45° chamfer round the top tray's bottom edge, which sits inside the rim
seat = 2.2;
// Sideways clearance between that chamfer and the rim
seat_clear = 0.3;
// Width of the rim at its top
rim_w = 0.5;
// Radius of the finger openings in the bottom tray's end walls, under the top tray
grip_r = 14;

/* [Lid] */
// Thickness of the lid's roof
roof_t = 2;
// Extra height of the lid. 0 is the lowest lid; add the room that is left
// between the lid and the inside of the tackle box's lid
lid_extra = 0;  // [0:0.5:120]
// Thickness of the lid's sloped faces
slope_t = 2.4;
// Thickness of the rails above the chips, and of the ribs
rib_t = 2.4;
// Ribs that stiffen a low lid, between the rows of chips: how far they hang below the chips' tops
rib_h = 8;

/* [Edges] */
// 45° chamfer on the channel lips
lip = 1;
// Radius of the outer vertical corners
corner_r = 2.4;

/* [Gauge] */
// Thickness of the gauge slice
gauge_t = 4;

/* [Quality] */
$fa = 1;   // Minimum angle — 1° gives max 360 facets per full circle
$fs = 0.4; // Minimum facet edge length (mm) — matched to a 0.4 mm nozzle

/* [Hidden] */
eps = 0.01;

// ------------------------------------------------------------
// Derived values
// ------------------------------------------------------------
R       = chip_d / 2 + chip_clear;               // channel radius
// Ridge width at the top surface: what the box's depth leaves between the channels.
ridge_w = (box_depth - 2 * box_clear - 2 * side_w - n_channels * 2 * R) / (n_channels - 1);
pitch   = 2 * R + ridge_w;                       // channel spacing
chip_gap = pitch - chip_d;                       // chip to chip, across a ridge
pocket_l = chips_per_group * chip_t + group_slack; // one group's pocket
group_p = pocket_l + gap_l;                      // group spacing
H       = floor_t + R;                           // tray height (top surface)
// The notch's top arc, in the channel's cross-section with the axis at
// the origin: through (0, notch_b) and the two points where it meets
// the channel wall, (±R sin(notch_ang), notch_m). Centre (0, notch_c).
notch_b = -R + notch_h;                          // notch top at the channel bottom
notch_m = -R * cos(notch_ang);                   // height where it meets the wall
notch_c = (notch_b * notch_b - R * R) / (2 * (notch_b - notch_m));
notch_r = notch_c - notch_b;                     // radius of the top arc

// Plastic left between a bevel and the channel beside it.
bevel_wall = (side_w + R + H - bevel) / sqrt(2) - R;

// Tray width (X) for n channels.
function tray_w(n) = n * 2 * R + (n - 1) * ridge_w + 2 * side_w;
// Centre X of channel i (0-based) of n.
function channel_x(i, n) = (i - (n - 1) / 2) * pitch;
// Channel length and tray length (Y) for g groups.
function inner_l(g) = g * pocket_l + (g - 1) * gap_l;
function tray_l(g) = inner_l(g) + 2 * end_w;
// Centre Y of group k (0-based) of g. Half-way between two groups is a divider.
function group_y(k, g) = (k - (g - 1) / 2) * group_p;
// Centre Y of chip j (0-based) of group k.
// The chips are spaced evenly in the pocket, slack shared between them.
chip_space = group_slack / (chips_per_group + 1);
function chip_y(j, k, g) =
    group_y(k, g) + (j - (chips_per_group - 1) / 2) * (chip_t + chip_space);

W  = tray_w(n_channels);
L  = tray_l(n_groups);
Wf = tray_w(1);

// Stack: height of the top tray's underside above the box floor, and
// the top of its chips. A chip rests on the channel bottom.
stack_z = floor_t + chip_d + stack_gap;
stack_h = stack_z + floor_t + chip_d;
// Height of the rim above the top tray's underside. Above it, the seam
// between the trays shows as a line seat - rim_h high.
rim_h   = seat - seat_clear - rim_w;

// Lid, measured from the top tray's top surface: where the rails end above
// the chips, and its outer height.
cav_h   = floor_t + chip_d + stack_gap - H;
lid_h   = cav_h + lid_extra + roof_t;
closed_h = stack_z + H + lid_h;                  // closed stack
// Free width each side of a ridge, between two rows of chips, where the ribs end.
cusp    = pitch / 2 - sqrt(pow(chip_d / 2, 2) - pow(chip_d / 2 + stack_gap - rib_h, 2));

// ------------------------------------------------------------
// Checks
// ------------------------------------------------------------
// Qidi Q2: 270 x 270 mm bed, 256 mm high.
assert(W <= 270 && L <= 270, str("tray ", W, " x ", L, " is larger than the 270 x 270 bed"));
assert(stack_z + rim_h <= 256, "bottom tray higher than the Q2's 256");
assert(L <= box_l - box_free - box_slope + 0.001,
       str("tray ", L, " long; the box leaves ", box_l - box_free - box_slope));
assert(stack_h <= box_h + 0.001, str("stack ", stack_h, " high, over the box's ", box_h));
assert(stack_gap >= 0.5, "chips of the bottom tray would carry the top tray");
assert(stack_z - grip_r > H, "finger openings reach into the channels");
assert(n_channels % 2 == 1, "the finger openings are at the two middle ridges, which needs an odd number of channels");
assert(rib_t / 2 + chip_clear < cusp, "ribs in the lid would touch the chips");
assert(lid_extra >= 0, "the lid would press on the chips");
assert(rim_h >= 1, "rim too low to hold the top tray");
assert(min(side_w, end_w) - seat >= 1, "under 1 mm of wall carries the top tray");
assert(abs(W - (box_depth - 2 * box_clear)) < 0.001, str("tray ", W, " wide does not suit the box"));
assert(bevel_wall >= 2, str("only ", bevel_wall, " of plastic between the bevel and the channel"));
assert(chip_gap >= 3, str("chips in neighbouring channels only ", chip_gap, " apart"));
assert(notch_h >= 1.5, str("notch only ", notch_h, " high; chips would slide over it"));
assert(notch_ang > 0 && notch_ang < 90, "notch must meet the channel wall below the lip");
assert(notch_h < R * (1 - cos(notch_ang)),
       "notch higher than where it meets the wall; its top would not sag");
assert(chip_clear > 0, "chips need clearance in the channel");
assert(group_slack >= 1, str("only ", group_slack, " slack per group of ", chips_per_group,
       " chips; they would jam"));
assert(end_w >= 2 && gap_l >= 1.6, "end walls or divider too thin to print well");
assert(2 * corner_r <= min(W, L) && corner_r <= min(side_w, end_w),
       "corner radius larger than the outer walls");
assert(ridge_w > 2 * lip && side_w > lip, "chamfers would eat the ridges");
assert(floor_t >= 1.2, "floor too thin");

echo(str("poker chip tray, ", n_channels * n_groups * chips_per_group, " chips: ",
         W, " x ", L, " x ", H, " mm; fit test ", Wf, " x ", tray_l(2),
         "; channel R ", R, ", pitch ", pitch, ", chips ", chip_gap, " apart, pocket ", pocket_l,
         " (slack ", group_slack, "), divider ", gap_l, " x ", notch_h, " high; ridge ", ridge_w,
         ", bevel ", bevel, " (", bevel_wall, " of plastic behind it); top tray at ", stack_z, ", stack ", stack_h, " high; lid ", lid_h, " high, closed stack ", closed_h));

// ------------------------------------------------------------
// Modules
// ------------------------------------------------------------

// The tray's outline, d smaller on every side.
module outline(w, l, d = 0) {
    offset(r = corner_r) square([w - 2 * (corner_r + d), l - 2 * (corner_r + d)], center = true);
}

// A block 1 mm larger than the outline everywhere, but with the 45° bevel
// along both bottom edges that run in Y. Bottom at z = 0, h high.
module bevel_mask(w, l, h) {
    b = w / 2 - bevel;  // half-width of the flat bottom
    rotate([90, 0, 0]) linear_extrude(l + 2, center = true)
        polygon([
            [-(b + bevel + 1), bevel + 1], [-(b - 1), -1], [b - 1, -1], [b + bevel + 1, bevel + 1],
            [b + bevel + 1, h + 1], [-(b + bevel + 1), h + 1],
        ]);
}

// Outer block: rounded vertical corners, flat top at H, and the bevels.
module body(w, l) {
    intersection() {
        linear_extrude(H) outline(w, l);
        bevel_mask(w, l, H);
    }
}

// The top tray's foot: the outline with the 45° seat chamfer all round,
// h high. With grow > 0 it is that much larger sideways: the room it
// gets inside the rim.
module foot(w, l, h, grow = 0) {
    hull() {
        linear_extrude(eps) outline(w, l, seat - grow);
        translate([0, 0, seat]) linear_extrude(h - seat) outline(w, l, -grow);
    }
}

// XZ profile of the divider (a notch), with the channel axis at the
// origin: what lies below the sagging top arc. Taken out of the
// channel cylinder over gap_l, it leaves the notch standing at the
// channel's base. It reaches past the channel; only its part inside
// the cylinder matters.
module notch_profile() {
    difference() {
        circle(r = R + 1);
        translate([0, notch_c]) circle(r = notch_r);
    }
}

// What is cut away for one channel of g groups at x = 0: the half-pipe
// less the dividers, plus the 45° lip chamfer along both lips.
module channel_cut(g) {
    // Half-pipe, axis along Y at z = H, between the end walls.
    difference() {
        translate([0, -inner_l(g) / 2, H])
            rotate([-90, 0, 0]) cylinder(r = R, h = inner_l(g));
        // The notches, extruded along Y over gap_l, between the groups.
        for (k = [0 : 1 : g - 2])
            translate([0, group_y(k + 0.5, g), H]) rotate([90, 0, 0])
                linear_extrude(gap_l, center = true) notch_profile();
    }
    // Lip chamfer: a 45° V along each lip. Its foot dips inside the
    // cylinder, so the chamfer meets the curve without a ledge.
    d = 1;
    translate([0, -inner_l(g) / 2, 0])
        rotate([-90, 0, 0])
            linear_extrude(inner_l(g))
                // (in XY here: rotate([-90,0,0]) maps y -> -z)
                polygon([
                    [-(R + lip + 1), -(H + 1)],
                    [  R + lip + 1,  -(H + 1)],
                    [  R - d,        -(H - lip - d)],
                    [-(R - d),       -(H - lip - d)],
                ]);
}

// The tray with n channels of g groups, in print orientation.
// Its foot has the large bevels for the box, or the seat for the stack.
module tray(n, g, on_top = false) {
    difference() {
        if (on_top) foot(tray_w(n), tray_l(g), H);
        else body(tray_w(n), tray_l(g));
        for (i = [0 : n - 1])
            translate([channel_x(i, n), 0, 0]) channel_cut(g);
    }
}

// The four outer walls, continued up to z, where the next part rests, and
// ending in the rim that holds that part's foot.
module walls_to(z) {
    z0 = H - lip - 0.5;  // starts below the chamfer on the outer lips, and fills it
    difference() {
        translate([0, 0, z0]) linear_extrude(z + rim_h - z0, convexity = 4)  // convexity: for the F5 preview
            difference() {
                outline(W, L);
                square([W - 2 * side_w, inner_l(n_groups)], center = true);
            }
        translate([0, 0, z]) foot(W, L, seat + 1, seat_clear);
    }
}

// The bottom tray: its four walls rise past the chips to carry the top
// tray. The finger openings are half-round and open at the top: nothing
// overhangs, and the wall has no long free edge that could flex while it
// prints.
module bottom_tray() {
    tray(n_channels, n_groups);
    difference() {
        walls_to(stack_z);
        for (x = [-pitch / 2, pitch / 2])
            translate([x, 0, stack_z]) rotate([90, 0, 0])
                linear_extrude(L + 2, center = true) {
                    circle(r = grip_r);
                    translate([-grip_r, 0]) square([2 * grip_r, seat + 1]);
                }
    }
}

// The top tray: flush with the bottom tray's walls, and resting on them.
// Its own walls end in the rim for the lid.
module top_tray() {
    tray(n_channels, n_groups, on_top = true);
    walls_to(H);
}

// The lid's outer shape as used: open end with the seat at z = 0, roof at
// lid_h, and the bevels along the roof.
module lid_block() {
    intersection() {
        foot(W, L, lid_h);
        translate([0, 0, lid_h]) mirror([0, 0, 1]) bevel_mask(W, L, lid_h);
    }
}

// The lid as used, z = 0 at the top tray's top surface. Rails and ribs run
// up through the roof, so they stand on the bed when it prints, and they
// end in walls at both ends, so none has a free edge.
module lid() {
    li = inner_l(n_groups);
    xi = W / 2 - side_w;                                 // inside half-width
    zr = lid_h - roof_t;                                 // underside of the roof
    xs = W / 2 - bevel + roof_t - slope_t * sqrt(2);     // inside half-width there, between the slopes
    difference() {
        lid_block();
        rotate([90, 0, 0]) linear_extrude(li, center = true)
            polygon([[-xi, -1], [xi, -1], [xi, zr - (xi - xs)], [xs, zr], [-xs, zr], [-xi, zr - (xi - xs)]]);
    }
    intersection() {
        lid_block();
        union() {
            // A rail above the middle of every row, and one wall across
            // them, above the middle dividers, as a brace.
            for (i = [0 : n_channels - 1])
                translate([channel_x(i, n_channels) - rib_t / 2, -li / 2 - 1, cav_h])
                    cube([rib_t, li + 2, lid_h - cav_h]);
            translate([-xi - 1, -rib_t / 2, cav_h]) cube([2 * xi + 2, rib_t, lid_h - cav_h]);
            // In a low lid the rails are low too: ribs between the rows stiffen it.
            if (lid_extra < rib_h)
                for (i = [0 : n_channels - 2])
                    translate([channel_x(i, n_channels) + (pitch - rib_t) / 2, -li / 2 - 1, cav_h - rib_h])
                        cube([rib_t, li + 2, lid_h - cav_h + rib_h]);
        }
    }
}

// The lid in print orientation: roof on the bed.
module lid_print() {
    translate([0, 0, lid_h]) rotate([180, 0, 0]) lid();
}

// The gauge: the tray's cross-section at the dividers (its stiffest
// section), gauge_t thick, lying flat on the bed. Two groups put a
// divider at y = 0, where the section is taken.
module gauge() {
    linear_extrude(gauge_t)
        translate([0, -H / 2])
            projection(cut = true) rotate([-90, 0, 0]) tray(n_channels, 2);
}

// One phantom chip, its centre at the origin.
module chip() {
    translate([0, -chip_t / 2, 0]) rotate([-90, 0, 0]) cylinder(d = chip_d, h = chip_t);
}

// The phantom chips for n channels of g groups: resting on the channel
// bottom (0.05 above it, so they don't touch), spaced evenly in each pocket.
chip_z = floor_t + chip_d / 2 + 0.05;
chip_colours = ["firebrick", "royalblue", "seagreen", "dimgray", "ivory"];
module chips(n, g) {
    for (i = [0 : n - 1])
        color(chip_colours[i % len(chip_colours)])
            for (k = [0 : g - 1], j = [0 : chips_per_group - 1])
                translate([channel_x(i, n), chip_y(j, k, g), chip_z]) chip();
}

// ------------------------------------------------------------
// Render
// ------------------------------------------------------------
if (part == "bottom") {
    bottom_tray();
} else if (part == "top") {
    top_tray();
} else if (part == "lid") {
    lid_print();
} else if (part == "fit") {
    tray(1, 2);
} else if (part == "gauge") {
    gauge();
} else if (part == "assembly") {
    color("burlywood") bottom_tray();
    chips(n_channels, n_groups);
    translate([0, 0, stack_z]) {
        color("burlywood") top_tray();
        chips(n_channels, n_groups);
        translate([0, 0, H + lid_lift]) color("burlywood") render(convexity = 10) lid();
    }
} else if (part == "clash") {
    intersection() {
        bottom_tray();
        chips(n_channels, n_groups);
    }
    intersection() {
        top_tray();
        chips(n_channels, n_groups);
    }
    // The top tray on the bottom one, raised by 2 eps so it doesn't touch the walls.
    intersection() {
        translate([0, 0, stack_z + 2 * eps]) top_tray();
        union() {
            bottom_tray();
            chips(n_channels, n_groups);
        }
    }
    // The lid on the top tray, raised likewise.
    intersection() {
        translate([0, 0, H + 2 * eps]) lid();
        union() {
            top_tray();
            chips(n_channels, n_groups);
        }
    }
} else {
    assert(false, str("unknown part \"", part, "\""));
}
