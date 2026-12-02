// ============================================================
// Drum shade — a twisted, bladed cylinder for the B22 bedside lamp
// ============================================================
//
// A second shade for the hub in lamp_shade.scad: an open cylinder,
// 250 mm across and 250 mm high, in the style of MODERN MACHINE's
// "Twisted Pendant Lamp" (photos in ref/twisted/). Our own geometry.
//
// It screws onto the hub with the globe's thread. The neck sits well
// above the drum's bottom edge and six struts climb from it to the wall,
// so the drum hangs low around the lamp.
//
// THE WALL. A solid shell, D thick, with every cell cut through it as a
// slanted tube. What is left between the tubes are the ribs: each a deep
// blade with a fat, round crest on the outside and a smaller round edge
// on the inside, the edge displaced from the crest (the slant). The cells are
// leaf-shaped and staggered, so every joint is a Y:
//
//   * a cell's sides leave its lower tip at ang_a and ang_c, and a middle
//     run at ang_b joins them (the outline is one smooth curve through
//     those three directions on each side);
//   * some cells are split by a thinner rib, and some carry a strand deep
//     inside, a second, finer layer seen through the cell;
//   * both edges are rows of points, the same height: the rows of cells are
//     centred on the drum, and the cells beyond the last row each way are
//     opened out to the edge (the "notches" between the points).
//
// WHY IT PRINTS WITHOUT SUPPORTS. The drum prints upside down, standing on
// the tips of its top points. Those tips alone would be a poor footing (24
// islands 2.4 mm wide, which Orca also flags), so they stand on a thin BED
// RING that joins them: cut it off at each tip after printing. The notches
// between the points then close over as arches, like every other cell.
// A rib may climb as shallowly as ang_a (35 deg), which alone would
// not print. But the blade below its crest is a slanted plate, and a plate
// that holds a line climbing at 35 deg AND a line running inward and up
// at the slant is much steeper than either: 50 deg here. The slant always
// rises going inward (in use), so in print each blade descends inward and
// its round crest has no shallow underside.
//
// Checks beyond the asserts (the scripts are in renders/):
//   * overhang_scan.py <print STL> 45: 97.2 % of the down-facing area is at
//     45 deg or steeper. The rest is the tips of the cells' arches (a few
//     mm2 each), thread facets, which read falsely shallow, and the round
//     inner edge of the 35 deg ribs on its lower side in print: an edge
//     climbing at 35 deg can't be rounded without passing through 35 deg
//     there, a strip about 1 mm wide (35 to 45 deg, 1.8 cm2 in all);
//   * floating_scan.py <print STL>: nowhere does solid start in mid-air;
//   * `make drum_canary` must FAIL: it proves Orca still checks this shape.
// Orca's "floating regions" is touchy here. It also means "resting on
// something thinner than one line", and a new seed or cell size can trip it
// at a cell tip or two: see RELIEF, and re-run `make drum` after any change.
//
// Frames (mm):
//   * drum: z = 0 at the tips of the bottom points, z = H at the tips of
//     the top ones, axis on z. Everything below is built in this frame, as
//     in use; the bed ring sits just above z = H.
//   * holder: as in lamp_shade.scad, z = 0 on the top of the lampholder's
//     shoulder ring. The drum frame sits z_b above it (z_b is negative:
//     the drum hangs below the shoulder).
//   * print: the drum turned over (a half turn about x, not a mirror, which
//     would reverse the thread), on the bed ring.
//   * unrolled: the wall's pattern is laid out flat, x round the drum
//     (arc length at radius R, seen from outside, increasing to the right)
//     and z up. A point at depth d below the outer surface is at radius
//     R - d and angle x / R.
//
// Printing (SUNLU PLA+ black, Qidi Q2, no supports, no brim: the bed ring
// is one). After printing, cut each top point free of the ring (flush
// cutters, two or three bites across its 13 mm) and sand the ends flat:
// ORCA: printer="Qidi Q2 0.4 nozzle @Q2 0.4" process="0.20mm Standard @Qidi Q2"
// ORCA: filament="SUNLU PLA+ 2.0 @Q2 0.4" brim_type=no_brim
// Solid blades: 3 walls fill a blade's thin edge and most of its crest.
// ORCA: layer_height=0.2 wall_loops=3
// Sliced 2026-12-02 (z_b = -50, points at both edges, round inner edges,
// bed ring included, about 10 g of it): 33 h 52 min, 790 g at 0.20 mm;
// 52 h 32 min, 807 g at 0.12 (`make drum LAYER=0.12`). The test band
// (`make band`) is 2 h 47 min, 67 g at 0.20, 4 h 15 min, 68 g at 0.12. Ø252 with the ring on a 270 mm
// bed: if Orca shows it outside the plate, nudge it 2 mm to the right (the
// Q2's front-left corner is an excluded area).
//
// Units: mm, degrees.
// ============================================================

/* [Part] */
part = "assembly";  // [assembly, drum, band, canary, drumuse, wall, wallprint, struts, hubfit, bulbfit]

/* [Size] */
H        = 250;    // Height
R        = 125;    // Outside radius
D        = 13;     // Wall depth: how far the blades reach inward
sector   = 360;    // Degrees of wall to build; under 360 for a quick look

/* [Cells] */
Nc       = 24;     // Cells per row. A multiple of 6, so each strut meets a joint
ang_a    = 35;     // A cell's side leaves its lower tip at this angle from horizontal,
ang_b    = 62;     // ...turns to this,
ang_c    = 90;     // ...and reaches its upper tip at this. The other side mirrors it
Lb       = 20;     // Length of the middle run
tooth_min = 8;     // The points at both edges are at least this high. As many rows fit as
                   // leave that, centred, so both edges get the same points (12.1 mm here)
