import sys, xml.etree.ElementTree as ET
sys.argv, files = sys.argv[:3], sys.argv[3:]
import importlib.util
spec = importlib.util.spec_from_file_location("value", __file__.rsplit("/",1)[0] + "/value.py"); 
BUDGET = {1: 308, 2: 344, 3: 756, 4: 808, 5: 1284, 6: 1347, 7: 1864, 8: 1928}
v = importlib.util.module_from_spec(spec); spec.loader.exec_module(v)
cache = {}
def val(d):
    if d not in cache: cache[d] = v.value(d) / 100
    return cache[d]
for f in files:
    for sq in ET.parse(f).getroot().iter("squad"):
        print(f"== {sq.get('id')}  ({sq.get('where_states')})")
        for t in sq.iter("tier"):
            lo = hi = 0; names = []
            for s in t.iter("ship"):
                n = s.get("count", "1"); a, _, b = n.partition("-"); a, b = int(a), int(b or a)
                x = val(s.get("design")); lo += a * x; hi += b * x; names.append(f"{s.get('design')}×{n} ({x:.0f})")
            bs = [int(p) for p in t.get("bands").split("-")]; b1, b2 = bs[0], bs[-1]
            bud = f"{BUDGET[b1]}" if b1 == b2 else f"{BUDGET[b1]}–{BUDGET[b2]}"
            rng = f"{lo:.0f}" if lo == hi else f"{lo:.0f}–{hi:.0f}"
            print(f"   bands {t.get('bands'):4s} value {rng:>10s}  budget {bud:>10s}  | {', '.join(names)}")
