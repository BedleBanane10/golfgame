extends VBoxContainer
signal closed
const Bay = preload("res://app/bay.gd")
var save_path = "user://gezeitenbucht.v1"
const Pad = preload("res://app/bay_pad.gd")
var pad = Pad.new()
var device = -1
var using_pad = false
var meter = ProgressBar.new()
var board = preload("res://app/bay_board.gd").new()
var bay
var club := 0
var paused := false
var hud := Label.new()
var row := HBoxContainer.new()
var controls := {}
var warning := ""

func _ready():
	size_flags_vertical = SIZE_EXPAND_FILL
	add_child(hud)
	hud.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hud.add_theme_font_size_override("font_size",14)
	hud.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	board.size_flags_vertical = SIZE_EXPAND_FILL
	add_child(meter)
	meter.step = 0.0
	meter.custom_minimum_size.y = 22
	meter.show_percentage = true
	board.pull_started.connect(touch)
	Input.joy_connection_changed.connect(connection)
	add_child(board)
	add_child(row)
	for id in Bay.CLUBS.keys()+["hit","brake","boost","pause","back","new"]:
		var b = Button.new()
		b.focus_mode = FOCUS_NONE
		b.add_theme_font_size_override("font_size",13)
		b.custom_minimum_size.y = 46
		b.size_flags_horizontal = SIZE_EXPAND_FILL
		b.pressed.connect(action.bind(id))
		row.add_child(b)
		controls[id] = b
	board.aim_changed.connect(aim)
	if FileAccess.file_exists(save_path):
		var file = FileAccess.open(save_path,FileAccess.READ)
		if file: bay = Bay.replay(file.get_var())
		if not bay:
			warning = "Unbekannter Spielstand bleibt geschützt"
			paused = true
	else:
		bay = Bay.new(randi())
		if not bay.checkpoint(save_path): warning = "Speicherfehler"
	board.hole = bay
	refresh()

func aim(dir,p):
	if paused or not bay or bay.result or bay.state!=Bay.State.AIM: return
	touch()
	board.direction = dir
	board.power_fraction = clampf(p,0.01,1)
	refresh()

func action(id):
	if id=="back" and (paused or bay.result):
		closed.emit()
		return
	if not bay: return
	if bay.result and id=="hit": id = "new"
	if id=="pause" and not bay.result:
		paused = not paused
		board.finish_pull(true)
	elif id=="new" and bay.result:
		bay = Bay.new(randi())
		board.hole = bay
		warning = "" if bay.checkpoint(save_path) else "Speicherfehler"
	elif paused or bay.result: return
	elif id in bay.chain.skills: bay.ability(id)
	elif bay.state==Bay.State.AIM:
		match id:
			"hit":
				if board.pointer==board.NONE: bay.launch(Bay.CLUBS.keys()[club],board.direction,board.power_fraction)
			"prev","next": club = posmod(club+(1 if id=="next" else -1),3)
			_: if id in Bay.CLUBS: club = Bay.CLUBS.keys().find(id)
	if not can_aim(): pad.cancel()
	refresh()

func can_aim():
	return bay and not paused and not bay.result and bay.state==Bay.State.AIM and board.pointer==board.NONE

func touch():
	pad.cancel()
	if using_pad:
		using_pad = false
		refresh()

func connection(id,_connected):
	if device==id:
		touch()
		device = -1
		pad = Pad.new()

func _notification(what):
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT: pad.cancel()

func _process(dt):
	if can_aim() and pad.advance(dt,board): update_preview()

