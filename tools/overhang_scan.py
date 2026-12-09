# scan.py file.stl [e_min]  -- STL is in PRINT orientation (z up, bed at z=0).
# Reports volume and the down-facing facet area by slope from horizontal.
import sys, struct, numpy as np
p = sys.argv[1]; e_min = float(sys.argv[2]) if len(sys.argv) > 2 else 45
b = open(p, 'rb').read()
if b[:5] == b'solid' and b'facet' in b[:400]:
    v = np.array([list(map(float, l.split()[1:4])) for l in b.decode().splitlines() if l.strip().startswith('vertex')]).reshape(-1, 3, 3)
else:
    n = struct.unpack('<I', b[80:84])[0]
    a = np.frombuffer(b[84:84 + n * 50], dtype=np.dtype([('n', '<3f4'), ('v', '<9f4'), ('a', '<u2')]))
    v = a['v'].reshape(-1, 3, 3).astype(float)
vol = np.einsum('ij,ij->i', v[:, 0], np.cross(v[:, 1], v[:, 2])).sum() / 6
nrm = np.cross(v[:, 1] - v[:, 0], v[:, 2] - v[:, 0]); area = np.linalg.norm(nrm, axis=1) / 2
ok = area > 1e-9; nz = np.where(ok, nrm[:, 2] / np.maximum(2 * area, 1e-12), 0)
zmin = v[:, :, 2].min(axis=1); zc = v[:, :, 2].mean(axis=1)
down = ok & (nz < -1e-6) & (zmin > 0.05)
slope = np.degrees(np.arccos(np.clip(-nz, 0, 1)))        # 0 = flat ceiling, 90 = vertical
print(f"{p.split('/')[-1]}: {vol/1000:.0f} cm3 solid, {len(v)} facets, z {v[:,:,2].min():.1f}..{v[:,:,2].max():.1f}")
tot = area[down].sum()
for lo, hi in [(0, 20), (20, 30), (30, 35), (35, 40), (40, 45), (45, 90.01)]:
    m = down & (slope >= lo) & (slope < hi)
    print(f"  down-facing {lo:>2}-{hi:<5.0f} deg: {area[m].sum():9.0f} mm2 ({100*area[m].sum()/max(tot,1):5.1f} %)" + (f"   biggest facet {area[m].max():.1f} mm2 at z {zc[m][area[m].argmax()]:.0f}" if m.any() else ""))
bad = down & (slope < e_min)
print(f"  shallowest down-facing slope: {slope[down].min():.1f} deg; area below {e_min:.0f} deg: {area[bad].sum():.0f} mm2")
