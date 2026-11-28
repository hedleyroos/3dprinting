// ============================================================
// Lamp shade — a twisted lattice globe for a B22 bedside lamp
// ============================================================
//
// The old shade broke at its mount when the cat knocked the lamp over.
// This one is two parts:
//
//   * a HUB that screws onto the B22 lampholder's barrel thread and
//     seats on the plain shoulder ring at the foot of that thread. Its
//     outside carries a coarse thread for the globe, and an Ø80 flange
//     that is the globe's stop and the grip for holding the hub still;
//   * a Ø200 lattice GLOBE that screws onto the hub. To change the bulb,
//     unscrew the globe and lift it off over the bulb (the neck clears a
//     G45 golf-ball bulb).
//
// The barrel thread's pitch is unknown, so `gauges` comes first: four
// test rings, each with exactly the hub's thread profile at one pitch.
//
// Frames (mm):
//   * holder: z = 0 on the top face of the shoulder ring, +z up the
//     barrel, axis on z. The hub's frame is the same: its flange's flat
//     face sits on the shoulder. `assembly` is drawn in this frame.
//   * gauges: z = 0 on the bed, each ring's axis vertical.
//   * globe: z = 0 at the neck's bed face (the globe prints neck down,
//     the way it stands in use). In the holder frame it sits on the
//     hub's flange, at z = hub_flange_t.
//
// The lattice ("kissing strands"). N ribbon-section strands run from
// the neck band to the rim collar. Along the profile they use the
// conformal coordinate u = integral(ds / r): a curve that crosses the
// meridians at a constant angle is a straight line in (u, theta), and
// cells keep their shape as the radius shrinks. Strand j sits at
//
//   theta_j(u) = 360 j / N + T(u) + A sin(Phi(u) + 180 j)
//
// Odd strands run in antiphase, so neighbours touch ("kiss") once per
// wave, which gives staggered lens-shaped cells. T is the twist and
// Phi the wave's phase; both advance at a rate k(u) that the overhang
// rule allows (see LATTICE below), so on the 45 deg cones k = 0 and the
// strands run straight down the meridians.
//
// Printing (SUNLU PLA+ black, Qidi Q2, no supports):
//   * gauges, hub: flat, 0.12 mm layers, 4 walls, 40 % infill, no brim.
//     The Makefile passes those on top of the ORCA lines below.
//   * globe: neck down, 0.20 mm, 8 mm outer brim (a small footprint for a
//     tall part). The ORCA lines below are the globe's. Every strand
//     climbs at 45 deg or steeper and grows out of the neck band, so no
//     region starts in mid-air.
//
// ORCA: printer="Qidi Q2 0.4 nozzle @Q2 0.4" process="0.20mm Standard @Qidi Q2"
// ORCA: filament="SUNLU PLA+ 2.0 @Q2 0.4" brim_type=outer_only brim_width=8
// Solid strands: the stock 2 walls leave a 3 mm strand two thin skins round a
// 15 % infill core, hollow where a knock bends it. 4 walls fill it.
// ORCA: wall_loops=4
//
// Units: mm, degrees.
// ============================================================

/* [Part] */
part = "assembly";  // [assembly, gauges, hub, globe, coupon, canary, strand, sector]

/* [Holder thread] */
// The lampholder's barrel: an external thread. Its pitch came from the
// gauge rings: the 1.5 fits. 60 deg profile (flanks 30 deg from radial): at a
// 1-1.5 mm pitch, 45 deg flanks would engage only ~0.1 mm.
holder_maj_d     = 26.8;   // Measured major (crest) diameter of the barrel thread
holder_pitch     = 1.5;    // The 1.5 gauge ring fits the barrel (2026-11-28)
holder_flank     = 30;     // Flank angle from radial (30 = a 60 deg thread)
holder_crest     = 0.125;  // Barrel's crest flat, as a fraction of the pitch (ISO: 1/8)
holder_clear_r   = 0.25;   // Radial clearance over the barrel's crest
holder_clear_ax  = 0.15;   // Axial clearance on EACH flank. 0.15 = the 0.25 radial
                           // clearance carried along a 30 deg flank, so the groove
                           // is the barrel's tooth grown evenly all round.
holder_engage    = 0.33;   // Ridge reach into the barrel, as a fraction of the
                           // pitch: female minor = major - 2 x engage x pitch.
                           // ISO goes to 0.54; 0.33 keeps clear of an unknown root.
barrel_thread_len = 10;    // MEASURE: threaded length of the barrel above the shoulder
holder_top_h     = 32;     // MEASURE: shoulder top to the holder's top rim

/* [Hub] */
hub_thread_len   = 8;      // Length of the holder thread in the hub
hub_relief_h     = 1.5;    // Plain bore below the thread, clearing the barrel's run-out
hub_relief_d     = 27.6;
hub_bed_chamfer  = 1;      // 45 deg chamfer on the bore at the bed face
hub_bore_d       = 28;     // Plain bore above the thread, clearing the bayonet section
hub_flange_d     = 80;     // The globe's stop, and the grip for holding the hub
hub_flange_t     = 2.4;
hub_flutes       = 24;     // Grip scallops round the flange rim
hub_flute_r      = 2.5;
hub_flute_depth  = 1.2;
hub_edge_ch      = 0.6;    // Chamfer on the flange's edges

/* [Globe thread] */
// Coarse single-start right-hand thread: male on the hub, female in the
// globe's neck. 45 deg flanks, self-supporting both ways up.
gthread_maj_d    = 54;     // Male major diameter (on the hub)
gthread_pitch    = 4;
gthread_depth    = 1.4;    // Radial depth
gthread_flank    = 45;     // Flank angle from radial
gthread_crest    = 0.6;    // Male crest flat (axial); the root flat is what's left
gthread_clear_r  = 0.3;    // Radial clearance
gthread_clear_ax = 0.3;    // Axial clearance on EACH flank (= 0.3 radial on a 45 deg flank)
gthread_len      = 12;     // Hub thread length = the globe's neck height
gthread_lead_in  = 1;      // Chamfer at the hub's top and the neck's mouth

