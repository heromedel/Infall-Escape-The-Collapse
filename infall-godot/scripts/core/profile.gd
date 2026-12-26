class_name Profile
extends RefCounted
## What carries over between runs: which starting ships are unlocked (GDD 7C: other starts unlock later).

const PATH := "user://profile.cfg"


static var _known: Array = []
static var _read: bool = false


static func unlocked() -> Array:
	if not _read:
		var file := ConfigFile.new()
		_known = file.get_value("profile", "unlocked", []) if file.load(PATH) == OK else []
		_read = true
	return _known.duplicate()


## What the player did to earn a start, by the people met (Infall: Ship Designs' start-unlocks.md,
## Ai-Generated-Proposal 2026-12-26): each start also has a fallback by distance or a win.
const DEEDS := {
	"spare_azurethea": "Show mercy to the Azurethea.",
	"deal_mecha": "Make a deal with the Mecha.",
	"record_senti": "Share your records with the Senti.",
	"feed_malphen": "Feed a Malphen growth, and live.",
}


static func unlock(key: String) -> bool:
	var list := unlocked()
	if list.has(key):
		return false
	list.append(key)
	_known = list.duplicate()
	var file := ConfigFile.new()
	file.load(PATH)
	file.set_value("profile", "unlocked", list)
	file.save(PATH)
	return true