jit      = 5.0;    // The joints are moved by up to this along the shallow ribs
                   // (which keeps those ribs' slope),
jit_x    = 1.2;    // ...and by this across them
seed     = 11;     // Which random pattern

/* [Ribs] */
rib_w    = 6.8;    // Rib width just below the crest, where it is widest
rib_in   = 4.4;    // Rib width at the inner surface, were the edge square (where the taper heads)
crest_in = 2.0;    // Depth over which the inner edge rounds off, the way the crest does
w_var    = 0.28;   // Cell-to-cell variation of the rib width, as a fraction
crest_f  = 0.5;    // Half-width of the flat left on the very crest
crest_d  = 2.8;    // Depth over which the crest rounds off
f_side   = 0.25;   // Rounding of a cell's side corners (0 sharp .. 0.25 one smooth curve)
f_lo     = 0.06;   // Rounding of its lower tip. That tip is a ceiling in print, so keep it
                   // small; but under 0.05 the tip is so sharp that the tube's facets twist
                   // there, and Orca reported "floating regions" at one joint (seed 11)
f_hi     = 0.10;   // Rounding of its upper tip
tip_w    = 2.4;    // Width of a point where it ends
// Relief at the inner edge of every cell's lower tip (see RELIEF below).
relief   = 4.0;    // The tip drops by this much at the inner surface,
relief_d = 2.2;    // ...over this last bit of the wall's depth,
relief_s = 3.5;    // ...fading out this far along the outline either side of the tip

/* [Slant] */
// The inner end of each cell tube is displaced from the outer end by this
// much, in use. slant_z must be positive: the tubes rise going inward.
slant_x  = -7;     // Round the drum
slant_z  = 9.5;    // Along the axis

/* [Strands] */
strand_p   = 0.42; // Share of the cells that carry a strand deep inside
split_p    = 0.2;  // Share of the cells split by a rib that comes out to the surface
strand_w   = 5.5;  // Its width (waisted: 0.8 of this in the middle, 1.8 at the ends)
strand_bow = 3.0;  // How far it may bow sideways
strand_d   = 6.0;  // How far a strand's outer face sits below the drum's surface

/* [Mount] */
// The drum's bottom edge, in the holder frame (z = 0 on the shoulder ring,
// where the hub sits). The user set it on 2026-12-02, unmeasured but sure
// it fits: 50 mm below the hub and 200 mm above it, "we can always
// adjust". With the other numbers as they are, the drum builds for any
// z_b from -3 to -67 (struts on row 3 down to -26, row 4 from -27);
// lower, even the top row would be too shallow for them.
z_b        = -50;
strut_n    = 6;
strut_t    = 5;      // Strut thickness
strut_th   = 9;      // Strut height where it meets the wall
strut_pen  = 2.5;    // How far a strut runs into the wall's depth
strut_sweep = 18;    // Each strut sweeps this many degrees round the axis on its way out
strut_min  = 50;     // The struts climb at least this steeply (degrees from horizontal)
strut_max  = 64;     // ...and at most this
strut_up   = 3;      // A strut's foot starts this far above the joint it lands on
pad_w      = 3;      // The rib a strut lands on is this much wider
collar_r   = 34.5;   // The openings between the struts close to a point at this radius

/* [Globe thread] */
// Copied from lamp_shade.scad, which owns these numbers: the hub's male
// thread and the female one in this neck. Change them there first.
gthread_maj_d    = 54;     // Male major diameter (on the hub)
gthread_pitch    = 4;
gthread_depth    = 1.4;    // Radial depth
gthread_flank    = 45;     // Flank angle from radial
gthread_crest    = 0.6;    // Male crest flat (axial); the root flat is what's left
gthread_clear_r  = 0.3;    // Radial clearance
gthread_clear_ax = 0.3;    // Axial clearance on EACH flank (= 0.3 radial on a 45 deg flank)
gthread_len      = 12;     // Hub thread length = the neck's height
gthread_lead_in  = 1;      // Chamfer at the hub's top and the neck's mouth
neck_od          = 66;     // Neck outside diameter
hub_flange_t     = 2.4;    // The hub's flange: the neck sits on its top face
hub_flange_d     = 80;
hub_bore_d       = 28;

/* [Lamp] */
// Phantoms for the assembly and the clearance checks (from lamp_shade.scad).
holder_maj_d  = 26.8;
holder_top_h  = 32;     // MEASURE: shoulder top to the holder's top rim
bulb_d        = 45;     // G45 golf-ball bulb
bulb_len      = 80;     // MEASURE: overall length, cap end to glass tip
bulb_cap_d    = 22;
bulb_cap_len  = 23;
bulb_insert   = 17;     // How far the cap sits inside the holder
shoulder_d    = 34;
base_top_z    = -20;    // MEASURE: the square base's top face, in the holder frame
base_w        = 90;     // MEASURE: its width

/* [Bed ring] */
// Printed under the tips of the top points, joined to them; cut off after.
ring_t   = 0.6;    // Thickness (3 layers at 0.20 mm, 5 at 0.12)
ring_in  = 5;      // How far it reaches inside the wall's inner surface,
ring_out = 1;      // ...and outside the drum

/* [Printability] */
e_min    = 45;     // Every down-facing blade face is at least this steep in print
band_h   = 70;     // Height of the test band (the first 70 mm of the print)
band_arc = 100;    // ...and how much of the circle it covers
slab_z0  = 0;      // part = "wallprint": the wall between these two print heights
slab_z1  = 250;