/* [Globe shape] */
// Profile of the lattice's mid-surface, bottom to top: vertical neck
// band, a fillet, a cone flaring out, the belly (part of an ellipse,
// tangent to both cones), a cone closing in, a fillet, a vertical rim
// collar with a rounded top.
globe_d          = 200;    // Outside diameter at the equator
belly_b          = 70;     // Vertical semi-axis of the belly ellipse
cone_angle       = 48;     // Slope of both cones from horizontal. 3 deg over the
                           // 45 deg limit: room to close the rim slots in pointed
                           // arches (below), and margin on the steepest part
neck_od          = 66;     // Neck band outside diameter: 5.7 mm of wall behind the
                           // thread, where a knocked-over lamp bends the mount
neck_fillet      = 8;      // Blend radius, neck band to lower cone
rim_d            = 70;     // Opening at the top (inside diameter)
rim_h            = 5;      // Straight part of the rim collar
rim_fillet       = 8;      // Blend radius, upper cone to rim collar
profile_step     = 1.5;    // Sampling step along the profile (and the strands)

/* [Lattice] */
density          = 64;     // [48, 56, 64] Number of strands; sets their width too. 64: the user's pick
strand_t         = 3.0;    // Strand thickness, across the surface (3 vs 2.5: 1.44x
                           // the bending strength, 1.7x the stiffness, against knocks)
alpha0           = 20;     // Twist: strand lean from the meridian at the equator
kiss_overlap     = 1.8;    // Neighbours overlap this much where they kiss (equator).
                           // 1.8 makes merged nodes (the joints that hold the lattice
                           // together); 0.8 was a bare touch
slot_min         = 0.8;    // Narrower slots than this are filled: the solid neck
                           // cone and rim collar run out to where slots reach it
twist_dir        = 1;      // [1, -1] Which way the lattice leans
sector           = 360;    // Strands drawn (deg); 60 for a quick preview

/* [Printability] */
e_min            = 45;     // Every strand climbs at least this steeply (from horizontal)
e_margin         = 1.5;    // Designed this much steeper; the asserts check e_min

/* [Gauges] */
gauge_pitches    = [1.0, 1.25, 1.5, 1.75];  // One ring per pitch
gauge_od         = 36;     // Ring outer diameter
gauge_h          = 6;      // Ring height: 3.4 turns at 1.75, 6 at 1.0
gauge_lead_in    = 0.5;    // 45 deg chamfer on the bore at both ends
gauge_chamfer    = 0.5;    // 45 deg chamfer on the outer edge at both ends
gauge_text_size  = 2.6;    // Pitch label: digit height (Liberation Sans Bold)
gauge_text_depth = 0.6;    // ...debossed this deep into the top face
gauge_gap        = 8;      // Gap between rings on the plate

/* [Coupon] */
coupon_sector    = 90;     // Degrees of lattice in the coupon (the neck stays whole)
coupon_z         = 100;    // The coupon is the globe below this height: the mount,
                           // the long lower ribs and the first row of joints (z 87-93
                           // by density), i.e. the load path a fall breaks

/* [Lamp] */
// Phantoms for the assembly and the clearance checks.
bulb_d           = 45;     // G45 golf-ball bulb
bulb_len         = 80;     // MEASURE: overall length, cap end to glass tip
bulb_cap_d       = 22;     // B22 cap
bulb_cap_len     = 23;
bulb_insert      = 17;     // How far the cap sits inside the holder
shoulder_d       = 34;     // Phantom shoulder ring (only drawn)

/* [Quality] */
$fa = 1;    // Minimum angle — 1 deg gives max 360 facets per full circle
$fs = 0.4;  // Minimum facet edge length (mm) — matched to a 0.4 mm nozzle

// ============================================================
// DERIVED
// ============================================================

eps = 0.01;
bed = [270, 270, 256];   // Qidi Q2 print volume

label_font = "Liberation Sans:style=Bold";

// Inclusive running sum.
function cumsum(v) = [ for (i = 0, a = 0; i < len(v); a = a + v[i], i = i + 1) a + v[i] ];

// --- Threads (generic) ---------------------------------------
// A female thread is the male's tooth grown by the clearances. At
// radius r the male tooth is  crest + 2 tan(flank) (R - r)  wide axially
// (R = its major radius); the groove adds 2 x clear_ax to that.
//   groove width at the groove bottom (R + clear_r):
function groove_w_out(crest, flank, clear_r, clear_ax) =
    crest - 2 * tan(flank) * clear_r + 2 * clear_ax;
//   ...and at radius r_in, further in:
function groove_w_in(w_out, flank, r_out, r_in) = w_out + 2 * tan(flank) * (r_out - r_in);

// --- Holder thread (female, cut into the gauges and the hub) --
// Everything is a function of the pitch, so one definition serves all
// four gauges and, once the pitch is known, the hub.
holder_maj_r = holder_maj_d / 2;
hf_maj_r     = holder_maj_r + holder_clear_r;                 // groove bottom
function hf_min_r(p) = holder_maj_r - holder_engage * p;      // ridge crest = bore
function hf_w_out(p) = groove_w_out(holder_crest * p, holder_flank,
                                    holder_clear_r, holder_clear_ax);
function hf_w_in(p)  = groove_w_in(hf_w_out(p), holder_flank, hf_maj_r, hf_min_r(p));
function hf_ridge(p) = p - hf_w_in(p);                        // ridge crest width

// --- Globe thread --------------------------------------------
gm_maj_r  = gthread_maj_d / 2;                 // male (hub)
gm_min_r  = gm_maj_r - gthread_depth;
gm_w_root = gthread_crest + 2 * tan(gthread_flank) * gthread_depth;
gm_root   = gthread_pitch - gm_w_root;         // root flat
gf_maj_r  = gm_maj_r + gthread_clear_r;        // female (globe neck)
gf_min_r  = gm_min_r + gthread_clear_r;
gf_w_out  = groove_w_out(gthread_crest, gthread_flank, gthread_clear_r, gthread_clear_ax);
gf_w_in   = groove_w_in(gf_w_out, gthread_flank, gf_maj_r, gf_min_r);

