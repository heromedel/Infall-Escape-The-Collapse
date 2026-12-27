# Economy tools (Infall: Eco)

Small Python 3 scripts Infall: Eco used to price ships and squads and to count event rewards. They read the game's
content files and change nothing. Run them with `python3 -I`, from any directory. All amounts are in Mawjig.

| Script | What it does | Inputs |
|---|---|---|
| `value.py` | A ship's value by the rule in Godot's `infall-godot/scripts/core/ship_value.gd`: hull, rooms, doors, mounts, reactor, systems and weapons; crew not counted. Reads a ship's `ship.xml` and applies a loadout patch. Check: the Outrider gives 420.11. | Godot content directory, Ship Designs' `docs/godot-ships` directory, then design ids (`outrider`, `vein-moth.mayfly`) |
| `squads.py` | Each squad tier's value range, against F13's budget for its band (`economy-findings.md`) | Godot content dir, Ship Designs dir, then squad XML files |
| `scale.py` | Compares squad tiers with the game's own scale: the median value of the tiers in a reference file, by band. Flags a tier over 1.35× as HIGH and under 0.7× as LOW. | Godot content dir, Ship Designs dir, a reference squad file, then the squad files to check |
| `gifts.py` | How many events can give Mawjig, a crew member or a weapon, and how many cost Mawjig, with F36's method: message and store events are not counted | A label, then event XML files |

Examples, from the repo root with the branches' content unpacked into folders (`git archive <branch> <path> | tar -x -C <dir>`):

```
python3 -I tools/economy/value.py <godot>/infall-godot/content <shipdesign>/docs/godot-ships outrider vein-moth.mayfly
python3 -I tools/economy/scale.py <godot>/infall-godot/content <shipdesign>/docs/godot-ships squads-before.xml <godot>/infall-godot/content/squads/*.xml
python3 -I tools/economy/gifts.py "Lori" <lori>/docs/godot/events-*.xml
```

Notes:
- `value.py` mirrors `ship_value.gd`. If the game's rule changes, change both, and check the Outrider still matches.
- Weapons outside the Godot content folder (new ones on Ship Designs' branch) must be copied into the content's
  `weapons/` folder first, or the weapon is priced at 0.
- `squads.py`'s budgets are F13's table, written into the script. Change them there if F13 changes.
