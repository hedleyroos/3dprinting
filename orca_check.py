#!/usr/bin/env python3
"""
Slice an exported 3MF with OrcaSlicer's command line and report three things:
which presets to print it with, how long it takes and how much filament it
uses, and whether Orca has any complaint about it.

Every Makefile export runs this after writing the 3MF. A model that Orca warns
about ("floating regions", "large overhangs", "empty layers", ...) fails the
export, so a 3MF you can't print as-is is never left looking ready.

Print settings live in the model
--------------------------------
A model declares its print settings in its own .scad, on one or more header
comment lines starting `// ORCA:`. Each holds shell-style key=value words:

    // ORCA: process="0.20mm Standard @Qidi Q2" filament="SUNLU PLA+ 2.0 @Q2 0.4"
    // ORCA: brim_type=no_brim
    // ORCA: note="filament change at 160.2 mm for two-colour labels"

    printer=, process=, filament=   preset names, exactly as in Orca's dropdowns.
                                    Several filaments: filament="A;B".
    note=                           printed with the settings (repeatable).
    accept=                         a slicer warning that is fine for this model,
                                    matched as a substring (repeatable). Say why
                                    in a comment next to it.
    arrange=0                       keep the model's own layout, centred on the
                                    bed. Without it Orca arranges the plate and
                                    leaves about 2 mm between parts, whatever
                                    the model says, so wide brims join. Not for
                                    a part nearly as wide as the bed: Orca's
                                    CLI refuses it unless it arranges.
    anything else                   an Orca setting overridden on top of the
                                    presets. The sliced G-code is checked to
                                    show that it took, so a misspelt key fails.

Keys left out take the everyday defaults (DEFAULTS below), and the report
says the model has no ORCA line.

The 3MF carries what the model needs, not whose presets it uses
---------------------------------------------------------------
Once the slice passes, Orca writes the 3MF again, and it is rewritten to
carry only what this model needs to print well. No preset names, speeds or
temperatures go in, so it opens with whatever printer, filament and process
the person opening it has selected:

    the ORCA line's process overrides   on each object (walls, brim, infill,
                                        layer height, ...); Orca applies them
                                        on top of any presets
    the aux and exhaust fan speeds      a G-code marker on the plate, one
                                        layer after the fans come on

When objects carry settings, the new 3MF is sliced once more with the plain
presets and must give the same time and filament as the check, which proves
the settings travel. Overrides of a filament or printer setting can't be
carried, and the report says so. A setting that matters for the model, such
as the layer height a thread needs, goes on the ORCA line by key: a process
preset's name doesn't travel. CHECK=0 skips all this, leaving geometry only.

The fans are decided here
-------------------------
Two fans run at one speed for the whole print, and Orca never varies
either with layer time: the auxiliary fan (the big side blower, M106 P2)
and the exhaust fan (M106 P3). "Exhaust" is Orca's name: it is not known
yet whether that fan blows air out of the printer or only moves it inside.
They are set per model, by material:

  PLA   The exhaust fan at EXHAUST_PLA. Qidi's own Q2 PLA profiles run it at
        100%, which is loud; 50% was as much as was tolerable, printing with
        the top off. The aux fan from the slice: AUX_ON if at least
        AUX_SHORT_SHARE of the layers take less than AUX_SHORT_LAYER_S
        (small parts want it), otherwise AUX_LOW, because blowing from one
        side for hours roughs up a big print (the lamp-shade globe at
        40%). Neither may go below PLA_FAN_MIN, even from an ORCA line,
        and the chamber heater must be off: with both fans at 0, the drum
        shade's test bands turned to spaghetti in a chamber that felt hot
        with the door open.
  ABS   (and ASA) Both fans off and the chamber heater on (from the filament
        preset), as in Qidi's own Q2 ABS and ASA profiles.
  other Left to the filament preset.

The PLA presets have the aux fan at AUX_LOW and the exhaust at EXHAUST_PLA,
for anything opened in Orca without going through here.
`additional_cooling_fan_speed=...` and `during_print_exhaust_fan_speed=...`
on the ORCA line override the choices (for PLA, not below PLA_FAN_MIN).

Presets are looked up by name in Orca's live config (your user presets, then
the system ones), then in slicer/orca_q2_presets/ for a machine without them.
Orca's CLI ignores `inherits`, silently using defaults for every key a preset
doesn't set itself, so each preset is flattened through its whole inherits
chain first.

Usage
-----
    ./orca_check.py drawer_divider.3mf --scad drawer_divider.scad
    ./orca_check.py thing.3mf --set brim_type=no_brim      # try a setting
    ORCA=/path/to/OrcaSlicer.AppImage ./orca_check.py thing.3mf

Exit status: 0 = sliced with no warnings (or only accepted ones), 1 = Orca
warned or failed, 2 = bad usage or settings. If OrcaSlicer can't be found it
says so and exits 0, so exports still work on a machine without it.
"""

import argparse
import copy
import json
import math
import os
import pathlib
import re
import shlex
import shutil
import subprocess
import sys
import tempfile
import zipfile
from xml.sax.saxutils import quoteattr

REPO = pathlib.Path(__file__).resolve().parent
ORCA_CONFIG = pathlib.Path.home() / ".config/OrcaSlicer"
REPO_PRESETS = REPO / "slicer/orca_q2_presets"
# The build the GUI runs comes first, so the check and the GUI agree.
ORCA_GUESSES = [
    "/data4/projects/OrcaSlicer/build/OrcaSlicer_Linux_V2.6.0-dev.AppImage",
    "/data4/projects/OrcaSlicer/build/OrcaSlicer_Linux_V2.5.0-dev.AppImage",
    "orca-slicer",
    "OrcaSlicer",
]