// --- Hub -----------------------------------------------------
hub_h     = hub_flange_t + gthread_len;
globe_z0  = hub_flange_t;                      // globe frame -> holder frame

// --- Gauges --------------------------------------------------
n_gauges   = len(gauge_pitches);
gauge_cols = 2;
gauge_rows = ceil(n_gauges / gauge_cols);
gauge_step = gauge_od + gauge_gap;
function gauge_pos(i) =
    [((i % gauge_cols) - (gauge_cols - 1) / 2) * gauge_step,
     -(floor(i / gauge_cols) - (gauge_rows - 1) / 2) * gauge_step, 0];

// The label sits on the flat top annulus, between the bore's chamfer
// and the rim's. Straight text on a curved band: its ends sit the
// sagitta further in than its middle.
gauge_band_r0  = hf_maj_r + gauge_lead_in;          // band inner edge
gauge_band_r1  = gauge_od / 2 - gauge_chamfer;      // band outer edge
gauge_text_w   = 2.6 * gauge_text_size;             // "1.75" (measured: 2.58 x size)
gauge_text_r   = (gauge_band_r0 + gauge_band_r1) / 2;
gauge_text_sag = gauge_text_r - sqrt(gauge_text_r ^ 2 - (gauge_text_w / 2) ^ 2);

function pitch_label(p) = p == round(p) ? str(p, ".0") : str(p);

// --- Globe profile -------------------------------------------
// Mid-surface of the shell. Each sample is [r, z, delta, seg], delta
// the tangent's direction from +r towards +z (90 = straight up, under
// 90 = flaring out, over 90 = closing in), seg the piece it lies on.
SEG_NECK = 0; SEG_F1 = 1; SEG_CONE1 = 2; SEG_BELLY = 3; SEG_CONE2 = 4; SEG_F2 = 5; SEG_RIM = 6;

// The strands' outside sits 0.1 inside the neck band's, so the two
// never share a surface.
r_neck  = neck_od / 2 - strand_t / 2 - 0.1;
r_top   = rim_d / 2 + strand_t / 2;
ell_a   = globe_d / 2 - strand_t / 2;
ell_b   = belly_b;
cc      = cone_angle;

// Lower fillet: centre to the right of the neck band's top.
f1_c    = [r_neck + neck_fillet, gthread_len];
f1_end  = f1_c + neck_fillet * [-sin(cc), cos(cc)];
// The belly ellipse meets each cone where its slope equals the cone's.
ell_t   = atan(ell_b / (ell_a * tan(cc)));
cone1_L = (ell_a * cos(ell_t) - f1_end.x) / cos(cc);
ell_zc  = f1_end.y + cone1_L * sin(cc) + ell_b * sin(ell_t);
ell_lo  = [ell_a * cos(ell_t), ell_zc - ell_b * sin(ell_t)];
ell_hi  = [ell_a * cos(ell_t), ell_zc + ell_b * sin(ell_t)];
// Upper fillet: ends vertical at r_top; its start lies on the upper cone.
f2_x0   = r_top + rim_fillet - rim_fillet * sin(cc);
cone2_L = (ell_hi.x - f2_x0) / cos(cc);
f2_c    = [r_top + rim_fillet, ell_hi.y + cone2_L * sin(cc) + rim_fillet * cos(cc)];
f2_beg  = [f2_x0, f2_c.y - rim_fillet * cos(cc)];
z_rim0  = f2_c.y;
z_rim1  = z_rim0 + rim_h;
globe_h = z_rim1 + strand_t / 2 + 0.3;          // top of the rim bead

function seg_line(p0, p1, d, seg) =
    let (n = max(1, ceil(norm(p1 - p0) / profile_step)))
    [ for (i = [0 : n - 1]) let (t = i / n) [p0.x + (p1.x - p0.x) * t, p0.y + (p1.y - p0.y) * t, d, seg] ];
function seg_arc(c, R, d0, d1, seg) =
    let (n = max(1, ceil(abs(d1 - d0) * PI / 180 * R / profile_step)))
    [ for (i = [0 : n - 1]) let (d = d0 + (d1 - d0) * i / n) [c.x - R * sin(d), c.y + R * cos(d), d, seg] ];
function seg_ellipse(t0, t1, seg) =
    let (n = max(1, ceil((t1 - t0) * PI / 180 * (ell_a + ell_b) / 2 / profile_step)))
    [ for (i = [0 : n - 1]) let (t = t0 + (t1 - t0) * i / n)
        [ell_a * cos(t), ell_zc + ell_b * sin(t), atan2(ell_b * cos(t), -ell_a * sin(t)), seg] ];

prof = concat(
    seg_line([r_neck, 0], [r_neck, gthread_len], 90, SEG_NECK),
    seg_arc(f1_c, neck_fillet, 90, cc, SEG_F1),
    seg_line(f1_end, ell_lo, cc, SEG_CONE1),
    seg_ellipse(-ell_t, ell_t, SEG_BELLY),
    seg_line(ell_hi, f2_beg, 180 - cc, SEG_CONE2),
    seg_arc(f2_c, rim_fillet, 180 - cc, 90, SEG_F2),
    seg_line([r_top, z_rim0], [r_top, z_rim1], 90, SEG_RIM),
    [[r_top, z_rim1, 90, SEG_RIM]]);
np = len(prof);

prof_ds = [0, for (i = [1 : np - 1]) norm([prof[i].x - prof[i - 1].x, prof[i].y - prof[i - 1].y])];
prof_du = [0, for (i = [1 : np - 1]) prof_ds[i] / ((prof[i].x + prof[i - 1].x) / 2)];
prof_u  = cumsum(prof_du);
// Slope from horizontal.
function slope(d) = d <= 90 ? d : 180 - d;

