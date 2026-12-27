"""Ship value by Godot's ship_value.gd rule, over ship.xml plus a loadout patch. Amounts in cents."""
import sys, os, glob, xml.etree.ElementTree as ET
GV, SD = sys.argv[1], sys.argv[2]   # Godot content dir, Ship Designs docs/godot-ships dir
HULL, ROOM, DOOR, MOUNT, SELF = 242, 48, 48, 605, 847
BARS = [363, 484, 605, 726, 847]; AZC = [1815, 2421, 3025, 3631, 4235]
def c(x): return int(round(float(x) * 100))
SYS = {}
for f in glob.glob(f"{GV}/systems/*/system.xml"):
    s = ET.parse(f).getroot()
    SYS[s.get("id")] = (s.get("behaviour"), c(s.get("buy") or 0), [c(u) for u in (s.get("upgrades") or "").split(",") if u])
WPN = {}
for f in glob.glob(f"{GV}/weapons/**/*.xml", recursive=True):
    for w in ET.parse(f).getroot().iter("weapon"):
        if w.get("price"): WPN[w.get("id")] = c(w.get("price"))
def key(n):
    t = n.tag
    if t in ("room", "door", "mount"): return f"{t}:{n.get('id')}"
    if t == "system": return f"system:{n.get('id')}:{n.get('label') or ''}"
    if t in ("reactor", "art", "weapons", "suits", "crew", "description", "ai"): return t
    return ""
def ship_path(sid):
    p = f"{SD}/{sid}/ship.xml"
    return p if os.path.exists(p) else f"{GV}/ships/{sid}/ship.xml"
def loadout_path(sid, lid):
    for base in (SD, f"{GV}/ships"):
        p = f"{base}/{sid}/loadout.{sid}.{lid}.xml"
        if os.path.exists(p): return p
def merged(design):
    sid, _, lid = design.partition(".")
    base = ET.parse(ship_path(sid)).getroot()
    if not lid: return base, list(base)
    patch = ET.parse(loadout_path(sid, lid)).getroot()
    if (patch.get("inherit") or "patch").lower() == "replace": return patch, list(patch)
    attrs = dict(base.attrib); attrs.update({k: v for k, v in patch.attrib.items() if k not in ("inherit", "ship", "id")})
    order, ent = [], {}
    for ch in base:
        k = key(ch)
        if k: order.append(k); ent[k] = ch
    for ch in patch:
        k = key(ch)
        if not k: continue
        if (ch.get("removed") or "").lower() in ("yes", "true"): ent.pop(k, None); continue
        if k not in ent: order.append(k)
        ent[k] = ch
    root = ET.Element("ship", attrs)
    return root, [ent[k] for k in order if k in ent]
def cells(r):
    (x1, y1), (x2, y2) = [tuple(int(float(v)) for v in r.get(a).split(",")) for a in ("from", "to")]
    return {(x, y) for x in range(min(x1, x2), max(x1, x2) + 1) for y in range(min(y1, y2), max(y1, y2) + 1)}
def lvl1(sid):
    b, buy, _ = SYS.get(sid, (None, 0, []))
    return AZC[0] if b == "power_core" else buy
def value(design, detail=False):
    root, kids = merged(design)
    rooms = [cells(r) for r in kids if r.tag == "room"]
    systems = [s for s in kids if s.tag == "system"]
    doors = [d for d in kids if d.tag == "door"]
    mounts = [m for m in kids if m.tag == "mount"]
    weapons = [w for blk in kids if blk.tag == "weapons" for w in blk.iter("weapon")] + [w for w in kids if w.tag == "weapon"]
    hull = int(root.get("hull", 10))
    st = hull * HULL + len(doors) * DOOR
    for cs in rooms:
        dear = -1
        for s in systems:
            t = tuple(int(float(v)) for v in s.get("tile").split(","))
            if t in cs: dear = max(dear, lvl1(s.get("id")))
        st += ROOM if dear < 0 else round(dear * 0.1)
    st += (len(mounts) if mounts else len(weapons)) * MOUNT
    rx = next((r for r in kids if r.tag == "reactor"), None)
    rt, rl = (rx.get("type"), int(rx.get("level", 0))) if rx is not None else ("none", 0)
    if rt == "pool": re = sum(BARS[min(b // 5, 4)] for b in range(rl))
    elif rt == "core": re = sum(AZC[min(l, 4)] for l in range(rl))
    else: re = sum(int(s.get("own_power") or 0) * SELF for s in systems)
    sy = 0
    for s in systems:
        b, buy, ups = SYS.get(s.get("id"), (None, 0, []))
        if b == "power_core" or b is None:
            if b is None: print(f"  ! unknown system {s.get('id')} in {design}")
            continue
        sy += buy + sum(max(0, ups[l - 1]) if l - 1 < len(ups) else 0 for l in range(1, int(s.get("level", 1))))
    wp = 0
    for w in weapons:
        if w.get("id") not in WPN: print(f"  ! unknown weapon {w.get('id')} in {design}")
        wp += WPN.get(w.get("id"), 0)
    tot = st + re + sy + wp
    return (tot, hull, st, re, sy, wp) if detail else tot
if __name__ == "__main__":
    for d in sys.argv[3:]:
        t, h, st, re, sy, wp = value(d, True)
        print(f"{d:42s} {t/100:8.2f}  hull {h:3d}  struct {st/100:7.2f} reactor {re/100:6.2f} systems {sy/100:7.2f} weapons {wp/100:6.2f}")
