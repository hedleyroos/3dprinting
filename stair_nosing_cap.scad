// ============================================================
// Stair Nosing Cap — inside corner
//
// A cap that fits over the corner of an aluminium stair nosing at the
// top of a staircase, where the nosing has lifted and become a trip
// hazard. The cap is glued down over the aluminium, so it holds the
// aluminium flat and gives the corner a safe top.
//
// The nosing is a standard 30 x 20 mm L-profile: a ribbed top 30 mm wide
// lying on the landing floor, and a leg 20 mm high hanging down the stair
// face. Where a white-painted wood piece sits under it, the leg is cut
// down to 6 mm: for 136 mm on the long run and 23.85 mm on the short run,
// both measured from the inside corner.
//
// The corner is an INSIDE corner of the stairwell: the landing floor
// wraps round three sides, the stairwell opening is the fourth quadrant.
//
// Coordinate system (as installed), units mm:
//   Z = 0  the landing floor's surface; +Z is up.
//   The stairwell opening is the +X,+Y quadrant.
//   Run A (the long run, along the white wood piece) runs along +X;
//     its stair face is the plane Y = 0.
//   Run B (the short run, over the laminate riser) runs along +Y;
//     its stair face is the plane X = 0.
//   The two runs meet on a 45-degree mitre along X = Y.
//
// Each run is one cross-section ("profile") pushed along the run. In the
// profile, u is the distance from the stair face toward the opening
// (+u is into the stairwell) and v is Z.
//
// PRINTING
// Upside down: the walking surface on the bed, the pocket that fits over
// the aluminium facing up. No supports. The edges a foot can strike are
// softened within that limit: the floor-side edge and the run ends are
// 45-degree bevels, the nose is a 4 mm round whose upper part is a
// 45-degree flat, and the rounds on edges that touch the bed rise under
// 0.6 mm off it, which prints like a first layer.
// The walking surface takes the textured PEI plate's grain, for grip.
// The first print is black PLA, to test the fit. A part that is stood on
// every day is structural, so the final one is ABS or PETG.
//
// ORCA: process="0.20mm Standard @Qidi Q2"
// ORCA: wall_loops=4 sparse_infill_density=100%
// ORCA: note="Stood on every day: PLA for the fit test, ABS or PETG for the stair."
//
// FITTING
// Glue: a bead of polyurethane construction adhesive on the aluminium.
// ============================================================

/* [Part] */
part = "print"; // [print, installed, section, fit_test]

/* [Aluminium nosing] */
alu_width  = 30;   // ribbed top: back edge to the front of the nose
alu_height = 20;   // overall: top of the nose to the bottom of the leg
alu_top    = 2.0;  // height of the top above the floor at the nose (not measured: a guess)
alu_leg    = 1.6;  // thickness of the leg (not measured: a guess)
cut_height = 6;    // overall height of the leg where the wood piece sits

/* [Runs] */
run_a = 180;   // run A (long), from the inside corner to the cap's end
cut_a = 136;   // run A's cut-down leg, from the inside corner
run_b = 100;   // run B (short), from the inside corner to the cap's end
cut_b = 23.85; // run B's cut-down leg, from the inside corner
cut_margin = 1.0; // the deep lip starts this far past each cut, in case the cut is long

/* [Cap] */
fit          = 0.25; // clearance per side over the aluminium
top          = 2.0;  // plate over the aluminium's top
lip          = 2.0;  // lip over the leg
back_wall    = 1.6;  // wall at the back edge, standing on the floor
back_slope   = 45;   // degrees from the floor; under 45 needs support upside down
end_chamfer  = 1.4;  // 45-degree bevel across the top at each run end

/* [Soft edges] */
// Where a foot can strike. Printed upside down, an edge on the bed can only
// be rounded where it rises less than about 0.6 mm off the bed; above that a
// slope must be 45 degrees or steeper.
nose_r      = 4.0; // round on the nose; its upper part is a 45-degree flat
edge_r      = 2.0; // round on the bevel's crest and where the nose meets the top
pocket_nose = 1.0; // 45-degree bevel in the pocket's front corner, inside the aluminium's
                   // rounded nose; keeps the cap's nose wall about 1.9 mm thick
lip_tip     = 0.8; // thickness of the lip's bottom edge
lip_taper   = 3.0; // height over which the lip tapers to lip_tip
corner_r    = 5.5; // plan radius of the L's outer point, at the floor

