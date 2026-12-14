// ============================================================
// poker_chip_tray.scad — a tray that holds 100 poker chips.
// Standalone, no external dependencies.
//
// Design record: poker_chips/PLAN.md.
//
// WHAT IT IS
//   Five half-pipe CHANNELS side by side, each holding 20 chips
//   standing on edge. A FINGER GAP in the middle of each channel
//   splits its 20 chips into two groups of 10, so a group of 10
//   can be pinched out without counting.
//   * Channel: a half-cylinder of radius R = chip_d/2 + chip_clear,
//     its axis in the tray's top surface. A chip's widest point sits
//     chip_clear below the surface; its upper half stands clear above
//     it for the fingers.
//   * Ridges between channels are ridge_w wide at the top, so chips
//     in neighbouring channels are (pitch - chip_d) apart and never
//     touch.
//   * Finger gap: a block gap_l long in the middle of each channel.
//     Over it the channel is cut only gap_drop deep: the block's top
//     is flat and the pocket above it follows the channel's curve.
//   * A 45° chamfer (lip) runs along every channel lip and along the
//     top edges of each finger-gap block, for the hand and for chips
//     going in. The outer vertical corners are rounded (corner_r).
//
// PRINTING
//   Printed as used: flat bottom on the bed, channels open upwards.
//   Every face of the channels and pockets faces up and every other
//   face is vertical, so nothing faces down but the bed face: no
//   supports. No wall ends free (the ridges meet the end walls and
//   the gap blocks), so no end columns are needed. PLA: the tray
//   carries no real load.
// ORCA: printer="Qidi Q2 0.4 nozzle @Q2 0.4" process="0.20mm Standard @Qidi Q2"
// ORCA: filament="SUNLU PLA+ 2.0 @Q2 0.4" brim_type=no_brim
//
// PARTS
//   tray     — the tray in print orientation (what `make` exports)
//   fit      — one channel, full length, side walls both sides:
//              tests the radius, both pockets and the finger gap
//              with 20 real chips (`make fit`)
//   assembly — the tray with 100 phantom chips in colour
//   clash    — intersection of the tray and the 100 phantom chips;
//              must be empty
//
// COORDINATES
//   Origin at the tray's centre on the bed. X runs across the
//   channels, Y along them, Z up. Units: mm.
// ============================================================

/* [Part] */
part = "tray";  // [tray, fit, assembly, clash]

/* [Chips] */
// Chip diameter (nominal; the fit test checks it)
chip_d = 40;
// Chip thickness (nominal)
chip_t = 3.3;
// Radial clearance between a chip and its channel
chip_clear = 0.75;
// Chips per group (one group each side of the finger gap)
chips_per_group = 10;
// Extra length per group, for brand-to-brand thickness and easy removal
group_slack = 2;

/* [Tray] */
// Channels across the tray
n_channels = 5;
// Ridge width at the top surface, between channels
ridge_w = 4;
// Outer side walls, at the top surface
side_w = 4;
// End walls
end_w = 4;
// Floor under the channel bottoms
floor_t = 2.4;

/* [Finger gap] */
// Length of the block in the middle of each channel
gap_l = 15;
// Depth of the channel over the block, below the top surface
gap_drop = 6;

/* [Edges] */
// 45° chamfer on the channel lips and the gap blocks' top edges
lip = 1;
// Radius of the outer vertical corners
corner_r = 4;

/* [Quality] */
$fa = 1;   // Minimum angle — 1° gives max 360 facets per full circle
$fs = 0.4; // Minimum facet edge length (mm) — matched to a 0.4 mm nozzle

/* [Hidden] */
eps = 0.01;

// ------------------------------------------------------------
// Derived values
// ------------------------------------------------------------
R       = chip_d / 2 + chip_clear;               // channel radius
pitch   = 2 * R + ridge_w;                       // channel spacing
chip_gap = pitch - chip_d;                       // chip to chip, across a ridge
pocket_l = chips_per_group * chip_t + group_slack; // one group's pocket
inner_l = 2 * pocket_l + gap_l;                  // channel length
H       = floor_t + R;                           // tray height (top surface)
L       = inner_l + 2 * end_w;                   // tray length (Y)
block_z = H - gap_drop;                          // top of the finger-gap block
block_h = R - gap_drop;                          // block above the channel bottom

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
assert(chip_gap >= 3, str("chips in neighbouring channels only ", chip_gap, " apart"));
assert(block_h >= chip_d / 4,
       str("finger-gap block only ", block_h, " above the channel bottom; chips would slide over it"));
assert(chip_clear > 0, "chips need clearance in the channel");
assert(group_slack > 0, "a group of chips needs slack in its pocket");
assert(gap_drop > lip && block_h > lip, "the lip chamfer must fit on the finger-gap block");
assert(2 * corner_r <= min(W, L) && corner_r <= min(side_w, end_w),
       "corner radius larger than the outer walls");
assert(ridge_w > 2 * lip && side_w > lip, "chamfers would eat the ridges");
assert(floor_t >= 1.2, "floor too thin");

echo(str("poker chip tray: ", W, " x ", L, " x ", H, " mm; fit test ", Wf, " x ", L,
         "; channel R ", R, ", pitch ", pitch, ", chips ", chip_gap, " apart, pocket ", pocket_l,
         ", block ", block_h, " high"));

// ------------------------------------------------------------
// Modules
// ------------------------------------------------------------

// Outer block: rounded vertical corners, flat top at H.
module body(w) {
    linear_extrude(H)
        offset(r = corner_r) square([w - 2 * corner_r, L - 2 * corner_r], center = true);
}

// YZ profile of the finger-gap block, with its top edges chamfered.
// Extruded across X and taken out of the channel cylinder, it leaves
// the block standing in the channel. Reaches below the floor; only
// its part inside the cylinder matters.
module block_profile() {
    b = gap_l / 2;
    polygon([
        [-b,          -1],
        [ b,          -1],
        [ b,          block_z - lip],
        [ b - lip,    block_z],
        [-(b - lip),  block_z],
        [-b,          block_z - lip],
    ]);
}

// What is cut away for one channel at x = 0: the half-pipe less the
// finger-gap block, plus the 45° lip chamfer along both lips.
module channel_cut() {
    // Half-pipe, axis along Y at z = H, between the end walls.
    difference() {
        translate([0, -inner_l / 2, H])
            rotate([-90, 0, 0]) cylinder(r = R, h = inner_l);
        // The block, extruded across X.
        rotate([90, 0, 90])
            linear_extrude(2 * R + 2, center = true) block_profile();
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

// One phantom chip, centred on the channel axis.
module chip() {
    translate([0, -chip_t / 2, 0]) rotate([-90, 0, 0]) cylinder(d = chip_d, h = chip_t);
}

// The phantom chips for n channels: chips_per_group each side of
// every finger gap, on the channel axis, spaced evenly in the pocket.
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
