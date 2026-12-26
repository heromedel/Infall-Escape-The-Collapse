class_name CrewMember
extends RefCounted
## One crew member: who they are (race, name, skills) and where they are (ship, tile, path, current task).
## Skills follow GDD 7H: one curve for every skill, 100 XP to level 1 and 250 to level 2, at the race's rate.

const SKILLS := ["piloting", "engines", "shields", "weapons", "repair", "combat"]
const LEVEL_XP := [100.0, 250.0]
const BASE_SPEED_TILES := 2.2      # tiles a second at speed 1.0: the genre's usual crew speed, measured (Infall: Eco, 2026-10-31)

var name: String
var race: RaceDef
var subtype: String = ""           # the colours they wear, e.g. "blue/forest" (CrewSkins, GV 7F); "" for a race without
var health: float = 100.0
var max_health: float = 100.0
var xp: Dictionary = {}            # skill -> XP, kept in decimals, shown whole
var side: int = 0                  # 0 player, 1 enemy
var home: Ship                     # the ship whose crew they are
var mind_ticks: int = 0            # held by an enemy's mind control for this long: they fight for the other side
var ship: Ship                     # the ship they are on now (boarding changes it)
var cell: Vector2i                 # the tile they stand on or are leaving
var position := Vector2.ZERO        # local pixels on `ship`
var previous_position := Vector2.ZERO
var path: Array[Vector2i] = []
var destination := Vector2i(999, 999)
var station_room: int = -1         # where "return to stations" sends them
var station_preference: String = ""
var task: String = "idle"           # idle, walking, manning, repairing, fighting, extinguishing, patching
var healing: bool = false          # a medbay is healing them this tick, whatever their task
var stun_ticks: int = 0
var door_wait: ShipDoor = null
var dead: bool = false
var rank: int = -1
var assigned: Array = []             # GV 4I: player ids of their own; empty follows their ship's
var own_assignment := false          # assigned on their own, not with their ship                 # GV 15A: -1 none, 0 Sgt. up to 5 Cpt.
var contract_id: int = 0           # a hired mercenary: the contract they came with (GV 7C); 0 for the squad's own
var in_suit: bool = false
var regrowing: bool = false         # dead, and being regrown by their ship's Growth Organ (GDD 8S)
var eva_to: Ship = null            # ordered across to this ship in an EVA suit: walking to an airlock first (GDD 8R)
var crossing: bool = false         # out between ships in an EVA suit
var eva_air: int = 0               # ticks of air left in their EVA suit; it refills aboard their own squad's ships
var offline: bool = false          # a Senti held in their ship's array: not broadcast, so nowhere aboard, but not dead
var rebroadcast_ticks: int = 0     # how long until the array can broadcast them again after they were killed
var teleporting_ticks: int = 0
var integrate_ticks: int = 0       # Mecha: time spent getting into a system
var suffocating: bool = false
var attack_cooldown: int = 0        # ticks until their next punch or shot
var melee_with: CrewMember = null   # the foe they share a tile with and punch (GV 7G); null for a fighter who shoots
var aim_at: CrewMember = null       # the foe they last shot at
var shot_at: CrewMember = null      # the foe their shot is flying at now
var shot_ticks: int = 0             # ticks until it lands
var shot_flight: int = 0            # ticks its whole flight takes
var hit_ticks: int = 0              # counts down after a hit lands on them, for the flash and the mark
var kills: int = 0
var selected: bool = false          # selected by a player on this machine (drawing only)
var selection_colour := UiColours.POWER_GREEN
var player_ordered: bool = false   # walking where the player sent them


static func create(race_def: RaceDef, crew_name: String) -> CrewMember:
	var member := CrewMember.new()
	member.race = race_def
	member.name = crew_name
	member.max_health = race_def.max_health
	member.health = member.max_health
	for skill in SKILLS:
		member.xp[skill] = 0.0
	return member


## Crew ranks (GV 15A): for show only, kept apart from the name. One is earned for each skill fully mastered (both
## levels), as Federation Home Planet does it; the player presses Promote when one is due. Losing a skill never takes
## a rank away. One ladder for every race until racial ranks are made.
const RANK_PREFIX := ["Sgt.", "Lt.", "Maj.", "Col.", "Cmd.", "Cpt."]
const RANK_TITLE := ["Sergeant", "Lieutenant", "Major", "Colonel", "Commander", "Captain"]