// --- Lattice -------------------------------------------------
// Strand width per density: more strands, slightly wider ones, so the
// denser lattices stay sturdy. The last column is the lens width the
// plan expects at the equator, which the asserts hold it near.
density_table = [[48, 3.4, 19], [56, 3.8, 14], [64, 4.2, 11]];
dens_rows = [ for (r = density_table) if (r[0] == density) r ];
dens_row  = dens_rows[0];
N         = dens_row[0];
strand_w  = dens_row[1];
lens_nominal = dens_row[2];

// Amplitude (rad): neighbours 2A closer than their spacing at a kiss,
// overlapping by kiss_overlap at the equator (taking the lean as 0
// there, which only adds overlap).
A_rad = (2 * PI / N - (strand_w - kiss_overlap) / ell_a) / 2;

// OVERHANG RULE. A strand crossing the meridians at angle gamma, on a
// surface sloping at beta from horizontal, climbs at e with
//   sin e = cos gamma * sin beta.
// In (u, theta) tan gamma = d theta / du, so e >= e_d needs
//   d theta / du <= tan(acos(sin e_d / sin beta)) = slack(beta),
// which is 1/tan(e_d) on the vertical equator and 0 where beta = e_d.
// d theta/du = k (tan alpha0 + A Phi0' cos(...)), so the strand is
// in budget everywhere if  k = slack(beta) / slack(90)  and, at the
// equator,  tan alpha0 + A Phi0' = slack(90).
e_d = e_min + e_margin;
function slack(b) = let (c = sin(e_d) / sin(b)) c >= 1 ? 0 : tan(acos(c));
slack90 = slack(90);
prof_k  = [ for (p = prof) p[3] == SEG_BELLY ? slack(slope(p[2])) / slack90 : 0 ];

// k integrated over u: twist and phase both advance in proportion.
prof_K  = cumsum([0, for (i = [1 : np - 1]) (prof_k[i] + prof_k[i - 1]) / 2 * prof_du[i]]);
K_tot   = prof_K[np - 1];

// The wave's phase must END on a whole number of half-waves (sin = 0)
// at both cones, so the strands straighten onto evenly spaced
// meridians there, not into pairs. The steepest wave the budget allows
// with the full twist has rate Phi0' = (slack90 - tan alpha0) / A; take
// the nearest whole number of half-waves. Fewer: a gentler wave. More:
// a steeper wave, paid for with less twist.
phi_rate0  = (slack90 - tan(alpha0)) / A_rad;          // rad per unit u
half_waves = max(1, round(phi_rate0 * K_tot / PI));
phi_rate   = half_waves * PI / K_tot;
alpha_eff  = phi_rate <= phi_rate0 ? alpha0 : atan(slack90 - A_rad * phi_rate);
lambda_u   = 2 * PI / phi_rate;                       // wavelength at k = 1

// Per-sample twist T and phase Phi, in degrees.
prof_T   = [ for (i = [0 : np - 1]) tan(alpha_eff) * prof_K[i] * 180 / PI ];
prof_Phi = [ for (i = [0 : np - 1]) phi_rate * prof_K[i] * 180 / PI ];
A_deg    = A_rad * 180 / PI;

// Base angle of strand q (0 or 1) at sample i. Strand 2m + q is strand
// q turned by 2m * 360/N, so two sweeps make the whole lattice.
function strand_theta(q, i) =
    360 * q / N + twist_dir * (prof_T[i] + (q == 0 ? 1 : -1) * A_deg * sin(prof_Phi[i]));

// Strands start buried in the neck band and end buried in the rim collar.
strand_i0 = [ for (i = [0 : np - 1]) if (prof[i].y >= gthread_len - 2) i ][0];
strand_i1 = np - 2;

// Solid shells: where the strands are closer than slot_min apart they are
// one solid cone, at the neck and at the rim. A spacing 2 pi r / N fits a
// strand plus a slot_min slot at r_fuse.
r_fuse   = (strand_w + slot_min) * N / (2 * PI);
// The neck fillet and the rim collar are always solid.
shell_lo = [ for (i = [0 : np - 1])
             if (prof[i][3] <= SEG_F1 || (prof[i][3] == SEG_CONE1 && prof[i].x < r_fuse)) i ];
shell_hi = [ for (i = [0 : np - 1])
             if (prof[i][3] >= SEG_F2 || (prof[i][3] == SEG_CONE2 && prof[i].x < r_fuse)) i ];

// POINTED ARCHES under the rim collar. Where the collar starts, the gaps
// between the ribs must already be closed. Each gap the collar fills in a
// single layer is an overhang island, and 56 of them in one layer pass
// Orca's limit of 100, which switches its floating-region check off for
// the whole model (the canary then passes). Two kinds of gap:
//   * the open slots: the ribs widen over arch_len below the collar, so
//     each slot closes in a pointed arch, its sides flaring no more than
//     the overhang rule allows on a cone_angle slope;
//   * the grooves where two elliptical ribs meet: they widen until they
//     overlap arch_fill times their spacing, which leaves grooves shallower
//     than the 0.35 mm a 0.2 mm layer may step out (Orca's 30 deg threshold),
//     less the 0.18 mm the cone itself steps in per layer. The collar is
//     0.1 thinner than the ribs, so it never stands proud of their crests.
arch_fill = 2.0;
prof_s   = cumsum(prof_ds);
i_hs     = shell_hi[0];                                   // collar's first sample
sp_hs    = 2 * PI * prof[i_hs].x / N;                     // rib spacing there
slot_hs  = sp_hs - strand_w;                              // slot width there
arch_tan = tan(acos(sin(e_d) / sin(cone_angle)));         // widest flare per side
arch_add = max(0, arch_fill * sp_hs - strand_w);
arch_len = arch_add / 2 / arch_tan * 1.5;
// Groove depth the collar fills, each face: half the strand less the
// ribs' joint half-thickness, less the collar's 0.05 inset.
arch_groove = strand_t / 2 * (1 - sqrt(1 - (sp_hs / (strand_w + arch_add)) ^ 2)) - 0.05;
function strand_wid(i) =
    strand_w + arch_add * min(1, max(0, (prof_s[i] - (prof_s[i_hs] - arch_len)) / arch_len));

