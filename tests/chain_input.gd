extends "res://tests/input_runs.gd"

func test():
	for device in ["mouse","touch","pad"]:
		mode = device
		ui = UI.instantiate()
		ui.cr_repo = ui.Saves.new("user://cr-input-%s"%Time.get_ticks_usec())
		ui.cr_repo.experimental = true
		root.add_child(ui)
		await click("Chain Reaction")
		await click("Sandbox")
		await click("Alle Fähigkeiten")
		if mode=="pad": pad(JOY_BUTTON_A)
		else: await click("Abschlagen")
		await settle()
		assert(ui.run.s.phase=="ROLLING" and ui.run.chain.energy==2)
		if mode=="pad": pad(JOY_BUTTON_X)
		else: await click("Ⅱ Bremse")
		await settle()
		assert(ui.run.chain.energy==1)
		while ui.run.s.phase=="ROLLING": await process_frame
		assert(not ui.cr_repo.resume())
		ui.chain_home()
		await click("Abprallball")
		await stroke(Vector2(135,22))
		assert(ui.run.s.phase=="CR_REWARD")
		await click("Mitnehmen")
		await click("Weiter")
		assert(ui.cr_repo.resume().s.course==2)
		print("CHAIN INPUT ",mode)
		ui.queue_free()
		await settle()
	quit()
