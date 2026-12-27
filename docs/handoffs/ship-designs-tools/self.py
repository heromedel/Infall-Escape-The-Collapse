import subprocess,re,glob,xml.etree.ElementTree as ET
B="origin/Cloud-C-Godot-Version"
def sh(c): return subprocess.run(c,shell=True,capture_output=True,text=True).stdout
W={}
for w in sh(f"git ls-tree --name-only {B} infall-godot/content/weapons/").split():
    w=w.split("/")[-1]; t=sh(f"git show {B}:infall-godot/content/weapons/{w}/weapon.xml")
    try: W[w]=ET.fromstring(t).attrib
    except Exception: pass
for p in glob.glob("docs/godot-weapons/*/weapon.xml"):
    try: W.setdefault(p.split("/")[2],ET.parse(p).getroot().attrib)
    except Exception: pass
def rng(s):
    a,_,b=s.partition("-"); return int(a),int(b or a)
NONVAN=["conduit","infection","spores","chain","heal","lockdown","repair","pierce"]
def nonvan(a):
    f=[k for k in NONVAN if a.get(k) not in (None,"0","no","false")]
    if int(a.get("charges","1"))>1: f.append("charges")
    if a.get("type")=="suit": f.append("suit")
    return f
def load(path_git=None,path_doc=None):
    if path_doc and glob.glob(path_doc): return ET.parse(path_doc).getroot(),"doc"
    t=sh(f"git show {B}:{path_git}"); return (ET.fromstring(t),"game") if t.strip() else (None,None)
def design(d):
    hull,_,lo=d.partition(".")
    base,_=load(f"infall-godot/content/ships/{hull}/ship.xml",f"docs/godot-ships/{hull}/ship.xml")
    if base is None: return None
    systems={}
    for s in base.iter("system"): systems[s.get("label") or s.get("id")]=(s.get("id"),int(s.get("level","1")))
    weps=[(w.get("id"),w.get("system")) for w in base.find("weapons").iter("weapon")] if base.find("weapons") is not None else []
    suits=[s.get("id") for s in base.iter("suit")]
    src="base"
    if lo:
        p,src=load(f"infall-godot/content/ships/{hull}/loadout.{hull}.{lo}.xml",f"docs/godot-ships/{hull}/loadout.{hull}.{lo}.xml")
        if p is None: return None
        for s in p.iter("system"):
            k=s.get("label") or s.get("id")
            if s.get("removed") in ("yes","true"): systems.pop(k,None); continue
            systems[k]=(s.get("id"),int(s.get("level","1")))
        if p.find("weapons") is not None: weps=[(w.get("id"),w.get("system")) for w in p.find("weapons").iter("weapon")]
        if p.find("suits") is not None: suits=[s.get("id") for s in p.iter("suit")]
    return systems,weps,suits,src
issues=set()
designs={}
def get(d):
    if d not in designs: designs[d]=design(d)
    return designs[d]
# per-design checks
files=glob.glob("docs/godot-ships/*/*.xml")
names=set()
for f in files:
    h=f.split("/")[2]; n=f.split("/")[3]
    names.add(h if n=="ship.xml" else h+"."+n.split(".")[2])
for d in sorted(names):
    r=get(d)
    if not r: issues.add(f"{d}: cannot load"); continue
    systems,weps,suits,src=r
    wsys=[k for k,(i,l) in systems.items() if i in("weapons","weapon-pod")]
    use={}
    for w,s in weps:
        if w not in W: issues.add(f"{d}: unknown weapon {w}"); continue
        k=s or (wsys[0] if wsys else None)
        if k not in systems: issues.add(f"{d}: weapon {w} on missing system {k}"); continue
        use[k]=use.get(k,0)+int(W[w].get("power","1"))
    for k,u in use.items():
        if u>systems[k][1]: issues.add(f"{d}: {k} level {systems[k][1]} < weapon power {u}")
    if "shields" in systems and systems["shields"][1]%2: issues.add(f"{d}: shields level {systems['shields'][1]} is odd (a wasted bar)")
# squad band checks
sq=[]
t=sh(f"git show {B}:infall-godot/content/squads/squads.xml")
sq.append(("game",ET.fromstring(t)))
for f in glob.glob("docs/godot-squads/*.xml"):
    try: sq.append((f,ET.parse(f).getroot()))
    except Exception: pass
for f,root in sq:
    for s in root.iter("squad"):
        for tier in s.iter("tier"):
            lo,hi=rng(tier.get("bands"))
            for sh_ in tier.iter("ship"):
                d=sh_.get("design"); r=get(d)
                if not r: continue
                systems,weps,suits,src=r
                for w,_ in weps:
                    a=W.get(w,{})
                    if a.get("bands"):
                        wl,wh=rng(a["bands"])
                        if lo<wl: issues.add(f"{f.split('/')[-1]} {s.get('id')} bands {tier.get('bands')}: {d} carries {w} (weapon bands {a['bands']})")
                    if lo==1 and nonvan(a): issues.add(f"{f.split('/')[-1]} {s.get('id')} band 1: {d} carries non-vanilla {w} {nonvan(a)}")
                if lo==1 and suits: issues.add(f"{f.split('/')[-1]} {s.get('id')} band 1: {d} carries suits {suits}")
                if lo<=2 and any(i=="evb-dock" for i,_ in systems.values()): issues.add(f"{f.split('/')[-1]} {s.get('id')} bands {tier.get('bands')}: {d} has an EVB dock (Likely: not in band 2)")
for i in sorted(issues): print(i)
print(len(issues),"issues")
