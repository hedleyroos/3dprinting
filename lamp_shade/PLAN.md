# Lamp shade: twisted organic lattice globe for a B22 bedside lamp

## Context

The cat knocked the bedside lamp over and broke its shade at the mount, which was the weak point. The new
shade should look like the inspiration photo: a globe with elongated, lens-shaped openings that all lean
along a helix, and smooth tube-like struts that merge and split. The mesh must be **denser** than the photo
(smaller openings, more material) so the bulb doesn't glare through. It will be printed in black PLA+ on
the Qidi Q2 without supports.

What we know:
- **Lamp:** B22 bayonet lampholder pointing up. Its barrel carries an external shade-ring thread, **major
  Ø ≈ 26.8 mm (measured)**. The **pitch is unknown**, so the test rings come first. A plain shoulder ring
  sits at the bottom of the thread, with the bayonet section above it.
- **Bulb:** B22 **G45 golf-ball LED**, about 45 mm across and 80 mm long, runs cool.
- **User choices:** **Ø200 mm globe**, **SUNLU PLA+ black**. The user wants the pitch found by test print.
- **Photos:** `lamp_shade/ref/inspiration_pendant.png` shows the look to aim for: a white pendant globe,
  but ours is denser and black. `lamp_shade/ref/lamp_holder.jpg` is the user's lamp: the B22 holder with
  its threaded barrel, the plain shoulder ring at the foot of the thread, and the knurled base on the lamp's
  square top.

## Design

### Parts (one standalone file, `part` selector)

| part | what | print (estimate, to be confirmed by Orca) |
|---|---|---|
| `gauges` | 4 female-thread test rings, pitches 1.0, 1.25, 1.5 and 1.75. Each is the hub's exact thread profile, OD 36, 6 mm tall, pitch debossed on top, chamfered both ends | flat, 0.12 mm, about 30 min, about 12 g |
| `hub` | screws onto the barrel and seats on the shoulder; carries the coarse thread for the globe | flange down, 0.12 mm, about 1 h, about 15 g |
| `coupon` | the globe cut at about z = 75 mm: neck, cone and the start of the belly lenses | as the globe, about 1 h, about 25 g |
| `globe` | the lattice shade | neck down (in-use orientation), 0.20 mm, about 6–8 h, about 95–155 g by density |
| `canary` | the globe plus one deliberately floating 3 mm cube near the top. Proves the Orca check still works on this geometry, and **must fail** | not printed |
| `assembly` | phantom holder + G45 bulb + hub + globe, for renders and clearance checks | not printed |

**Why two parts (hub + globe).** The bulb (45 mm) is wider than the holder thread (27 mm). A shade screwed
straight onto the barrel would make you change the bulb by reaching about 130 mm in through the top. With
a hub, you unscrew the globe, lift it off over the bulb, and change the bulb. The hub is also a fast,
chunky mount that proves the thread fit before the long print. It is solid PLA about 12 mm thick around
the bore, so layer stresses from a knock are tiny, unlike the thin mount that broke.

### Hub (z = 0 at its seat on the shoulder)

- **Bore:** female thread for the holder.
  - Use a **60° profile** (flanks 30° from radial). At a 1–1.5 mm pitch, the repo's 45° flanks are too
    shallow to grip: about 0.1 mm of engagement.
  - Female major Ø = 26.8 + 2 × 0.25. Female minor Ø ≈ 26.8 − 2 × 0.33p, which gives about 0.3p of radial
    engagement. Axial clearance is about 0.15.
  - Thread length defaults to 8 mm; assert it is at most the measured threaded length of the barrel.
  - Below the thread, a 1.5 mm plain relief Ø27.6 clears the run-out, with a 1 mm chamfer at the bed face.
  - Above the thread, a plain bore Ø28 clears the bayonet section.
- **Outside:** the globe thread, Ø54, pitch 4, depth 1.4, 45° flanks (self-supporting), single start,
  **right-hand**, 12 mm tall (about 3 turns). Clearance 0.3 radial and 0.3 axial, with a top lead-in
  chamfer.