/* [Fit test] */
test_len = 25; // length of the straight test piece

/* [Quality] */
$fa = 1;   // Minimum angle — 1° gives max 360 facets per full circle
$fs = 0.4; // Minimum facet edge length (mm) — matched to a 0.4 mm nozzle

// ============================================================
// DERIVED
// ============================================================

u_nose = alu_leg;                    // front face of the aluminium leg
u_pf   = u_nose + fit;               // pocket front = inner face of the lip
u_f    = u_pf + lip;                 // front face of the cap
u_ab   = u_nose - alu_width - fit;   // pocket back = aluminium's back edge + fit
u_bw   = u_ab - back_wall;           // outer face of the back wall, at the top
top_z  = alu_top + fit + top;        // cap's top surface above the floor
u_foot = u_bw - top_z / tan(back_slope); // where the floor-side bevel meets the floor

c0     = u_foot + corner_r;          // centre of the rounded outer point, on X and on Y

span_a = run_a - u_foot;             // footprint along X
span_b = run_b - u_foot;             // footprint along Y
print_h = top_z + alu_height - alu_top; // height upside down, to the bottom of the deep lip

assert(back_slope >= 45, "a bevel under 45 degrees overhangs when printed upside down");
assert(span_a <= 265 && span_b <= 265, "the cap does not fit the 270 x 270 mm bed");
assert(print_h <= 256, "the cap is taller than the printer's 256 mm");
assert(c0 <= u_ab, "corner_r reaches the pocket");
assert(edge_r <= nose_r, "edge_r must not exceed nose_r");
assert(top_z - nose_r >= alu_top - cut_height + lip_taper, "the nose round and the lip taper overlap");

// ============================================================
// PROFILES (2-D, in u, v)
// ============================================================

// Points on an arc round c, from angle a0 to a1 (degrees).
function arc(c, r, a0, a1) =
    let (n = max(2, ceil(abs(a1 - a0) / 5)))
    [for (i = [0:n]) let (a = a0 + (a1 - a0) * i / n) c + r * [cos(a), sin(a)]];

// The nose: a round of nose_r whose upper part, where it would face up at
// less than 45 degrees, is replaced by its 45-degree tangent; the corner
// between that flat and the top is rounded by edge_r.
nose_o  = [u_f - nose_r, top_z - nose_r];              // centre of the nose round
nose_j  = u_f - nose_r * (2 - sqrt(2));                // where the 45-degree flat meets the top
crest_t = edge_r * tan(back_slope / 2);                // bevel crest round, tangent length
join_t  = edge_r * tan(22.5);                          // nose flat round, tangent length

// The cap's cross-section with a lip reaching the bottom of a leg of
// overall height h.
module cap_profile(h) {
    lb = alu_top - h;                                  // bottom of the lip
    pz = alu_top + fit;                                // pocket ceiling
    difference() {
        polygon(concat(
            [[u_foot, 0]],                                                  // bevel's foot on the floor
            arc([u_bw + crest_t, top_z - edge_r], edge_r, 90 + back_slope, 90), // bevel crest
            arc([nose_j - join_t, top_z - edge_r], edge_r, 90, 45),        // top into the nose flat
            arc(nose_o, nose_r, 45, 0),                                     // nose round
            [[u_f, lb + lip_taper],                                         // lip, outside
             [u_pf + lip_tip, lb],                                          // tapered bottom edge
             [u_pf, lb],
             [u_pf, 0]]
        ));
        // Pocket over the aluminium's top, open to the floor.
        polygon([[u_ab, -1], [u_ab, pz], [u_pf - pocket_nose, pz],
                 [u_pf, pz - pocket_nose], [u_pf, -1]]);
    }
}

// The aluminium's cross-section, for the ghost views.
module alu_profile(h) {
    translate([u_nose - alu_width, 0]) square([alu_width, alu_top]);
    translate([0, alu_top - h]) square([alu_leg, h]);
}

// ============================================================
// RUNS
// ============================================================

// A profile pushed along +X from x0 to x1 (its u becomes Y, its v Z).
module along_x(x0, x1) {
    translate([x0, 0, 0]) rotate([90, 0, 90])
        linear_extrude(height = x1 - x0, convexity = 6) children();
}