// Centreline point of strand q at sample i.
function strand_pt(q, i) =
    let (th = strand_theta(q, i)) [prof[i].x * cos(th), prof[i].x * sin(th), prof[i].y];

// Sweep frame at sample i: [P, n, b]. n is the profile's exact normal,
// b = n x t lies in the surface across the strand.
function strand_frame(q, i) =
    let (P  = strand_pt(q, i),
         th = strand_theta(q, i),
         d  = prof[i][2],
         n  = [cos(th) * sin(d), sin(th) * sin(d), -cos(d)],
         tr = strand_pt(q, min(i + 1, strand_i1)) - strand_pt(q, max(i - 1, strand_i0)),
         tp = tr - (tr * n) * n,
         t  = tp / norm(tp))
    [P, n, cross(n, t)];

// --- Measured from the sampled strands (for the asserts) ----
// The centreline and both edges (+-width/2 along b) of each strand: an
// edge that flares, as in the arches, climbs less steeply than the centre.
function strand_line(q, side) = [ for (i = [strand_i0 : strand_i1])
    let (f = strand_frame(q, i)) f[0] + side * strand_wid(i) / 2 * f[2] ];
function seg_sin_e(P) = [ for (i = [1 : len(P) - 1]) let (d = P[i] - P[i - 1]) d.z / norm(d) ];
min_sin_e = min([ for (q = [0, 1], side = [-1, 0, 1]) min(seg_sin_e(strand_line(q, side))) ]);

// Centre-to-centre gaps between neighbours, across the strands: the arc
// between them along the parallel, times cos(lean). Both pairs, 0-1 and
// 1-2 (strand 2 is strand 0 turned 720/N), since they kiss in turn.
// Measured on the belly, where the strands wave.
belly_i = [ for (i = [1 : np - 2]) if (prof_k[i] > 0.02) i ];
function lean(i) = let (q0 = (strand_theta(0, i + 1) - strand_theta(0, i - 1)),
                        q1 = (strand_theta(1, i + 1) - strand_theta(1, i - 1)))
                   atan((q0 + q1) / 2 * PI / 180 / (prof_u[i + 1] - prof_u[i - 1]));
function gap01(i) = prof[i].x * (strand_theta(1, i) - strand_theta(0, i)) * PI / 180 * cos(lean(i));
function gap12(i) = prof[i].x * (strand_theta(0, i) + 720 / N - strand_theta(1, i)) * PI / 180
                    * cos(lean(i));
function local_minima(g) = [ for (m = [1 : len(g) - 2]) if (g[m] <= g[m - 1] && g[m] <= g[m + 1]) g[m] ];
gaps01    = [ for (i = belly_i) gap01(i) ];
gaps12    = [ for (i = belly_i) gap12(i) ];
kiss_gaps = concat(local_minima(gaps01), local_minima(gaps12));
min_overlap = strand_w - max(kiss_gaps);
first_kiss_z = min([ for (g = [gaps01, gaps12]) for (m = [1 : len(g) - 2])
                     if (g[m] <= g[m - 1] && g[m] <= g[m + 1]) prof[belly_i[m]].y ]);
max_lens    = max(concat(gaps01, gaps12)) - strand_w;

// --- Lamp phantoms (holder frame) ----------------------------
bulb_z0    = holder_top_h - bulb_insert;              // cap end
bulb_zc    = bulb_z0 + bulb_len - bulb_d / 2;         // glass centre
// Nearest approach of the shell's inner face to the glass, from the
// profile (holder frame).
bulb_gap = min([ for (p = prof) if (p[3] != SEG_NECK)
                 let (n = [sin(p[2]), -cos(p[2])],
                      q = [p.x, p.y + globe_z0] - strand_t / 2 * n)
                 norm(q - [0, bulb_zc]) - bulb_d / 2 ]);

// ============================================================
// ASSERTS
// ============================================================

// Threads
for (p = gauge_pitches) {
    assert(hf_w_out(p) > 0.05,
           str("Holder thread p=", p, ": groove has no width at its bottom"));
    assert(hf_ridge(p) >= 0.15,
           str("Holder thread p=", p, ": ridge crest only ", hf_ridge(p),
               " mm wide; lower holder_engage or the clearances"));
    assert(hf_min_r(p) > holder_maj_r - 0.6 * p,
           str("Holder thread p=", p, ": ridges reach past an ISO root"));
}
assert(hub_thread_len / holder_pitch >= 2, "Hub engages the barrel by under 2 turns");
assert(hub_thread_len <= barrel_thread_len,
       str("Hub thread (", hub_thread_len, ") is longer than the barrel's (", barrel_thread_len, ")"));
assert(gm_root > 0.2, str("Globe thread: root flat only ", gm_root));
assert(gthread_pitch - gf_w_in > 0.2, "Globe thread: the neck's ridges have no crest");
assert((gthread_len - gthread_lead_in - (gf_maj_r - gf_min_r)) / gthread_pitch >= 2,
       "Globe thread engages under 2 turns (after the neck's entry chamfer)");
assert(gm_min_r - hub_bore_d / 2 >= 8, "Hub wall under 8 mm behind the globe thread");

// Gauges
assert(gauge_od / 2 - hf_maj_r >= 3, "Gauge ring wall under 3 mm behind the thread");
assert(gauge_text_size + gauge_text_sag <= gauge_band_r1 - gauge_band_r0 - 0.3,
       str("Gauge label (", gauge_text_size + gauge_text_sag, " mm) doesn't fit the ",
           gauge_band_r1 - gauge_band_r0, " mm top band"));
