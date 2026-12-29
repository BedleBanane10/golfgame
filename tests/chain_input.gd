extends "res://tests/input_runs.gd"

func test():
	for device in ["mouse","touch","pad"]:
		mode = device
		ui = UI.instantiate()
		ui.cr_repo = ui.Saves.new("user://cr-input-%s"%Time.get_ticks_usec())
		ui.cr_repo.experimental = true
		root.add_child(ui)
		ui.developer_menu()
		await click("Sandbox")
		await click("Alle Fähigkeiten")
		if mode=="pad": pad(JOY_BUTTON_A)
		else: await click("Abschlagen")
		await settle()
		assert(ui.run.s.phase=="ROLLING" and ui.run.chain.energy>=2)
		var energy = ui.run.chain.energy
		if mode=="pad": pad(JOY_BUTTON_X)
		else: await click("Ⅱ Bremse")
		await settle()
		assert(ui.run.chain.energy==energy-1)
		while ui.run.s.phase=="ROLLING": await process_frame
		assert(not ui.cr_repo.resume())
		if mode=="pad":
			pad(JOY_BUTTON_B)
			await settle()
			pad(JOY_BUTTON_B)
			await settle()
		else:
			await click("Zurück")
			await click("Zurück")
		ui.developer_menu()
		await click("Neuer Run")
		await click("Abprallball")
		await stroke(Vector2(135,22))
		assert(ui.run.s.phase=="CR_REWARD")
		await click("Mitnehmen")
		await click("Golfbag")
		await click("Statistiken")
		await click("Energiekapazität")
		await click("Zurück")
		await click("Golfbag")
		var before = ui.run.snapshot().duplicate(true)
		await click("Aufwerten")
		await click("Abbrechen")
		assert(ui.run.snapshot()==before)
		await click("Aufwerten")
		await click("Bestätigen")
		assert(ui.run.chain.levels.boost==2)
		await click("Zurück")
		await click("Weiter")
		assert(ui.cr_repo.resume().s.course==2)
		await swap_skill()
		print("CHAIN INPUT ",mode)
		ui.queue_free()
		await settle()
	quit()

func swap_skill():
	var r = ui.Run.new()
	assert(r.start_foundation("bank",50))
	for target in [Vector2(135,22),Vector2(56,40),Vector2(135,40)]:
		var delta = target-r.hole.ball
		assert(r.shoot(delta,sqrt(2*r.hole.drag*delta.length())/148))
		while r.s.phase=="ROLLING": r.tick()
		if r.s.phase=="CR_REWARD" and r.s.course==1:
			assert(r.chain_choice("brake") and r.chain_choice("skip"))
	assert(r.chain_choice("core"))
	ui.run = r
	ui.cr_offer(r.s.offers.find("magnet"))
	var original = r.snapshot().duplicate(true)
	await click("Kaufen")
	await click("Bremse")
	await click("Abbrechen")
	assert(original==r.snapshot())
	await click("Kaufen")
	await click("Bremse")
	await click("Bestätigen")
	assert(r.chain.skills==["boost","magnet","core"])
	assert(r.s.coins==original[2]-10 and r.s.course==3)
	assert(ui.cr_repo.resume().snapshot()==r.snapshot())
