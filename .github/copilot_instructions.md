# Project Ground Rules — 3D Printing OpenSCAD Models

**Printer:** Qidi Q2, enclosed, 0.4 mm nozzle, 270 × 270 mm bed, 256 mm high. Put the limits in an `assert`.

**Rules live in this file.** When the user states a standing rule, write it here in the same session. An
assistant's own memory is not enough: other sessions and accounts never read it.

## Standalone files only

Every `.scad` file must be **completely self-contained**.
- No `use <other.scad>` or `include <other.scad>` between project files.
- A `.scad` file defines its own parameters, derived variables, modules, and render logic.
- If a file was previously split (e.g. a "parent" and a "sliced" variant), merge the parent's geometry into the variant and delete the parent.

## File structure

A single `.scad` file contains:
1. **Header comment** — what the model is, coordinate system, units.
2. **Customizer parameters** — grouped under `/* [Category] */` comments.
3. **Derived variables** — computed from the parameters.
4. **Modules** — all geometry modules defined locally.
5. **Render section** — an `if/else` chain on a `part` variable.

## Part selector

The `part` variable controls what renders:

```openscad
part = "both";  // bottom | top | both | exploded
```

- `"bottom"` — lower half only (print orientation).
- `"top"` — upper half only (print orientation).
- `"both"` — assembled, for fit checking.
- `"exploded"` — pieces laid flat on the XY plane, arranged to fit a 270×270 mm bed, with a visible gap between parts.

**Plates of several parts:** on export, each top-level statement in the render section, and each turn of a
top-level `for`, becomes its own object. A module call is ONE object, however many pieces it draws. So write
plate loops in the render section and share the layout through functions, as `epoxy_spike_stand.scad` does.
Don't use `&` in `--names`: it goes into the 3MF's XML unescaped.

## Exploded view layout

For two-piece models, the exploded view places both pieces **flat on the print bed**:
- Bottom piece: natural orientation (floor down).
- Top piece: upside-down (brim/flat-top down).
- Flat back walls face each other across a small gap (typically 5 mm).
- Curved fronts point outward to opposite bed edges.
- The layout must fit within a 270 × 270 mm rectangle centred at the origin.

## Design considerations

Consider the stresses a printed item may need to withstand (shear, tensile, compaction etc), and orient the
model accordingly. We must however try and avoid supports when printing if possible. If the stresses are
such that a single orientation will not suffice, then split the model into components that can be assembled.

**Work from the `.scad` and the user's instructions.** Don't open or measure built 3MF or STL files to work out
what was printed. If an instruction conflicts with a value in the file, say so in one sentence and carry on.

**Start with the simplest form that does the job, and report grams early**, before building out features. Put
mesh in floors and plates that print flat. Keep upright walls solid unless asked: every hole in them adds
print time on every layer. A model's own plan can set this aside (the drum shade does).

**Design for the material the part will be printed in**, and ask if it isn't clear. Structural parts are ABS or
better, with `filament=` set on the `ORCA:` line, because the default is PLA. ABS bridges about 20 mm with
little sag; PLA sags noticeably more. The layer ribbing on ABS adds grip in friction fits.

**Model sites refuse automated access:** Printables, Thingiverse, Cults3D, MakerWorld, MyMiniFactory and Thangs.
Don't try to get round the bot check. Use search results for sizes and settings, and ask the user to save
the page or photos into the model's `ref/` folder.

## Columns at free wall ends

**A thin wall whose vertical edge ends free while it prints gets a column along that edge, the full height
of the wall.** Design it in from the start, along with the wall.

The reason is how a tall thin wall prints. It is held only at its foot and wherever it meets another wall.
Where two walls meet, each braces the other edge-on, so a corner doesn't move. A free end has nothing but
the thin wall behind it. As the wall grows, that end flexes away from the nozzle, each layer lands slightly off
the one below, and the edge drifts out of line toward the top. This was seen on the medicine tray: 1.6 mm walls
160 mm high flexed at their free ends, while their corners stayed true. The two bins printed without columns
drifted so far that they didn't fit their neighbours and had to be reprinted.

- **"Free" means free on the print bed, not in use.** A wall left open to lock onto a neighbouring part,
  which is common in models split to fit the bed, is a free end while it prints, even though it is closed
  once assembled.
- **Make the column deep across the wall.** Depth across the wall resists the flex, and stiffness grows with
  the cube of that depth. About 10 mm across, i.e. the wall plus about 8 mm standing proud, works. The
  medicine tray uses a 10 × 4.85 mm post.
- **Run it the full height, from the floor to the top.** A column that stops partway leaves the wall above
  it free again. Features that are banded to save time, such as joint rails, can stay banded, but the column
  can't.
- **Grow it from the bed or floor**, so it needs no support.
- **If the end carries a joint, the joint's post is the column.** Keep any channel a mating part slides
  through open for the full height, so the parts still assemble.
