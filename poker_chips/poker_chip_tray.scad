// ============================================================
// poker_chip_tray.scad — a tray that holds 100 poker chips.
// Standalone, no external dependencies.
//
// Design record: poker_chips/PLAN.md.
//
// WHAT IT IS
//   Five half-pipe CHANNELS side by side, each holding 20 chips
//   standing on edge. A DIVIDER in the middle of each channel
//   splits its 20 chips into two groups of 10, so a group of 10
//   can be taken out without counting. The tray's outer length
//   along the channels is fixed (tray_l); the slack in each group's
//   pocket is what is left over.
//   The tray stands across the depth of a tackle box, from the front
//   latch to the rear hinge. Its width follows from that depth
//   (box_depth), and the ridges take what is left over. Its two bottom
//   edges at the box's front and rear walls carry a 45° BEVEL, to
//   clear the sloped corner between the box's floor and those walls.
//   The box's short walls have the same slope; the tray ignores it and
//   must stand clear of them.
//   * Channel: a half-cylinder of radius R = chip_d/2 + chip_clear,
//     its axis in the tray's top surface. A chip's widest point sits
//     chip_clear below the surface; its upper half stands clear above
//     it for the fingers.
//   * Ridges between channels are ridge_w wide at the top, so chips
//     in neighbouring channels are (pitch - chip_d) apart and never
//     touch.
//   * Divider: a low notch gap_l long at the base of each channel,
//     in its middle. Its top is an arc that sags like the channel:
//     notch_h above the channel bottom, meeting the channel wall
//     notch_ang up each side. It keeps the two groups apart.
//   * A 45° chamfer (lip) runs along every channel lip, for the hand
//     and for chips going in. The outer vertical corners are rounded
//     (corner_r).
//
// PRINTING
//   Printed as used: flat bottom on the bed, channels open upwards.
//   Every face of the channels and pockets faces up. Only the two
//   bevels face down, at 45°, so no supports. No wall ends free (the ridges meet the end walls), so
//   no end columns are needed. PLA: the tray
//   carries no real load.
// ORCA: printer="Qidi Q2 0.4 nozzle @Q2 0.4" process="0.20mm Standard @Qidi Q2"
// ORCA: filament="SUNLU PLA+ 2.0 @Q2 0.4" brim_type=no_brim
//
// PARTS
//   tray     — the tray in print orientation (what `make` exports)
//   fit      — one channel, full length, side walls both sides:
//              tests the radius, both pockets and the divider
//              with 20 real chips (`make fit`)
//   gauge    — a thin slice of the tray at its dividers, lying flat:
//              tests the tray's width and both bevels in the box
//              (`make gauge`)
//   assembly — the tray with 100 phantom chips in colour
//   clash    — intersection of the tray and the 100 phantom chips;
//              must be empty
//
// COORDINATES
//   Origin at the tray's centre on the bed. X runs across the
//   channels, Y along them, Z up. Units: mm.
// ============================================================

/* [Part] */
part = "tray";  // [tray, fit, gauge, assembly, clash]

/* [Chips] */
// Chip diameter (nominal; the fit test checks it)
chip_d = 40;
// Chip thickness (measured with calipers by the user)
chip_t = 3.3;
// Radial clearance between a chip and its channel
chip_clear = 0.75;
// Chips per group (one group each side of the divider)
chips_per_group = 10;

/* [Box] */
// Inside depth of the tackle box, front latch to rear hinge (measured by the user)
box_depth = 230;
// Clearance between the tray and the box wall, front and rear
box_clear = 1;
// 45° bevel on the tray's bottom edges at the front and rear walls (height = width)
bevel = 11;

/* [Tray] */
// Outer length along the channels (required; the group slack follows from it)
tray_l = 75.85;
// Channels across the tray
n_channels = 5;
// Outer side walls, at the top surface
side_w = 4;
// End walls
end_w = 2.4;
// Floor under the channel bottoms
floor_t = 2.4;

/* [Divider] */
// Length of the divider (notch) along the channel, in its middle
gap_l = 2;
// Height of the notch above the channel bottom
notch_h = 5;
// Where the notch meets the channel wall, in degrees up from the bottom
notch_ang = 60;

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
// Slack per group: what tray_l leaves after the walls, the divider and the chips.
group_slack = (tray_l - 2 * end_w - gap_l) / 2 - chips_per_group * chip_t;
pocket_l = chips_per_group * chip_t + group_slack; // one group's pocket
inner_l = 2 * pocket_l + gap_l;                  // channel length
H       = floor_t + R;                           // tray height (top surface)
L       = inner_l + 2 * end_w;                   // tray length (Y)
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
// Centre Y of chip j (0-based) of a group; side = -1 or +1.
// The chips are spaced evenly in the pocket, slack shared between them.
chip_space = group_slack / (chips_per_group + 1);
function chip_y(j, side) =
    side * (gap_l / 2 + chip_space + chip_t / 2 + j * (chip_t + chip_space));