/* [Quality] */
$fa = 1;    // Minimum angle — 1 deg gives max 360 facets per full circle
$fs = 0.4;  // Minimum facet edge length (mm) — matched to a 0.4 mm nozzle
ns  = 5;    // Samples per spline segment of a cell outline
sm  = 7;    // Samples along each side of a strand

// ============================================================
// DERIVED
// ============================================================

eps = 0.01;
bed = [270, 270, 256];   // Qidi Q2 print volume

function unit(v) = v / norm(v);
function lerp(a, b, t) = a + t * (b - a);
function clamp01(t) = min(1, max(0, t));
function mean2(L) = [ for (c = [0, 1]) [ for (p = L) p[c] ] * [ for (p = L) 1 ] ] / len(L);

// --- Lattice (unrolled) ----------------------------------------
// Three edge vectors make a cell: from its lower tip P the right side
// runs va, vb, vc to the upper tip Q, and the left side vc, vb, va.
// va.z = vc.z, so every row of cells is level.
C_   = 2 * PI * R;
Px   = C_ / Nc;                                           // column pitch
hA   = Px / (1 / tan(ang_a) - 1 / tan(ang_c));
va   = [hA / tan(ang_a), hA];
vc   = [hA / tan(ang_c), hA];
vb   = Lb * [cos(ang_b), sin(ang_b)];
Pz   = vb.y + vc.y;                                       // row pitch
row  = vb + vc;                                           // row-to-row step
cell_h = va.y + vb.y + vc.y;
m_top  = floor((H - 2 * tooth_min - cell_h) / Pz);       // the last whole row: rows 0 .. m_top
tooth  = (H - m_top * Pz - cell_h) / 2;                   // the points' height, both edges
ua   = [cos(ang_a), sin(ang_a)];
na   = [-sin(ang_a), cos(ang_a)];

// --- Mount -----------------------------------------------------
gm_maj_r  = gthread_maj_d / 2;                 // male (hub)
gm_min_r  = gm_maj_r - gthread_depth;
gm_w_root = gthread_crest + 2 * tan(gthread_flank) * gthread_depth;
gf_maj_r  = gm_maj_r + gthread_clear_r;        // female (this neck)
gf_min_r  = gm_min_r + gthread_clear_r;
gf_w_out  = gthread_crest - 2 * tan(gthread_flank) * gthread_clear_r + 2 * gthread_clear_ax;
gf_w_in   = gf_w_out + 2 * tan(gthread_flank) * (gf_maj_r - gf_min_r);

zn0  = hub_flange_t - z_b;                     // neck: its mouth, on the hub's flange
zn1  = zn0 + gthread_len;                      // ...and its upper end, where the collar starts
r_w  = R - D;                                  // the wall's inner surface

// Each strut lands on the upright rib (vc) above a joint P(k, m_s): the
// rib's inner edge is a vertical line, so the strut's foot sits on it
// over its whole height. The foot's top is at z_att on the inner surface.
function z_att_of(m) = tooth + m * Pz + slant_z + strut_up + strut_th;
function slope_of(m) = atan((z_att_of(m) - zn1) / (r_w - gf_min_r));
// The collar's numbers for struts climbing at s (see THE COLLAR below).
// An arch edge that turns from the radial direction by g climbs at
// atan(tan(s) cos(g)); the arches are held to e_min + 1.
function arch_g_of(s)    = acos(tan(e_min + 1) / tan(s));
function arch_open_of(s) = collar_r * exp((180 / strut_n - asin(strut_t / 2 / collar_r)) * PI / 180 / tan(arch_g_of(s)));
// the steepest a strut's edge turns from radial as it sweeps round
function sweep_g_of(s)   = let (ao = arch_open_of(s))
    atan((r_w + ao) / 2 * 1.5 * strut_sweep * PI / 180 / (r_w - ao));
// A row will do if its strut is steep enough, and still steep enough
// along its edges once it sweeps (the sweep makes them about 4 deg
// shallower, so strut_min alone would pick rows the asserts then reject).
function row_ok(m) = let (s = slope_of(m))
    s >= max(strut_min, e_min + 1) ? atan(tan(s) * cos(sweep_g_of(s))) >= e_min + 1 : false;
// the lowest row that does
rows_ok = [ for (m = [0 : m_top]) if (row_ok(m)) m ];
m_s     = min(rows_ok);
z_att   = z_att_of(m_s);
strut_s = slope_of(m_s);                       // the struts' slope, from horizontal
function strut_k(j) = j * Nc / strut_n;
function is_strut_joint(k, m) = m == m_s && ((k % Nc) + Nc) % (Nc / strut_n) == 0;

// THE COLLAR. In print the cone of struts narrows upward into the neck,
// and the openings between the struts close as pointed arches. An arch
// edge that turns from the radial direction by gamma climbs at
// atan(tan(strut_s) cos(gamma)); it is held to e_min + 1.
arch_g   = arch_g_of(strut_s);
// Half-width (degrees) of an opening at radius r while it is still closing:
function arch_half(r) = r <= collar_r ? 0 : tan(arch_g) * ln(r / collar_r) * 180 / PI;
arch_open = arch_open_of(strut_s);
r_e      = r_w + strut_pen;                    // where the struts end, inside the wall

