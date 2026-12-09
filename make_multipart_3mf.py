#!/usr/bin/env python3
"""
Rewrite an OpenSCAD lazy-union 3MF so its top-level objects become
COMPONENTS of one object instead of separate build items.

Why this exists
---------------
`openscad --enable=lazy-union -o out.3mf ...` writes one <item> per
top-level object. A slicer reads that as several independent objects
sitting on the plate — you can move them apart, but they are not parts
of one thing, and OrcaSlicer will not offer per-part filament.

Core 3MF has a second mechanism: an <object> whose body is a
<components> list referencing other objects. PrusaSlicer-family
slicers (OrcaSlicer included) map each component to a separate
volume/part of a single object — which is exactly what you need to
assign the text its own filament.

This script does that rewrite. It touches only the build/object
structure; every vertex is passed through untouched, so the parts stay
in perfect registration.

Usage:
    openscad --enable=lazy-union -o /tmp/raw.3mf -D 'part="printplate"' ginos.scad
    python3 make_multipart_3mf.py /tmp/raw.3mf ginos_plate.3mf --group=1,2

For ginos.scad's "printplate" the build items are, in order:
    1 pedestal, 2 text plug, 3 hand
so --group=1,2 fuses the pedestal and plug into one two-part object
and leaves the hand as its own object on the plate, free to carry its
own ironing, speed and support settings.

The intermediate file is disposable — only the output is worth keeping.
"""

import re
import sys
import zipfile

NS = "http://schemas.microsoft.com/3dmanufacturing/core/2015/02"
MODEL_PATH = "3D/3dmodel.model"


def rewrite(xml: str, group: list) -> str:
    ids = re.findall(r'<item\s+objectid="(\d+)"', xml)
    if len(ids) < 2:
        raise SystemExit(
            f"expected 2+ build items, found {len(ids)}. Did you forget "
            f"--enable=lazy-union? Without it OpenSCAD unions the top-level "
            f"objects into a single mesh and there is nothing to split."
        )

    if not group:
        group = list(range(1, len(ids) + 1))
    bad = [g for g in group if not 1 <= g <= len(ids)]
    if bad:
        raise SystemExit(f"--group index out of range: {bad} (file has {len(ids)} items)")
    if len(set(group)) < 2:
        raise SystemExit("--group needs at least two distinct indices")

    grouped = [ids[g - 1] for g in group]
    loose = [i for n, i in enumerate(ids, 1) if n not in group]

    used = [int(n) for n in re.findall(r'<object\s+id="(\d+)"', xml)]
    new_id = max(used) + 1

    components = "".join(f'<component objectid="{i}"/>' for i in grouped)
    wrapper = (
        f'<object id="{new_id}" type="model">'
        f"<components>{components}</components>"
        f"</object>"
    )

    # The wrapper must be declared before it is referenced in <build>.
    xml = xml.replace("</resources>", wrapper + "</resources>", 1)

    # One build item for the wrapper, plus one for every object left
    # out of it. A grouped component must NOT also be a build item, or
    # the slicer places its mesh twice.
    items = f'<item objectid="{new_id}"/>' + "".join(
        f'<item objectid="{i}"/>' for i in loose
    )
    build = re.search(r"<build[^>]*>.*?</build>", xml, re.S)
    xml = xml[: build.start()] + f"<build>{items}</build>" + xml[build.end():]
    return xml


def main() -> None:
    args = [a for a in sys.argv[1:] if not a.startswith("--")]
    flags = [a for a in sys.argv[1:] if a.startswith("--")]

    group = []
    for f in flags:
        if f.startswith("--group="):
            group = [int(n) for n in f.split("=", 1)[1].split(",")]
        else:
            raise SystemExit(f"unknown flag {f}")

    if len(args) != 2:
        raise SystemExit(
            f"usage: {sys.argv[0]} <in.3mf> <out.3mf> [--group=1,2]\n"
            f"  --group  1-based build-item indices to fuse into ONE object.\n"
            f"           Everything else stays a separate object.\n"
            f"           Omit to fuse all of them."
        )
    src, dst = args

    with zipfile.ZipFile(src) as z:
        names = z.namelist()
        if MODEL_PATH not in names:
            raise SystemExit(f"{src} has no {MODEL_PATH}")
        blobs = {n: z.read(n) for n in names}

    blobs[MODEL_PATH] = rewrite(blobs[MODEL_PATH].decode("utf-8"), group).encode("utf-8")

    with zipfile.ZipFile(dst, "w", zipfile.ZIP_DEFLATED) as z:
        for name, data in blobs.items():
            z.writestr(name, data)

    out = blobs[MODEL_PATH].decode("utf-8")
    parts = len(re.findall(r"<component ", out))
    objs = len(re.findall(r"<item ", out))
    print(f"{dst}: {objs} object(s) on the plate; the first has {parts} parts")


if __name__ == "__main__":
    main()
