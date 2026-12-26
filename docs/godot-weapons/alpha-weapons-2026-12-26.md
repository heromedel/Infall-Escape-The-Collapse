# Alpha weapons (2026-12-26), Ai-Generated-Proposal, Infall: Ship Designs

Manager (approving for heromedel): Production's alpha goal is 64 weapons and the game had 57. Seven new weapons, each
for a race and role that lacked one (race profiles' tech tiers), built from parts (GDD 8E; `weapon-budget-table.md`,
`mawjig-cost-table.md`); each file shows its sums. Godot's form: `docs/godot-weapons/<id>/weapon.xml`.

| Weapon | Race | Role it fills | Power | Shape | Bands | Price | Given to |
|---|---|---|---|---|---|---|---|
| **Ink** | Tentauri | disabling, not destroying (profile 2) | 1 | ion bomb, 2 ion | 3–8 | 11.68 | Thicket, Weapons B (in place of Grasp) |
| **Lash** | Tentauri | high-tech heavy beam | 3 | beam, 2 damage, 3 rooms | 6–8 | 16.82 | Seedcase (in place of the Tendril Beam; weapons 5) |
| **HB-DR Heavy Beam** | Mecha | high tech: heavy beams (profile 10) | 4 | beam, 3 damage, 2 rooms | 6–8 | 20.91 | Lancer Frame (pod 6, own power 5) |
| **Beam Battlesuit** | Mecha | high tech: beam battlesuits (profile 10) | 0 | suit, 2 damage every 5 s | 5–8 | 14.52 | Lancer Frame, beside the laser suit |
| **Marrow Lance** | Malphen | a heavy fleshy missile | 3 | missile, 3 damage, 30% infection | 6–8 | 16.43 | Bloom (in place of one Brood Swarm; weapons 6) |
| **Antenna** | Azurethea | mid tech: disable and stun, no breach or fire (profile 10) | 2 | laser, 2 shots, 1 ion and 2 s stun each | 2–8 | 11.78 | Sphinx Moth (in place of the Lantern; weapons 4) |
| **Pounce** | Lykario | a missile of their own (most of their guns are stolen) | 1 | missile, 1 damage, 30% breach | 1–8 | 7.12 | Scavenger (in place of the Fang) |

**Shield check** on each loadout that gets one (can it get through the shields its bands meet?):
- Thicket (7–8): Siphon (missile) and Ink (bomb) ignore shields and knock layers out; the Tendril Beam on Weapons A then lands. Yes.
- Seedcase (6–8): the Siphon takes a layer, Grasp holds a crew member; Lash lands once the shield is down. Yes, slowly.
- Lancer Frame (7–8): the TS-ST Light Laser's three shots and two battlesuits (suits ignore shields) bring shields down for the heavy beam. Yes.
- Bloom (6–8): Brood Swarm and Marrow Lance are missiles, through shields. Yes.
- Sphinx Moth (4–6): the Mandible (missile) and the Antenna's ion. Yes.
- Scavenger (3–5): Pounce (missile) and the Chase's chain. Yes.

The Beam Battlesuit has no art yet (the game's missing-art fallback; Infall: Arty). No weapon names a genre title; each
cites the genre baseline in `docs/reference`.

Revised after Eco F37: the Antenna had the Tentauri Grasp's exact numbers, so it is now two shots (its own shape); the Pounce got its bands attribute.