// --- Jitter ----------------------------------------------------
rows_ = m_top + 6;                             // tables cover rows -2 .. m_top + 3
rP  = rands(-1, 1, 2 * Nc * rows_, seed);
rQ  = rands(-1, 1, 2 * Nc * rows_, seed + 1);
rW  = rands(-1, 1, Nc * rows_, seed + 2);
rS  = rands(0, 1, 4 * Nc * rows_, seed + 3);
function wrapk(k) = ((k % Nc) + Nc) % Nc;
function ji(k, m) = wrapk(k) + Nc * (m + 2);
function jv(r, i) = jit * r[2 * i] * ua + jit_x * r[2 * i + 1] * na;
// P(k, m): the lower tip of cell (k, m).  Q(k, m): its upper tip.
// The two ends of each rib a strut lands on are not jittered, so that rib
// is exactly upright and all the struts' feet are at one height.
function P(k, m) = [k * Px, tooth] + m * row + (is_strut_joint(k, m) ? [0, 0] : jv(rP, ji(k, m)));
function Q(k, m) = [k * Px, tooth] + m * row + va + vb + vc
                   + (is_strut_joint(k + 1, m + 1) ? [0, 0] : jv(rQ, ji(k, m)));
// Counter-clockwise, seen from outside: lower tip, right side, upper tip, left side.
function cell_poly(k, m) = [P(k, m), Q(k, m - 1), P(k + 1, m + 1), Q(k, m), P(k, m + 1), Q(k - 1, m - 1)];
// The gap between two bottom points: the cell below the bottom row, opened downward.
// Its sides lean out so that each point narrows to tip_w at the edge.
z_far  = -40;
spread = (rib_w - tip_w) / 2 * (tooth - z_far) / tooth;
function notch_poly(k) = [[P(k, 0).x - spread, z_far], [P(k + 1, 0).x + spread, z_far],
                          P(k + 1, 0), Q(k, -1), P(k, 0)];
// The same at the top, turned half round: the cell above the top row, opened
// upward. Its lower tip is corner 0, so it gets the tip relief: in print it
// is the top of an arch, like every cell's.
z_far_t = H - z_far;
function notch_top_poly(k) = [P(k, m_top + 1), Q(k, m_top), [Q(k, m_top).x + spread, z_far_t],
                              [Q(k - 1, m_top).x - spread, z_far_t], Q(k - 1, m_top)];
// The rib a strut lands on is the edge P(k, m_s) -> Q(k - 1, m_s - 1). Two cells share
// it: cell (k, m_s), on its left side, and cell (k - 1, m_s - 1), on its right. Both
// get wider ribs, with no variation, so the strut's foot is wholly on the rib.
function beside_strut(k, m) = is_strut_joint(k, m) || is_strut_joint(k + 1, m + 1);
function cell_w(k, m) = beside_strut(k, m) ? rib_w + pad_w : rib_w * (1 + w_var * rW[ji(k, m)]);
// A strand, or none: [where it leaves the lower side, where it meets the upper side,
// its bow, whether it comes out to the surface].
function strand_of(k, m) = let (i = 4 * ji(k, m))
    !beside_strut(k, m) && rS[i] < strand_p + split_p
        ? [0.36 + 0.3 * rS[i + 1], 0.34 + 0.3 * rS[i + 2], strand_bow * (2 * rS[i + 3] - 1), rS[i] < split_p]
        : undef;

// --- Blade section ---------------------------------------------
// Rib half-width by depth below the outer surface: a round crest, then a
// straight taper, then a round inner edge. The inner edge is the crest
// again, smaller: a quarter ellipse over crest_in down to the same flat.
rc   = rib_w / 2;
d_ri = D - crest_in;                           // where the inner edge starts to round
function taper(d) = rc + (rib_in / 2 - rc) * (d - crest_d) / (D - crest_d);
function hw(d) = d <= 0 ? crest_f
               : d < crest_d ? max(crest_f, rc * sqrt(1 - pow(1 - d / crest_d, 2)))
               : d <= d_ri ? taper(d)
               : d < D ? max(crest_f, taper(d_ri) * sqrt(1 - pow((d - d_ri) / crest_in, 2)))
               : crest_f;
// A rib of width w (just below the crest) is this wide at depth d.
function rib_at(w, d) = w - 2 * (rc - hw(d));
// The depths the tubes are built at. The crest, the inner edge and the
// relief zone are sampled finely, because they are curves.
function qsort(v) = len(v) <= 1 ? v : let (p = v[floor(len(v) / 2)])
    concat(qsort([ for (x = v) if (x < p) x ]), [ for (x = v) if (x == p) x ], qsort([ for (x = v) if (x > p) x ]));
function dedup(v) = [ for (i = [0 : len(v) - 1]) if (i == 0 || v[i] - v[i - 1] > 0.05) v[i] ];
f_round = [0.06, 0.16, 0.32, 0.55, 0.8, 1];    // the crest's samples, as fractions of its depth
d_rel  = dedup(qsort(concat([ for (i = [0 : 6]) D - relief_d + relief_d * i / 6 ],
                            [ for (f = f_round) D - f * crest_in ])));
depths = concat([-3, 0], [ for (f = f_round) f * crest_d ], [(crest_d + d_ri) / 2], d_rel, [D + 3]);
d_out  = [ for (d = depths) if (d < strand_d - 0.3) d ];
d_in   = concat([strand_d - 0.6, (strand_d + d_ri) / 2], d_rel, [D + 3]);
// RELIEF. In print a cell's lower tip is the top of an arch, and the two
// blades beside it close over it. Because the tubes slant, they would close
// first right at the inner surface, where each blade meets the surface as a
// thin wedge: for a layer or two the new solid hangs on necks thinner than
// one line of plastic, and Orca reports "floating regions" (at 2 tips of
// 144, differently for every seed). So the tip is cut away a little at the
// inner edge: the arch then closes first inside the wall, between thick
// parts, and the last opening at the inner surface just shrinks shut.
// The cut starts with no slope and deepens as a square curve. A straight
// ramp left a sharp peak along the depth where it began: the arch closed
// there as two thin cusps meeting mid-slot, and Orca flagged one tip in
// most seeds and layer heights (seen 2026-12-02 with the struts on row 4).
// Rounded, the arch closes along a short front instead of at a point.
// Past the inner surface it carries on straight (it only has to cut air).
function relief_e(d) = let (u = max(0, d - (D - relief_d)) / relief_d)
    relief * (u <= 1 ? u * u : u);