- **Flange:** **Ø80** × 2.4, with grip flutes on its rim.
  - It is the globe's positive stop.
  - Hold it while unscrewing the globe so the hub stays put. Both threads are right-hand, so tightening
    the globe also tightens the hub.
- **Print:** 0.12 mm layers, 4 walls, 40% infill. The threads and flange take the hand-tightening load.

### Globe profile (lattice mid-surface; globe z = 0 at the neck's bed face)

A G1 polyline at about 1 mm steps:

1. **Neck band:** vertical, 12 mm, OD 62. Female coarse thread (Ø54.6 major, Ø51.8 minor), so it passes
   over the 45 mm bulb with 3.4 mm per side. 1 mm entry chamfer.
2. A **45° cone** flaring out.
3. **Belly:** half an ellipse, a = 100 and b ≈ 70.
4. A **45° cone** closing in.
5. A rounded **top rim**, opening about Ø70.

The globe is about 190 mm tall; tune b and the cone angle by eye in the renders. The cones are needed
because the globe prints neck-down: near the poles a sphere's surface is nearly horizontal, which can't print
without supports.

The bulb centre sits about 45 mm below the equator, so expect a brighter lower half. An off-the-shelf B22
extension adapter (about 35 mm) would centre it; mention this to the user and don't design around it.

### Twisted organic lattice: "kissing strands" (support-free by construction)

- **Strands.** N strands (N even; default 56, variants 48 and 64). Each is a ribbon tube, about 3.8 mm wide
  along the surface and 2.5 mm thick radially, running from inside the neck band to inside the rim.
- **Coordinates.** Work in the conformal coordinate u = ∫ds/r, a numeric cumulative sum over the profile.
  A constant-angle helix is a straight line there, and cells keep their shape as they shrink toward the
  poles.
- **Strand path.** The angle of strand j around the axis is
  `θ_j(u) = 360·j/N + T(u) + k(u)·A·sin(360·u/Λ + 180·j)`.
  - Odd strands run in antiphase, so neighbours **kiss** once per wavelength. That makes staggered lens
    cells and thick merged nodes, as in the photo.
  - The twist is `T(u) = ∫ k·tanα0 du`, with α0 ≈ 20° at the belly.
- **Overhang constraint.**
  - The angle from the meridian, γ, satisfies `tanγ = k·(tanα0 ± 2πA/Λ)`.
  - The strand's elevation e satisfies `sin e = cosγ · sinβ`, where β is the surface slope from
    horizontal. Require e ≥ e_min = 45°; lower it to 40° only if the coupon prints cleanly.
  - The taper is `k(u) = min(1, tan(acos(sin e_min / sinβ)) / (tanα0 + 2πA/Λ))`, smoothed.
  - On the belly the budget is tanα0 + 2πA/Λ ≤ 1, which gives lenses of about 2.5:1.
  - On the 45° cones k → 0, so the strands straighten into meridians. Where the spacing drops below the
    strand width they fuse into a solid neck cone and rim collar.
  - No strand ever starts in mid-air, so Orca's floating-region rule is satisfied by construction.
- **Sizing at the belly.**
  - Pick A so neighbours overlap by about 0.8 mm at the nodes: `r·(2π/N − 2A)·cosα0 ≤ w − 0.8`.
  - Pick Λ from the slope budget.
  - Resulting lenses:

    | N | lens size | open area |
    |---|---|---|
    | 56 | about 14 × 32 mm | about 60% |
    | 64 (strands 4.2 wide) | about 11 × 24 mm | about 54% |
    | 48 (strands 3.4 wide) | about 19 × 42 mm | about 70% |

    The photo is about 70–75% open, with cells about twice as big.
- **Geometry.**
  - Each strand is **one polyhedron sweep**: a 12-point ellipse section (an intentional fixed count) in a
    frame built from the exact profile normal n, with lateral b = n × tangent, at 1.5–2 mm steps.
  - The end caps are buried inside the neck band and rim, then everything goes through one Manifold union
    with them, and the neck thread is cut.
  - Expect about 100–200k vertices, about 20–60 s to render, and a 3MF around 10 MB.
  - **Get one strand rendering cleanly (closed, correct winding) before unioning all of them.**
  - A `sector` parameter (for example 60°) renders a slice for quick previews.