- **It is cheap.** On the medicine tray, two columns cost about 30 min and 5 g on a 4–6 h bin.
- **Check:** in the print orientation, every vertical wall edge either meets another wall or has a column.

## Reinforcing collars for tube sockets

**Any printed socket that grips tubing and carries real load gets a separate slide-on collar,
printed in a different orientation.** This is not optional and not a later refinement — it is the
only way to carry torque into a printed socket, and it must be designed in from the start.

The reason is layer adhesion. A socket is a box around the tube, and whichever of its walls lie
**parallel to the layer planes are whole layers**. Lever the tube sideways and those walls are not
bent, they are peeled off the stack in pure tension across the layer bonds — the one direction FDM
has no fibre in. Thicker walls and denser infill do not help, because the load is carried across the
bonds rather than along them. The tube itself is far stiffer than the bracket, so all of the torque
arrives at that interface.

A collar solves it by changing the direction of the material, not the amount:

- Print the collar **standing, closed-face down**, so its layers run perpendicular to the host
  part's. The bursting load then acts as **hoop tension, in-plane** for the collar.
- Size the bore to the socket's outer section plus ~0.15 mm per side, with a flared mouth.
- Cover the socket **mouth**, where the reaction from a levered tube peaks.
- **Bore corners must be SHARP, plus corner relief** (~1 mm). The section being slid over has sharp
  arrises; `corner_round` in a profile becomes rounded *edges running across* the collar, not
  rounded corners of the section. A rounded bore binds — verify with `intersection()` against the
  host part and require an empty result.
- Run the socket's self-tapper **through the collar as well**, so one screw pins collar, host and
  tube together and the collar cannot creep.

**Leave the collar somewhere to land.** A collar can only be fitted if the socket's outside has a
constant-section run reaching an open end. Gussets, webs and fillets crowding a socket's exterior
make it permanently unreinforceable — the collar simply cannot be slid on afterwards. Plan that
landing at the same time as the socket, before adding bracing.

## Mesh quality / resolution

Every `.scad` file MUST define global quality variables under a `/* [Quality] */`
Customizer block:

```openscad
/* [Quality] */
$fa = 1;   // Minimum angle — 1° gives max 360 facets per full circle
$fs = 0.4; // Minimum facet edge length (mm) — matched to a 0.4 mm nozzle
```

- **Do NOT set a global `$fn`.** It locks every circle to a fixed segment count
  regardless of size, producing faceted large curves and wasteful density on small
  holes. OpenSCAD picks the approach that produces the fewest fragments among
  `$fn`, `$fa`, and `$fs` — a low `$fn` cripples the adaptive pair.
- `$fa=1; $fs=0.4;` with no `$fn` is the correct default for FDM printing with a
  0.4 mm nozzle. It produces ~0.8 mm facets on a 90 mm diameter curve (glassy
  smooth) while keeping small features efficient.
- Local `$fn` overrides are allowed on specific features where a fixed polygon
  count is intentional (e.g. `cylinder($fn=6)` for a hexagon, `sphere($fn=24)`
  for a tiny rounding detail, or `$fn=24` on an M3 clearance hole).

## Checking geometry

- **Clearance:** the `intersection()` of the two parts must be empty. OpenSCAD then writes no file and prints
  `Current top level object is empty`, so delete the old output first, or you will measure the last run. A
  flat, zero-volume result means the parts only touch.
- **Overhangs:** run both scans on the STL in print orientation. Export it with `--export-format=binstl`,
  because the second script reads only binary STL.
  - `python3 tools/overhang_scan.py <stl> [min_deg]` gives the volume and the down-facing area by slope (0° is a
    flat ceiling), with the area below `min_deg` (default 45). A numpy error after a table of zeros means that
    nothing faces down, which is a pass.
  - `python3 tools/floating_scan.py <stl> [grid_mm] [height]` lists the places where solid starts in mid-air
    (default grid 0.4 mm); a flat overhang counts too. Its "in use" figure is `height − z`,
    which only suits a part printed upside down.
  - Look for one large flat facet at one height. A horizontal cylinder always shows a shallow strip along its
    bottom. To see if a change made things worse, scan the committed version too.
  - Twisted threads give false readings; check a thread by intersecting it with its mating part.
- **Errors:** match `^ERROR`. A clean run prints `NoError`, so a search for "error" always hits.
- **`--render` goes before `-o`.** It takes an optional argument and would swallow the model's filename.

## Slicer check (OrcaSlicer)

**Every model must slice cleanly in OrcaSlicer with its declared settings.** A face-angle check
is not enough: Orca also catches regions that start in mid-air over a void, cantilevers, and parts
that don't fit the printer, all of which a model can pass a 45° overhang check and still have.