sl     = [slant_x, slant_z];

// How steep a blade's down-facing (in print) face is, for a rib climbing
// at `ang`: the plate holds the rib's direction and the slant, less what
// the taper takes back.
taper_eq = (rib_w - rib_in) / 2 * D / (D - crest_d);
function s_perp(ang) = cos(ang) * slant_z - sin(ang) * slant_x;
function face_slope(ang) = acos(D * cos(ang) / norm([D, s_perp(ang) - taper_eq]));
// The blade's true thickness where its inner edge starts to round, for a
// rib climbing at `ang`.
function edge_thick(ang) = 2 * taper(d_ri) * (R - d_ri) / R * cos(atan(s_perp(ang) / D));

// --- Lamp phantoms ---------------------------------------------
bulb_z0 = holder_top_h - bulb_insert;              // cap end (holder frame)
bulb_zc = bulb_z0 + bulb_len - bulb_d / 2;         // glass centre

// ============================================================
// CHECKS
// ============================================================

assert(Nc % strut_n == 0, "Nc must be a multiple of strut_n, so every strut meets a joint");
assert(ang_a < ang_b && ang_b < ang_c && ang_c <= 100, "Cell angles must rise: ang_a < ang_b < ang_c");
assert(hA > 0 && m_top >= 2, "The cells don't fit the drum");
assert(slant_z > 0, "slant_z must be positive: the tubes must rise going inward");
assert(face_slope(ang_a) >= e_min + 3,
       str("Blades on the shallow ribs would print at only ", face_slope(ang_a), " deg; add slant"));
assert(min(edge_thick(ang_a), edge_thick(ang_b), edge_thick(ang_c)) >= 2,
       str("A blade's inner edge is only ", min(edge_thick(ang_a), edge_thick(ang_b), edge_thick(ang_c)), " mm thick"));
assert(rib_w * (1 - w_var) - 2 * crest_f > 3 && rib_in > 2, "Ribs too thin");
assert(crest_in > 2 * crest_f && d_ri > strand_d + 1 && d_ri > crest_d + 2, "crest_in out of range");
assert(Lb * 0.25 > rib_w / 2 && norm(vc) > 2 * rib_w, "Cells too small for their ribs");
assert(strand_d > crest_d + 1 && strand_d < D - 3, "strand_d must lie between the crest and the inner edge");
assert(tooth >= tooth_min && tooth < Pz, str("The points would be ", tooth, " high"));
assert(ring_t > 0 && ring_in >= 0 && ring_out >= 0 && 2 * (R + ring_out) <= bed[0], "Bed ring out of range");
// in print the relief's face climbs inward at this angle on average (the
// curve starts level, at the top of the arch, and ends twice as steep)
relief_slope = atan(relief / relief_d - (slant_z - (rib_w - rib_in) / 2 * D / (D - crest_d)) / D);
assert(relief_slope >= e_min, str("The tip relief's face would print at only ", relief_slope, " deg: deepen it"));
assert(relief < 0.6 * hA && relief_d < D - strand_d - 1, "The tip relief is too big for the cells");
assert(len(rows_ok) > 0,
       str("No row gives a steep enough strut for z_b = ", z_b, ": try a smaller strut_sweep"));
assert(strut_s <= strut_max,
       str("The struts would climb at ", strut_s, " deg: raise strut_max, or move z_b"));
assert(arch_open <= r_w - 12,
       str("The openings between the struts only finish closing at r = ", arch_open));
assert(collar_r > neck_od / 2 + 1, "collar_r must lie outside the neck");
assert(atan(tan(strut_s) * cos(sweep_g)) >= e_min + 1,
       str("The struts sweep too fast: their edges would climb at only ", atan(tan(strut_s) * cos(sweep_g)), " deg"));
assert(z_att + 1 <= tooth + m_s * Pz + slant_z + norm(vc) && z_att - strut_th >= tooth + m_s * Pz + slant_z + 2,
       "A strut's foot runs off the rib it lands on");
assert(z_att < H - tooth - 20, "The struts would reach the top points");
// the rib a strut lands on, at the depth where the strut ends and where the
// rib's inner edge starts to round (inside that, the foot's sides stand a
// little proud of the rounding, for the last crest_in of the depth)
rib_at_e = rib_at(rib_w + pad_w, D - strut_pen) * r_e / R;
rib_at_w = rib_at(rib_w + pad_w, d_ri) * (R - d_ri) / R;
assert(min(rib_at_e, rib_at_w) >= strut_t + 0.2,
       str("A strut's foot (", strut_t, " thick) is wider than its rib (", rib_at_e, " and ", rib_at_w, "): raise pad_w"));
assert(zn0 > 5, "The neck would hang below the drum's bottom edge");
assert(gf_min_r - bulb_d / 2 >= 3, str("Neck clears the bulb by ", gf_min_r - bulb_d / 2, " per side"));
assert(neck_od / 2 - gf_maj_r >= 5, "Neck wall under 5 mm behind the thread");
assert(2 * R <= bed[0] && H <= bed[2], "The drum doesn't fit the printer");
assert(z_b + tooth > base_top_z || R - D > base_w * sqrt(2) / 2 + 5,
       "The drum's bottom edge would foul the lamp's base");

// ============================================================
// THREADS (from lamp_shade.scad, unchanged)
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

// ============================================================
// THE WALL
// ============================================================