DEFAULTS = {
    "printer": "Qidi Q2 0.4 nozzle @Q2 0.4",
    "process": "0.20mm Standard @Qidi Q2",
    "filament": "SUNLU PLA+ 2.0 @Q2 0.4",
}
# The plate the GUI has selected for the Q2 ("curr_bed_type" 3, Orca's
# name for smooth PEI). The plate on the printer is textured PEI, but on the
# Q2 the plate type only sets the bed temperature: 60 °C from the PLA
# presets, which works on it (the user, 2026-12-03). "Textured PEI Plate"
# would give 55 °C, inherited from Orca's generic PLA.
# The CLI's own default is the cool plate, which would put a 35 °C bed in
# the G-code and, worse, into the project 3MF the GUI opens.
# `curr_bed_type="Textured PEI Plate"` on an ORCA line changes it.
BED_TYPE = "High Temp Plate"
KINDS = {"printer": "machine", "process": "process", "filament": "filament"}
META_KEYS = set(KINDS) | {"note", "accept", "arrange"}
NO_ARRANGE = ["--arrange", "0"]    # for a model with arrange=0
TIMEOUT_S = 1800

# The fans decided here, by material (see the docstring).
AUX_KEY = "additional_cooling_fan_speed"        # the side blower, M106 P2
EXHAUST_KEY = "during_print_exhaust_fan_speed"  # Orca's "exhaust fan", M106 P3
# PLA: the aux fan from the layer times, the exhaust fan at one speed.
AUX_ON = 40                 # percent, when the layers are short
AUX_SHORT_LAYER_S = 15      # a layer quicker than this is "short"
AUX_SHORT_SHARE = 0.10      # this share of short layers turns the fan on
AUX_LOW = 20                # percent otherwise
EXHAUST_PLA = 50            # Qidi runs 100%; 50% is as loud as is tolerable
PLA_FAN_MIN = 20            # neither fan below this for PLA, even from an ORCA line
# ABS and ASA: both fans off, as in Qidi's own profiles.


# The report is collected and printed in one block at the end, so several
# checks running under `make -j` don't interleave their lines.
REPORT = []


def say(line):
    REPORT.append(line)


def fail(msg, code=2):
    say(f"orca_check: ERROR: {msg}")
    sys.exit(code)


# ---------------------------------------------------------------- settings

def read_orca_lines(scad):
    """key=value words from the scad's `// ORCA:` lines, in order."""
    words = []
    for line in pathlib.Path(scad).read_text(errors="replace").splitlines():
        m = re.match(r"\s*//\s*ORCA:\s*(.*)$", line)
        if m:
            try:
                words += shlex.split(m.group(1))
            except ValueError as e:
                fail(f"{scad}: can't parse ORCA line ({e}): {line.strip()}")
    return words


def parse_words(words, where):
    presets, overrides, notes, accept, arrange = {}, {}, [], [], True
    for w in words:
        if "=" not in w:
            fail(f"{where}: '{w}' is not key=value")
        k, v = w.split("=", 1)
        if k == "note":
            notes.append(v)
        elif k == "accept":
            accept.append(v)
        elif k == "arrange":
            if v not in ("0", "1"):
                fail(f"{where}: arrange={v} must be 0 or 1")
            arrange = v == "1"
        elif k in KINDS:
            presets[k] = v
        else:
            overrides[k] = v
    return presets, overrides, notes, accept, arrange


# ---------------------------------------------------------------- presets

def index_presets():
    """name -> [(path, data)], live user presets first, then system, then repo."""
    index = {}
    roots = [ORCA_CONFIG / "user", ORCA_CONFIG / "system", REPO_PRESETS]
    for root in roots:
        if not root.is_dir():
            continue
        for p in sorted(root.rglob("*.json")):
            try:
                d = json.loads(p.read_text())
            except (OSError, ValueError):
                continue
            # presets have a type or a parent; vendor index files have neither
            if isinstance(d, dict) and isinstance(d.get("name"), str) \
                    and ("type" in d or "inherits" in d):
                index.setdefault(d["name"], []).append((p, d))
    return index


def vendor_root(path):
    """system/<Vendor>/... -> system/<Vendor>; anything else -> its parent."""
    parts = path.parts
    if "system" in parts:
        i = parts.index("system")
        if i + 1 < len(parts):
            return pathlib.Path(*parts[: i + 2])
    return path.parent


def pick(index, name, near=None, kind=None):
    cands = index.get(name, [])
    if kind:
        cands = [c for c in cands if c[1].get("type", kind) == kind] or cands
    if not cands:
        return None
    if near is not None:
        for c in cands:
            if vendor_root(c[0]) == vendor_root(near):
                return c
    return cands[0]


def flatten(index, name, kind, near=None, seen=()):
    """The preset with its whole inherits chain merged in (child wins)."""
    if name in seen:
        fail(f"preset inherits loop at '{name}'")
    found = pick(index, name, near, kind)
    if found is None:
        return None
    path, data = found
    parent = data.get("inherits")
    merged = {}
    if parent:
        base = flatten(index, parent, kind, path, seen + (name,))
        if base is None:
            fail(f"preset '{name}' inherits '{parent}', which isn't installed")
        merged.update(base)
    merged.update(data)
    merged.pop("inherits", None)
    merged["from"] = "system"
    return merged