- **Declare the print settings in the model.** Each `.scad` header carries one or more
  `// ORCA:` lines with shell-style `key=value` words, next to its printing notes:

  ```openscad
  // ORCA: printer="Qidi Q2 0.4 nozzle @Q2 0.4" process="0.20mm Standard @Qidi Q2"
  // ORCA: filament="SUNLU PLA+ 2.0 @Q2 0.4" brim_type=no_brim
  // ORCA: note="two-colour labels: filament change at layer 160.2 mm"
  ```

  `printer`, `process` and `filament` are preset names exactly as in Orca's dropdowns (the
  user presets are in `slicer/orca_q2_presets/`). Any other key is an Orca setting overridden on
  top of them, and the sliced G-code is checked to show it took. `note=` is printed with the
  settings. Leaving a key out gives the everyday default (PLA, `0.20mm Standard`).
- **Every export runs the check.** Each Makefile rule that writes a 3MF runs
  `orca_check.py <3mf> --scad <scad>` right after the export (see the root `Makefile`). It
  prints the presets, the estimated print time and filament, and Orca's verdict. Any Orca
  warning or failure fails the export, and the 3MF is deleted. A new Makefile must do the same.
  `CHECK=0` skips the check for a quick export; `make -j4` slices several models at once.
- **On a lattice, or any model with many islands, prove that the check ran.** Orca silently stops looking for
  floating regions and cantilevers after 30 s, or once a layer has more than 100 overhang areas, and then
  passes everything. Give the model a `canary` part (the model plus one floating cube) that must FAIL the
  check, as in `lamp_shade/Makefile`. If the canary passes, Orca's verdict means nothing.
- **Check the 45° overhangs yourself.** With supports off, Orca reports only floating regions and cantilevers
  over 6 mm, never a shallow overhang.
- **The 3MF carries what the model needs, not whose presets it uses.** It holds no preset names, speeds
  or temperatures, so anyone opens it with their own printer, filament and process.
  - The `ORCA:` line's process overrides (walls, brim, infill, layer height, …) go on each object, and
    Orca applies them on top of any presets.
  - The aux- and exhaust-fan speeds go in as a layer G-code marker.
  - So **name every setting that matters by key**, e.g. `wall_loops=5` or `layer_height=0.12`. A
    process preset's name doesn't travel.
  - Filament and printer overrides can't be carried, and the report says so.
  - When objects carry settings, the check slices the new 3MF again with the plain presets and requires
    the same time and filament.
  - `CHECK=0` leaves a plain, geometry-only 3MF.
- **The check decides two fans per model, by material.** Both run at one speed for the whole print:
  the aux fan (the side blower, `M106 P2`) and the exhaust fan (`M106 P3`). "Exhaust" is Orca's name; the
  printer's panel calls it the Chamber Circulation Fan. **It is not known yet whether it blows air out of
  the printer or only moves it inside**, so don't reason from either.
  - **PLA: exhaust 50%, aux 20%, or 40% for small parts, with the printer's top off.** Qidi's own
    PLA profiles run the exhaust at 100%, but that is too loud; 50% is tolerable. The aux fan
    goes to 40% only when at least 10% of the layers take under 15 s, and the report says why. At 40% on
    a big print it roughs up the side it blows on (the lamp-shade globe).
  - **Neither PLA fan goes below 20%, and the chamber heater stays off.** On 2026-12-02 the drum
    shade's test bands turned to spaghetti with both fans at 0, in a chamber that felt hot even with
    the door open and the lid half off. An `ORCA:` line asking for less, or a PLA preset with the
    heater on, fails the check.
  - **ABS and ASA: both fans off** and the chamber heater on (the filament preset's `chamber_temperature`,
    60 °C in `Creality ABS @Q2 0.4`), as in Qidi's own Q2 ABS and ASA profiles. The
    report shows the heater's setting. Print them with the top on.
  - Other materials are left to the filament preset. `additional_cooling_fan_speed=…` and
    `during_print_exhaust_fan_speed=…` on the `ORCA:` line force a value.
  - The speeds travel as one marker (`M106 P2` and `M106 P3`) one layer after the fans come on. P2 is
    the aux fan on Qidi and Bambu printers.
  - Orca loads the marker when the 3MF is opened as a project, not on a geometry-only import.
  - It is a filament setting, so it can't differ between objects. A plate mixing small and large parts
    gets one value, so split such parts across plates.
  - When a PLA print fails, ask about the fans and the top before changing the geometry.
- **A model isn't done until it passes.** Fix the geometry rather than switching supports on,
  unless the design needs them; then say so with `enable_support=1` on the `ORCA:` line. A
  warning that is genuinely fine (e.g. a bridge the printer handles) can be accepted with
  `accept="<part of the warning text>"`, with a comment on the line above saying why.
- **Report the estimate** (time and filament from the check) when presenting a model or a
  change to one.
