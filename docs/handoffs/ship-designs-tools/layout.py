import sys,xml.etree.ElementTree as ET
MANNED={"piloting","engines","shields","weapons","sensors","doors"}
D={"north":(0,-1),"south":(0,1),"west":(-1,0),"east":(1,0)}
for f in sys.argv[1:]:
    r=ET.parse(f).getroot(); err=[]
    P=lambda s:tuple(int(v) for v in s.split(","))
    rooms={}; tile2room={}
    for rm in r.iter("room"):
        a=P(rm.get("from")); b=P(rm.get("to"))
        for x in range(a[0],b[0]+1):
            for y in range(a[1],b[1]+1):
                if (x,y) in tile2room: err.append(f"overlap {(x,y)}")
                tile2room[(x,y)]=rm.get("id")
    cons={}
    for s in r.iter("system"):
        t=P(s.get("tile"))
        if t not in tile2room: err.append(f"system {s.get('id')} off floor {t}")
        if t in cons: err.append(f"two systems on {t}")
        cons[t]=s.get("id")
    doors=[]; air=0
    for d in r.iter("door"):
        t=P(d.get("tile")); dx,dy=D[d.get("facing")]; n=(t[0]+dx,t[1]+dy)
        if t in cons: err.append(f"door {d.get('id')} on console {cons[t]}")
        if t not in tile2room: err.append(f"door {d.get('id')} off floor")
        if n in tile2room:
            if tile2room[n]==tile2room.get(t): err.append(f"door {d.get('id')} inside one room")
            doors.append((tile2room[t],tile2room[n]))
        else:
            air+=1
            if d.get("note")!="airlock": err.append(f"door {d.get('id')} leads outside without airlock note")
    if not air: err.append("no airlock")
    for m in r.iter("mount"):
        if m.get("tile") and P(m.get("tile")) in tile2room: err.append(f"mount {m.get('id')} inside a room")
    byroom={}
    for t,s in cons.items(): byroom.setdefault(tile2room.get(t),[]).append(s)
    for rid,ss in byroom.items():
        if "medbay" in ss and MANNED & set(ss): err.append(f"medbay shares room {rid} with {MANNED & set(ss)}")
        for dock in ("eva-dock","evb-dock"): pass
    ids={rm.get("id") for rm in r.iter("room")}; seen={next(iter(ids))}; ch=True
    while ch:
        ch=False
        for a,b in doors:
            if (a in seen)!=(b in seen): seen|={a,b}; ch=True
    if seen!=ids: err.append(f"rooms not connected: {ids-seen}")
    print(f, "OK" if not err else err)
