extends SceneTree
const UI = preload("res://app/harbor.tscn")
var ui
var mode := ""

func _initialize(): call_deferred("test")

func settle():
	for i in 4: await process_frame

func pointer(point: Vector2,down):
	var e
	if mode=="touch":
		e = InputEventScreenTouch.new()
		e.index = 0
	else:
		e = InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = down
	e.position = point
	root.push_input(e,true)

func pad(id):
	var e := InputEventJoypadButton.new()
	e.button_index = id
	e.pressed = true
	root.push_input(e)
	e.pressed = false
	root.push_input(e)

func click(text):
	await settle()
	for b in ui.column.find_children("*","Button",true,false):
		if b.text.begins_with(text):
			var pos = b.get_global_rect().get_center()
			assert(root.get_visible_rect().has_point(pos) and not b.disabled)
			if mode=="pad":
				var steps := 0
				while root.gui_get_focus_owner()!=b and steps<20:
					var from = root.gui_get_focus_owner()
					assert(from)
					var diff = pos-from.get_global_rect().get_center()
					if absf(diff.y)>10: pad(JOY_BUTTON_DPAD_DOWN if diff.y>0 else JOY_BUTTON_DPAD_UP)
					else: pad(JOY_BUTTON_DPAD_RIGHT if diff.x>0 else JOY_BUTTON_DPAD_LEFT)
					steps+=1
					await process_frame
				assert(root.gui_get_focus_owner()==b,"Focus "+text)
				pad(JOY_BUTTON_A)
			else:
				pointer(pos,true)
				pointer(pos,false)
			await settle()
			return
	assert(false,"Missing "+text)

func stroke(target: Vector2,force:=0.0):
	var dir = target-ui.run.hole.ball
	var launch = force if force>0 else sqrt(2*ui.run.hole.drag*dir.length())/148
	var x := 0.01
	while ui.LegacyUI.launch_power(x)<launch: x+=0.001
	if mode=="pad":
		var turns = roundi((rad_to_deg(dir.angle())-ui.angle.value)/0.2)
		for i in absi(turns): pad(JOY_BUTTON_DPAD_RIGHT if turns>0 else JOY_BUTTON_DPAD_LEFT)
		var steps = roundi((100*x-ui.power.value)/0.5)
		for i in absi(steps): pad(JOY_BUTTON_DPAD_UP if steps>0 else JOY_BUTTON_DPAD_DOWN)
	else:
		var center = ui.board.get_global_rect().get_center()
		var drag = (ui.board.COURSE_PROJECTION*dir).normalized()*(4+145*x)
		pointer(center,true)
		pointer(center-drag,false)
	var before = ui.run.s.shots
	await click("Abschlagen")
	assert(ui.run.s.shots==before+1)
	for i in 600:
		if ui.run.s.phase!="ROLLING" and not ui.transient: break
		await process_frame
	await settle()

func test():
	for device in ["mouse","touch","pad"]:
		mode = device
		ui = UI.instantiate()
		ui.repo = ui.Saves.new("user://input-%s" % Time.get_ticks_usec())
		root.add_child(ui)
		await click("Neue Hafenrunde")
		await click("Bremshandschuh")
		await click("Ohne Auftrag")
		await stroke(Vector2(128,18))
		await click("Zum Kai")
		await stroke(Vector2(118,50))
		assert(ui.run.s.phase=="CHEST")
		await click(ui.Run.Rules.data.stock[ui.run.s.offers[0]][0])
		await click("Zone · +1 Schlag")
		await stroke(Vector2(60,41))
		await stroke(Vector2(129,48))
		assert(ui.run.s.phase=="REWARD")
		await click(ui.Run.Rules.data.stock[ui.run.s.offers[0]][0])
		await stroke(Vector2(121,-28),0.9)
		assert(not ui.run.s.armor)
		await stroke(Vector2(134,32))
		assert(ui.run.s.phase=="VICTORY")
		await click("Gleiche Runde")
		assert(ui.key==ui.run.s.key)
		print("UI VICTORY ",mode)
		ui.queue_free()
		if DisplayServer.get_name()!="headless": OS.delay_msec(260)
		await settle()
	quit()
