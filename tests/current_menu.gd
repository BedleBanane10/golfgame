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
	ui.pilot_repo.path = path+".pilot"
	ui.metrics_enabled = true
	assert(DirAccess.copy_absolute("res://tests/fixtures/chain50.bin",path)==OK)
	assert(DirAccess.copy_absolute("res://tests/fixtures/chain49.bin",path+".bak")==OK)
	var old := FileAccess.get_sha256(path)
	var backup := FileAccess.get_sha256(path+".bak")
	root.add_child(ui)
	assert(labels()==["Neuer Run","Sandbox","Einstellungen","2.5D-Testlauf"])
	await press("Einstellungen")
	await press("Hilfe")
	assert(ui.column.get_child(0).text=="Hilfe · Chain Reaction")
	await press("Zurück")
	await press("Zurück")
	await press("Sandbox")
	await press("Visual Lab")
	var lab := root.get_node("Pier")
	assert(lab and not ui.visible)
	lab.leave()
	await process_frame
	await press("Zurück")
	assert(labels()==["Neuer Run","Sandbox","Einstellungen","2.5D-Testlauf"])
	assert(FileAccess.get_sha256(path)==old and FileAccess.get_sha256(path+".bak")==backup)
	await press("2.5D-Testlauf")
	await press("Standardball")
	assert(ui.run.dock_pilot and ui.run.hole.ground and FileAccess.file_exists(ui.pilot_repo.path))
	await press("Zurück")
	await press("2.5D-Testlauf")
	await press("Testlauf fortsetzen")
	assert(ui.run.dock_pilot and ui.run.s.shots==0)
	await press("Zurück")
	assert(FileAccess.get_sha256(path)==old and FileAccess.get_sha256(path+".bak")==backup)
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
	assert(labels()==["Run fortsetzen","Neuer Run","Sandbox","Einstellungen","2.5D-Testlauf"])
	await press("Run fortsetzen")
	assert(ui.run.snapshot()==snapshot)
	print("CURRENT_MENU_OK")
	quit()