- **Options:**
  - `jitter`, per-strand phase/spacing noise from a seeded `rands`, default 0. If it is used, keep the
    kiss-overlap assert at 0.3 mm or more.
  - `wave_skew`, which gives fatter, leaf-like cells within the same overhang budget.
  - `twist_dir`.

## Files

- **`lamp_shade/lamp_shade.scad`:** standalone, following `.github/copilot_instructions.md`.
  - Header: frames, print notes, and the globe's `// ORCA:` line:
    `printer="Qidi Q2 0.4 nozzle @Q2 0.4" process="0.20mm Standard @Qidi Q2"
    filament="SUNLU PLA+ 2.0 @Q2 0.4" brim_type=outer_only brim_width=8`. The brim is there because
    the neck footprint is small for a 190 mm-tall part; also confirm that z-hop/Auto Lift is on.
  - Customizer blocks: [Part], [Holder thread], [Hub], [Globe thread], [Globe shape], [Lattice],
    [Printability], [Gauges], [Coupon], [Quality] `$fa=1; $fs=0.4`.
- **`lamp_shade/Makefile`:** modelled on `medicine/Makefile`.
  - Targets `gauges`, `hub`, `coupon` and `globe`: export via `../make_separate_3mf.py`, then
    `../orca_check.py --scad lamp_shade.scad`.
  - The hub and gauges add `--set 'process=0.12mm Detail @Q2 0.4' --set wall_loops=4 --set
    sparse_infill_density=40%`. Later `--set` words override the scad's.
  - **`canary`** inverts the result: it fails if orca_check passes, and deletes its 3MF.
  - `renders` writes PNGs to `renders/`.
- **`lamp_shade/ref/`:** the two photos.
- **`lamp_shade/PLAN.md`:** this plan.

## Reuse (copy verbatim into the file; no includes)

- **`magnet_pill_container.scad`, THREAD GENERATION** (`lobe_angle`, `thread_lobe_pts`,
  `thread_profile_2d`, `thread_solid`; about lines 793–865). Its female thread is the male + `fit_clear_r`,
  with the lobe widened by `lobe_angle(fit_clear_ax, pitch)`.
  - The flank angle is set by the lobe angles: flank axial width = depth × tan(flank angle).
  - One generator therefore serves the 60° holder thread and the 45° globe thread.
- **`flute_ring`** from the same file, for the hub's grip.
- **The checks** ("Checking geometry" in `.github/copilot_instructions.md`):
  - empty `intersection()` for clearance;
  - a facet-normal overhang scan of ASCII STL;
  - grep for `^ERROR`;
  - `--render` before `-o`;
  - `/usr/local/bin/openscad`;
  - the ASCII-STL volume proxy for early grams.

## Steps, with user checkpoints

1. **Set up:** `lamp_shade/` with `ref/` photos, `PLAN.md` and a Makefile skeleton.
2. **Gauges:**
   - Write the thread generator and `gauges`, then `make gauges` until it is clean. Hand them to the user.
   - **Ask the user to report:**
     - which ring spins on, and whether it is loose, snug or tight;
     - whether it runs down to the shoulder;
     - the barrel's threaded length;
     - the height from the shoulder to the holder's top rim;
     - the real bulb length.
   - If no ring fits, print a flat pitch-comb plate (1.0–2.0 plus 18/20/24 tpi). If the right ring is
     loose or tight, print 2-turn rings at 3 clearances.
3. **Globe, while the gauges print:**
   - Build the profile and strands, starting with one strand and then a sector.
   - Report grams early from the volume proxy.
   - Render the assembly plus the **3 density variants** at the same camera, with grams and Orca time,
     and **let the user pick**.
4. **Hub:** set the pitch, clearance and thread length, `make hub`, and the user test-fits it.
5. **Coupon:** `make coupon`; the user prints it.
   - It checks the neck thread on the real hub, bed adhesion, the steepest struts, stringing, and glare
     (hold it in front of the lit bulb).
   - Adjust if needed.
