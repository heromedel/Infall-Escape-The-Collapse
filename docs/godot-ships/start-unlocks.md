# Unlock conditions for the four new starting ships, Ai-Generated-Proposal (2026-12-26)

Infall: Ship Designs, for heromedel's review (Manager asked for these tonight). The Patrol Cutter unlocks by reaching
band 3; the Thistledown by band 5; the Packrunner by winning. The four new starts each unlock by meeting their people
in the way their race profile describes, so a player finds them by playing, not only by getting farther. Each has a
band fallback so a player who never meets the event still gets there.

| Start | Unlock (Proposed id) | Fallback | Why (race profile) | Hint text |
|---|---|---|---|---|
| Azurethea Mayfly | `spare_azurethea`: accept an Azurethea ship's surrender, or let an Azurethea convoy pass unharmed | reach band 4 | near-pacifists who remember who spared them (2, 4) | "Show mercy to the Azurethea." |
| Mecha Scout Frame | `deal_mecha`: complete a trade or a surrender deal with a Mecha squad | reach band 5 | they respect a deal they profit from (2, 3) | "Make a deal with the Mecha." |
| Senti Survey Picket | `record_senti`: trade records with the Senti (any Senti store or the Record Traders) or reach a Senti relay | reach band 5 | collectors of knowledge (2, 3) | "Share your records with the Senti." |
| Malphen Nodule | `feed_malphen`: pay a Malphen mass in matter instead of fighting, or win the Alliance victory | win | patient, payable in matter (2); a growth breaks away only from a mass that let you live | "Feed a Malphen growth, and live." |

Where Godot Version has no such event yet, use the fallback alone until it does. Two of the starts lose early in
Godot's playtests (the Mayfly and Survey Picket, below), so an earlier unlock for them only matters once they are fixed.