// --- Outlines (unrolled, 2D) ------------------------------------
// Inset a counter-clockwise polygon by w.
function inset(V, w) = let (n = len(V),
        nl = [ for (i = [0 : n - 1]) let (e = unit(V[(i + 1) % n] - V[i])) [-e.y, e.x] ])
    [ for (i = [0 : n - 1]) let (a = nl[(i + n - 1) % n], b = nl[i]) V[i] + w * (a + b) / (1 + a * b) ];
// Control polygon: each corner i is replaced by two points, a fraction
// F[i] of the way along its two edges. F = 0.25 at every corner is the
// plain quadratic B-spline of the polygon; less is a sharper corner.
function ctrl(V, F) = let (n = len(V)) [ for (i = [0 : n - 1])
        each [V[i] + F[i] * (V[(i + n - 1) % n] - V[i]), V[i] + F[i] * (V[(i + 1) % n] - V[i])] ];
// Closed quadratic B-spline.
function spline(Cp) = let (n = len(Cp)) [ for (j = [0 : n - 1])
        let (m0 = (Cp[(j + n - 1) % n] + Cp[j]) / 2, m1 = (Cp[j] + Cp[(j + 1) % n]) / 2)
        for (s = [0 : ns - 1]) let (t = s / ns) (1 - t) * (1 - t) * m0 + 2 * t * (1 - t) * Cp[j] + t * t * m1 ];
// A cell's outline where its ribs are widest: per point [x, z, nx, nz, wt],
// with the outward normal, and wt = how much of the tip relief the point
// gets (1 at the lower tip, 0 beyond relief_s from it; no relief if !tip).
// The lower tip is corner 0 of the polygon, so it is spline sample ns.
function outline4(V, w, F, tip = true) = let (O = spline(ctrl(inset(V, w / 2), F)), n = len(O))
    [ for (i = [0 : n - 1]) let (t = unit(O[(i + 1) % n] - O[(i + n - 1) % n]))
        [O[i].x, O[i].y, t.y, -t.x, tip ? max(0, 1 - norm(O[i] - O[ns]) / relief_s) : 0] ];

F_cell  = [f_lo, f_side, f_side, f_hi, f_side, f_side];
F_notch = [0.1, 0.1, f_side, f_hi, f_side];
F_top   = [f_lo, f_side, 0.1, 0.1, f_side];

// --- Strands ----------------------------------------------------
// A strand runs from L on a cell's lower side to U on its upper side.
// Position along it is t (0..1); it bows sideways and is waisted.
function s_hw(t) = strand_w * (0.4 + 0.5 * pow(2 * t - 1, 2));
function s_mid(t, bow) = bow * sin(180 * t);
function s_val(q, L, u, nl, ln, bow, side) = let (p = [q[0], q[1]] - L, t = clamp01(p * u / ln))
    side * (p * nl - s_mid(t, bow)) - s_hw(t);
function s_pt(t, L, U, nl, bow, side) = let (c = L + t * (U - L) + (s_mid(t, bow) + side * s_hw(t)) * nl)
    [c.x, c.y, -0.5 * side * nl.x, -0.5 * side * nl.y, 0];
// The part of outline O on one side of the strand (side = 1: its left;
// -1: its right), closed along the strand's curved edge.
function clipc(O, L, U, bow, side) = let (n = len(O), dv = U - L, ln = norm(dv), u = dv / ln, nl = [-u.y, u.x],
        s = [ for (q = O) s_val(q, L, u, nl, ln, bow, side) ],
        X = [ for (i = [0 : n - 1]) let (j = (i + 1) % n) if (s[i] * s[j] < 0)
                let (t = s[i] / (s[i] - s[j]), q = O[i] + t * (O[j] - O[i])) [([q[0], q[1]] - L) * u / ln, s[i] >= 0] ],
        ex = [ for (x = X) if (x[1]) x[0] ],  en = [ for (x = X) if (!x[1]) x[0] ],
        ok = len(ex) == 1 && len(en) == 1,
        curve = ok ? [ for (k = [1 : sm]) s_pt(clamp01(ex[0] + (en[0] - ex[0]) * k / (sm + 1)), L, U, nl, bow, side) ] : [])
    [ for (i = [0 : n - 1]) let (j = (i + 1) % n) each concat(
        s[i] >= 0 ? [O[i]] : [],
        s[i] * s[j] < 0 ? [ let (t = s[i] / (s[i] - s[j]), q = O[i] + t * (O[j] - O[i]), nn = unit([q[2], q[3]]))
                            [q[0], q[1], nn.x, nn.y, q[4]] ] : [],
        s[i] >= 0 && s[j] < 0 ? curve : []) ];

// --- Tubes (3D) -------------------------------------------------
function to3d(p, d) = let (rho = R - d, th = p.x / R * 180 / PI) [rho * cos(th), rho * sin(th), p.y];
// The outline at depth d: grown where the rib is thinner, moved by the
// slant, and dropped at the lower tip by the relief.
function ring3(O, d) = let (g = rc - hw(d), e = relief_e(d))
    [ for (q = O) to3d([q[0] + g * q[2], q[1] + g * q[3] - e * q[4]] + sl * d / D, d) ];
// The solid tube through outline O over the depths ds. Each end is closed
// by a fan; capL / capH push the fan's centre out, so that its chords stay
// clear of the wall.
module loft(O, ds, capL = 8, capH = 8) {
    n   = len(O);  K = len(ds);
    cen = mean2([ for (q = O) [q[0], q[1]] ]);
    pts = concat([ for (d = ds) each ring3(O, d) ],
                 [to3d(cen + sl * ds[0] / D, ds[0] - capL), to3d(cen + sl * ds[K - 1] / D, ds[K - 1] + capH)]);
    c0 = K * n;  c1 = K * n + 1;
    faces = concat(
        [ for (j = [0 : K - 2], i = [0 : n - 1]) let (i1 = (i + 1) % n)
            [j * n + i1, (j + 1) * n + i1, (j + 1) * n + i, j * n + i] ],
        [ for (i = [0 : n - 1]) [c0, (i + 1) % n, i] ],
        [ for (i = [0 : n - 1]) [c1, (K - 1) * n + i, (K - 1) * n + (i + 1) % n] ]);
    polyhedron(pts, faces, convexity = 4);
}