6. **Globe:** `make globe` and `make canary`. Report Orca's time and grams. If the time is long, try a
   0.24 mm layer override.

## Verification

- **In-file asserts, computed from the sampled strand points, not the formulas:**
  - every centreline segment has Δz > 0 and Δz/|Δ| ≥ sin(e_min);
  - the profile slope is at least 45° everywhere;
  - neighbour overlap at the belly nodes is at least 0.5 mm, so the strands really kiss;
  - the largest lens width is within the expected range;
  - the neck clears the bulb by at least 3 mm per side;
  - the globe's inner surface clears the bulb glass by at least 15 mm;
  - each thread engages at least 2 turns;
  - the hub's thread length is at most the measured barrel thread;
  - every part fits 270 × 270 × 256.
- **Empty-intersection checks:** globe ∩ phantom bulb, and hub ∩ globe as assembled.
- **Facet-normal scan** of the globe in print orientation: no large, flat downward faces.
- **Orca:** every 3MF passes `orca_check.py`, and **the `canary` must fail**.
  - Orca only warns about floating regions and cantilevers over 6 mm, and it silently stops checking after
    30 s or when a layer has more than 100 overhang areas (`OrcaSlicer/src/libslic3r/Support/TreeSupport.cpp:990`,
    checked).
  - If the canary passes, the Orca result for the globe means nothing: say so, and rely on the asserts,
    the facet scan and the coupon.
- **Renders:** assembly, globe, lattice close-up, hub, gauges.
- **Physical:** gauges → hub on the lamp → coupon against the lit bulb → globe.
- **Risk to note:** if the PLA+ hub creeps loose near the warm bulb base, reprint it with the
  `Creality ABS @Q2 0.4` preset.

## Status

- **2026-11-28.** The user approved the plan in the planning session. `lamp_shade/`, `ref/` (both photos)
  and this `PLAN.md` exist. Nothing else is built yet. The next session starts at step 1 with the Makefile
  skeleton, then step 2 (gauges).
- **2026-11-28, implementation session.** Steps 1–3 done; waiting on the user.
  - **Gauges** (`make gauges`): 1 h 13 min, 12.3 g, Orca clean (ironing off so the labels stay crisp).
    Proven against a nominal ISO 60° barrel by empty `intersection()`: flank gap between 0.12 and 0.18
    (designed 0.15), crest gap about 0.25. That needed the thread generator's lobe steps made adaptive
    (about 2° each); the fixed 10/16 steps lost 0.03–0.06 mm on these fine pitches.
  - **Waiting for:** which ring fits (loose/snug/tight), whether it runs to the shoulder, barrel thread
    length, shoulder-to-holder-top height, real bulb length. Placeholders in the scad: `holder_pitch`
    1.25, `barrel_thread_len` 10, `holder_top_h` 32, `bulb_len` 80.
  - **Globe built** (all parts exist: hub, globe, coupon, canary, assembly, strand, sector). Union of 56
    strands takes about 2 s. Changes from the lattice formulas above:
    - the amplitude A is constant; k scales the phase rate (`Φ' = k·2π/Λ`), not `k·A`. With `k·A`,
      neighbours stop kissing wherever k < 1, which is almost everywhere off the equator;
    - the total phase is rounded to a whole number of half-waves, so both cones get evenly spaced
      meridian ribs; rounding up is paid for with less twist (`alpha_eff`);
    - strands 2m+q are strand q turned by 2m·360/N, so only two sweeps are built;
    - `jitter` and `wave_skew` are not implemented yet.
  - **Variants** (Orca, 0.20 mm, brim 8): N=48 11 h 38 min / 97.8 g; N=56 13 h 27 min / 124.9 g;
    N=64 14 h 21 min / 155.8 g. N=56 at 0.24 mm: 11 h 29 min. **The canary fails as it must**, so these
    Orca verdicts mean something. Renders: `renders/compare_globe.png`, `renders/compare_lattice.png`,
    `renders/assembly.png`.
  - **Checks passing:** every strand segment ≥ 45°, kiss overlap ≥ 0.98 mm, lens 14.2 mm (N=56), bulb
    glass gap 36 mm, hub ∩ globe and globe ∩ bulb empty (the hub test collides if the globe is turned 45°).
    Facet scan: nothing over 45° outside the neck thread, whose twisted-extrude sliver triangles give
    false steep normals.
  - **Open questions for the user:** density; `kiss_overlap` 0.8 (plan) or about 1.8 (longer merged
    nodes, closer to the photo, twist 17°); the onion-like shape (`belly_b`, `cone_angle`); print time
    roughly double the plan's 6–8 h guess.
  - Orca from the `coder` account: `~/.config/OrcaSlicer/system` is a symlink to the OrcaSlicer source
    tree's `resources/profiles`, plus a stand-in user printer `Qidi Q2 0.4 nozzle @Q2 0.4` that inherits
    the stock Q2 (stock z-hop: 0.4 mm, Auto Lift).
