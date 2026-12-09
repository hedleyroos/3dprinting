#!/usr/bin/env python3
"""
Export an OpenSCAD model to a 3MF whose top-level objects stay SEPARATE
objects on the plate, each with a readable name.

Why this exists
---------------
By default `openscad -o out.3mf model.scad` unions every top-level node
into a single mesh: the slicer sees one object and you cannot arrange,
rotate or configure the pieces independently.

`--enable=lazy-union` fixes that — it writes one <item> per top-level
object — but it names them "OpenSCAD Model 1", "OpenSCAD Model 2", ...
which tells you nothing once four of them are sitting on the plate.
This script runs the export and rewrites those names.

It is the OPPOSITE of make_multipart_3mf.py, which fuses build items
into components of ONE object so a slicer will give them per-part
filament. Use that one for a single thing printed in two colours; use
this one for several pieces of a set printed side by side.

Only the object names and the zip container are touched — every vertex
is passed through untouched, so nothing shifts.

Usage
-----
    # straight from a .scad, naming both halves
    ./make_separate_3mf.py drawer_divider.scad drawer_divider.3mf \\
        -D part=exploded --names "divider left,divider right"

    # -D takes OpenSCAD syntax. A bare word like part=exploded would be
    # read as a VARIABLE by OpenSCAD, not the string "exploded", so a
    # part selector would silently miss every branch and fall through to
    # the last else. This script quotes bare words for you and says so;
    # numbers, true/false/undef and anything already quoted pass through.
    ./make_separate_3mf.py thing.scad thing.3mf -D count=4 -D mode=wide

    # rename the objects in a 3MF you already exported
    ./make_separate_3mf.py raw.3mf named.3mf --names "base,lid"

Names run in build-item order, which is the order the top-level nodes
appear in the .scad render section. Give fewer names than there are
objects and the rest fall back to "<stem> 1", "<stem> 2", ...
"""

import argparse
import pathlib
import re
import shutil
import subprocess
import sys
import zipfile

MODEL_PATH = "3D/3dmodel.model"

# A -D value OpenSCAD reads as-is: a number, a literal, or something
# already quoted, bracketed or otherwise punctuated. Anything else is a
# bare identifier, which OpenSCAD resolves as a variable name.
LITERAL = re.compile(r"""^(?: -?\d+(?:\.\d+)?(?:[eE][-+]?\d+)?   # number
                            | true | false | undef
                            | ".*" | \[.*\] )$""", re.X | re.S)


def openscad_value(assignment):
    """Quote a bare identifier so OpenSCAD sees a string, not a variable."""
    if "=" not in assignment:
        raise SystemExit(f"-D {assignment}: expected VAR=VALUE")
    var, value = assignment.split("=", 1)
    if value and not LITERAL.match(value.strip()):
        quoted = f'{var}="{value}"'
        print(f"note: -D {assignment} would be read as a variable; "
              f"exporting with -D {quoted}", file=sys.stderr)
        return quoted
    return assignment


def run_openscad(scad, out, defines, openscad):
    """Export scad to a 3MF, keeping top-level objects separate."""
    cmd = [openscad, "--enable=lazy-union", "-o", str(out)]
    for d in defines:
        cmd += ["-D", openscad_value(d)]
    cmd.append(str(scad))

    proc = subprocess.run(cmd, capture_output=True, text=True)
    # OpenSCAD reports ECHO/WARNING on stderr even on success, so trust
    # the exit status and pass its commentary through for the record.
    if proc.stderr.strip():
        print(proc.stderr.rstrip(), file=sys.stderr)
    if proc.returncode != 0:
        raise SystemExit(f"openscad failed ({proc.returncode})")


def object_order(xml):
    """Object ids in the order the build places them."""
    return re.findall(r'<item\s+objectid="(\d+)"', xml)


def rename(xml, ids, names):
    """Set the name attribute of each listed object, in build order."""
    for obj_id, name in zip(ids, names):
        pattern = re.compile(rf'(<object\s+id="{obj_id}"[^>]*?)\sname="[^"]*"')
        xml, n = pattern.subn(rf'\1 name="{name}"', xml, count=1)
        if not n:
            # Object carries no name attribute yet — add one.
            pattern = re.compile(rf'(<object\s+id="{obj_id}")')
            xml = pattern.sub(rf'\1 name="{name}"', xml, count=1)
    return xml


def main():
    ap = argparse.ArgumentParser(
        description="Export a .scad (or rewrite a .3mf) so its top-level "
                    "objects stay separate, named objects on the plate.")
    ap.add_argument("source", help="input .scad to export, or .3mf to rename")
    ap.add_argument("output", help="output .3mf")
    ap.add_argument("-D", dest="defines", action="append", default=[],
                    metavar="VAR=VALUE",
                    help="passed through to openscad -D (repeatable)")
    ap.add_argument("--names", default="",
                    help="comma-separated object names, in build-item order")
    ap.add_argument("--openscad", default="openscad",
                    help="path to the openscad binary (default: openscad)")
    args = ap.parse_args()

    src = pathlib.Path(args.source)
    out = pathlib.Path(args.output)
    if not src.exists():
        raise SystemExit(f"{src}: no such file")

    if src.suffix.lower() == ".3mf":
        if args.defines:
            raise SystemExit("-D only applies when the source is a .scad")
        shutil.copyfile(src, out)
    else:
        run_openscad(src, out, args.defines, args.openscad)

    with zipfile.ZipFile(out) as z:
        names_in_zip = z.namelist()
        if MODEL_PATH not in names_in_zip:
            raise SystemExit(f"{out} has no {MODEL_PATH}")
        # Every entry is carried over; a 3MF missing [Content_Types].xml
        # or _rels/.rels will not open.
        blobs = {n: z.read(n) for n in names_in_zip}

    xml = blobs[MODEL_PATH].decode("utf-8")
    ids = object_order(xml)
    if not ids:
        raise SystemExit(f"{out} has no build items")
    if len(ids) == 1:
        print("note: only one object on the plate. If you expected several, "
              "check that the .scad's render section leaves them as separate "
              "top-level nodes rather than unioning them.", file=sys.stderr)

    wanted = [n.strip() for n in args.names.split(",") if n.strip()]
    if len(wanted) > len(ids):
        raise SystemExit(f"--names gives {len(wanted)} names but the file has "
                         f"{len(ids)} object(s)")
    stem = out.stem
    full = wanted + [f"{stem} {k}" for k in range(len(wanted) + 1, len(ids) + 1)]

    blobs[MODEL_PATH] = rename(xml, ids, full).encode("utf-8")

    with zipfile.ZipFile(out, "w", zipfile.ZIP_DEFLATED) as z:
        for name, data in blobs.items():
            z.writestr(name, data)

    listing = ", ".join(f"{n!r}" for n in full)
    print(f"{out}: {len(ids)} separate object(s) on the plate — {listing}")


if __name__ == "__main__":
    main()
