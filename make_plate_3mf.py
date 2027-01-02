#!/usr/bin/env python3
"""
Put the objects of several 3MFs on one plate, well apart, each still its own
object.

Use it for a set made from more than one .scad, such as two hinges and a latch.
Every argument after the output is one COLUMN of the plate: 3MFs separated by
commas, a file named twice going on twice. The objects of a column are stacked
along Y and centred on each other, and the columns stand side by side along X,
with --gap mm between neighbours everywhere.

    ./make_plate_3mf.py door.3mf --gap 20 hinge.3mf,hinge.3mf latch.3mf

Inputs are plain exports from make_separate_3mf.py, before the slicer check.
Check the result with `orca_check.py <out> --scad <scad> --set arrange=0`, or
Orca packs the plate tightly again. The check takes its settings from one
.scad, so the models must share the same `// ORCA:` lines.
"""

import argparse
import re
import sys
import uuid
import zipfile

MODEL_PATH = "3D/3dmodel.model"


def objects(path):
    """(name, mesh xml, bounding box) of each object in a plain 3MF."""
    xml = zipfile.ZipFile(path).read(MODEL_PATH).decode()
    if "transform=" in xml or "<component" in xml:
        sys.exit(f"{path}: has moved or nested objects; give the plain export, without the slicer check")
    found = []
    for head, mesh in re.findall(r"<object ([^>]*)>(.*?)</object>", xml, re.S):
        points = [tuple(map(float, p)) for p in re.findall(r'<vertex x="([^"]+)" y="([^"]+)" z="([^"]+)"', mesh)]
        box = [(min(axis), max(axis)) for axis in zip(*points)]
        mesh = re.sub(r' (?:pid|pindex|p1|p2|p3)="\d+"', "", mesh)     # the colours stay behind
        found.append((re.search(r'name="([^"]*)"', head)[1], mesh, box))
    if not found:
        sys.exit(f"{path}: no objects in it")
    return found


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("output", help="output .3mf")
    ap.add_argument("columns", nargs="+", metavar="COLUMN", help="3MFs for one column, separated by commas")
    ap.add_argument("--gap", type=float, default=20, help="mm between objects (default 20)")
    ap.add_argument("--bed", type=float, default=270, help="bed size in mm (default 270)")
    args = ap.parse_args()

    columns = [[o for path in column.split(",") for o in objects(path)] for column in args.columns]
    wide = [max(x1 - x0 for _, _, ((x0, x1), _, _) in column) for column in columns]
    deep = [sum(y1 - y0 for _, _, (_, (y0, y1), _) in column) + args.gap * (len(column) - 1) for column in columns]
    total = sum(wide) + args.gap * (len(columns) - 1)
    if max(total, *deep) > args.bed:
        sys.exit(f"the plate is {total:.0f} x {max(deep):.0f} mm, too big for the bed: use a smaller --gap")

    parts, items, names = [], [], {}
    left = -total / 2
    for column, w, d in zip(columns, wide, deep):
        top = d / 2
        for name, mesh, ((x0, x1), (y0, y1), (z0, _)) in column:
            names[name] = names.get(name, 0) + 1
            label = name if names[name] == 1 else f"{name} ({names[name]})"
            move = f"{left + w / 2 - (x0 + x1) / 2:.3f} {top - y1:.3f} {-z0:.3f}"
            n = len(parts) + 1
            parts.append(f'<object id="{n}" name="{label}" type="model" p:UUID="{uuid.uuid4()}">{mesh}</object>')
            items.append(f'<item objectid="{n}" p:UUID="{uuid.uuid4()}" transform="1 0 0 0 1 0 0 0 1 {move}"/>')
            top -= y1 - y0 + args.gap
        left += w + args.gap

    with zipfile.ZipFile(args.columns[0].split(",")[0]) as first, \
            zipfile.ZipFile(args.output, "w", zipfile.ZIP_DEFLATED) as out:
        xml = first.read(MODEL_PATH).decode()
        xml = (xml[:xml.index("<resources>")] + "<resources>\n" + "\n".join(parts)
               + "\n</resources>\n<build>\n" + "\n".join(items) + "\n</build>\n</model>\n")
        for entry in first.namelist():
            out.writestr(entry, xml if entry == MODEL_PATH else first.read(entry))
    print(f"{args.output}: {len(parts)} objects, {total:.0f} x {max(deep):.0f} mm, {args.gap:g} mm apart")


if __name__ == "__main__":
    main()