// The half of the plan that belongs to run A: Y <= X.
module half_a() {
    big = 1000;
    translate([0, 0, -big / 2])
        linear_extrude(height = big)
            polygon([[-big, -big], [big, big], [big, -big]]);
}

// One run of the cap along +X: the shallow lip over the cut-down leg,
// the deep lip beyond it, cut on the mitre and bevelled at its end.
module cap_run(len, cut) {
    x0 = u_foot - 1;                         // start behind the mitre's outer end
    xc = min(u_nose + cut + cut_margin, len); // where the deep lip starts
    e  = lip - lip_tip;                      // bevel on the lip's end, in plan
    intersection() {
        difference() {
            union() {
                along_x(x0, xc) cap_profile(cut_height);
                if (xc < len) along_x(xc, len) cap_profile(alu_height);
            }
            // 45-degree bevel across the top at the run's end.
            translate([len, 0, top_z]) rotate([0, 45, 0])
                cube([end_chamfer * sqrt(2), 1000, end_chamfer * sqrt(2)], center = true);
            // 45-degree bevel, in plan, on the outside of the lip's end.
            translate([len, u_f, 0]) rotate([0, 0, 45])
                cube([e * sqrt(2), e * sqrt(2), 1000], center = true);
        }
        half_a();
    }
}

// The L's outer point, rounded in plan: the floor-side profile swept a
// quarter turn round a vertical axis at (c0, c0). Its radius r is c0 - u.
module outer_point() {
    translate([c0, c0, 0]) rotate([0, 0, 180])
        rotate_extrude(angle = 90)
            intersection() {
                translate([c0, 0]) mirror([1, 0]) cap_profile(cut_height);
                translate([0, -1]) square([corner_r, top_z + 2]);
            }
}

// The aluminium along +X, for the ghost views.
module alu_run(len, cut) {
    x0 = u_nose - alu_width - 1;
    xc = min(u_nose + cut, len);
    intersection() {
        union() {
            along_x(x0, xc) alu_profile(cut_height);
            if (xc < len) along_x(xc, len) alu_profile(alu_height);
        }
        half_a();
    }
}

// Run B is a run along +X reflected across the mitre plane X = Y.
module to_b() { mirror([1, -1, 0]) children(); }

module cap() {
    difference() {
        union() {
            cap_run(run_a, cut_a);
            to_b() cap_run(run_b, cut_b);
        }
        translate([c0 - 500, c0 - 500, -500]) cube([500, 500, 1000]);
    }
    outer_point();
}

// Upside down, centred on the bed.
module print_pose() {
    translate([-(u_foot + run_a) / 2, (u_foot + run_b) / 2, top_z])
        rotate([180, 0, 0]) children();
}

// ============================================================
// GHOST VIEWS
// ============================================================

module landing() {
    depth = 60;
    color([0.55, 0.53, 0.50])
        difference() {
            translate([-120, -120, -depth]) cube([run_a + 140, run_b + 140, depth]);
            translate([0, 0, -depth - 1]) cube([run_a + 100, run_b + 100, depth + 2]);
        }
}

module installed() {
    // Turned so the view matches the first photo: run B (short) runs to
    // the right, run A (long) runs down the picture.
    rotate([0, 0, -90]) {
        landing();
        color([0.80, 0.80, 0.82]) {
            alu_run(run_a + 40, cut_a);
            to_b() alu_run(run_b + 40, cut_b);
        }
        color([0.12, 0.12, 0.12]) cap();
    }
}

// The cross-section over the full leg, with the aluminium and the stair.
module section() {
    color([0.12, 0.12, 0.12]) cap_profile(alu_height);
    color([0.80, 0.80, 0.82]) alu_profile(alu_height);
    color([0.55, 0.53, 0.50]) {
        translate([u_foot - 10, -12]) square([-(u_foot - 10), 12]);   // landing floor
        translate([-12, -40]) square([12, 28]);                       // stair face
    }
}

// ============================================================
// RENDER
// ============================================================

if (part == "print") {
    print_pose() cap();
} else if (part == "installed") {
    installed();
} else if (part == "section") {
    section();
} else if (part == "fit_test") {
    // A straight piece with the deep lip: try it on the full-height leg.
    translate([0, 0, top_z]) rotate([180, 0, 0])
        rotate([90, 0, 90]) linear_extrude(height = test_len) cap_profile(alu_height);
}
