# Mods

Drop a mod's folder in here, beside the game (or in the game's user folder, under `mods`). Each mod is laid out like
the game's own content:

| Folder | Holds |
|---|---|
| `ships/<ship>/ship.xml` | a ship: rooms, systems, doors, mounts, weapons, crew; `loadout.<ship>.<name>.xml` beside it for a variant |
| `weapons/<weapon>/weapon.xml` | a weapon |
| `systems/<system>/system.xml` | a system |
| `races/<race>/race.xml` | a race |
| `squads/*.xml` | squads: which ships fly together, where, and in which bands |
| `events/*.xml` | events |

- A folder whose name starts with `_` is not loaded. `_sample-ship` is a working example: take the `_` off its name
  to switch it on, then look for "Courier Gone Rogue" in a run (the debug console's `event SAMPLE_COURIER_GONE_ROGUE`
  opens it at once).
- A mod's ship, weapon, squad or event with an id the game already has replaces the game's.
- A ship folder may hold only loadouts for one of the game's own ships; the ship's own file is then the game's.
- Pictures are plain PNG files beside the XML that names them.
- In a LAN game every machine needs the same mods, or the machines fall out of step.
- The game's own files are the best reference: every ship, weapon, squad and event in the game is written this way.
