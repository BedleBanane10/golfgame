extends VBoxContainer
signal closed
const Bay = preload("res://app/bay.gd")
var save_path = "user://gezeitenbucht.v1"
const PAD = {JOY_BUTTON_A:"hit",JOY_BUTTON_X:"brake",JOY_BUTTON_Y:"boost",JOY_BUTTON_START:"pause",JOY_BUTTON_B:"back",JOY_BUTTON_LEFT_SHOULDER:"prev",JOY_BUTTON_RIGHT_SHOULDER:"next",JOY_BUTTON_DPAD_UP:"more",JOY_BUTTON_DPAD_DOWN:"less",JOY_BUTTON_DPAD_LEFT:"left",JOY_BUTTON_DPAD_RIGHT:"right"}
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
			"left","right": board.direction = board.direction.rotated(0.035 if id=="right" else -0.035)
			"more","less": board.power_fraction = clampf(board.power_fraction+(0.025 if id=="more" else -0.025),0.01,1)
			_: if id in Bay.CLUBS: club = Bay.CLUBS.keys().find(id)
	refresh()

func _input(event):
	if event is InputEventJoypadButton and event.pressed and event.button_index in PAD:
		get_viewport().set_input_as_handled()
		action(PAD[event.button_index])
	elif event is InputEventJoypadMotion and event.axis in [JOY_AXIS_LEFT_X,JOY_AXIS_LEFT_Y]:
		var v = Vector2(Input.get_joy_axis(event.device,JOY_AXIS_LEFT_X),Input.get_joy_axis(event.device,JOY_AXIS_LEFT_Y))
		if v.length()>0.24: aim(board.unproject_direction(v),board.power_fraction)
	elif event is InputEventKey and event.pressed and event.keycode==KEY_ESCAPE:
		action("pause")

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
	board.set_process_input(not paused)
	if paused:
		hud.text = "Pause · Nordweg oder Steg? Muschel finden und einlochen.   "+warning
		if bay: show_action("pause","Weiter")
		show_action("back","Zum Menü")
		return
	var status = "Ausdauer %d   Energie %d   Muschel %d/1"%[bay.stamina,bay.chain.energy,int(bay.found)]
	if bay.result:
		var outcome = {"main.v1":"Hauptloch · +1 Testbonus","side.v1":"Nebenloch · sicher","empty":"Erschöpft · Rettung offen"}[bay.result]
		hud.text = outcome+(" · Geborgen " if bay.result!="empty" else " · Gefunden ")+str(int(bay.found))+" · Rest-Ausdauer "+str(bay.stamina)+" "+warning
		show_action("back","Zum Menü")
		show_action("new","Neue Bucht")
		return
	hud.text = "TEST · Gezeitenbucht   "+status+"   %d%% "%roundi(board.power_fraction*100)+warning
	if bay.state==Bay.State.AIM:
		var selected = Bay.CLUBS.keys()[club]
		for id in Bay.CLUBS:
			var spec = Bay.CLUBS[id]
			show_action(id,("• " if id==selected else "")+spec[0]+" "+str(spec[1]),spec[1]<=bay.stamina)
		board.trail = bay.predict(selected,board.direction,board.power_fraction)
		show_action("hit","Abschlag",not board.trail.is_empty())
	for id in bay.chain.skills: show_action(id,bay.chain.cfg.skills[id].name,bay.chain.can(bay,id))
	show_action("pause","Pause")
