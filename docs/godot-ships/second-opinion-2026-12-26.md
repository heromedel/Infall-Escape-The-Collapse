# Second-opinion items (S11), Infall: Ship Designs, 2026-12-26

From `docs/items-needing-second-opinion.md` (Cloud-C-Production-Flow), checked against the game's files today.

1. **Two weapon systems on the Hijacker and Burr: done; close it.** Godot Version's `pirate-hijacker/ship.xml` has
   Weapons A (Gat 2.1, level 2) and B (Sporewing, level 1), and `tentauri-scout/ship.xml` has Weapons A and B, one
   Defense Laser each, as `ship-suggestions.md` designed them (GDD 8L). Every loadout of both uses `system="A|B"`.
2. **The Polyp's growth organ: done; close it.** The game now regrows a dead crew member in a working Growth Organ
   (`ship.gd` regrows, GDD 8S: 400, 300 or 200 ticks by power), which is what the Polyp's design asked for: "killing
   its one crew member doesn't end it: the organ grows another unless it is destroyed first". Nothing to change in the
   Polyp's files.
