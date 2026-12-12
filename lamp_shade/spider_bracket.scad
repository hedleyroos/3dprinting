// ============================================================
// Spider bracket — the original rattan shade on the lamp's hub
// ============================================================
//
// The lamp's first shade is rattan on a wire frame. Three wire spokes,
// wrapped in rattan, run in from its ring to a small centre ring that sat
// on the lampholder's barrel. When the cat knocked the lamp over, that
// ring broke off (photos in ref/original/). This bracket takes its place,
// on the hub from lamp_shade.scad:
//
//   * the BODY screws onto the hub's coarse thread, like the globe's
//     neck, and seats on the hub's flange. A flat plate round its foot
//     carries three V-grooves at 120 deg, which the spokes lie in;
//   * the CAP is a ring with matching V-grooves. It slips over the body's
//     neck onto the spokes and is glued down: the two flat faces, the
//     grooves round the spokes and the bore round the neck. The spokes are
//     then sealed in, and the shade and the bracket are one piece.
//
// The spokes are cut back about 20 mm, so their tips land just clear of
// the neck (spoke_tip_r). The neck's bore clears a G45 bulb, so the
// shade, with the bracket glued on, goes on and off over the bulb:
// lower it over the bulb and turn it to screw it onto the hub.
//
// With the faces together, each pair of V-grooves makes a diamond-shaped
// channel. It holds the thickest measured spoke with groove_clear to
// spare for the glue, and every spoke touches all four flanks or nearly.
//
// Frames (mm):
//   * bracket: z = 0 on the body's bed face, which sits on the hub's
//     flange; +z up, axis on z. The spokes lie along +x turned by 0, 120
//     and 240 deg, their axes in the joint between body and cap.
//   * cap: z = 0 on its underside, which faces the spokes. In the bracket
//     frame it sits at z = z_cap.
//   * holder (`assembly`): z = 0 on the top face of the lampholder's
//     shoulder ring, as in lamp_shade.scad. The bracket sits at
//     z = hub_flange_t.
//
// Printing (no supports): the body plate down, the cap the way it sits
// in use, grooves on the bed. The cap's groove flanks stand 50 deg from
// the bed, steeper than the 45 deg limit. Both parts' layers lie in the
// joint's plane: the glue joint is loaded in shear along the layers, and
// the spokes push on the groove flanks, so no load pulls layers apart.
// PLA+ at the user's choice (2026-12-12): the hub's thread fit is known
// in it, and the G45 LED runs cool.
//
// ORCA: printer="Qidi Q2 0.4 nozzle @Q2 0.4" process="0.20mm Standard @Qidi Q2"
// ORCA: filament="SUNLU PLA+ 2.0 @Q2 0.4" brim_type=no_brim
// ORCA: wall_loops=4 sparse_infill_density=40%
//
// Units: mm, degrees.

/* [Part] */
// bottom = the body, top = the cap, each in print orientation.
// both = assembled; exploded = the print plate; assembly = on the lamp.
// fit_cap / fit_hub: intersections that must come out empty or flat (faces touching).
part = "both";  // [bottom, top, both, exploded, assembly, fit_cap, fit_hub]

/* [Spokes] */
spoke_n      = 3;
spoke_d_min  = 4.07;  // Measured spoke diameter, rattan wrap included (2026-12-12)
spoke_d_max  = 4.17;
spoke_tip_r  = 35;    // Where the cut tips end, from the axis. 34-40 all fit
spoke_chord_now = [24.5, 27.8];  // Measured gap between neighbouring tips, before cutting
groove_half  = 40;    // Half-angle of the V-grooves, from vertical
groove_clear = 0.1;   // Extra depth on each groove, past a snug fit on the thickest spoke

/* [Body and cap] */
plate_d   = 110;   // Body plate and cap: outside diameter
plate_t   = 6;     // Body plate thickness
cap_t     = 6;     // Cap thickness
cap_clear = 0.3;   // Radial clearance, cap bore over the neck
edge_ch   = 1;     // Chamfer on the top edges (none on the bed faces)