assert(gauge_cols * gauge_step <= bed[0] && gauge_rows * gauge_step <= bed[1],
       "Gauges don't fit the bed");

// Globe shape
assert(cone_angle >= 45 && cone_angle < 80, "cone_angle must be 45..80");
assert(cone1_L > 0 && cone2_L > 0, "Profile: a cone has negative length; check the fillets");
assert(min([ for (p = prof) slope(p[2]) ]) >= 45 - 1e-6, "Profile: slope under 45 deg");
assert(min([ for (i = [1 : np - 1]) prof[i].y - prof[i - 1].y ]) > 0, "Profile doesn't always rise");
assert(N % 2 == 0, "density must be even: neighbours wave in antiphase");
assert(len(dens_rows) == 1, "density must be 48, 56 or 64");
assert(r_neck - strand_t / 2 > gf_maj_r + 0.5, "Neck: the thread would cut the strands");

// Lattice: measured from the sampled strands, not the formulas
assert(min_sin_e >= sin(e_min) - 1e-9,
       str("A strand segment climbs at only ", asin(min_sin_e), " deg (e_min ", e_min, ")"));
assert(cone_angle > e_d, "cone_angle must exceed e_min + e_margin, or the rim slots can't arch shut");
// (Conservative: sliced in OpenSCAD, a collar this formula put at 0.43 mm
// stepped 0.351 mm past the layer below; at 0.33 mm it left no overhang.)
assert(arch_groove + 0.2 / tan(cone_angle) <= 0.346,
       str("Rim collar steps ", arch_groove + 0.2 / tan(cone_angle),
           " mm past the layer below; Orca counts it as an overhang. Raise arch_fill"));
assert(prof[i_hs][3] != SEG_CONE2 || prof_k[[ for (i = [0 : np - 1])
           if (prof_s[i] >= prof_s[i_hs] - arch_len) i ][0]] == 0,
       "The rim arches reach down into the waving belly");
assert(len(kiss_gaps) >= 2, "Neighbouring strands never kiss");
assert(min_overlap >= 0.5, str("Strands overlap only ", min_overlap, " mm at the kisses"));
assert(max_lens > 0.6 * lens_nominal && max_lens < 1.4 * lens_nominal,
       str("Largest lens ", max_lens, " mm wide; expected about ", lens_nominal));
assert(alpha_eff >= 5, str("Twist fell to ", alpha_eff, " deg to fit the wave"));

assert(first_kiss_z + 5 <= coupon_z,
       str("The coupon stops below the first joints (z ", first_kiss_z, "); raise coupon_z"));

// Lamp
assert(gf_min_r - bulb_d / 2 >= 3, str("Neck clears the bulb by ", gf_min_r - bulb_d / 2, " per side"));
assert(bulb_gap >= 15, str("Shade comes within ", bulb_gap, " mm of the bulb glass"));

// Bed
assert(globe_d + 2 * 8 <= bed[0] && globe_h <= bed[2], "Globe (with brim) doesn't fit the printer");
assert(hub_flange_d <= bed[0], "Hub doesn't fit the bed");

// ============================================================
// THREAD GENERATION
// ============================================================
//
// Copied from magnet_pill_container.scad (no includes between files).
//
// Built with linear_extrude(twist=...) over a polar wedge, not a
// hand-rolled polyhedron (fragile face winding) and not stacked
// rotate_extrude slices (staircased and slow).
//
// Under linear_extrude(height=H, twist=T), the horizontal slice at
// height z is the 2D shape rotated by -T*z/H. Take H = pitch*turns and
// T = -360*turns, so a slice at z is rotated by +360*z/pitch: a helix of
// exactly one pitch per turn.
//
// Now let the 2D shape be a disc of radius r_min plus a lobe whose
// ANGULAR half-width phi(r) varies with radius. A point at (r, theta, z)
// is solid iff |theta + 360*z/pitch| <= phi(r), i.e. iff z lies in an
// interval of axial half-height  phi(r) * pitch / 360,  repeating every
// pitch. So the AXIAL profile of the thread is read straight off the
// lobe's angular width: wide at the root, narrow at the crest. phi runs
// linearly in r, so the flanks are straight, and their angle from radial
// is set by the two widths:
//
//      tan(flank) = (w_root - w_crest) / 2 / depth
//
// That is how one generator cuts both the 60 deg holder thread and the
// 45 deg globe thread.
//
// twist = -360*turns makes it RIGHT-handed: OpenSCAD's positive twist
// rotates clockwise going up, and a right-hand helix advances
// counter-clockwise.

// Angular half-width of the lobe that yields a given axial width.
function lobe_angle(axial_width, pitch) = (axial_width / 2) / pitch * 360;

// Boundary of the lobe, as a closed polygon. Traverses the +phi flank
// outward, the crest arc, then the -phi flank inward; the polygon closes
// on a straight chord across the back, which lies inside the r_min disc
// it is unioned with.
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

// The helical solid: core cylinder of radius r_min with a thread
// wrapped around it, starting at z = 0 and rising `turns` turns.
//
// Changed from the pill container: the lobe's step counts follow its
// angles (about 2 deg a step) instead of a fixed 10 and 16. A fine
// 60 deg thread's flank sweeps ~120 deg of lobe angle over half a
// millimetre of radius, and at 12 deg a step the chords and the twisted
// triangulation lost 0.03-0.06 mm of a 0.15 mm flank clearance.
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
// SHARED HELPERS
// ============================================================

// Ring-shaped cutter that chamfers an outside edge. Removes everything
// outside a cone running from radius r1 at the bottom to r2 at the top,
// over height h. (From magnet_pill_container.scad.)
module outer_chamfer(h, r1, r2, outer = 200) {
    difference() {
        cylinder(h = h, r = outer);
        translate([0, 0, -eps])
            cylinder(h = h + 2 * eps, r1 = r1, r2 = r2);
    }
}