W  = tray_w(n_channels);
Wf = tray_w(1);

// ------------------------------------------------------------
// Checks
// ------------------------------------------------------------
// Qidi Q2: 270 x 270 mm bed, 256 mm high.
assert(W <= 270 && L <= 270, str("tray ", W, " x ", L, " is larger than the 270 x 270 bed"));
assert(H <= 256, str("tray is ", H, " high, over the Q2's 256"));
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
assert(abs(L - tray_l) < 0.001, str("tray ", L, " long, not ", tray_l));
assert(end_w >= 2 && gap_l >= 1.6, "end walls or divider too thin to print well");
assert(2 * corner_r <= min(W, L) && corner_r <= min(side_w, end_w),
       "corner radius larger than the outer walls");
assert(ridge_w > 2 * lip && side_w > lip, "chamfers would eat the ridges");
assert(floor_t >= 1.2, "floor too thin");

echo(str("poker chip tray: ", W, " x ", L, " x ", H, " mm; fit test ", Wf, " x ", L,
         "; channel R ", R, ", pitch ", pitch, ", chips ", chip_gap, " apart, pocket ", pocket_l,
         " (slack ", group_slack, "), divider ", gap_l, " x ", notch_h, " high; ridge ", ridge_w,
         ", bevel ", bevel, " (", bevel_wall, " of plastic behind it)"));

// ------------------------------------------------------------
// Modules
// ------------------------------------------------------------

// Outer block: rounded vertical corners, flat top at H, and the 45°
// bevel along both bottom edges that run in Y.
module body(w) {
    b = w / 2 - bevel;  // half-width of the flat bottom
    intersection() {
        linear_extrude(H)
            offset(r = corner_r) square([w - 2 * corner_r, L - 2 * corner_r], center = true);
        // XZ outline, 1 mm larger than the block everywhere but at the bevels.
        rotate([90, 0, 0]) linear_extrude(L + 2, center = true)
            polygon([
                [-(b + bevel + 1), bevel + 1], [-(b - 1), -1], [b - 1, -1], [b + bevel + 1, bevel + 1],
                [b + bevel + 1, H + 1], [-(b + bevel + 1), H + 1],
            ]);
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

// What is cut away for one channel at x = 0: the half-pipe less the
// divider, plus the 45° lip chamfer along both lips.
module channel_cut() {
    // Half-pipe, axis along Y at z = H, between the end walls.
    difference() {
        translate([0, -inner_l / 2, H])
            rotate([-90, 0, 0]) cylinder(r = R, h = inner_l);
        // The notch, extruded along Y over gap_l.
        translate([0, 0, H]) rotate([90, 0, 0])
            linear_extrude(gap_l, center = true) notch_profile();
    }
    // Lip chamfer: a 45° V along each lip. Its foot dips inside the
    // cylinder, so the chamfer meets the curve without a ledge.
    d = 1;
    translate([0, -inner_l / 2, 0])
        rotate([-90, 0, 0])
            linear_extrude(inner_l)
                // (in XY here: rotate([-90,0,0]) maps y -> -z)
                polygon([
                    [-(R + lip + 1), -(H + 1)],
                    [  R + lip + 1,  -(H + 1)],
                    [  R - d,        -(H - lip - d)],
                    [-(R - d),       -(H - lip - d)],
                ]);
}

// The tray with n channels, in print orientation.
module tray(n) {
    difference() {
        body(tray_w(n));
        for (i = [0 : n - 1])
            translate([channel_x(i, n), 0, 0]) channel_cut();
    }
}

// The gauge: the tray's cross-section at the dividers (its stiffest
// section), gauge_t thick, lying flat on the bed.
module gauge() {
    linear_extrude(gauge_t)
        translate([0, -H / 2])
            projection(cut = true) rotate([-90, 0, 0]) tray(n_channels);
}

// One phantom chip, centred on the channel axis.
module chip() {
    translate([0, -chip_t / 2, 0]) rotate([-90, 0, 0]) cylinder(d = chip_d, h = chip_t);
}

// The phantom chips for n channels: chips_per_group each side of
// every divider, on the channel axis, spaced evenly in the pocket.
chip_colours = ["firebrick", "royalblue", "seagreen", "dimgray", "ivory"];
module chips(n) {
    for (i = [0 : n - 1])
        color(chip_colours[i % len(chip_colours)])
            for (side = [-1, 1], j = [0 : chips_per_group - 1])
                translate([channel_x(i, n), chip_y(j, side), H]) chip();
}

// ------------------------------------------------------------
// Render
// ------------------------------------------------------------
if (part == "tray") {
    tray(n_channels);
} else if (part == "fit") {
    tray(1);
} else if (part == "gauge") {
    gauge();
} else if (part == "assembly") {
    color("burlywood") tray(n_channels);
    chips(n_channels);
} else if (part == "clash") {
    intersection() {
        tray(n_channels);
        chips(n_channels);
    }
} else {
    assert(false, str("unknown part \"", part, "\""));
}