def make_compatible(flat):
    """List the printer as compatible with the process and filaments.

    A user printer (stock plus a network address) has its own name, which
    the stock presets don't list. The GUI follows inherits for that; the
    CLI (builds before Orca's is_compatible_with_printer fix) matches the
    name literally and refuses to slice, even when the list is empty.
    """
    name = flat["printer"]["name"]
    for p in (flat["process"], *flat["filament"]):
        p["compatible_printers"] = [name]
        p["compatible_printers_condition"] = ""
        if "compatible_prints" in p:
            p["compatible_prints"] = []
            p["compatible_prints_condition"] = ""


def apply_overrides(presets, overrides):
    """Put each override into the preset that owns the key (process if none)."""
    for k, v in overrides.items():
        owner = next((p for p in (presets["process"], *presets["filament"], presets["printer"])
                      if k in p), presets["process"])
        targets = presets["filament"] if any(owner is f for f in presets["filament"]) else [owner]
        for t in targets:
            t[k] = [v] if isinstance(t.get(k), list) else v


# ---------------------------------------------------------------- slicing

def find_orca(given):
    for cand in [given, os.environ.get("ORCA"), *ORCA_GUESSES]:
        if not cand:
            continue
        p = shutil.which(cand) or (cand if os.access(cand, os.X_OK) else None)
        if p:
            return p
    return None


def arrange_words(orca):
    """The CLI words to arrange the plate the way the GUI may: turning objects
    about Z so they fit. 2.5 always did; 2.6 needs --allow-rotations, which
    2.5 doesn't know."""
    try:
        with tempfile.TemporaryDirectory(prefix="orca_check_") as tmp:   # its log lands in cwd
            run = subprocess.run([orca, "--help"], cwd=tmp, capture_output=True, text=True,
                                 timeout=120)
        rotations = "--allow-rotations" in run.stdout + run.stderr
    except (OSError, subprocess.TimeoutExpired):
        rotations = False
    return ["--arrange", "1"] + (["--allow-rotations"] if rotations else [])


def hms(text):
    """'6h 16m 21s' / '1d 2h 3m 4s' -> seconds."""
    mult = {"d": 86400, "h": 3600, "m": 60, "s": 1}
    return sum(int(n) * mult[u] for n, u in re.findall(r"(\d+)\s*([dhms])", text))


def fmt_time(s):
    h, m = divmod(round(s / 60), 60)
    return f"{h} h {m:02d} min" if h else f"{m} min"


def gcode_summary(path):
    head, config = {}, {}
    with open(path, errors="replace") as f:
        in_config = False
        for line in f:
            if not line.startswith(";"):
                continue
            if "CONFIG_BLOCK_START" in line:
                in_config = True
                continue
            if "CONFIG_BLOCK_END" in line:     # 2.6 puts the statistics after it
                in_config = False
                continue
            m = re.match(r";\s*([^=]+?)\s*=\s*(.*)$", line.rstrip("\n"))
            if m:
                (config if in_config else head)[m.group(1)] = m.group(2)
    mm = sum(float(x) for x in head.get("filament used [mm]", "0").split(",") if x.strip())
    return {
        "time": hms(head.get("estimated printing time (normal mode)", "")),
        "grams": float(head.get("total filament used [g]", 0) or 0),
        "metres": mm / 1000,
        "config": config,
    }


def layer_times(path, total_s):
    """[(z, seconds)] for each layer of a sliced plate.

    Each move between Orca's `;LAYER_CHANGE` markers is timed as its
    length over its feed rate, which ignores acceleration. Then every
    layer is scaled by one factor, so that together they take what Orca
    says they take: the share of `total_s` between the `M73 P` progress
    lines at the first layer change and at the filament end G-code. The
    shape across the layers is this estimate's; the total is Orca's.
    """
    layers = []            # [z, seconds] per layer
    x = y = z = 0.0
    feed = 1.0             # mm/s
    rel_xyz = False
    pct = 0
    p_first = p_end = None
    in_layers = False
    with open(path, errors="replace") as f:
        for line in f:
            c = line[:1]
            if c == ";":
                if line.startswith(";LAYER_CHANGE"):
                    if p_first is None:
                        p_first = pct
                    in_layers = True
                    layers.append([None, 0.0])
                elif line.startswith(";Z:") and layers and layers[-1][0] is None:
                    layers[-1][0] = float(line[3:])
                elif line.startswith("; filament end gcode") and in_layers:
                    p_end, in_layers = pct, False
                continue
            if c == "M":
                if line.startswith("M73 P"):
                    pct = int(line.split()[1][1:])
                continue
            if c != "G":
                continue
            words = line.split(";", 1)[0].split()
            cmd = words[0]
            if cmd == "G90":
                rel_xyz = False
                continue
            if cmd == "G91":
                rel_xyz = True
                continue
            if cmd == "G4":
                if in_layers:
                    for w in words[1:]:
                        if w[0] == "P":
                            layers[-1][1] += float(w[1:]) / 1000
                        elif w[0] == "S":
                            layers[-1][1] += float(w[1:])
                continue
            if cmd not in ("G0", "G1", "G2", "G3"):
                continue
            v = {w[0]: float(w[1:]) for w in words[1:] if len(w) > 1 and w[0] in "XYZEFIJR"}
            if "F" in v:
                feed = max(v["F"] / 60, 0.1)
            if rel_xyz:
                nx, ny, nz = x + v.get("X", 0), y + v.get("Y", 0), z + v.get("Z", 0)
            else:
                nx, ny, nz = v.get("X", x), v.get("Y", y), v.get("Z", z)
            if cmd in ("G2", "G3") and ("I" in v or "J" in v):
                cx, cy = x + v.get("I", 0), y + v.get("J", 0)
                a0 = math.atan2(y - cy, x - cx)
                a1 = math.atan2(ny - cy, nx - cx)
                sweep = (a1 - a0) if cmd == "G3" else (a0 - a1)
                sweep %= 2 * math.pi
                if sweep == 0:
                    sweep = 2 * math.pi
                flat_len = math.hypot(x - cx, y - cy) * sweep
                dist = math.hypot(flat_len, nz - z)
            else:
                dist = math.dist((x, y, z), (nx, ny, nz))
            if dist == 0:
                dist = abs(v.get("E", 0))      # a retract or prime on the spot
            if in_layers:
                layers[-1][1] += dist / feed
            x, y, z = nx, ny, nz

    ours = sum(t for _, t in layers)
    if ours > 0 and total_s > 0 and p_first is not None and p_end is not None \
            and p_end > p_first:
        scale = total_s * (p_end - p_first) / 100 / ours
    else:
        scale = 1.0
    return [((lz if lz is not None else 0.0), t * scale) for lz, t in layers]