// Grip scallops, as cutters, evenly spaced around a cylinder of
// diameter d_out. (From magnet_pill_container.scad.)
module flute_ring(d_out, h, count, r, depth) {
    dist = d_out / 2 + r - depth;
    for (i = [0 : count - 1])
        rotate([0, 0, i * 360 / count])
            translate([dist, 0, -eps])
                cylinder(h = h + 2 * eps, r = r);
}

// ============================================================
// HOLDER THREAD — the female thread for the barrel
// ============================================================

// Everything a female holder thread of pitch p removes from z = 0 to
// z = h: the bore, the helical groove (run out past both ends), and a
// 45 deg lead-in at each end. The same cutter makes the gauges and the
// hub, so a gauge that fits proves the hub's thread.
module holder_thread_negative(p, h, lead_in) {
    turns = ceil(h / p) + 2;
    translate([0, 0, -p])
        thread_solid(hf_min_r(p), hf_maj_r,
                     lobe_angle(hf_w_in(p), p), lobe_angle(hf_w_out(p), p),
                     turns, p);
    if (lead_in > 0) {
        translate([0, 0, -eps])
            cylinder(h = lead_in + eps, r1 = hf_maj_r + lead_in, r2 = hf_maj_r);
        translate([0, 0, h - lead_in])
            cylinder(h = lead_in + eps, r1 = hf_maj_r, r2 = hf_maj_r + lead_in);
    }
}

// ============================================================
// GAUGES — thread test rings
// ============================================================

// One test ring: the hub's exact thread at pitch p, its pitch debossed
// on the top face. Chamfered both ends, so either end starts onto the
// barrel.
module gauge_ring(p) {
    r = gauge_od / 2;
    difference() {
        cylinder(h = gauge_h, r = r);

        holder_thread_negative(p, gauge_h, gauge_lead_in);

        translate([0, 0, -eps])
            outer_chamfer(gauge_chamfer + eps, r - gauge_chamfer, r);
        translate([0, 0, gauge_h - gauge_chamfer])
            outer_chamfer(gauge_chamfer + eps, r, r - gauge_chamfer);

        translate([0, gauge_text_r, gauge_h - gauge_text_depth])
            linear_extrude(gauge_text_depth + 1)
                text(pitch_label(p), size = gauge_text_size, font = label_font,
                     halign = "center", valign = "center");
    }
}

// ============================================================
// HUB — holder frame, flange down (its print orientation)
// ============================================================

// The male globe thread starts on the flange's top face with its lobe
// at angle 0; the globe's female thread is cut in the same phase, so the
// assembly meshes.
module hub() {
    p = holder_pitch;
    difference() {
        union() {
            cylinder(h = hub_flange_t, d = hub_flange_d);
            cylinder(h = hub_h, r = gm_min_r);
            translate([0, 0, hub_flange_t])
                thread_solid(gm_min_r, gm_maj_r,
                             lobe_angle(gm_w_root, gthread_pitch),
                             lobe_angle(gthread_crest, gthread_pitch),
                             gthread_len / gthread_pitch, gthread_pitch);
        }

        // Lead-in on the globe thread's top.
        translate([0, 0, hub_h - gthread_lead_in])
            outer_chamfer(gthread_lead_in + eps, gm_maj_r, gm_maj_r - gthread_lead_in);

        // Bore: relief over the barrel's run-out (45 deg chamfer at the bed
        // face, 45 deg step up to the thread), the holder thread, then a
        // plain bore over the bayonet section.
        translate([0, 0, -eps])
            cylinder(h = hub_relief_h + eps, d = hub_relief_d);
        translate([0, 0, -eps])
            cylinder(h = hub_bed_chamfer + eps,
                     r1 = hub_relief_d / 2 + hub_bed_chamfer, r2 = hub_relief_d / 2);
        translate([0, 0, hub_relief_h - eps])
            cylinder(h = hub_relief_d / 2 - hf_min_r(p) + eps,
                     r1 = hub_relief_d / 2, r2 = hf_min_r(p));
        intersection() {
            translate([0, 0, hub_relief_h])
                holder_thread_negative(p, hub_thread_len, 0);
            translate([0, 0, hub_relief_h - eps])
                cylinder(h = hub_thread_len + 2 * eps, r = hf_maj_r + 1);
        }
        translate([0, 0, hub_relief_h + hub_thread_len])
            cylinder(h = hub_h, d = hub_bore_d);

        // Flange grip and edges.
        flute_ring(hub_flange_d, hub_flange_t, hub_flutes, hub_flute_r, hub_flute_depth);
        translate([0, 0, -eps])
            outer_chamfer(hub_edge_ch + eps, hub_flange_d / 2 - hub_edge_ch, hub_flange_d / 2);
        translate([0, 0, hub_flange_t - hub_edge_ch])
            outer_chamfer(hub_edge_ch + eps, hub_flange_d / 2, hub_flange_d / 2 - hub_edge_ch);
    }
}

// ============================================================
// GLOBE — globe frame, neck down (its print orientation)
// ============================================================

// One strand: a 12-point elliptical section (strand_w across the
// surface, strand_t through it) swept along the centreline, in a frame
// built from the profile's exact normal n and the lateral b = n x t. The
// section runs anticlockwise about t (b x n = t), so the start cap lists
// its ring in order and the end cap in reverse.
ns = 12;
function strand_ring(q, i) =
    let (f = strand_frame(q, i), w = strand_wid(i))
    [ for (k = [0 : ns - 1])
        let (psi = 360 * k / ns)
        f[0] + w / 2 * cos(psi) * f[2] + strand_t / 2 * sin(psi) * f[1] ];

nrings = strand_i1 - strand_i0 + 1;
strand_faces = concat(
    [[ for (k = [0 : ns - 1]) k ]],
    [[ for (k = [ns - 1 : -1 : 0]) (nrings - 1) * ns + k ]],
    [ for (i = [0 : nrings - 2], k = [0 : ns - 1])
        let (a = i * ns + k, b = i * ns + (k + 1) % ns)
        [a, (i + 1) * ns + k, (i + 1) * ns + (k + 1) % ns, b] ]);

