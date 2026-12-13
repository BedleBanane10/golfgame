extends SceneTree
const Run = preload("res://app/run.gd")
const Saves = preload("res://app/save_repository.gd")
const Inv = Run.Inventory
const Effects = Inv.Effects

func _initialize():
	var repo = Saves.new("user://build-test-%s" % Time.get_ticks_usec())
	var old = repo.read("res://tests/shop_010.bin")
	assert(old and old.s.rules == 2 and old.s.gear == "rebound_ball")
	assert(old.s.items == ["hardened"] and old.s.coins == 2)
	assert(old.decide("stroke") and repo.save(old) and repo.resume().s.rules == 2)
	var latest = repo.read("res://tests/fixtures/build44.v3")
	assert(latest and latest.s.rules == 2 and latest.history[1][0]=="shot2")
	assert(latest.decide("stroke") and repo.save(latest) and repo.resume().s.rules == 2)
	assert(Effects.passive_ids() == Inv.PASSIVES)
	var ids = Inv.PASSIVES + ["precision","hardened"]
	for gear in [Run.Hole.GLOVE, Run.Hole.REBOUND]:
		for mask in 256:
			var items := []
			for i in ids.size():
				if mask & (1 << i): items.append(ids[i])
			var legacy = Inv.values(gear,items,2)
			var current = Inv.values(gear,items,3)
			for key in legacy: assert(legacy[key] == current[key])
			assert(current.compass == ("compass" in items))
			items.reverse()
			assert(current == Inv.values(gear,items,3))
	var custom = [{"id":"test","kind":"item","rules":[{"on":"equip","op":"multiply_drag"},{"on":"equip","op":"multiply_capture"}]}]
	var mods = Effects.modifiers(Run.Hole.GLOVE,Effects.compile(["test"],custom,{"test":["","",2,1.1]}))
	assert(mods.drag == 1.1 and mods.catch == 1.1)
	var r = Run.new()
	assert(r.start(17,"brake_glove","") and repo.save(r))
	assert(repo.resume().s.rules == 3)
	for bad in [0, [[-1,"ability.brake"]], [[0,"other"]], [[0,"ability.brake"],[1,"ability.brake"]]]:
		assert(not r.replay(["shot",Vector2.RIGHT,0.4,bad]))
	assert(r.shoot(Vector2.RIGHT,0.4))
	r.tick()
	assert(not r.activate_ability("unknown") and r.brake() and not r.brake())
	assert(r.history.back()[3] == [[1,"ability.brake"]])
	while r.s.phase == "ROLLING": r.tick()
	assert(repo.save(r) and repo.resume().snapshot() == r.snapshot())
	r.s.items = ["cash","ring"]
	Inv.apply(r.s,r.hole)
	for event in ["contract_completed","budget_empty"]:
		r.s.strokes = 0
		assert(Effects.trigger(r.s,event) and r.s.strokes == 1)
		assert(not Effects.trigger(r.s,event) and r.s.strokes == 1)
	print("BUILD EFFECTS OK 512 comparisons, data-only combination, saves and payouts")
	quit()