func _input(event):
	if event is InputEventScreenTouch or event is InputEventMouseButton:
		if event.pressed: touch()
		return
	if event is InputEventKey and event.pressed and not event.echo and event.keycode==KEY_ESCAPE:
		action("pause")
		return
	var motion = event is InputEventJoypadMotion
	if motion:
		if not event.axis in Pad.AXES: return
	elif not (event is InputEventJoypadButton and event.button_index in Pad.BUTTONS): return
	get_viewport().set_input_as_handled()
	if device!=event.device:
		if motion:
			var threshold = Pad.TRIGGER if Pad.AXES[event.axis] in ["raise","lower"] else Pad.DEAD
			if absf(event.axis_value)<=threshold: return
		if not motion and not event.pressed: return
		device = event.device
		pad = Pad.new()
	if motion:
		if not pad.motion(Pad.AXES[event.axis],event.axis_value,can_aim()): return
		if not using_pad:
			using_pad = true
			refresh()
		return
	var id = Pad.BUTTONS[event.button_index]
	if not event.pressed:
		pad.repeats.erase(id)
		return
	if board.pointer!=board.NONE and id!="pause": return
	using_pad = true
	if id in Pad.STEPS:
		if not can_aim() or pad.repeats.has(id): return
		pad.repeats[id] = 0.0
		pad.advance(0.0,board)
		pad.repeats[id] = Pad.DELAY
		refresh()
	elif id.begins_with("slot"):
		if paused or (bay and bay.result):
			if id=="slot3": action("back")
		elif bay and bay.state==Bay.State.ROLL:
			var index = int(id.right(1))-1
			if index<bay.chain.skills.size(): action(bay.chain.skills[index])
	else:
		if id=="hit" and can_aim(): pad.advance(0.0,board)
		action(id)

func _physics_process(_dt):
	if paused or not bay or bay.state!=Bay.State.ROLL: return
	var energy = bay.chain.energy
	bay.tick()
	board.queue_redraw()
	if bay.state!=Bay.State.ROLL:
		warning = "" if bay.checkpoint(save_path) else "Speicherfehler"
		refresh()
	elif energy!=bay.chain.energy: refresh()

func show_action(id,title,enabled=true):
	var b = controls[id]
	b.text = title
	b.visible = true
	b.disabled = not enabled

func refresh():
	for b in controls.values(): b.hide()
	board.trail = []
	board.queue_redraw()
	meter.visible = bay != null and not paused and not bay.result and bay.state==Bay.State.AIM
	meter.value = board.power_fraction*100
	board.set_process_input(not paused)
	if paused:
		hud.text = "Pause · Nordweg oder Steg? Muschel finden und einlochen.   "+warning
		if using_pad: hud.text += "  Options Weiter · B/○ Menü" if bay else "  B/○ Menü"
		if bay: show_action("pause","Weiter")
		show_action("back","Zum Menü")
		return
	var status = "Ausdauer %d   Energie %d   Muschel %d/1"%[bay.stamina,bay.chain.energy,int(bay.found)]
	if bay.result:
		var outcome = {"main.v1":"Hauptloch · +1 Testbonus","side.v1":"Nebenloch · sicher","empty":"Erschöpft · Rettung offen"}[bay.result]
		hud.text = outcome+(" · Geborgen " if bay.result!="empty" else " · Gefunden ")+str(int(bay.found))+" · Rest-Ausdauer "+str(bay.stamina)+" "+warning
		show_action("back","Zum Menü")
		if using_pad: hud.text += "  A/× Neu · B/○ Menü"
		show_action("new","Neue Bucht")
		return
	hud.text = "TEST · Gezeitenbucht   "+status+" "+warning
	if bay.state==Bay.State.AIM:
		if using_pad: hud.text += "  Stick Ziel · LT/RT Kraft · ✚ Fein · LB/RB Club · A/× Schlag"
		var selected = Bay.CLUBS.keys()[club]
		for id in Bay.CLUBS:
			var spec = Bay.CLUBS[id]
			show_action(id,("• " if id==selected else "")+spec[0]+" "+str(spec[1]),spec[1]<=bay.stamina)
		update_preview()
		show_action("hit","Abschlag",not board.trail.is_empty())
	elif using_pad: hud.text += "  X/□ Bremse · Y/△ Schub"
	for id in bay.chain.skills: show_action(id,bay.chain.cfg.skills[id].name,bay.chain.can(bay,id))
	show_action("pause","Options" if using_pad else "Pause")

func update_preview():
	meter.value = board.power_fraction*100
	board.trail = bay.predict(Bay.CLUBS.keys()[club],board.direction,board.power_fraction)
	controls.hit.disabled = board.trail.is_empty()
	board.queue_redraw()