def object_sizes(model):
    """[(name, x, y, z)] for each mesh object in a 3MF; [] for anything else."""
    import zipfile
    try:
        xml = zipfile.ZipFile(model).read("3D/3dmodel.model").decode(errors="replace")
    except (zipfile.BadZipFile, KeyError, OSError):
        return []
    sizes = []
    for obj in re.findall(r"<object\b[^>]*>.*?</object>", xml, re.S):
        v = re.findall(r'<vertex x="([^"]+)" y="([^"]+)" z="([^"]+)"', obj)
        if v:
            name = re.search(r'name="([^"]*)"', obj)
            ext = [max(float(t[i]) for t in v) - min(float(t[i]) for t in v) for i in range(3)]
            sizes.append((name.group(1) if name else "object", *ext))
    return sizes


def bed_size(printer):
    """(x, y, z) of the printable volume, from the printer preset."""
    pts = [tuple(map(float, p.split("x"))) for p in printer.get("printable_area", [])]
    if not pts:
        return None
    return (max(p[0] for p in pts) - min(p[0] for p in pts),
            max(p[1] for p in pts) - min(p[1] for p in pts),
            float(printer.get("printable_height", 0) or 0))


def centre_on_bed(model, printer):
    """Shift the build items of an exported 3MF, all by the same amount, so that
    the layout's middle is the bed's middle. Rewrites the file in place. One
    that Orca wrote (its meshes are in other files) is already placed."""
    pts = [tuple(map(float, p.split("x"))) for p in printer.get("printable_area", [])]
    if not pts:
        fail("arrange=0: the printer preset has no printable_area")
    try:
        with zipfile.ZipFile(model) as z:
            parts = {n: z.read(n) for n in z.namelist()}
        xml = parts["3D/3dmodel.model"].decode()
    except (zipfile.BadZipFile, KeyError):
        fail(f"arrange=0 needs a 3MF, not {model}")
    if "<component " in xml:
        return
    meshes = {}
    for obj in re.findall(r"<object\b[^>]*>.*?</object>", xml, re.S):
        v = re.findall(r'<vertex x="([^"]+)" y="([^"]+)" z="([^"]+)"', obj)
        meshes[re.search(r'\bid="(\d+)"', obj).group(1)] = [tuple(map(float, t)) for t in v]

    def matrix(item):
        m = re.search(r'\btransform="([^"]*)"', item)
        return list(map(float, m.group(1).split())) if m else [1, 0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0]

    xs, ys = [], []
    items = re.findall(r"<item\b[^>]*>", xml)
    for item in items:
        t = matrix(item)
        for x, y, z in meshes[re.search(r'\bobjectid="(\d+)"', item).group(1)]:
            xs.append(x * t[0] + y * t[3] + z * t[6] + t[9])
            ys.append(x * t[1] + y * t[4] + z * t[7] + t[10])
    if not xs:
        fail(f"arrange=0: no parts in {model}")
    dx = (min(p[0] for p in pts) + max(p[0] for p in pts) - min(xs) - max(xs)) / 2
    dy = (min(p[1] for p in pts) + max(p[1] for p in pts) - min(ys) - max(ys)) / 2

    def moved(m):
        t = matrix(m.group(0))
        t[9], t[10] = t[9] + dx, t[10] + dy
        bare = re.sub(r'\s*\btransform="[^"]*"', "", m.group(0))
        return bare.replace("<item", '<item transform="' + " ".join(f"{v:.6g}" for v in t) + '"', 1)

    parts["3D/3dmodel.model"] = re.sub(r"<item\b[^>]*>", moved, xml).encode()
    staged = model.with_name(model.name + ".part")
    with zipfile.ZipFile(staged, "w", zipfile.ZIP_DEFLATED) as z:
        for name, data in parts.items():
            z.writestr(name, data)
    os.replace(staged, model)


def too_big(model, printer):
    """Objects that can't fit the bed even turned 90 degrees."""
    bed = bed_size(printer)
    if not bed:
        return []
    bx, by, bz = bed
    return [(n, x, y, z, bed) for n, x, y, z in object_sizes(model)
            if z > bz or not ((x <= bx and y <= by) or (y <= bx and x <= by))]


