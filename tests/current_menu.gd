extends SceneTree

const Harbor = preload("res://app/harbor.tscn")
var ui

func _initialize():
	test.call_deferred()

func buttons() -> Array:
	return ui.column.find_children("*","Button",true,false)

func labels() -> Array:
	return buttons().map(func(button): return button.text)

func press(label: String) -> void:
	for button in buttons():
		if button.text==label:
			button.pressed.emit()
			await process_frame
			await process_frame
			return
	assert(false,"Missing button: "+label)

func test() -> void:
	ui = Harbor.instantiate()
	var path := ProjectSettings.globalize_path("user://menu-test-"+str(Time.get_ticks_usec()))
	ui.cr_repo.path = path
	ui.club_repo.path = path+".pilot"
	ui.normal_repo.path = path+".normal"
	ui.test_profile = preload("res://app/club.gd").new(path+".profile")
	assert(DirAccess.copy_absolute("res://tests/fixtures/chain50.bin",path)==OK)
	assert(DirAccess.copy_absolute("res://tests/fixtures/chain49.bin",path+".bak")==OK)
	var old := FileAccess.get_sha256(path)
	var backup := FileAccess.get_sha256(path+".bak")
	root.add_child(ui)
	assert(labels()==["Spielen","Fortsetzen","Testmodus","Einstellungen"])
	await press("Einstellungen")
	await press("Hilfe")
	assert(ui.column.get_child(0).text=="Hilfe · Chain Reaction")
	await press("Zurück")
	await press("Zurück")
	var tap = InputEventMouseButton.new()
	tap.button_index = MOUSE_BUTTON_LEFT
	tap.pressed = true
	var version = ui.column.get_child(2)
	for i in 7: version.gui_input.emit(tap)
	assert(ui.developer)
	await press("Sandbox")
	await press("Visual Lab")
	var lab := root.get_node("Pier")
	assert(lab and not ui.visible)
	lab.leave()
	await process_frame
	await press("Zurück")
	assert(labels()==["Spielen","Fortsetzen","Testmodus","Einstellungen"])
	assert(FileAccess.get_sha256(path)==old and FileAccess.get_sha256(path+".bak")==backup)
	await press("Testmodus")
	assert(ui.screen=="bay")
	var expedition = ui.column.get_child(0)
	assert(expedition.graphics and expedition.combat and expedition.bay.crab and expedition.bay.tide)
	var combat_path = expedition.save_path
	assert(ui.testing and ui.profile==ui.test_profile and ui.profile.path!=ui.normal_profile.path)
	assert(combat_path=="user://graphics76.v4")
	await process_frame
	assert(expedition.board.get_global_rect().position.is_zero_approx())
	assert(expedition.board.size==root.get_visible_rect().size)
	expedition.closed.emit()
	await process_frame
	await press("Spielen")
	await press("Expedition")
	expedition = ui.column.get_child(0)
	assert(expedition.bay.crab and expedition.multi and expedition.tide and not expedition.graphics and expedition.save_path!=combat_path)
	expedition.closed.emit()
	await process_frame
	await press("Zurück")
	await press("Testmodus")
	ui.column.get_child(0).closed.emit()
	await process_frame
	ui.set_test(true)
	ui.club_home()
	await process_frame
	assert(ui.testing and ui.profile.path!=ui.normal_profile.path)
	for size in [Vector2i(640,360),Vector2i(780,360),Vector2i(640,480)]:
		root.size = size
		await process_frame
		await process_frame
		check_bounds()
		await press("Ausrüstung")
		check_bounds()
		await press("Clubhaus")
		await press("Ausbau")
		check_bounds()
		assert(not labels().has("Kauf bestätigen"))
		await press("Zurück")
	root.size = Vector2i(640,360)
	await press("Run starten")
	check_bounds()
	assert(not labels().has("Sprungball"))
	await press("Standardball")
	assert(ui.column.get_child(0).text.begins_with("TEST"))
	assert(ui.run.dock_pilot and ui.run.hole.ground and FileAccess.file_exists(ui.club_repo.path))
	await press("Zurück")
	ui.set_test(true)
	ui.club_home()
	await process_frame
	check_bounds()
	await press("Fortsetzen")
	assert(ui.run.chain.contacts and ui.run.dock_pilot and ui.run.s.shots==0)
	await press("Zurück")
	assert(FileAccess.get_sha256(path)==old and FileAccess.get_sha256(path+".bak")==backup)
	await press("Fortsetzen")
	assert(ui.run.s.rules==6)
	ui.menu()
	ui.developer_menu()
	await press("Neuer Run")
	var catalog = ui.Catalog.get_data()
	var id = catalog.balls.keys()[ui.ball_index]
	var ball = catalog.balls[id]
	await press(ball.name+"  ·  "+catalog.skills[ball.start].name)
	assert(ui.run.s.rules==7)
	assert(FileAccess.get_sha256(path+".regel-6-"+old)==old)
	assert(FileAccess.get_sha256(path+".regel-5-"+backup)==backup)
	var snapshot = ui.run.snapshot()
	await press(ui.Catalog.text("ui.back"))
	assert(labels()==["Spielen","Fortsetzen","Testmodus","Einstellungen"])
	await press("Fortsetzen")
	assert(ui.run.snapshot()==snapshot)
	root.size = Vector2i(640,360)
	ui.menu()
	ui.set_test(true)
	ui.club_home()
	await process_frame
	await press("Abbruch")
	await press("Abbruch bestätigen")
	await press("Zum Clubhaus")
	assert(ui.profile.balance()==0 and labels().has("Run starten"))
	ui.profile.config.set_value("club","tokens",7)
	await press("Ausbau")
	await press("Schuppen · Sprungball · 2 Marken")
	await press("Kauf bestätigen")
	check_bounds()
	await press("Run starten")
	check_bounds()
	await press("Sprungball")
	assert(ui.run.history[0][1]=="float" and "jump" in ui.run.chain.skills)
	ui.menu()
	var digest = FileAccess.get_sha256(ui.club_repo.path)
	await press("Spielen")
	assert(ui.profile.upgrades_enabled)
	assert(not ui.profile.repaired())
	await press("Run starten")
	await press("Standardball")
	assert(not ui.testing and ui.run.chain.contacts and ui.run.dock_pilot and ui.normal_repo.resume())
	assert(FileAccess.get_sha256(ui.club_repo.path)==digest)
	ui.menu()
	for size in [Vector2i(640,360),Vector2i(780,360),Vector2i(640,480)]:
		root.size = size
		await process_frame
		await process_frame
		for b in buttons():
			assert(b.size.y>=44 and root.get_visible_rect().encloses(b.get_global_rect()))
	await press("Fortsetzen")
	await press("2D-Runde")
	assert(ui.run.snapshot()==snapshot)
	root.size = Vector2i(640,360)
	ui.menu()
	ui.set_test(true)
	ui.club_home()
	await process_frame
	await press("Abbruch")
	await press("Abbruch bestätigen")
	await press("Zum Clubhaus")
	for label in ["Schwarzes Brett · Aufträge für +1 Marke · 2 Marken","Werkstatt · Standardball mit Schub · 3 Marken"]:
		await press("Ausbau")
		await press(label)
		await press("Kauf bestätigen")
	await press("Run starten")
	check_bounds()
	await press("Auftrag wählen")
	check_bounds()
	await press("5 Münzen sammeln")
	await press("Standardball · "+catalog.skills.core.name+" wechseln")
	await press("Standardball")
	assert(ui.run.job=="five_coins" and ui.run.chain.skills==["boost"])
	check_bounds()
	print("CURRENT_MENU_OK")
	quit()

func check_bounds():
	for b in buttons():
		assert(b.size.y>=44 and root.get_visible_rect().encloses(b.get_global_rect()))