- **2026-11-28, later: "strong enough to withstand my cat".** The user is printing the gauges.
  - **Changes for strength:**
    - `wall_loops=4` on the globe's ORCA line, so the strands print solid. The stock 2 walls left a
      15 % infill core, including in the joints.
    - `strand_t` 2.5 → 3.0, giving 1.44× the bending strength and 1.7× the stiffness.
    - `kiss_overlap` 0.8 → 1.8, so the joints are 1.9 mm wide instead of 1.0 (twist 17° at N=56).
    - `neck_od` 62 → 66, putting 5.7 mm of wall behind the thread and 1.6× the bending section across
      the layers.
  - **Changes these forced:**
    - The canary started passing. One layer at the rim collar's start (z ≈ 194) had 56–112 overhang
      islands, which tripped Orca's >100 limit and switched the check off for the whole model, through
      `tbb::parallel_for`.
    - Fixes:
      - `cone_angle` 45 → 48;
      - the ribs widen below the collar until the slots close in pointed arches (`arch_fill` 2,
        about 18 mm at N=56);
      - the collar is 0.1 *thinner* than the ribs, not thicker;
      - the collar's start face is skewed 0.7 mm so it climbs at about 50°.
    - Verified by re-slicing the layers in OpenSCAD with Orca's own test (the layer below grown by
      0.346 mm), and by debug-logging Orca: no cutoff message at any density, and the canary is flagged.
  - The edges of the strands, not only their centrelines, are now checked against 45°. The shallowest
    climb is 46.3°.
  - The coupon is raised to z = 100 so that it holds the first row of joints (z 87–93), with an assert.
  - **Orca, final geometry:** N=48 11 h 56 min / 130 g; N=56 13 h 56 min / 161 g; N=64 16 h 28 min /
    204 g; the canary fails as it must. N=56 in `Creality ABS @Q2 0.4`: 13 h 55 min / 131 g. N=56 at
    0.24 mm layers: 11 h 55 min.
  - **Material: the user is staying with SUNLU PLA+ black** (asked, 2026-11-28; ABS was offered for toughness).
  - **Density: 64 strands** (the user: "more strands"); `density` defaults to 64. `make globe`: 16 h
    28 min / 204 g (0.24 mm layers: 14 h 06 min); `make canary` fails as it must.
  - **Coupon is now a wedge:** the full ring up to z = 100 sliced at 7 h 31 min / 99 g. Now it keeps the
    whole neck and solid neck cone (so it screws onto the hub) and only `coupon_sector` = 90° of the
    lattice: 2 h 40 min / 56 g. The wedge's cut sides are unbraced, so it is a conservative strength test.
  - **Next:** the gauge results set the hub (step 4), then the coupon (step 5), then the globe (step 6).