def same_value(want, got):
    norm = lambda s: str(s).strip().strip('"').replace(" ", "")
    return norm(want) == norm(got) or norm(got).split(",")[0] == norm(want)


def write_presets(tmp, flat):
    """Write the flattened presets into tmp; the CLI words that load them."""
    paths = {}
    for key in ("printer", "process"):
        paths[key] = tmp / f"{key}.json"
        paths[key].write_text(json.dumps(flat[key], indent=1))
    fil = []
    for i, f in enumerate(flat["filament"]):
        fil.append(tmp / f"filament_{i}.json")
        fil[-1].write_text(json.dumps(f, indent=1))
    return ["--load-settings", f"{paths['printer']};{paths['process']}",
            "--load-filaments", ";".join(map(str, fil))]


# ---------------------------------------------------------------- fans

def first(value):
    """A filament setting's value (they are stored as one-per-filament lists)."""
    return value[0] if isinstance(value, list) and value else value


def filament_type(fil):
    return str(first(fil.get("filament_type", ""))).upper()


def material(flat):
    """"PLA" if any filament is PLA, "ABS" if any is ABS or ASA, else None.

    PLA wins a mix: it is the one that can't take the heat."""
    types = [filament_type(f) for f in flat["filament"]]
    if any(t.startswith("PLA") for t in types):
        return "PLA"
    if any(t.startswith(("ABS", "ASA")) for t in types):
        return "ABS"
    return None


def chamber_heat(flat):
    """The chamber heater's target (°C) the start G-code will send (M141)."""
    return max(int(first(f.get("chamber_temperature", "0")) or 0) for f in flat["filament"])


def check_pla_heat(flat, overrides):
    """Refuse what cooks PLA: a fan below PLA_FAN_MIN, or the chamber heater on."""
    if material(flat) != "PLA":
        return
    for k in (AUX_KEY, EXHAUST_KEY):
        if k in overrides and float(overrides[k]) < PLA_FAN_MIN:
            fail(f"{k}={overrides[k]}: PLA needs at least {PLA_FAN_MIN}% (with the aux and "
                 f"exhaust fans at 0 the drum shade's test bands turned to spaghetti)")
    if chamber_heat(flat) > 0:
        fail(f"PLA with the chamber heater at {chamber_heat(flat)} °C: a hot chamber softens "
             f"PLA in the heat break and clogs the nozzle. Set chamber_temperature=0")


def fans_off_layers(filaments):
    """How many first layers Orca keeps the fans off for."""
    return max(int(first(f.get("close_fan_the_first_x_layers", "0")) or 0) for f in filaments)


def decide_aux(flat, overrides, plates):
    """The aux-fan speed (%) this model wants, and the report text.

    None leaves it to the filament preset: not PLA, ABS or ASA."""
    if AUX_KEY in overrides:
        return round(float(overrides[AUX_KEY])), f"{overrides[AUX_KEY]}% (set on the ORCA line)"
    mat = material(flat)
    if mat == "ABS":
        return 0, "off (ABS/ASA: a draught from one side warps it)"
    if mat != "PLA":
        return None, "left to the filament preset (only PLA, ABS and ASA are decided here)"
    pla = [f for f in flat["filament"] if filament_type(f).startswith("PLA")]
    layers = [l for p in plates for l in p["layers"][fans_off_layers(pla):]]
    if not layers:
        return AUX_LOW, f"{AUX_LOW}% (PLA; too few layers to judge, so the low speed)"
    share = sum(1 for _, t in layers if t < AUX_SHORT_LAYER_S) / len(layers)
    z, t = min(layers, key=lambda l: l[1])
    speed = AUX_ON if share >= AUX_SHORT_SHARE else AUX_LOW
    return speed, (f"{speed}% (auto): {share:.0%} of layers under "
                   f"{AUX_SHORT_LAYER_S} s, shortest {t:.0f} s at z {z:g}")


def decide_exhaust(flat, overrides):
    """The exhaust-fan speed (%) this model wants, and the report text.

    None leaves it to the filament preset: not PLA, ABS or ASA."""
    if EXHAUST_KEY in overrides:
        return round(float(overrides[EXHAUST_KEY])), f"{overrides[EXHAUST_KEY]}% (set on the ORCA line)"
    mat = material(flat)
    if mat == "PLA":
        return EXHAUST_PLA, f"{EXHAUST_PLA}% (PLA)"
    if mat == "ABS":
        return 0, "off (ABS/ASA, as in Qidi's profiles)"
    return None, "left to the filament preset (only PLA, ABS and ASA are decided here)"


def fan_gcode(aux, exhaust):
    """The fan commands as Orca writes them (GCodeWriter::set_additional_fan
    and set_exhaust_fan), one per line; None leaves that fan alone."""
    lines = []
    for p, what, speed in ((2, "aux", aux), (3, "exhaust", exhaust)):
        if speed is not None:
            state = f"{speed}%" if speed else "off"
            lines.append(f"M106 P{p} S{int(255.0 * speed / 100.0)} ; {what} fan {state} for this model")
    return "\n".join(lines)


