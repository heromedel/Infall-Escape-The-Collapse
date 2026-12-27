"""Counts how many Infall events can give Mawjig, a crew member or a weapon (F36's method: message and store events
not counted). Args: a label, then event XML files."""
import sys, glob, re, xml.etree.ElementTree as ET
def parse(f):
    t = open(f, encoding="utf-8", errors="replace").read()
    t = re.sub(r'<\?xml[^>]*\?>', '', t)
    t = re.sub(r'<!--.*?-->', '', t, flags=re.S)
    return ET.fromstring("<root>" + t + "</root>")
def infall(files):
    flags = dict(n=0, mawjig=0, crew=0, weapon=0, cost=0)
    for f in files:
        for e in parse(f).iter("event"):
            if e.get("kind") == "message": continue
            if e.find(".//store") is not None: continue
            flags["n"] += 1
            s = any(m.get("size") for m in e.iter("mawjig"))
            co = any((m.get("amount") or "0").startswith("-") for m in e.iter("mawjig"))
            c = any(not (x.get("amount") or x.get("count") or "1").startswith("-") for x in e.iter("crew") if x.get("race") or x.get("amount") or x.get("count") or True)
            w = any(True for _ in e.iter("weapon"))
            for k, v in (("mawjig", s), ("crew", c), ("weapon", w), ("cost", co)): flags[k] += v
    return flags
def show(name, f):
    n = f["n"]; print(name, "events", n, " ".join(f"{k} {v} ({100*v/n:.0f}%)" for k, v in f.items() if k != "n"))
show(sys.argv[1], infall(sys.argv[2:]))
