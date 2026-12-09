# floating_scan.py file.stl [grid_mm] [H]
#
# Binary STL in PRINT orientation (z up, bed at z = 0). Finds the places where
# solid starts in mid-air, which Orca reports as "floating regions" without
# saying where.
#
# How: a vertical line is dropped through every cell of an x-y grid, and the
# heights where it crosses the mesh give the solid spans in that column. A
# span that starts above the bed is fine if a neighbouring column has solid
# just below its start (an overhang, but a supported one). If none has, the
# span's start is the bottom of a lump hanging in air.
#
# Prints each place: print height, and on a drum its angle, radius and the
# height in use (H - z).
import sys, struct, numpy as np

p = sys.argv[1]
g = float(sys.argv[2]) if len(sys.argv) > 2 else 0.4       # grid pitch
H = float(sys.argv[3]) if len(sys.argv) > 3 else 250.0
LAYER = 0.2          # "just below" = within this of the span's start
REACH = 2            # neighbours up to this many cells away count as support

b = open(p, 'rb').read(); n = struct.unpack('<I', b[80:84])[0]
a = np.frombuffer(b[84:84 + n * 50], dtype=np.dtype([('n', '<3f4'), ('v', '<9f4'), ('a', '<u2')]))
T = a['v'].reshape(-1, 3, 3).astype(np.float64)
lo = T[:, :, :2].min(axis=(0, 1)) - g; hi = T[:, :, :2].max(axis=(0, 1)) + g
nx, ny = (np.ceil((hi - lo) / g)).astype(int)

# crossings: for every triangle, the grid cells its x-y shadow covers
cols = []; zs = []
ax, ay = T[:, 0, 0], T[:, 0, 1]
e1 = T[:, 1] - T[:, 0]; e2 = T[:, 2] - T[:, 0]
det = e1[:, 0] * e2[:, 1] - e1[:, 1] * e2[:, 0]
ok = np.abs(det) > 1e-12                                   # vertical faces cross no column
i0 = np.floor((T[:, :, 0].min(axis=1) - lo[0]) / g).astype(int); i1 = np.floor((T[:, :, 0].max(axis=1) - lo[0]) / g).astype(int)
j0 = np.floor((T[:, :, 1].min(axis=1) - lo[1]) / g).astype(int); j1 = np.floor((T[:, :, 1].max(axis=1) - lo[1]) / g).astype(int)
for t in np.nonzero(ok)[0]:
    xs = lo[0] + (np.arange(i0[t], i1[t] + 1) + 0.5) * g
    ys = lo[1] + (np.arange(j0[t], j1[t] + 1) + 0.5) * g
    X, Y = np.meshgrid(xs, ys, indexing='ij')
    dx = X - ax[t]; dy = Y - ay[t]
    u = (dx * e2[t, 1] - dy * e2[t, 0]) / det[t]
    v = (dy * e1[t, 0] - dx * e1[t, 1]) / det[t]
    m = (u >= 0) & (v >= 0) & (u + v <= 1)                 # half-open enough: centres rarely sit on an edge
    if not m.any(): continue
    I, J = np.nonzero(m)
    cols.append((I + i0[t]) * ny + (J + j0[t]))
    zs.append(T[t, 0, 2] + u[m] * e1[t, 2] + v[m] * e2[t, 2])
cols = np.concatenate(cols); zs = np.concatenate(zs)
order = np.lexsort((zs, cols)); cols = cols[order]; zs = zs[order]
# spans: consecutive pairs of crossings in a column
start = np.r_[0, np.nonzero(np.diff(cols))[0] + 1]; count = np.diff(np.r_[start, len(cols)])
good = count % 2 == 0                                      # an odd count is a grazing hit: skip the column
spans = {}                                                 # column -> array of [z0, z1]
for s, c in zip(start[good], count[good]):
    spans[cols[s]] = zs[s:s + c].reshape(-1, 2)

found = []
for col, sp in spans.items():
    i, j = divmod(col, ny)
    for z0, z1 in sp:
        if z0 < 0.3 or z1 - z0 < 0.05: continue
        held = False
        for di in range(-REACH, REACH + 1):
            for dj in range(-REACH, REACH + 1):
                q = spans.get((i + di) * ny + (j + dj))
                if q is None: continue
                # a neighbour holds it if it has solid within LAYER below z0
                if ((q[:, 0] < z0 - 1e-6) & (q[:, 1] > z0 - LAYER)).any(): held = True; break
            if held: break
        if not held: found.append((z0, lo[0] + (i + 0.5) * g, lo[1] + (j + 0.5) * g, z1 - z0))
found.sort()
# merge hits that are the same lump
keep = []
for f in found:
    if not any(abs(f[0] - k[0]) < 3 and np.hypot(f[1] - k[1], f[2] - k[2]) < 4 for k in keep): keep.append(f)
print(f"{p.split('/')[-1]}: {len(spans)} columns at {g} mm; {len(keep)} place(s) where solid starts in mid-air")
for z0, x, y, t in keep[:80]:
    print(f"  print z {z0:7.2f} (in use {H - z0:7.2f})  angle {np.degrees(np.arctan2(y, x)) % 360:6.1f}  radius {np.hypot(x, y):6.2f}  {t:5.2f} mm of solid above it")