# ---------------------------------------------------------------- the 3MF
#
# The 3MF carries what this model needs to print well, and nothing about
# whose printer, filament or process it is printed with: no preset names,
# speeds or temperatures. Two things go in:
#
#  * Process overrides from the ORCA line (and --set), on each object
#    (Metadata/model_settings.config). Orca applies an object's settings on
#    top of whatever presets are selected, and keeps them even when a 3MF
#    is imported as geometry only.
#  * The aux- and exhaust-fan speeds, as a custom G-code marker on the
#    plate (Metadata/custom_gcode_per_layer.xml), because they are filament
#    settings and Orca ignores filament settings on an object. It sits one
#    layer after Orca switches the fans on, so Orca's own aux command can't
#    land after it, and holds to the end (Orca only re-sends the aux speed
#    after a filament change, and the exhaust speed only at the start).
#    Orca loads markers when the 3MF is opened as a project, not when it is
#    imported as geometry only. P2 is the aux fan on Qidi and Bambu
#    printers, P3 the fan Orca drives as the "exhaust fan".
#
# Filament and printer overrides can't be carried; the report says so.

MODEL_SETTINGS = "Metadata/model_settings.config"
PROJECT_SETTINGS = "Metadata/project_settings.config"
LAYER_GCODE = "Metadata/custom_gcode_per_layer.xml"
CUSTOM = 4        # CustomGCode::Type::Custom


def owner_kind(flat, key):
    """The preset a setting lives in (the order apply_overrides looks in)."""
    if key in flat["process"]:
        return "process"
    if any(key in f for f in flat["filament"]):
        return "filament"
    if key in flat["printer"]:
        return "printer"
    return "process"


def marker_xml(markers, single_filament):
    """custom_gcode_per_layer.xml for [(plate id, z, gcode)], as Orca writes it."""
    mode = "SingleExtruder" if single_filament else "MultiAsSingle"
    lines = ['<?xml version="1.0" encoding="utf-8"?>', "<custom_gcodes_per_layer>"]
    for plate in sorted({m[0] for m in markers}):
        lines += ["<plate>", f'<plate_info id="{plate}"/>']
        for _, z, gcode in (m for m in markers if m[0] == plate):
            g = quoteattr(gcode)
            lines.append(f'<layer top_z="{z:g}" type="{CUSTOM}" extruder="1" color="" '
                         f"extra={g} gcode={g}/>")
        lines += [f'<mode value="{mode}"/>', "</plate>"]
    lines.append("</custom_gcodes_per_layer>")
    return "\n".join(lines) + "\n"


def repack(src, dst, carry, markers, single_filament):
    """Orca's exported 3MF minus its presets, plus `carry` on every object and
    the layer `markers`. Raises ValueError if the objects can't be found."""
    with zipfile.ZipFile(src) as zin, zipfile.ZipFile(dst, "w", zipfile.ZIP_DEFLATED) as zout:
        names = zin.namelist()
        if MODEL_SETTINGS not in names:
            raise ValueError(f"Orca's export has no {MODEL_SETTINGS}")
        for name in names:
            if name in (PROJECT_SETTINGS, LAYER_GCODE):
                continue
            data = zin.read(name)
            if name == MODEL_SETTINGS and carry:
                add = "".join(f"\n    <metadata key={quoteattr(k)} value={quoteattr(str(v))}/>"
                              for k, v in carry.items())
                text, n = re.subn(r'(<object id="\d+"[^>]*>)', lambda m: m.group(1) + add,
                                  data.decode())
                if not n:
                    raise ValueError(f"no objects in {MODEL_SETTINGS}")
                data = text.encode()
            zout.writestr(name, data)
        if markers:
            zout.writestr(LAYER_GCODE, marker_xml(markers, single_filament))


# ---------------------------------------------------------------- running Orca

def keep_place(model, tmp, printer):
    """A copy of an Orca-written 3MF that names the bed it was laid out on.
    Without that, Orca takes it for a 200 mm bed and shifts every part by half
    the difference, which can push a wide plate over the edge."""
    with zipfile.ZipFile(model) as z:
        names = z.namelist()
    if MODEL_SETTINGS not in names or PROJECT_SETTINGS in names:
        return model
    placed = tmp / "placed.3mf"
    shutil.copyfile(model, placed)
    bed = {k: printer[k] for k in ("printable_area", "bed_exclude_area") if k in printer}
    with zipfile.ZipFile(placed, "a", zipfile.ZIP_DEFLATED) as z:
        z.writestr(PROJECT_SETTINGS, json.dumps(bed))
    return placed


def run_orca(orca, tmp, flat, words, model):
    """Run the CLI in `tmp` (it drops a log in its cwd). The CompletedProcess."""
    if words[:2] == NO_ARRANGE:
        model = keep_place(model, tmp, flat["printer"])
    cmd = [orca, "--datadir", str(tmp / "data"), *write_presets(tmp, flat), *words,
           str(pathlib.Path(model).resolve())]
    return subprocess.run(cmd, cwd=tmp, capture_output=True, text=True, timeout=TIMEOUT_S)


def slice_plates(orca, tmp, flat, arrange, model):
    """Slice into tmp/out: (run, result.json, [plate G-code paths in order])."""
    out = tmp / "out"
    out.mkdir()
    run = run_orca(orca, tmp, flat, [*arrange, "--slice", "0", "--outputdir", str(out)], model)
    result = {}
    rj = out / "result.json"
    if rj.is_file():
        try:
            result = json.loads(rj.read_text())
        except ValueError:
            pass
    gcodes = sorted(out.glob("plate_*.gcode"), key=plate_id)
    return run, result, gcodes


def plate_id(gcode):
    return int(re.sub(r"\D", "", pathlib.Path(gcode).stem) or 0)


