import sys, statistics, xml.etree.ElementTree as ET, importlib.util
GV, SD, ref = sys.argv[1:4]; NEW = sys.argv[4:]
sys.argv = sys.argv[:3]
spec = importlib.util.spec_from_file_location("value", __file__.rsplit("/",1)[0] + "/value.py")
v = importlib.util.module_from_spec(spec); spec.loader.exec_module(v)
cache = {}
def val(d):
    if d not in cache: cache[d] = v.value(d) / 100
    return cache[d]
def tiers(f):
    for sq in ET.parse(f).getroot().iter("squad"):
        if not sq.get("where_states"): continue
        for t in sq.iter("tier"):
            lo = hi = 0; names = []
            for s in t.iter("ship"):
                a, _, b = s.get("count", "1").partition("-"); a, b = int(a), int(b or a)
                x = val(s.get("design")); lo += a * x; hi += b * x; names.append(f"{s.get('design')}×{s.get('count','1')}")
            bs = [int(p) for p in t.get("bands").split("-")]
            yield sq.get("id"), range(bs[0], bs[-1] + 1), (lo + hi) / 2, lo, hi, names
scale = {b: [] for b in range(1, 9)}
for _, bands, mid, *_ in tiers(ref):
    for b in bands: scale[b].append(mid)
med = {b: statistics.median(x) for b, x in scale.items() if x}
print("game scale (median of existing tiers):", {b: round(m) for b, m in med.items()})
for sid, bands, mid, lo, hi, names in (t for f in NEW for t in tiers(f)):
    m = statistics.mean(med[b] for b in bands)
    r = mid / m
    flag = "  <-- HIGH" if r > 1.35 else "  <-- LOW" if r < 0.7 else ""
    print(f"{sid:22s} b{bands[0]}-{bands[-1]}  {lo:5.0f}-{hi:5.0f}  vs {m:5.0f}  x{r:.2f}{flag}  {', '.join(names)}")