// Everything one cell removes from the shell.
module tube(V, w, F, strand = undef, tip = true) {
    O = outline4(V, w, F, tip);
    if (is_undef(strand)) loft(O, depths);
    else {
        L = lerp(V[0], V[1], strand[0]);  U = lerp(V[4], V[3], strand[1]);
        if (strand[3]) {
            // split through the whole wall: two tubes
            loft(clipc(O, L, U, strand[2], 1), depths);
            loft(clipc(O, L, U, strand[2], -1), depths);
        } else {
            // one tube down to the strand's outer face, then one each side of it
            loft(O, concat(d_out, [strand_d]), capH = 0);
            loft(clipc(O, L, U, strand[2], 1), d_in);
            loft(clipc(O, L, U, strand[2], -1), d_in);
        }
    }
}

function in_arc(x, arc) = arc >= 360 || (((x / R * 180 / PI) % 360) + 360) % 360 < arc + 25;

module cells(arc = sector) {
    for (m = [0 : m_top], k = [0 : Nc - 1])
        if (in_arc(P(k, m).x, arc)) tube(cell_poly(k, m), cell_w(k, m), F_cell, strand_of(k, m));
    for (k = [0 : Nc - 1]) {
        if (in_arc(P(k, 0).x, arc)) tube(notch_poly(k), rib_w, F_notch, tip = false);
        if (in_arc(P(k, m_top + 1).x, arc)) tube(notch_top_poly(k), rib_w, F_top);
    }
}

module wall(arc = sector) {
    difference() {
        rotate_extrude(angle = arc) translate([R - D, 0]) square([D, H]);
        cells(arc);
    }
}

// The bed ring (print only): just above the top points' tips, overlapping
// them a hair so it joins them.
module bed_ring(arc = sector) {
    translate([0, 0, H - eps])
        rotate_extrude(angle = arc) translate([R - D - ring_in, 0]) square([D + ring_in + ring_out, ring_t + eps]);
}

// ============================================================
// THE MOUNT: neck, collar and struts
// ============================================================

// The struts and the collar are one cone-shaped band from the neck's bore
// up and out to the wall, with an opening cut between each pair of
// struts. The band's upper face (zU) is the one that faces down in print.
function zU(r) = zn1 + (r - gf_min_r) * tan(strut_s);
function zL(r) = lerp(zn1, z_att - strut_th, (r - neck_od / 2) / (r_w - neck_od / 2));

// A strut's centre angle at radius r. Inside the wall it follows its rib,
// which the slant moves sideways with depth (or its foot would hang off
// the rib's side). From the rib's inner edge at r_w it sweeps round as it
// comes in, easing at both ends, then runs straight through the collar.
function ease(t) = let (c = clamp01(t)) c * c * (3 - 2 * c);
function strut_th0(j) = (P(strut_k(j), m_s).x + slant_x) / R * 180 / PI;
function strut_ang(j, r) = r >= r_w
    ? (P(strut_k(j), m_s).x + slant_x * (R - r) / D) / R * 180 / PI
    : strut_th0(j) - strut_sweep * ease((r_w - r) / (r_w - arch_open));
// Its angular half-width: strut_t thick, measured square to its own line.
function strut_half(r) = let (dr = 1,
        da = r >= r_w ? 0
           : (strut_sweep * (ease((r_w - r + dr) / (r_w - arch_open)) - ease((r_w - r - dr) / (r_w - arch_open)))) / (2 * dr),
        tb = r * da * PI / 180)
    asin(strut_t / 2 / r) * sqrt(1 + tb * tb);

// The steepest a strut's edge turns from the radial direction as it sweeps.
sweep_g = sweep_g_of(strut_s);

// The opening between struts j and j + 1, as a plan outline. Out to
// arch_open it is a pointed arch about its own centre line; beyond, it
// runs from one strut's side to the next one's.
module slot2d(j) {
    rs = [ for (i = [0 : 60]) collar_r + 0.01 + (r_e + 6 - collar_r) * i / 60 ];
    c0 = strut_ang(j, collar_r) + 180 / strut_n;
    function a_lo(r) = max(strut_ang(j, r) + strut_half(r), c0 - arch_half(r));
    function a_hi(r) = min(strut_ang(j, r) + 360 / strut_n - strut_half(r), c0 + arch_half(r));
    r1 = rs[len(rs) - 1];
    polygon(concat([ for (r = rs) r * [cos(a_lo(r)), sin(a_lo(r))] ],
                   // round the outer end: a straight chord would cut back inside the wall
                   [ for (i = [1 : 23]) let (a = lerp(a_lo(r1), a_hi(r1), i / 24)) r1 * [cos(a), sin(a)] ],
                   [ for (i = [len(rs) - 1 : -1 : 0]) let (r = rs[i]) r * [cos(a_hi(r)), sin(a_hi(r))] ]));
}

module strut_band() {
    g0 = gf_min_r - 1;
    difference() {
        rotate_extrude(convexity = 4)
            polygon([[g0, zU(g0)], [neck_od / 2, zU(g0)], [neck_od / 2, zn1],
                     [r_e, zL(r_e)], [r_e, zU(r_e)]]);
        for (j = [0 : strut_n - 1])
            translate([0, 0, zn1 - 5]) linear_extrude(zU(r_e) - zn1 + 10, convexity = 4) slot2d(j);
    }
}