/* [Globe thread] */
// Copied from lamp_shade.scad, which owns these numbers: the hub's male
// thread and the female one in the globe's neck. Change them there first.
gthread_maj_d    = 54;     // Male major diameter (on the hub)
gthread_pitch    = 4;
gthread_depth    = 1.4;    // Radial depth
gthread_flank    = 45;     // Flank angle from radial
gthread_crest    = 0.6;    // Male crest flat (axial)
gthread_clear_r  = 0.3;    // Radial clearance
gthread_clear_ax = 0.3;    // Axial clearance on EACH flank
gthread_len      = 12;     // Hub thread length
gthread_lead_in  = 1;      // Chamfer at the neck's mouth
neck_od          = 66;     // Neck outside diameter, as the globe's
hub_flange_t     = 2.4;    // The hub's flange: the body sits on its top face
hub_flange_d     = 80;

/* [Lamp] */
// Phantoms for the assembly (from lamp_shade.scad).
holder_maj_d  = 26.8;
holder_top_h  = 32;     // Shoulder top to the holder's top rim
shoulder_d    = 34;
bulb_d        = 45;     // G45 golf-ball bulb
bulb_len      = 80;
bulb_cap_d    = 22;
bulb_cap_len  = 23;
bulb_insert   = 17;     // How far the cap sits inside the holder

/* [Printer] */
bed      = [270, 270];
max_h    = 256;
plate_gap = 5;          // Between the parts on the print plate

/* [Quality] */
$fa = 1;    // Minimum angle — 1 deg gives max 360 facets per full circle
$fs = 0.4;  // Minimum facet edge length (mm) — matched to a 0.4 mm nozzle

eps = 0.01;

// ============================================================
// DERIVED
// ============================================================

// --- Thread (female, in the neck) ------------------------------
gm_maj_r  = gthread_maj_d / 2;                 // male (hub)
gm_min_r  = gm_maj_r - gthread_depth;
gm_w_root = gthread_crest + 2 * tan(gthread_flank) * gthread_depth;
gf_maj_r  = gm_maj_r + gthread_clear_r;        // female (this neck)
gf_min_r  = gm_min_r + gthread_clear_r;
gf_w_out  = gthread_crest - 2 * tan(gthread_flank) * gthread_clear_r + 2 * gthread_clear_ax;
gf_w_in   = gf_w_out + 2 * tan(gthread_flank) * (gf_maj_r - gf_min_r);

// --- Joint -----------------------------------------------------
// A round spoke of diameter d in a V of half-angle g has its axis
// (d / 2) / sin(g) from the apex. Each groove is cut groove_h deep, so
// the closed diamond holds a spoke up to channel_d across.
function v_centre(d) = (d / 2) / sin(groove_half);
groove_h  = v_centre(spoke_d_max) + groove_clear;
channel_d = 2 * groove_h * sin(groove_half);
z_cap     = plate_t;                           // the cap's underside
z_spoke   = plate_t;                           // the spokes' axis
neck_h    = max(gthread_len, z_cap + cap_t);   // flush with the cap's top
groove_r0 = neck_od / 2;                       // grooves start at the neck

// --- Cutting the spokes ------------------------------------------
// With the spokes at 120 deg, a tip sits chord / sqrt(3) from the axis.
tip_r_now   = [ for (c = spoke_chord_now) c / sqrt(3) ];
cut_len     = [ for (r = tip_r_now) spoke_tip_r - r ];
chord_after = spoke_tip_r * sqrt(3);

// --- Lamp phantoms ---------------------------------------------
bulb_z0 = holder_top_h - bulb_insert;              // cap end (holder frame)
bulb_zc = bulb_z0 + bulb_len - bulb_d / 2;         // glass centre

// ============================================================
// CHECKS
// ============================================================
assert(2 * plate_d + plate_gap <= bed[0] && plate_d <= bed[1], "Print plate doesn't fit the bed");
assert(neck_h <= max_h, "Taller than the printer");
assert(2 * gf_min_r >= bulb_d + 4, "Neck bore doesn't clear the bulb by 2 mm a side");
assert(spoke_tip_r >= neck_od / 2 + 0.5, "Spoke tips would hit the neck");
assert(plate_d / 2 - spoke_tip_r >= 15, "Under 15 mm of spoke held");
assert(plate_t - groove_h >= 2.5, "Under 2.5 mm of plate below the grooves");
assert(cap_t - groove_h >= 2.5, "Under 2.5 mm of cap above the grooves");
assert(90 - groove_half >= 48, "The cap's groove flanks overhang too far for printing");
assert(groove_h * tan(groove_half) > spoke_d_max / 2,
       "Spoke wider than its groove at the face: it would sit on the edges");