- **2026-11-28, gauge result: the 1.5 ring fits the barrel.** `holder_pitch` = 1.5 (ridge 0.44 mm,
  minor Ø25.81, 5.3 turns in the hub's 8 mm). Step 4: `make hub` → 2 h 33 min / 24.5 g at the gauges'
  settings (0.12 mm, 4 walls, 40 %, ironing off; 2 h 49 min with the Detail preset's ironing), Orca
  clean; the plan's 1 h / 15 g guess was low. Same cutter and same process as the gauge, so the hub's
  bore fits as the gauge did.
  - **Still placeholders:** how snug the ring was and whether it ran down to the shoulder (decides
    whether the hub seats); `barrel_thread_len` 10 (only the assert uses it); `holder_top_h` 32 and
    `bulb_len` 80 (set the globe's bulb clearance, not the hub).
  - **Next:** the user prints the hub and test-fits it (seats on the shoulder, flange flat). Then the
    coupon (step 5).
- **2026-11-28, later: the user prints the globe now,** skipping the coupon and before the hub's test
  fit. Re-exported from the current scad: 16 h 28 min / 203.9 g, Orca clean, canary fails as it must.
  The neck thread's fit is proven in CAD (0.3 mm radial and axial clearance), and the hub is the part to
  adjust if the neck comes out tight or loose. `holder_top_h` and `bulb_len` are still guesses; they only
  feed the bulb-clearance assert (36 mm against the 15 required). The bulb is assumed to be a G45 (Ø45).
- **2026-11-28, later: new top** (the user: less taper at the top, no huge solid cone, strands may end
  unjoined; like the reference photo).
  - The upper cone is now 56° (`top_slope`), not 48°, and stops at a Ø120 opening (`top_d`). The rim
    collar, its fillet, the solid upper cone and the pointed arches are gone.
  - On a 56° slope a strand may lean up to 27°, so the strands keep waving to the top (k ≈ 0.6 there);
    only the lower cone keeps k = 0 and its solid neck cone.
  - The phase now ends on a kiss at the top (a whole number of half-waves plus a quarter), so every other
    pair is merged there. The lattice is cut level through those joints: 32 tips (pairs overlapping
    2.8 mm) with V notches between them (5.7 mm wide, 17 mm deep). The zigzag of joints is a closed hoop.
    Asserts: tips overlap ≥ 0.5, notches ≥ 2 mm wide, the top wider than `r_fuse`.
  - Globe 200 × 185 mm (was 209). `make globe`: 14 h 14 min / 166.4 g (was 16 h 28 min / 204 g), Orca
    clean; `make canary` fails as it must; `make coupon` 2 h 40 min / 55.9 g. N=48 and 56 pass the asserts
    too. Renders: `renders/globe_64.png`, `renders/top.png`, `renders/assembly.png`.
  - Not done: the same treatment at the neck (pairs merging into 32 legs instead of the solid neck cone).
  - **Rounded tips** (the user: the points must not hurt a hand). The level cut left a crisp ~50° edge on
    each tip, so each strand now ends in a quarter-ellipse cap over its last `tip_round` = 2.5 mm, sampled
    every 0.25 mm. A pair stays one piece until its last 0.15 mm. The edge-climb assert stops where the caps
    begin (the cap's upper side turns up, not over); a facet scan of the top 20 mm finds nothing past 45°.
- **2026-11-29: the globe is printed.**
  - The side that faced the Q2's aux fan (the big side blower) came out fuzzy and ridged. The PLA preset
    ran that fan at 40% for the whole 14 h, and Orca never varies it with layer time.
  - The fix is repo-wide, in `orca_check.py`:
    - the aux fan is now chosen per model from the slice's layer times;
    - the presets keep it at 0;
    - the 3MF carries the model's own settings with no preset names: the globe's 4 walls and 8 mm
      brim sit on the object, and the aux fan is a G-code marker (`M106 P2 S0` at z 0.6);
    - the hub and gauges carry `layer_height=0.12` by key, since a preset name doesn't travel.
  - The globe now comes out **off**: none of its layers is under 15 s, and the shortest is 14 s at the tips.
  - The hub and the gauges are off too.
  - The coupon is **on** (63% of its layers are under 15 s, since it is a 90° wedge). Put
    `additional_cooling_fan_speed=0` on the coupon's settings if it is reprinted to judge the globe's finish.
  - The hairs at some joints in the middle rows are stringing on travel moves. They are not fixed here.
