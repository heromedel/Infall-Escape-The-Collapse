import subprocess,re,glob,sys,xml.etree.ElementTree as ET
B="origin/Cloud-C-Godot-Version"
ls=subprocess.run(f"git ls-tree -r --name-only {B} infall-godot/content",shell=True,capture_output=True,text=True).stdout.split()
known=set();weps=set()
for p in ls+glob.glob("docs/godot-ships/*/*.xml"):
    p2=p.replace("docs/godot-ships","infall-godot/content/ships")
    m=re.match(r'infall-godot/content/ships/([^/]+)/(ship\.xml|loadout\.[^.]+\.([^.]+)\.xml)$',p2)
    if m: known.add(m.group(1) if m.group(2)=="ship.xml" else m.group(1)+"."+m.group(3))
    m=re.match(r'infall-godot/content/weapons/([^/]+)/weapon\.xml',p)
    if m: weps.add(m.group(1))
for p in glob.glob("docs/godot-weapons/*/weapon.xml"): weps.add(p.split("/")[2])
for f in glob.glob("docs/godot-squads/*.xml"):
    try: r=ET.parse(f).getroot()
    except Exception: continue
    miss={s.get("design") for s in r.iter("ship")}-known
    if miss: print(f,"missing designs:",miss)
for f in glob.glob("docs/godot-ships/*/*.xml"):
    w={x.get("id") for x in ET.parse(f).getroot().iter("weapon")}-weps
    if w: print("missing weapons",f,w)
print("checked")
names={}
for w in weps:
    t=subprocess.run(f"git show {B}:infall-godot/content/weapons/{w}/weapon.xml",shell=True,capture_output=True,text=True).stdout or (open(f"docs/godot-weapons/{w}/weapon.xml").read() if glob.glob(f"docs/godot-weapons/{w}/weapon.xml") else "")
    m=re.search(r'<weapon [^>]*? name="([^"]*)"',t)
    if m: names[m.group(1)]=w
for f in glob.glob("docs/godot-ships/*/*.xml"):
    for t in ET.parse(f).getroot().iter():
        if t.tag in("target",) and t.get("weapon") and t.get("weapon") not in names: print("bad plan weapon",f,t.get("weapon"))
print("names checked")
