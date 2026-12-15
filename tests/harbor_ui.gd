extends SceneTree
const UI = preload("res://app/harbor.tscn")
var ui
func _initialize(): call_deferred("test")

func pad(id):
	var e := InputEventJoypadButton.new()
	e.button_index = id
	e.pressed = true
	root.push_input(e)
	e.pressed = false
	root.push_input(e)
	await process_frame
	await process_frame

func test():
	ui = UI.instantiate()
	ui.repo = ui.Saves.new("user://ui-test-"+str(Time.get_ticks_usec()))
	root.add_child(ui)
	await process_frame
	assert(root.gui_get_focus_owner().text.begins_with("Chain Reaction"))
	await pad(JOY_BUTTON_DPAD_DOWN)
	await pad(JOY_BUTTON_A)
	assert(ui.screen=="setup")
	await pad(JOY_BUTTON_A)
	assert(ui.gear=="brake_glove")
	await pad(JOY_BUTTON_A)
	assert(ui.screen=="game")
	var value = ui.power.value
	await pad(JOY_BUTTON_DPAD_UP)
	assert(ui.power.value>value)
	await pad(JOY_BUTTON_START)
	assert(ui.screen=="pause")
	await pad(JOY_BUTTON_B)
	assert(ui.screen=="game")
	await pad(JOY_BUTTON_A)
	assert(ui.run.s.shots==1 and ui.run.hole.brake_ready)
	await pad(JOY_BUTTON_X)
	assert(not ui.run.hole.brake_ready)
	while ui.run.s.phase=="ROLLING": await physics_frame
	ui.pause_game()
	ui.confirm(false)
	ui.abandon(false)
	assert(ui.screen=="menu" and ui.run==null)
	ui.queue_free()
	for i in 3: await process_frame
	print("HARBOR UI OK")
	quit()