assert(channel_d - spoke_d_min <= 0.4, "Channel loose on the thinnest spoke by over 0.4 mm");

// ============================================================
// THREAD
// ============================================================
// A thread is a 2D "lobe" extruded with twist: a point at angle theta
// and height z is solid iff |theta + 360 z / pitch| <= phi(r), so the
// axial profile is read straight off the lobe's angular width. twist =
// -360 * turns makes it right-handed.

// Angular half-width of the lobe that yields a given axial width.
function lobe_angle(axial_width, pitch) = (axial_width / 2) / pitch * 360;

function thread_lobe_pts(r_min, r_maj, p_root, p_crest,
                         flank_steps = 10, crest_steps = 16) =
    concat(
        [ for (k = [0 : flank_steps])
            let (t = k / flank_steps,
                 r = r_min  + (r_maj  - r_min ) * t,
                 p = p_root + (p_crest - p_root) * t)
            [r * cos(p), r * sin(p)] ],
        [ for (k = [1 : crest_steps - 1])
            let (p = p_crest - 2 * p_crest * k / crest_steps)
            [r_maj * cos(p), r_maj * sin(p)] ],
        [ for (k = [flank_steps : -1 : 0])
            let (t = k / flank_steps,
                 r = r_min  + (r_maj  - r_min ) * t,
                 p = -(p_root + (p_crest - p_root) * t))
            [r * cos(p), r * sin(p)] ]
    );

module thread_solid(r_min, r_maj, p_root, p_crest, turns, pitch) {
    linear_extrude(height     = pitch * turns,
                   twist      = -360 * turns,
                   slices     = max(24, round(turns * 72)),
                   convexity  = 10)
        union() {
            circle(r = r_min);
            polygon(thread_lobe_pts(r_min, r_maj, p_root, p_crest,
                                    max(10, ceil(abs(p_root - p_crest) / 2)),
                                    max(16, ceil(p_crest))));
        }
}

// What the thread removes: the female thread, run out past both ends and
// in phase with the hub's (a whole number of pitches below the flange's
// top), and the entry chamfer at the mouth.
module thread_cut() {
    translate([0, 0, -gthread_pitch])
        thread_solid(gf_min_r, gf_maj_r,
                     lobe_angle(gf_w_in, gthread_pitch),
                     lobe_angle(gf_w_out, gthread_pitch),
                     ceil(neck_h / gthread_pitch) + 2, gthread_pitch);
    translate([0, 0, -eps])
        cylinder(h = gthread_lead_in + gf_maj_r - gf_min_r + eps,
                 r1 = gf_maj_r + gthread_lead_in, r2 = gf_min_r - eps);
}

// ============================================================
// BRACKET
// ============================================================

// A spoke's V-groove, cut into a face at z = 0, along +x from groove_r0
// past the rim. s = -1: the V opens upward (the body's top face);
// s = +1: it opens downward (the cap's underside).
module groove(s) {
    e = 1;
    translate([groove_r0, 0, 0])
        rotate([90, 0, 90])     // polygon (u, v) -> (y, z); extruded along x
            linear_extrude(plate_d / 2 + 1 - groove_r0)
                polygon([[0, s * groove_h],
                         [ (groove_h + e) * tan(groove_half), -s * e],
                         [-(groove_h + e) * tan(groove_half), -s * e]]);
}

module at_spokes() { for (i = [0 : spoke_n - 1]) rotate([0, 0, i * 360 / spoke_n]) children(); }

// A disc with its top edge chamfered.
module chamfered_disc(d, h) {
    cylinder(h = h - edge_ch, d = d);
    translate([0, 0, h - edge_ch - eps]) cylinder(h = edge_ch + eps, d1 = d, d2 = d - 2 * edge_ch);
}

// Bracket frame, plate down: as it prints and as it sits on the hub.
module body() {
    difference() {
        union() {
            chamfered_disc(plate_d, plate_t);
            cylinder(h = neck_h, d = neck_od);
        }
        thread_cut();
        // Neck top: chamfer the outer edge and the thread's exit.
        translate([0, 0, neck_h - edge_ch])
            difference() {
                cylinder(h = edge_ch + eps, d = neck_od + 1);
                cylinder(h = edge_ch + eps, d1 = neck_od, d2 = neck_od - 2 * edge_ch);
            }
        translate([0, 0, neck_h - edge_ch])
            cylinder(h = edge_ch + eps, r1 = gf_min_r, r2 = gf_min_r + edge_ch + eps);
        at_spokes() translate([0, 0, plate_t]) groove(-1);
    }
}