# ---------------------------------------------------------------- main

def main():
    try:
        return run_check()
    finally:
        if REPORT:
            print("\n".join(REPORT), flush=True)


def run_check():
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0],
                                 formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("model", help="the 3MF (or STL) to slice")
    ap.add_argument("--scad", help="the .scad it came from, for its `// ORCA:` lines")
    ap.add_argument("--set", action="append", default=[], metavar="KEY=VALUE",
                    help="extra setting on top of the scad's (repeatable)")
    ap.add_argument("--orca", help="OrcaSlicer executable (default: $ORCA, then known paths)")
    args = ap.parse_args()

    model = pathlib.Path(args.model)
    if not model.is_file():
        fail(f"{model}: no such file")
    words = read_orca_lines(args.scad) if args.scad else []
    declared = bool(words)
    presets_named, overrides, notes, accept, may_arrange = parse_words(
        words + args.set, args.scad or "--set")
    names = {k: presets_named.get(k, DEFAULTS[k]) for k in KINDS}

    say(f"orca_check: {model}")
    if not declared:
        where = args.scad or "the model"
        say(f"  settings  defaults ({where} has no `// ORCA:` line)")
    say(f"  printer   {names['printer']}")
    say(f"  filament  {names['filament']}")
    say(f"  process   {names['process']}")
    say(f"  plate     {overrides.get('curr_bed_type', BED_TYPE)}")
    if overrides:
        say("  override  " + " ".join(f"{k}={v}" for k, v in overrides.items()))
    for n in notes:
        say(f"  note      {n}")

    orca = find_orca(args.orca)
    if orca is None:
        say("  slicer    SKIPPED: OrcaSlicer not found (set ORCA=/path/to/OrcaSlicer)")
        return 0

    arrange = arrange_words(orca) if may_arrange else NO_ARRANGE
    index = index_presets()
    flat = {}
    for key, kind in KINDS.items():
        if key == "filament":
            fl = [flatten(index, n, kind) for n in names[key].split(";")]
            missing = [n for n, f in zip(names[key].split(";"), fl) if f is None]
        else:
            fl = flatten(index, names[key], kind)
            missing = [names[key]] if fl is None else []
        if missing:
            fail(f"no {kind} preset named '{missing[0]}' in {ORCA_CONFIG} or {REPO_PRESETS}")
        flat[key] = fl
    make_compatible(flat)
    # The plate type goes in like an override, so it is checked in the
    # G-code the same way, but it isn't listed as one.
    plain = copy.deepcopy(flat)
    apply_overrides(plain, {"curr_bed_type": overrides.get("curr_bed_type", BED_TYPE)})
    checked = {"curr_bed_type": BED_TYPE, **overrides}
    apply_overrides(flat, checked)
    check_pla_heat(flat, overrides)
    if not may_arrange:
        centre_on_bed(model, flat["printer"])
        say("  layout    the model's own, centred on the bed (arrange=0)")

    with tempfile.TemporaryDirectory(prefix="orca_check_") as tmp:
        tmp = pathlib.Path(tmp)
        try:
            run, result, gcodes = slice_plates(orca, tmp, flat, arrange, model)
        except subprocess.TimeoutExpired:
            say(f"  slicer    FAILED: no result after {TIMEOUT_S // 60} min")
            return 1
        if result.get("return_code", run.returncode) != 0 or not gcodes:
            err = result.get("error_string") or "no G-code produced"
            say(f"  slicer    FAILED: {err}")
            big = too_big(model, flat["printer"])
            for n, x, y, z, (bx, by, bz) in big:
                say(f"            '{n}' is {x:.0f} x {y:.0f} x {z:.0f} mm: it doesn't fit "
                    f"the {bx:.0f} x {by:.0f} x {bz:.0f} mm print volume")
            if not big:
                for line in (run.stdout + run.stderr).strip().splitlines()[-8:]:
                    say(f"            | {line}")
            return 1

        plates = [gcode_summary(g) for g in gcodes]
        for p, g in zip(plates, gcodes):
            p["layers"] = layer_times(g, p["time"])
            p["id"] = plate_id(g)
        warnings = [w.strip() for pl in result.get("sliced_plates", [])
                    for w in str(pl.get("warning_message", "")).split("\n") if w.strip()]

    total_t = sum(p["time"] for p in plates)
    total_g = sum(p["grams"] for p in plates)
    total_m = sum(p["metres"] for p in plates)
    per_plate = ""
    if len(plates) > 1:
        per_plate = "  [" + ", ".join(f"plate {i + 1}: {fmt_time(p['time'])}, {p['grams']:.0f} g"
                                      for i, p in enumerate(plates)) + "]"
    say(f"  estimate  {fmt_time(total_t)}, {total_g:.1f} g ({total_m:.1f} m){per_plate}")
    if total_t <= 0 or total_g <= 0:
        say("  slicer    FAILED: no time or filament in the G-code. Either the plate "
            "came out empty, or this Orca build writes its statistics somewhere "
            "gcode_summary() doesn't look")
        return 1

    # Every override must show up in the G-code's config, or it didn't take.
    bad = []
    cfg = plates[0]["config"]
    for k, v in checked.items():
        if k not in cfg:
            bad.append(f"{k}: not an Orca setting")
        elif not same_value(v, cfg[k]):
            bad.append(f"{k}: asked for {v}, sliced with {cfg[k]}")
    if bad:
        for b in bad:
            say(f"  override  FAILED: {b}")
        return 1

    accepted = [w for w in warnings if any(a in w for a in accept)]
    rejected = [w for w in warnings if w not in accepted]
    for w in accepted:
        say(f"  slicer    accepted warning: {w}")
    for w in rejected:
        say(f"  slicer    WARNING: {w}")
    if rejected:
        hint = f" in {args.scad}" if args.scad else ""
        say(f"            Fix the model, or if this is fine for it, add "
            f"accept=\"...\" to the `// ORCA:` line{hint} with a comment saying why.")
        return 1
    if not accepted:
        say("  slicer    OK, no warnings")

    aux, why = decide_aux(flat, overrides, plates)
    say(f"  aux fan   {why}")
    exhaust, why = decide_exhaust(flat, overrides)
    say(f"  exhaust   {why}")
    heat = chamber_heat(flat)
    say(f"  chamber   heater {f'{heat} °C' if heat else 'off'}")
    if model.suffix.lower() != ".3mf":
        say("  3mf       nothing written: only a 3MF can carry settings")
        return 0
    return write_3mf(orca, model, flat, plain, arrange, overrides, (aux, exhaust), plates,
                     (total_t, total_g))


