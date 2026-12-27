# Infall: Lori's event checker (2026-12-27). Run from the repository root.
#   mkdir -p /tmp/g && git fetch origin Cloud-C-Godot-Version && git archive FETCH_HEAD infall-godot/content | tar -x -C /tmp/g
#   python3 docs/handoffs/lori-tools/check_events.py --godot /tmp/g/infall-godot/content docs/godot/events-*.xml
# Checks each event against the game's own lists (races, systems, ships, squads, kinds, effects), the writing rules
# (no semicolons or dashes, no repeated ", and", Tentauri never "several", "period" not "full stop"), ids and titles
# against the game, then prints the reward mix (share of choice events that can give each reward, following fights
# into their follow-up messages). It mirrors infall-godot/tools/check_content.gd; that script is the real authority.
import sys,re,glob,os,collections,xml.etree.ElementTree as ET
a=sys.argv[1:]; G=a[a.index('--godot')+1]; files=[f for f in a if f.endswith('.xml') and f!=G]
STATES=["Doing Fine","Struggling","Doomed","Refugee","Core","Border","Occupied","At War","Abandoned","Unclaimed"]
REQ="crew system mawjig hire weapon squad collapse renewal tech no_tech pledged not_pledged pledges state not_state crew_with afford_tech".split()
EFF="mawjig hull repair crew crew_hurt crew_lose weapon system_damage upgrade ship renew_contract end_contract tech alliance_goal pledge tech_goal fight store event reveal xp vector_goal vector_trail vector_part vector_drive".split()
KINDS="store store_guard hostile distress neutral nothing hazard items opening final message wait revisit contract surrender alliance rival".split()
HAZ="asteroids sun nebula ion_storm collapse_edge".split(); SKILLS="piloting engines shields weapons repair combat".split()
RACES=os.listdir(G+'/races'); SYS=os.listdir(G+'/systems'); SHIPS=os.listdir(G+'/ships')
SQ=['convoy']
for f in glob.glob(G+'/squads*')+glob.glob(G+'/squads/*.xml'):
  if os.path.isfile(f): SQ+=re.findall(r'squad id="([^"]*)"',open(f).read())
SAME=('message','nothing','store','store_guard')  # follow-ups and store pairs may repeat a title
game={}; gkind={}  # id -> title and kind, from the game's own event files
for f in glob.glob(G+'/events/*.xml'):
  for e in ET.parse(f).getroot().iter('event'): game.setdefault(e.get('id'),e.get('title')); gkind.setdefault(e.get('id'),e.get('kind'))
E={}; probs=[]
for f in files:
  for e in ET.parse(f).getroot().findall('event'): E[e.get('id')]=(f,e)
titles=collections.defaultdict(set)
for i,t in game.items():
  if gkind[i] not in SAME: titles[t].add(i)
for i,(f,e) in E.items():
  if e.get('kind') not in SAME: titles[e.get('title')].add(i)
for i,(f,e) in E.items():
  P=lambda m: probs.append(f"{os.path.basename(f)} {i}: {m}")
  if i in game and game[i] not in (None,e.get('title')): P("id already in the game, as '%s'"%game[i])
  if e.get('kind') not in SAME and len(titles[e.get('title')])>1: P("title shared with "+' '.join(sorted(titles[e.get('title')]-{i})))
  if e.get('kind') not in KINDS: P("kind "+str(e.get('kind')))
  if e.get('hazard') and e.get('hazard') not in HAZ: P("hazard "+e.get('hazard'))
  for r in (e.get('races') or '').split(','):
    if r and r not in RACES+['any']: P("race "+r)
  for r in (e.get('owners') or '').split(','):
    if r and r not in RACES: P("owner "+r)
  for s in (e.get('states') or '').split(','):
    if s and s not in STATES: P("state "+s)
  for t in [x.text or '' for x in e.iter('text')]+[c.get('text','') for c in e.iter('choice')]:
    if ';' in t: P("semicolon: "+t[:60])
    if re.search(r'\s-\s|—|–',t): P("dash: "+t[:60])
    if 'several' in t and 'Tentauri' in t: P("several with Tentauri")
    if 'full stop' in t: P("full stop")
    if t.count(', and')>1: P("repeated ', and': "+t[:60])
  if not list(e.iter('choice')) and e.get('kind')!='nothing': P("no choice")
  for c in e.iter('choice'):
    for req in [c.get('requires',''),c.get('also','')]:
      if not req: continue
      p=req.split(':')
      if p[0] not in REQ: P("requirement "+req)
      elif p[0] in ["crew","crew_with","pledged","not_pledged","tech","no_tech","afford_tech"] and p[1] not in RACES: P("race in "+req)
      elif p[0] in ["state","not_state"] and any(s not in STATES for s in p[1].split(',')): P("state in "+req)
      elif p[0]=="system" and any(s not in SYS for s in p[1].split(',')): P("system in "+req)
      elif p[0]=="crew_with" and any(s not in SYS for s in p[2].split(',')): P("system in "+req)
      elif p[0]=="mawjig" and p[1].endswith('0'): P("mawjig ends in 0: "+req)
    for o in c.iter('outcome'):
      for x in o:
        if x.tag=='text': continue
        if x.tag not in EFF: P("effect <%s>"%x.tag)
        A=x.attrib
        if x.tag=='fight':
          if 'squad' in A and A['squad'] not in SQ: P("squad "+A['squad'])
          if 'then' in A and A['then'] not in E and A['then'] not in game: P("then "+A['then'])
        if x.tag=='event' and A.get('id') not in E and A.get('id') not in game: P("event "+str(A.get('id')))
        if x.tag=='ship' and 'design' in A and A['design'].split('.')[0] not in SHIPS: P("ship "+A['design'])
        if x.tag=='ship' and A.get('hire') and A['hire'] not in ['region']+RACES: P("hire "+A['hire'])
        if x.tag in ['pledge','tech','crew'] and A.get('race','') not in ['','region','refugees'] and A['race'] not in RACES: P("race "+A['race'])
        if x.tag=='mawjig' and 'amount' in A and A['amount'].rstrip().endswith('0'): P("mawjig amount ends in 0: "+A['amount'])
        if x.tag=='mawjig' and 'amount' in A and 'size' in A: P("mawjig has both size and amount")
        if x.tag=='xp' and A.get('skill','repair') not in SKILLS: P("skill "+A.get('skill'))
        if x.tag=='weapon' and A.get('tier') not in (None,'low','mid'): P("weapon tier "+A['tier'])
        if x.tag=='weapon' and A.get('race') and A['race'] not in RACES: P("weapon race")
print(len(E),"events;",len(probs),"problems")
for p in probs: print(" ",p)
def gives(e,tag,seen=()):
  for o in e.iter('outcome'):
    for x in o:
      if x.tag==tag and (tag!='mawjig' or x.get('size')): return True
      n=x.get('then') if x.tag=='fight' else (x.get('id') if x.tag=='event' else None)
      if n in E and n not in seen and E[n][1].get('kind')=='message' and gives(E[n][1],tag,seen+(n,)): return True
  return False
top=[e for f,e in E.values() if e.get('kind') not in ('message','nothing','store')]
if top: print("reward mix of",len(top),"choice events:",', '.join('%s %d%%'%(t,100*sum(gives(e,t) for e in top)/len(top)) for t in ('crew','weapon','mawjig','upgrade','reveal')))