module strand(q) {
    polyhedron(points = [ for (i = [strand_i0 : strand_i1]) each strand_ring(q, i) ],
               faces = strand_faces, convexity = 6);
}

// All strands that start inside `arc` degrees.
module lattice(arc = sector) {
    for (j = [0 : N - 1])
        if (360 * j / N < arc)
            rotate([0, 0, 360 * (j - j % 2) / N])
                strand(j % 2);
}

// Solid shell over profile samples idx, revolved over `sector`. Its
// thickness differs from the strands' by 0.1 so their faces never
// coincide: thicker at the neck (a smooth cone), thinner at the rim collar,
// whose faces must sit just inside the ribs' crests (see POINTED ARCHES).
//
// skew moves the outer corner of the start face that far along the profile.
// The rim collar starts on the upper cone, where a face square to a 48 deg
// cone leans at 42 deg: past the overhang limit. 0.7 tilts it to about 50.
module shell(idx, thick, skew = 0) {
    h = thick / 2;
    pts = [ for (i = idx) prof[i] ];
    rotate_extrude(angle = sector, convexity = 4)
        polygon(concat(
            [ for (m = [0 : len(pts) - 1])
                let (p = pts[m], k = m == 0 ? skew : 0)
                [p.x + h * sin(p[2]) + k * cos(p[2]), p.y - h * cos(p[2]) + k * sin(p[2])] ],
            [ for (m = [len(pts) - 1 : -1 : 0])
                let (p = pts[m]) [p.x - h * sin(p[2]), p.y + h * cos(p[2])] ]));
}

// lat_arc: how much of the lattice to draw (the coupon takes a wedge).
module globe_body(lat_arc = sector) {
    union() {
        // Neck band, solid to the bore (the thread is cut below).
        rotate_extrude(angle = sector)
            translate([gf_min_r - 1, 0]) square([neck_od / 2 - gf_min_r + 1, gthread_len]);
        // Solid neck cone, from the band up to r_fuse.
        shell(shell_lo, strand_t + 0.1);
        // Rim collar, from r_fuse on the upper cone to the top, and its
        // rounded bead (overhangs only 0.3 mm each side).
        shell(shell_hi, strand_t - 0.1, skew = 0.7);
        rotate_extrude(angle = sector)
            translate([r_top, z_rim1]) circle(r = strand_t / 2 + 0.3, $fn = 24);
        lattice(lat_arc);
    }
}

module globe(lat_arc = sector) {
    difference() {
        globe_body(lat_arc);
        // Female thread in the neck, run out past both ends, in phase with
        // the hub's (an integer number of pitches below globe z = 0).
        translate([0, 0, -gthread_pitch])
            thread_solid(gf_min_r, gf_maj_r,
                         lobe_angle(gf_w_in, gthread_pitch),
                         lobe_angle(gf_w_out, gthread_pitch),
                         ceil(gthread_len / gthread_pitch) + 2, gthread_pitch);
        // Entry chamfer at the mouth: one 45 deg cone from outside the
        // groove in to the ridges' crest. (Stopping at the groove radius
        // left the ridge starting square above it: a 1.4 mm flat overhang.)
        translate([0, 0, -eps])
            cylinder(h = gthread_lead_in + gf_maj_r - gf_min_r + eps,
                     r1 = gf_maj_r + gthread_lead_in, r2 = gf_min_r - eps);
    }
}

// ============================================================
// ASSEMBLY PHANTOMS — holder frame
// ============================================================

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

echo(str("Holder thread: female major Ø", 2 * hf_maj_r,
         [ for (p = gauge_pitches)
             str("p", p, ": minor Ø", 2 * hf_min_r(p), ", ridge ", hf_ridge(p)) ]));
echo(str("Globe: ", globe_d, " x ", globe_h, " mm, equator at z ", ell_zc,
         "; N ", N, " strands ", strand_w, " x ", strand_t,
         "; A ", A_deg, " deg; ", half_waves, " half-waves, lambda ", lambda_u,
         " (", lambda_u * ell_a, " mm at the equator); twist ", alpha_eff, " deg"));
echo(str("Rim arches: slots ", slot_hs, " mm close over ", arch_len, " mm; grooves ", arch_groove, " mm"));
echo(str("Lattice measured: steepest-slope floor ", asin(min_sin_e), " deg; kiss overlap >= ",
         min_overlap, " mm; largest lens ", max_lens, " mm wide; bulb gap ", bulb_gap,
         " mm; r_fuse ", r_fuse));

if (part == "gauges") {
    // Top-level for: each ring is its own object on the plate.
    for (i = [0 : n_gauges - 1])
        translate(gauge_pos(i))
            gauge_ring(gauge_pitches[i]);
} else if (part == "hub") {
    hub();
} else if (part == "globe") {
    globe();
} else if (part == "coupon") {
    // Whole neck and solid neck cone (it has to screw onto the hub), but
    // only a wedge of the lattice: the full ring to z = 100 is half the
    // lower globe, 7.5 h. The wedge's cut sides have no neighbours bracing
    // them, so it is the weaker test piece: if it survives, the globe will.
    intersection() {
        globe(lat_arc = coupon_sector);
        translate([0, 0, -1]) cylinder(h = coupon_z + 1, r = globe_d);
    }
} else if (part == "canary") {
    // One object: the globe plus a cube floating near the top. Orca must
    // flag it; if it doesn't, its check is blind on this geometry.
    union() {
        globe();
        translate([-1.5, -1.5, globe_h - 30]) cube(3);
    }
} else if (part == "strand") {
    strand(0);
} else if (part == "sector") {
    globe();
} else if (part == "assembly") {
    lamp_phantom();
    bulb_phantom();
    color("#202020") render() hub();
    color("#151515") translate([0, 0, globe_z0]) render() globe();
} else {
    assert(false, str("Unknown part \"", part, "\""));
}