func mastered_skills() -> int:
	return SKILLS.filter(func(skill): return skill_level(skill) >= 2).size()


## The rank they have earned and don't wear yet, or -1.
func rank_due() -> int:
	var earned := mini(RANK_PREFIX.size(), mastered_skills()) - 1
	return earned if earned > rank else -1


## Whether a player may give them orders: their own assignment, or else their ship's (GV 4I).
func commanded_by(player_id: int) -> bool:
	if own_assignment:
		return assigned.is_empty() or assigned.has(player_id)
	return home == null or home.commanded_by(player_id)


## Their name as the game shows it: with their rank in front.
func display_name() -> String:
	return "%s %s" % [RANK_PREFIX[rank], name] if rank >= 0 else name


func skill_level(skill: String) -> int:
	var points: float = xp.get(skill, 0.0)
	if points >= LEVEL_XP[1]:
		return 2
	if points >= LEVEL_XP[0]:
		return 1
	return 0


## Adds XP at the race's rate; returns true when a skill level was gained.
func gain_xp(skill: String, amount: float) -> bool:
	if skill.is_empty() or not xp.has(skill):
		return false
	var before := skill_level(skill)
	xp[skill] = minf(LEVEL_XP[1], xp[skill] + amount * race.xp_rate)
	return skill_level(skill) > before


func speed_pixels_per_tick() -> float:
	return BASE_SPEED_TILES * race.speed * ShipDesign.TILE / 20.0


func is_active() -> bool:
	return not dead and not in_suit and not offline and teleporting_ticks <= 0


## Whether their own side can give them orders: not while stunned, and not while an enemy's mind control holds them.
func can_act() -> bool:
	return is_active() and stun_ticks <= 0 and mind_ticks <= 0


## Mind control puts them on the other side for a while; when it wears off they are their home ship's again.
func end_mind_control() -> void:
	if mind_ticks > 0 or (home != null and side != home.side):
		mind_ticks = 0
		side = home.side if home else side
		melee_with = null
		aim_at = null
		path.clear()


func is_moving() -> bool:
	return not path.is_empty()


func health_fraction() -> float:
	return clampf(health / max_health, 0.0, 1.0)


func is_boarding() -> bool:
	return ship != home


func to_save() -> Dictionary:
	var data := {"name": name, "race": race.id, "health": health, "xp": xp.duplicate(), "station": station_room, "post": station_preference, "contract": contract_id, "rank": rank, "assigned": assigned.duplicate(), "own_assignment": own_assignment, "subtype": subtype}
	# Someone held in their ship's array, or still regrowing in its Growth Organ, is still held after a Continue
	if offline or regrowing:
		data["held"] = {"offline": offline, "regrowing": regrowing, "ticks": rebroadcast_ticks}
	if kills > 0:
		data["kills"] = kills
	return data


static func from_save(data: Dictionary) -> CrewMember:
	var member := create(Library.race(data.get("race", "terran")), data.get("name", "Crew"))
	member.health = data.get("health", member.max_health)
	var saved_xp: Dictionary = data.get("xp", {})
	for skill in saved_xp:
		member.xp[skill] = float(saved_xp[skill])
	member.station_room = int(data.get("station", -1))
	member.kills = int(data.get("kills", 0))
	member.station_preference = String(data.get("post", ""))     # the console they man: without it a loaded ship gave a newcomer a console already taken
	member.contract_id = int(data.get("contract", 0))
	var held: Dictionary = data.get("held", {})
	member.offline = bool(held.get("offline", false))
	member.regrowing = bool(held.get("regrowing", false))
	member.rebroadcast_ticks = int(held.get("ticks", 0))
	member.rank = int(data.get("rank", -1))
	member.subtype = data.get("subtype", "")
	member.assigned.assign(data.get("assigned", []).map(func(id): return int(id)))
	member.own_assignment = bool(data.get("own_assignment", false))
	return member