// Cap frame: underside at z = 0, the way it sits in use and prints.
module cap() {
    difference() {
        chamfered_disc(plate_d, cap_t);
        translate([0, 0, -eps]) cylinder(h = cap_t + 2 * eps, r = neck_od / 2 + cap_clear);
        translate([0, 0, cap_t - edge_ch])
            cylinder(h = edge_ch + eps, r1 = neck_od / 2 + cap_clear, r2 = neck_od / 2 + cap_clear + edge_ch + eps);
        at_spokes() groove(+1);
    }
}

module bracket() {
    color("#b8b0a0") body();
    color("#8a8070") translate([0, 0, z_cap]) cap();
}

// The cut spokes (thinnest), for the pictures.
module spokes(len = 140) {
    color("#d8c090") at_spokes()
        translate([spoke_tip_r, 0, z_spoke]) rotate([0, 90, 0]) cylinder(h = len, d = spoke_d_min);
}

// ============================================================
// ASSEMBLY PHANTOMS — holder frame
// ============================================================

// The hub's outline (lamp_shade.scad's hub, without its bore and flutes).
module hub_phantom() {
    cylinder(h = hub_flange_t, d = hub_flange_d);
    cylinder(h = hub_flange_t + gthread_len, r = gm_min_r);
    intersection() {
        translate([0, 0, hub_flange_t])
            thread_solid(gm_min_r, gm_maj_r,
                         lobe_angle(gm_w_root, gthread_pitch),
                         lobe_angle(gthread_crest, gthread_pitch),
                         gthread_len / gthread_pitch, gthread_pitch);
        cylinder(h = hub_flange_t + gthread_len, r = gm_maj_r + 1);
    }
}

module lamp_phantom() {
    color("#3a3a3a") {
        cylinder(h = holder_top_h, d = holder_maj_d);
        translate([0, 0, -5]) cylinder(h = 5, d = shoulder_d);
        translate([0, 0, -20]) cylinder(h = 15, d = shoulder_d + 4);
        translate([-45, -45, -45]) cube([90, 90, 25]);
    }
}

module bulb_phantom() {
    color("#e8e0c0", 0.55) {
        translate([0, 0, bulb_z0]) cylinder(h = bulb_cap_len, d = bulb_cap_d);
        hull() {
            translate([0, 0, bulb_z0 + bulb_cap_len - 1]) cylinder(h = 1, d = bulb_cap_d + 2);
            translate([0, 0, bulb_zc]) sphere(d = bulb_d);
        }
    }
}

// ============================================================
// RENDER
// ============================================================

echo(str("Joint: grooves ", groove_h, " deep; the channel holds Ø", channel_d, " (spoke ", spoke_d_min,
         " .. ", spoke_d_max, "); spokes held over ", plate_d / 2 - spoke_tip_r,
         " mm; spoke axis ", z_spoke + hub_flange_t, " above the shoulder"));
echo(str("Cutting: tips now ", tip_r_now, " from the axis; cut ", cut_len,
         " off each; then neighbouring tips are ", chord_after, " apart (", (neck_od / 2 + 1) * sqrt(3),
         " .. ", (plate_d / 2 - 15) * sqrt(3), " fits)"));
echo(str("Bore over the bulb: Ø", 2 * gf_min_r, " for a Ø", bulb_d, " bulb"));

if (part == "bottom") {
    body();
} else if (part == "top") {
    cap();
} else if (part == "both") {
    bracket();
    spokes();
} else if (part == "exploded") {
    // Each statement is one object on the plate.
    translate([-(plate_d + plate_gap) / 2, 0, 0]) body();
    translate([ (plate_d + plate_gap) / 2, 0, 0]) cap();
} else if (part == "assembly") {
    lamp_phantom();
    color("#606060") hub_phantom();
    translate([0, 0, hub_flange_t]) { bracket(); spokes(); }
    bulb_phantom();
} else if (part == "fit_cap") {
    intersection() { body(); translate([0, 0, z_cap]) cap(); }
} else if (part == "fit_hub") {
    intersection() { translate([0, 0, hub_flange_t]) body(); hub_phantom(); }
}