def write_3mf(orca, model, flat, plain, arrange, overrides, fans, plates, totals):
    """Replace the model's 3MF with one carrying its own settings (see "the
    3MF" above), proved by slicing it with the plain presets. 0, or 1."""
    carry = {k: v for k, v in overrides.items()
             if k not in (AUX_KEY, EXHAUST_KEY, "curr_bed_type") and owner_kind(flat, k) == "process"}
    left = [k for k in overrides if k not in (AUX_KEY, EXHAUST_KEY) and k not in carry]
    markers = []
    if fan_gcode(*fans):
        at = fans_off_layers(flat["filament"]) + 1
        markers = [(p["id"], p["layers"][at][0], fan_gcode(*fans))
                   for p in plates if len(p["layers"]) > at]

    with tempfile.TemporaryDirectory(prefix="orca_check_") as tmp:
        tmp = pathlib.Path(tmp)
        exported, final = tmp / "exported.3mf", tmp / "final.3mf"
        try:
            run = run_orca(orca, tmp, flat, [*arrange, "--export-3mf", str(exported)], model)
        except subprocess.TimeoutExpired:
            say(f"  3mf       FAILED: Orca wrote nothing in {TIMEOUT_S // 60} min")
            return 1
        if run.returncode != 0 or not exported.is_file():
            say("  3mf       FAILED: Orca didn't write it")
            for line in (run.stdout + run.stderr).strip().splitlines()[-4:]:
                say(f"            | {line}")
            return 1
        try:
            repack(exported, final, carry, markers, len(flat["filament"]) == 1)
        except ValueError as e:
            say(f"  3mf       FAILED: {e}")
            return 1

        if carry:
            say("  3mf       on each object: " + " ".join(f"{k}={v}" for k, v in carry.items()))
        for _, z, gcode in markers[:1]:
            say(f"  3mf       marker at z {z:g}: "
                + " + ".join(l.split(" ;")[0] for l in gcode.splitlines())
                + (f" (and on {len(markers) - 1} more plates)" if len(markers) > 1 else ""))
        if left:
            say("  3mf       can't carry (a filament or printer setting, or the plate): "
                + " ".join(f"{k}={overrides[k]}" for k in left))

        # Proof: the plain presets plus this 3MF must print what was checked.
        # It is arranged again, as the first slice was. Without that, Orca's
        # CLI tests each object's bounding box against the bed, corner
        # exclusion included, and calls a part nearly as wide as the bed
        # (the Ø250 drum shade on the Q2's 270 mm bed) "not fully inside the
        # print volume", though it had just sliced it in the same place.
        # But it is NOT turned again: the export already holds the arranged
        # orientation, and turning a part that isn't round (a 100° arc of the
        # drum, its test band) slices its infill differently, which once
        # cost 1.2 % of the grams and failed this proof falsely.
        if carry:
            sub = tmp / "travel"
            sub.mkdir()
            no_turn = [w for w in arrange if w != "--allow-rotations"]
            try:
                run, result, gcodes = slice_plates(orca, sub, plain, no_turn, final)
            except subprocess.TimeoutExpired:
                say("  3mf       FAILED: re-slicing it with the plain presets timed out")
                return 1
            got = [gcode_summary(g) for g in gcodes]
            t, g = sum(p["time"] for p in got), sum(p["grams"] for p in got)
            want_t, want_g = totals
            if (result.get("return_code", run.returncode) != 0 or not got
                    or abs(t - want_t) > max(0.01 * want_t, 30)
                    or abs(g - want_g) > max(0.01 * want_g, 0.2)):
                say(f"  3mf       FAILED: with the plain presets it slices to {fmt_time(t)}, "
                    f"{g:.1f} g, not {fmt_time(want_t)}, {want_g:.1f} g. One of "
                    f"{', '.join(carry)} isn't a per-object setting.")
                return 1
            say("  3mf       checked: the plain presets plus this 3MF slice the same")

        # Copy next to the model first: tmp may be another filesystem, and the
        # swap must be one rename so a half-written 3MF never shows.
        staged = model.with_name(model.name + ".part")
        shutil.copyfile(final, staged)
        os.replace(staged, model)
    say("  3mf       written with no presets in it: it opens with whatever you have selected")
    return 0


if __name__ == "__main__":
    sys.exit(main())
