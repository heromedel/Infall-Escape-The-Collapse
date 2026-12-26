extends Node
## Checks mercenary contracts (GV 7C): hiring, counting jumps, renewing at a rising price, leaving with their own
## crew after losses, saving and loading, and that mercenaries alone don't keep a run alive.
## Run: godot --headless --path . tools/mercenary_test.tscn

var failures := 0


func _ready() -> void:
	var run := RunState.start(4242, "outrider")
	run.mawjig = 5000
	var runner := EventRunner.new(run)
	# An event may name a squad that doesn't sail until later bands: in band 1 its own people's squad stands in
	var early := 0
	for roll in 20:
		var stand_in := runner.pick_squad("lykario-den-pack")
		early += 1 if stand_in.faction == "lykario" and stand_in.has_band(1) else 0
	_check(early == 20, "a den's pack named in band 1 is a Lykario squad of band 1 (%d of 20)" % early)
	_check(runner.pick_squad("lykario-lone-whelp").id == "lykario-lone-whelp", "a named squad that sails this early is itself")
	# Every hire event's own text fills its placeholders, a follow-up message's and a region's included
	var unfilled: Array = []
	for def in Library.events.values():
		if def.hire != "":
			var shown := runner.fill_text(runner.event_text(def))
			if shown.contains("{hire") or runner.hire_offer.is_empty():
				unfilled.append(def.id)
	_check(unfilled.is_empty(), "every hire event names its ship and its jumps: %s" % str(unfilled))
	print("      ", runner.fill_text(runner.event_text(Library.events["HIRE_LYKARIO_PROVEN"])))
	print("      ", runner.fill_text(runner.event_text(Library.events["HIRE_THE_HIRING_BOARD"])))
	# The hire hook (GDD 7G): the race's ship for the band, its length of contract, the event's pay times its rate
	var offer_event: EventDef = Library.events["NEUTRAL_MERCENARY"]
	var hire: Dictionary = offer_event.choices[0]
	_check(offer_event.hire == "lykario", "the event knows whose ship it offers")
	runner.event_text(offer_event)
	_check(runner.hire_offer.get("design", "") == "lykario-whelp", "in band 1 the Lykario offer a Whelp: %s" % runner.hire_offer.get("design", ""))
	var asked := run.hire_price(9.66 * 0.7)
	_check(runner.requirement_label(hire) == "(%s Mawjig)" % Mawjig.format(asked), "the choice shows the Lykario rate: %s" % runner.requirement_label(hire))
	_check(runner.most_given_away(hire) == asked, "the low Mawjig warning knows the price")
	var purse := run.mawjig
	var hired_result: Dictionary = runner.resolve(hire, "")
	_check(purse - run.mawjig == asked, "hiring takes the price shown: %d against %d" % [purse - run.mawjig, asked])
	_check(run.squad.size() == 2, "hiring adds the ship")
	var merc: Ship = run.squad[1]
	_check(merc.design.id == "lykario-whelp", "the ship hired is the one offered")
	_check(merc.is_mercenary() and int(merc.contract.jumps_left) == 2, "the Lykario contract runs 2 jumps")
	_check(runner.fill_text("The {hire} of the {hire_race}, {hire_jumps}") == "The %s of the Lykario, 2 jumps" % merc.design.name, "{hire} names the ship: %s" % runner.fill_text("The {hire} of the {hire_race}, {hire_jumps} jumps"))
	_check(Library.hire_offer("lykario", 5, ["Border"]).get("design", "") == "packrunner.huntmaster", "in band 5 they offer a Huntmaster")
	_check(Library.hire_offer("lykario", 5, ["Occupied"]).is_empty(), "the Lykario don't hire out in an occupied cluster")
	_check(Library.hire_offer("azurethea", 5, ["Border"]).is_empty() and Library.hire_offer("malphen", 5, ["Border"], true).is_empty(), "the Azurethea and the Malphen never hire out")
	_check(merc.crew.all(func(m): return m.contract_id == int(merc.contract.id)), "its crew are on the contract")
	_check(run.own_ships().size() == 1, "a mercenary is not one of the squad's own ships")
	for index in 2:
		run.jump_to(run.cluster().links[0])
	_check(run.contracts_due() == [merc], "the contract is due after 2 jumps")
	var before := run.mawjig
	runner.mercenary = merc
	var renewal := run.renewal_price(merc)
	_check(absi(renewal - int(round(asked * 1.25))) <= 1, "renewal costs a quarter more: %d after %d" % [renewal, asked])
	_check(runner.requirement_label({"requires": "renewal"}) == "(%s Mawjig)" % Mawjig.format(renewal), "the renewal choice shows it")
	runner.resolve(Library.events["MERCENARY_CONTRACT_UP"].choices[0], "")
	_check(before - run.mawjig == renewal and int(merc.contract.jumps_left) == 2, "renewing pays and resets the term")
	_check(run.renewal_price(merc) > renewal, "the next renewal costs more again: %d" % run.renewal_price(merc))
	# One of ours aboard the mercenary ship, one mercenary aboard ours
	var ours := run.squad[0].crew[0]
	run.squad[0].crew.erase(ours)
	merc.add_crew(ours)
	var hired: CrewMember = merc.crew[0]
	merc.crew.erase(hired)
	run.squad[0].add_crew(hired)
	run.count_mercenary_crew()
	merc.crew[1].dead = true
	_check(run.mercenaries_with_losses() == [merc], "a dead mercenary counts as a loss")
	# Saving and loading keeps the contract
	var saved := Ship.from_save(merc.to_save(), 0)
	_check(int(saved.contract.id) == int(merc.contract.id) and saved.crew.any(func(m): return m.contract_id == int(merc.contract.id)), "the contract survives a save")
	runner.resolve(Library.events["MERCENARY_WALKOUT"].choices[1], "")
	_check(run.squad.size() == 1, "letting them go removes the ship")
	_check(run.squad[0].crew.has(ours), "our crew member comes back aboard")
	_check(not run.squad[0].crew.has(hired), "their crew member leaves with them")
	runner.mercenary = null
	# Mercenaries alone don't keep the run alive
	runner.resolve(hire, "")
	var encounter := Encounter.new()
	encounter.setup(run.living_ships(), [Ship.from_design(Library.ship("pirate-scrapper"), 1, run.rng)], 1)
	run.squad[0].destroyed = true
	encounter.step()
	_check(encounter.outcome == "lost", "the fight is lost when only mercenaries are left")
	print("PASS" if failures == 0 else "FAIL: %d" % failures)
	get_tree().quit()


func _check(ok: bool, what: String) -> void:
	print("%s  %s" % ["ok  " if ok else "FAIL", what])
	if not ok:
		failures += 1