module mount_body() {
    // neck band, solid to the bore (the thread is cut below)
    rotate_extrude() translate([gf_min_r - 1, zn0]) square([neck_od / 2 - gf_min_r + 1, gthread_len]);
    strut_band();
}

// What the thread removes: the female thread, run out past both ends and
// in phase with the hub's (a whole number of pitches below the flange's
// top), and the entry chamfer at the mouth.
module thread_cut() {
    translate([0, 0, zn0 - gthread_pitch])
        thread_solid(gf_min_r, gf_maj_r,
                     lobe_angle(gf_w_in, gthread_pitch),
                     lobe_angle(gf_w_out, gthread_pitch),
                     ceil(gthread_len / gthread_pitch) + 2, gthread_pitch);
    translate([0, 0, zn0 - eps])
        cylinder(h = gthread_lead_in + gf_maj_r - gf_min_r + eps,
                 r1 = gf_maj_r + gthread_lead_in, r2 = gf_min_r - eps);
}

// ============================================================
// THE DRUM — drum frame, as in use
// ============================================================

module drum(arc = sector) {
    difference() {
        union() {
            wall(arc);
            mount_body();
        }
        thread_cut();
    }
}

// Turned over for the bed: top points down, on the bed ring. A half turn,
// not a mirror.
module print_up() { translate([0, 0, H + ring_t]) rotate([180, 0, 0]) children(); }

// ============================================================
// ASSEMBLY PHANTOMS — holder frame
// ============================================================

// The hub's outline (lamp_shade.scad's hub, without its bore and flutes):
// enough to prove the neck clears it.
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
        translate([0, 0, base_top_z]) cylinder(h = -base_top_z - 5, d = shoulder_d + 4);
        translate([-base_w / 2, -base_w / 2, base_top_z - 25]) cube([base_w, base_w, 25]);
    }
}

// grow: extra radius all round (the clearance check uses 10).
module bulb_solid(grow = 0) {
    translate([0, 0, bulb_z0 - grow]) cylinder(h = bulb_cap_len + grow, d = bulb_cap_d + 2 * grow);
    hull() {
        translate([0, 0, bulb_z0 + bulb_cap_len - 1]) cylinder(h = 1, d = bulb_cap_d + 2 + 2 * grow);
        translate([0, 0, bulb_zc]) sphere(d = bulb_d + 2 * grow);
    }
}

// ============================================================
// RENDER
// ============================================================

echo(str("Wall: ", Nc, " x ", m_top + 1, " cells, pitch ", Px, " x ", Pz, "; a cell is ", cell_h, " high",
         "; points ", tooth, " high at both edges",
         "; ribs ", rib_w, " -> ", rib_in, " over ", D, " deep; blade faces print at ",
         face_slope(ang_a), " / ", face_slope(ang_b), " / ", face_slope(ang_c), " deg",
         "; inner edges ", edge_thick(ang_a), " / ", edge_thick(ang_b), " / ", edge_thick(ang_c), " thick"));
echo(str("Mount: neck z ", zn0, "..", zn1, " (drum frame); struts land on row ", m_s, ", feet at z ",
         z_att - strut_th, "..", z_att, ", climbing ", strut_s, " deg; arches turn ", arch_g,
         " deg and are open by r = ", arch_open));

if (part == "drum") {
    print_up() { drum(); bed_ring(); }
} else if (part == "band") {
    // Test print: the first band_h of the drum as printed (the bed ring, the
    // top points and the rows above them), over band_arc degrees. The cut
    // ends are free while it prints, so each gets a column, the full depth
    // of the wall.
    print_up() {
        bed_ring(band_arc);
        intersection() {
            wall(band_arc);
            translate([0, 0, H - band_h]) cylinder(h = band_h + 1, r = R + 5);
        }
        for (a = [0, band_arc])
            rotate([0, 0, a]) translate([R - D, a == 0 ? 0 : -5, H - band_h]) cube([D, 5, band_h]);
    }
} else if (part == "canary") {
    // The drum plus a cube floating in a cell high up. Orca must flag it;
    // if it doesn't, its check is blind on this geometry.
    print_up() union() {
        drum();
        bed_ring();
        translate([-1.5, -1.5, 60]) cube(3);
    }
} else if (part == "wallprint") {
    // the wall alone, as printed, between two print heights: to find what a
    // slicer complaint is about
    translate([0, 0, -slab_z0]) intersection() {
        print_up() { wall(); bed_ring(); }
        translate([0, 0, slab_z0]) cylinder(h = slab_z1 - slab_z0, r = R + 5);
    }
} else if (part == "drumuse") {
    // the drum the way it hangs, for looking at
    color("#e9e6df") drum();
} else if (part == "wall") {
    color("#e9e6df") wall();
} else if (part == "struts") {
    difference() { mount_body(); thread_cut(); }
} else if (part == "hubfit") {
    // Must be empty: the drum on the hub.
    intersection() {
        translate([0, 0, z_b + 0.05]) drum();   // lifted a hair: the neck rests ON the flange
        hub_phantom();
    }
} else if (part == "bulbfit") {
    // Must be empty: the drum against the bulb grown by 10 mm.
    intersection() {
        translate([0, 0, z_b]) drum();
        bulb_solid(grow = 10);
    }
} else if (part == "assembly") {
    lamp_phantom();
    color("#e8e0c0", 0.55) bulb_solid();
    color("#202020") render() hub_phantom();
    color("#d9d5cc") translate([0, 0, z_b]) render() drum();
} else {
    assert(false, str("Unknown part \"", part, "\""));
}
