extends VBoxContainer
signal closed
const Bay = preload("res://app/bay.gd")
var multi := false
var tide := false
var graphics := false
var mixer
var vitals
var stamina_text
var energy_text
var cursor := 0
var combat := false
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

var before_shot = []
var zoom_device := -1
var camera_device := 0
var camera_stick := Vector2.ZERO
var assist_buttons := {}
var lab = null

func setup_lab():
	lab = HBoxContainer.new()
	add_child(lab)
	for title in ["Wiederholen","Ball","Gegner","Kamera","Tempo","Neigung","Linie","Physik"]:
		var button = Button.new()
		button.text = title
		button.custom_minimum_size.y = 42
		button.add_theme_font_size_override("font_size",13)
		button.pressed.connect(test_action.bind(title))
		lab.add_child(button)
		assist_buttons[title] = button

func test_action(title):
	if not graphics or not paused or not bay: return
	match title:
		"Wiederholen":
			if before_shot.is_empty(): return
			bay = before_shot[0].snapshot()
			board.hole = bay
			club = before_shot[1]
			board.direction = before_shot[2]
			board.power_fraction = before_shot[3]
			assist_buttons.stamina.set_pressed_no_signal(bay.free_stamina)
			assist_buttons.energy.set_pressed_no_signal(bay.chain.free_energy)
			bay.practice = true
			board.effects.clear()
		"Ball","Gegner":
			if bay.state!=Bay.State.AIM: return
			var fresh = Bay.new(bay.seed_id,true,true,true)
			fresh.zones = bay.zones
			fresh.zone = bay.zone
			fresh.crab = Bay.Crab.new()
			fresh.place_enemy()
			if title=="Ball":
				bay.ball = fresh.ball
				bay.deck = false
				bay.z = 0
			else: bay.crab = fresh.crab
			bay.practice = true
		"Kamera":
			board.zoom = 1.0
			board.scene_key = ""
			board.follow(0)
		"Tempo": board.sensitivity = 0.5 if board.sensitivity>=2 else board.sensitivity+0.5
		"Neigung":
			board.base_pitch = 15 if board.base_pitch>=45 else board.base_pitch+5
			board.orbit(Vector2.ZERO)
			board.target_pitch = board.base_pitch
		"Physik": bay.select_preset((bay.preset+1)%3)
		"Linie":
			board.guide = (board.guide+1)%3
			board.aiming = true
	board.sea.previous = Vector2.INF
	refresh()

func eye():
	var button = controls.center
	var tint = Color("70ffe5") if board.looking else Color("fff6d7")
	for i in 2:
		var points = PackedVector2Array()
		for j in 17:
			points.append(Vector2(button.size.x/2-13+j*1.625,15+sin(PI*j/16)*(8 if i else -8)))
		button.draw_polyline(points,tint,2,true)
	button.draw_circle(Vector2(button.size.x/2,15),4,tint)

func _ready():
	size_flags_vertical = SIZE_EXPAND_FILL
	if graphics:
		board.free()
		board = preload("res://app/coast/board.gd").new()
		mixer = HBoxContainer.new()
		add_child(mixer)
		for title in ["Effekte","Meer"]:
			var label = Label.new()
			label.text = title
			mixer.add_child(label)
			var slider = HSlider.new()
			slider.size_flags_horizontal = SIZE_EXPAND_FILL
			slider.custom_minimum_size = Vector2(90,44)
			slider.value = 65 if title=="Effekte" else 25
			slider.value_changed.connect(adjust.bind(title))
			mixer.add_child(slider)
		var low = CheckButton.new()
		low.text = "Weniger Effekte"
		low.toggled.connect(func(on): board.reduced = on)
		mixer.add_child(low)
		var calm = CheckButton.new()
		calm.text = "Ruhige Kamera"
		calm.toggled.connect(func(on): board.calm = on)
		var helpers = HBoxContainer.new()
		add_child(helpers)
		helpers.add_child(calm)
		for key in ["stamina","energy"]:
			var toggle = CheckButton.new()
			toggle.text = "∞ Ausdauer" if key=="stamina" else "∞ Energie"
			toggle.toggled.connect(toggle_help.bind(key))
			helpers.add_child(toggle)
			assist_buttons[key] = toggle
		setup_lab()
		helpers.visible = paused and bay!=null
		mixer.visibility_changed.connect(func(): helpers.visible = paused and bay!=null)
		vitals = HBoxContainer.new()
		vitals.alignment = BoxContainer.ALIGNMENT_CENTER
		add_child(vitals)
		vitals.draw.connect(draw_vitals)
		stamina_text = Label.new()
		stamina_text.add_theme_color_override("font_color",Color("e9b44d"))
		vitals.add_child(stamina_text)
		var bolt = TextureRect.new()
		bolt.texture = preload("res://app/coast/icons/energie.png")
		bolt.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		bolt.custom_minimum_size = Vector2(24,24)
		vitals.add_child(bolt)
		energy_text = Label.new()
		energy_text.add_theme_color_override("font_color",Color("4ce8e3"))
		vitals.add_child(energy_text)
		hud.add_theme_color_override("font_color",Color("fff0cf"))
		var fill = StyleBoxFlat.new()
		fill.set_corner_radius_all(10)
		var background = fill.duplicate()
		background.bg_color = Color("073b46")
		meter.add_theme_stylebox_override("background",background)
		fill.bg_color = Color("e9b44d")
		meter.add_theme_stylebox_override("fill",fill)
	add_child(hud)
	hud.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hud.add_theme_font_size_override("font_size",14)
	hud.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	board.size_flags_vertical = SIZE_EXPAND_FILL
	add_child(meter)
	meter.step = 0.0
	meter.custom_minimum_size.y = 22
	meter.show_percentage = true
	if graphics:
		var power = Label.new()
		power.text = "  Kraft"
		power.add_theme_color_override("font_outline_color",Color("073b46"))
		power.add_theme_constant_override("outline_size",4)
		meter.add_child(power)
	board.pull_started.connect(touch)
	Input.joy_connection_changed.connect(connection)
	add_child(board)
	add_child(row)
	for id in Bay.CLUBS.keys()+["center","hit","brake","boost","pause","back","new","abort","first","second","prev","next"]:
		var b = Button.new()
		b.focus_mode = FOCUS_NONE
		b.add_theme_font_size_override("font_size",13)
		b.custom_minimum_size.y = 46
		b.size_flags_horizontal = SIZE_EXPAND_FILL
		b.pressed.connect(action.bind(id))
		if graphics and id=="center":
			board.add_child(b)
			b.draw.connect(eye)
			b.add_theme_font_size_override("font_size",11)
			b.add_theme_color_override("font_color",Color("fff4bf"))
		else: row.add_child(b)
		if graphics:
			# Leave the harbor safe-area margins intact on compact displays.
			for state in ["normal","pressed","disabled","hover","focus"]:
				var style = b.get_theme_stylebox(state).duplicate()
				style.content_margin_left = 5
				style.content_margin_right = 5
				if style is StyleBoxFlat: style.bg_color.a = 0.82
				b.add_theme_stylebox_override(state,style)
		controls[id] = b
		if graphics and id in Bay.CLUBS.keys()+["brake","boost"]:
			var icon = {"brake":"bremse","boost":"schub"}.get(id,id.get_slice(".",0))
			b.icon = load("res://app/coast/icons/"+icon+".png")
			b.add_theme_constant_override("icon_max_width",26)
			b.add_theme_color_override("font_color",Color("fff0cf"))
	if graphics:
		move_child(board,0)
		sort_children.connect(layout_overlay)
		row.sort_children.connect(layout_buttons)
		for label in [stamina_text,energy_text,hud]:
			label.add_theme_constant_override("outline_size",5)
			label.add_theme_color_override("font_outline_color",Color("092e38"))
		for id in ["hit","boost","brake"]:
			var style = StyleBoxFlat.new()
			style.bg_color = Color({"hit":"e95343","boost":"087a84","brake":"904824"}[id])
			style.set_corner_radius_all(12)
			controls[id].add_theme_stylebox_override("normal",style)
			controls[id].add_theme_stylebox_override("hover",style)
	board.aim_changed.connect(aim)
	# Continue an unfinished club round under its original rules.
	if save_path=="user://club_bay.v4" and not FileAccess.file_exists(save_path):
		for version in ["v3","v2","v1"]:
			var path = "user://club_bay."+version
			if not FileAccess.file_exists(path): continue
			var source = FileAccess.open(path,FileAccess.READ)
			var run = Bay.replay(source.get_var()) if source else null
			if run and not run.result:
				save_path = path
				tide = run.tide
				multi = run.multi
				combat = run.crab!=null
			break
	if save_path=="user://club_bay.v3" and not FileAccess.file_exists(save_path):
		for version in ["v2","v1"]:
			var path = "user://club_bay."+version
			if not FileAccess.file_exists(path): continue
			var source = FileAccess.open(path,FileAccess.READ)
			var run = Bay.replay(source.get_var()) if source else null
			if run and not run.multi and not run.result:
				save_path = path
				multi = false
				combat = run.crab!=null
			break
	if save_path=="user://club_bay.v2" and not FileAccess.file_exists(save_path) and FileAccess.file_exists("user://club_bay.v1"):
		var legacy = FileAccess.open("user://club_bay.v1",FileAccess.READ)
		var old = Bay.replay(legacy.get_var()) if legacy else null
		if old and not old.crab and not old.result:
			save_path = "user://club_bay.v1"
			combat = false
	if FileAccess.file_exists(save_path):
		var file = FileAccess.open(save_path,FileAccess.READ)
		if file:
			bay = Bay.replay(file.get_var())
			if bay and (bay.feel!=graphics or bay.stable!=graphics or bay.flight!=graphics or bay.vertical!=graphics or bay.natural!=graphics or bay.camera_rules!=graphics or (bay.crab!=null)!=combat or bay.multi!=multi or bay.tide!=tide): bay = null
		if not bay:
			warning = "Unbekannter Spielstand bleibt geschützt"
			paused = true
	else:
		bay = Bay.new(7029 if graphics else randi(),combat,multi,tide)
		if graphics: bay.explore(true,true,true,true,true)
		if not bay.checkpoint(save_path): warning = "Speicherfehler"
	board.hole = bay
	refresh()

func aim(dir,p):
	if paused or not bay or bay.result or bay.state!=Bay.State.AIM: return
	touch()
	board.direction = dir
	board.power_fraction = 0.0 if graphics and p<=0 else clampf(p,0.01,1)
	refresh()

func save_rest():
	if not bay.practice: warning = "" if bay.checkpoint(save_path) else "Speicherfehler"

func toggle_help(on,key):
	if not graphics or not paused or not bay: return
	bay.practice = bay.practice or on
	if key=="stamina": bay.free_stamina = on
	else: bay.chain.free_energy = on
	refresh()

func action(id):
	if id=="back" and (paused or bay.result):
		closed.emit()
		return
	if not bay: return
	if bay.practice and id in ["abort","new"]:
		if paused or bay.result: closed.emit()
		return
	if id=="center" and graphics and can_aim():
		board.toggle_eye()
		controls.center.queue_redraw()
		return
	if paused and combat and id=="abort":
		if DirAccess.remove_absolute(ProjectSettings.globalize_path(save_path))==OK: closed.emit()
		else:
			warning = "Speicherfehler"
			refresh()
		return
	var choices = options()
	if choices:
		if id in ["prev","next"]:
			cursor = posmod(cursor+(1 if id=="next" else -1),choices.size())
		elif id=="hit":
			var choice = choices[cursor]
			if needs_choice(): bay.rescue(choice)
			else: bay.decide(choice)
			cursor = 0
			save_rest()
		refresh()
		return
	if needs_choice():
		var index = ["first","second"].find(id)
		if index>=0 and index<bay.finds.size() and bay.rescue(bay.finds[index]):
			save_rest()
			refresh()
		return
	if bay.result and id=="hit": id = "new"
	if id=="pause" and not bay.result:
		paused = not paused
		camera_stick = Vector2.ZERO
		if paused and combat and bay.state==Bay.State.AIM:
			save_rest()
		board.finish_pull(true)
	elif id=="new" and bay.result:
		if save_path.begins_with("user://club_bay."):
			tide = true
			save_path = "user://club_bay.v4"
			multi = true
			combat = true
		bay = Bay.new((7061 if bay.seed_id==7029 else 7029) if graphics else randi(),combat,multi,tide)
		if graphics:
			before_shot.clear()
			bay.explore(true,true,true,true,true)
			club = 0
			pad.cancel()
			board.finish_pull(true)
			board.direction = Vector2.RIGHT
			board.power_fraction = 0.68
			board.effects.clear()
			board.sea.golf.rotation = Vector3.ZERO
			board.sea.previous = Vector2.INF
		board.hole = bay
		if graphics: board.follow(0)
		save_rest()
	elif paused or bay.result: return
	elif id in bay.chain.skills:
		if bay.ability(id) and graphics: board.cue(id,bay.ball)
	elif bay.state==Bay.State.AIM:
		match id:
			"hit":
				var snapshot = bay.snapshot() if graphics else null
				if board.pointer==board.NONE and bay.launch(Bay.CLUBS.keys()[club],board.direction,board.power_fraction) and graphics:
					before_shot = [snapshot,club,board.direction,board.power_fraction]
					board.cue(Bay.CLUBS.keys()[club].get_slice(".",0),bay.ball)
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
	if zoom_device==id: zoom_device = -1
	camera_stick = Vector2.ZERO
	if device==id:
		touch()
		device = -1
		pad = Pad.new()

func _notification(what):
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT:
		camera_stick = Vector2.ZERO
		zoom_device = -1
		pad.cancel()
		if combat and bay and not paused and not bay.result: action("pause")

func _process(dt):
	if graphics and can_aim() and camera_stick.length()>Pad.DEAD:
		var delta = camera_stick.limit_length()*minf(dt,0.05)*1.9
		if zoom_device==camera_device:
			board.adjust_zoom(exp(delta.y))
			delta.y = 0
		if delta!=Vector2.ZERO: board.orbit(delta)
	if can_aim() and pad.advance(dt,board,graphics): update_preview()

func _input(event):
	if event is InputEventScreenTouch or event is InputEventMouseButton:
		if event.pressed: touch()
		return
	if event is InputEventKey and event.pressed and not event.echo and event.keycode==KEY_ESCAPE:
		action("pause")
		return
	if graphics and event is InputEventJoypadButton and event.button_index==JOY_BUTTON_LEFT_STICK:
		if event.pressed: zoom_device = event.device
		elif zoom_device==event.device: zoom_device = -1
		get_viewport().set_input_as_handled()
		return
	if graphics and event is InputEventJoypadButton and event.button_index==JOY_BUTTON_RIGHT_STICK:
		if event.pressed and can_aim():
			camera_stick = Vector2.ZERO
			board.center_aim()
		get_viewport().set_input_as_handled()
		return
	var motion = event is InputEventJoypadMotion
	if graphics and motion and event.axis in [JOY_AXIS_RIGHT_X,JOY_AXIS_RIGHT_Y]:
		camera_device = event.device
		camera_stick[0 if event.axis==JOY_AXIS_RIGHT_X else 1] = event.axis_value
		get_viewport().set_input_as_handled()
		return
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
	if not multi and needs_choice() and id in ["slot1","slot2"]:
		action("first" if id=="slot1" else "second")
		return
	if paused and combat and id=="slot2":
		action("abort")
		return
	if id in Pad.STEPS:
		if not can_aim() or pad.repeats.has(id): return
		pad.repeats[id] = 0.0
		pad.advance(0.0,board,graphics)
		pad.repeats[id] = Pad.DELAY
		refresh()
	elif id.begins_with("slot"):
		if paused or (bay and bay.result):
			if id=="slot3": action("back")
		elif bay and bay.state==Bay.State.ROLL:
			var index = int(id.right(1))-1
			if index<bay.chain.skills.size(): action(bay.chain.skills[index])
	else:
		if id=="hit" and can_aim(): pad.advance(0.0,board,graphics)
		action(id)

func _physics_process(_dt):
	if paused or not bay or bay.result: return
	if bay.state==Bay.State.AIM:
		if combat and bay.crab.hp:
			bay.tick()
			if bay.waiting%6==0: update_preview()
		return
	var count = bay.events.size()
	var energy = bay.chain.energy
	var impacts = bay.impacts
	var orb_taken = bay.chain.gone.has("orb.v1")
	bay.tick()
	if graphics:
		if not orb_taken and bay.chain.gone.has("orb.v1"): board.cue("pickup",bay.ball)
		if bay.crab.warning==bay.crab.SPEC.warning: board.cue("warning",bay.crab.pos)
		if impacts!=bay.impacts:
			board.cue("wall",bay.ball,0,bay.z+Bay.Motion81.R)
		if bay.boundary_hit:
			var contact = bay.ball
			for axis in 2:
				if contact[axis]==1: contact[axis] -= 1
				elif contact[axis]==(99 if axis==0 else 43): contact[axis] += 1
			board.cue("wall",contact)
		if bay.sink_ticks==1:
			board.cue("splash",bay.ball,0,bay.z)
			refresh()
		if bay.cup_ticks==52: board.cue("cup",bay.ball)
		if not bay.cup and bay.landed: board.cue("land",bay.ball,0,bay.z)
		if bay.result in ["route","main.v1","side.v1"]: board.cue("exit",bay.ball)
		for i in range(count,bay.events.size()):
			var e = bay.events[i]
			match e[1]:
				"shell_hit.v1": board.cue("hit",bay.crab.pos+bay.crab.pos.direction_to(bay.ball)*bay.crab.SPEC.radius,e[3],minf(bay.crab.SPEC.height,bay.z+0.5))
				"push","defeat": board.cue(e[1],bay.crab.pos)
				"pickup": board.cue("pickup",bay.ball)
	board.queue_redraw()
	if bay.state!=Bay.State.ROLL:
		save_rest()
		refresh()
	elif count!=bay.events.size() or energy!=bay.chain.energy: refresh()

func show_action(id,title,enabled=true):
	var b = controls[id]
	b.text = title
	b.visible = true
	b.disabled = not enabled

func needs_choice():
	return combat and bay and not bay.practice and bay.result=="empty" and bay.finds.size()>0 and bay.secured.is_empty()

func names(items):
	var labels = []
	for id in items:
		var label = Bay.FINDS[id.get_slice(":",0)]
		if multi: label += " (%d)"%Bay.VALUES.get(id.get_slice(":",0),1)
		labels.append(label)
	return ", ".join(labels) if labels else "–"

func options():
	if not multi or not bay: return []
	if needs_choice(): return bay.finds
	if bay.result=="route": return ["home","continue"]
	if bay.result in ["upgrade","cache"]: return Bay.ITEMS.keys()+["skip"]
	return []

func equipment():
	var parts = []
	for key in bay.bag: parts.append("%d× %s"%[bay.level(key),Bay.ITEMS[key]])
	return "Golfbag · "+(" · ".join(parts) if parts else "leer")

func decision(status):
	var choices = options()
	var id = choices[cursor]
	var label = ""
	if needs_choice():
		hud.text = "Erschöpft · Einen Fund retten · "+names(bay.finds)
		label = Bay.FINDS[id.get_slice(":",0)]+" retten"
	elif bay.result=="route":
		hud.text = status+"\nHeimkehr sichert alles + Bonus. Schrottküste mit Goldkern (Wert 4) und Upgrade · Ausdauer → %d (+5, max. 10). Bei Erschöpfung nur ein Fund."%mini(10,bay.stamina+5)
		label = "Heimkehr + Bonus" if id=="home" else "Weiterziehen"
	else:
		hud.text = "Upgrade bis Expeditionsende · stapelbar · "+equipment()
		label = Bay.ITEMS.get(id,"Überspringen")
	hud.text += "  "+warning
	show_action("prev","LB ‹")
	show_action("hit","A %d/%d · %s"%[cursor+1,choices.size(),label])
	show_action("next","› RB")
	show_action("back","B Menü")

func adjust(value,title):
	if title=="Meer": board.ambient.volume_db = linear_to_db(maxf(0.00001,value/100.0))
	else: board.volume = value/100.0

func refresh():
	if graphics:
		hud.clip_text = false
		hud.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lab.visible = paused and bay!=null
		if lab.visible:
			assist_buttons.Wiederholen.disabled = before_shot.is_empty()
			for key in ["Ball","Gegner"]: assist_buttons[key].disabled = bay.state!=Bay.State.AIM
			assist_buttons.Tempo.text = "Tempo %.1f"%board.sensitivity
			assist_buttons.Neigung.text = "Neigung %d°"%board.base_pitch
			assist_buttons.Physik.disabled = bay.state!=Bay.State.AIM or bay.result!=""
			assist_buttons.Physik.text = ["A · B81","B · Erdig","C · Arcade"][bay.preset]
			assist_buttons.Linie.text = "Linie "+"ABC"[board.guide]
		mixer.visible = paused
		vitals.visible = bay!=null and not paused and not bay.result
		if vitals.visible:
			vitals.queue_redraw()
			stamina_text.text = "Ausdauer ∞    " if bay.free_stamina else "Ausdauer %d    "%bay.stamina+("Wasser −1  " if bay.water_cost else "")
			energy_text.text = "Energie ∞" if bay.chain.free_energy else "Energie %d"%bay.chain.energy
			for id in controls:
				controls[id].icon_alignment = HORIZONTAL_ALIGNMENT_LEFT
				controls[id].add_theme_constant_override("icon_max_width",20 if size.x<730 else 26)
	for b in controls.values(): b.hide()
	board.trail = []
	board.queue_redraw()
	meter.visible = bay != null and not paused and not bay.result and (bay.state==Bay.State.AIM or (graphics and bay.state==Bay.State.ROLL))
	meter.value = board.power_fraction*100
	board.set_process_input(not paused)
	if paused:
		if graphics and bay and bay.state==Bay.State.AIM: update_preview()
		hud.text = "Pause · Nordweg oder Steg? Muschel finden und einlochen.   "+warning
		if using_pad: hud.text += "  Options Weiter · B/○ Menü" if bay else "  B/○ Menü"
		if bay: show_action("pause","Weiter")
		if bay and combat:
			hud.text = "Pause · Gold links treffen · B Menü (letzter Ruhepunkt) "+warning
			if multi: hud.text += "\n"+equipment()
			if graphics and bay.practice: hud.text = "TEST · Ohne Speicherung und Belohnungen bis zum Verlassen"
			elif graphics: hud.text = "Pause · Wiederholen, Ball und Gegner deaktivieren das Speichern."
			if not bay.practice: show_action("abort","Y Abbruch · Funde weg")
		show_action("back","Zum Menü")
		return
	if bay.practice and bay.result and not options():
		hud.text = "TEST beendet · Keine Speicherung oder Belohnung"
		show_action("back","Zum Menü")
		return
	var status = "Ausdauer %d   Energie %d   Muschel %d/1"%[bay.stamina,bay.chain.energy,int(bay.found)]
	if combat:
		status = "Ausdauer %d · Energie %d · Ungesichert %s"%[bay.stamina,bay.chain.energy,names(bay.finds)]
		if multi and options():
			decision(status)
			if bay.practice: hud.text = "TEST · "+hud.text
			return
		if bay.result:
			var title = {"empty":"Erschöpft","main.v1":"Hauptloch","side.v1":"Nebenloch"}[bay.result]
			var kills = bay.defeated+int(bay.crab.hp==0)
			hud.text = ("Wasser −1 · " if bay.water_cost else "")+"%s · Besiegt %d/%d · Gefunden %s · %s %s "%[title,kills,bay.visited.size(),names(bay.finds),"Gerettet" if bay.result=="empty" else "Gesichert",names(bay.secured)]+warning
			if multi:
				var lost = bay.finds.filter(func(key): return key not in bay.secured)
				var route = " → ".join(bay.visited.map(func(key): return Bay.ZONES[key].name))
				hud.text = route+" · "+hud.text+" · Verloren "+names(lost)+"\n"+equipment()
			show_action("back","Zum Menü")
			if needs_choice():
				for i in bay.finds.size():
					show_action(["first","second"][i],["X ","Y "][i]+Bay.FINDS[bay.finds[i]]+" retten")
			else: show_action("new","A Neue Bucht")
			return
	if bay.result:
		var outcome = {"main.v1":"Hauptloch","side.v1":"Nebenloch · sicher","empty":"Erschöpft"}[bay.result]
		hud.text = outcome+(" · Geborgen " if bay.result!="empty" else " · Gefunden ")+str(int(bay.found))+" · Rest-Ausdauer "+str(bay.stamina)+" "+warning
		show_action("back","Zum Menü")
		if using_pad: hud.text += "  A/× Neu · B/○ Menü"
		show_action("new","Neue Bucht")
		return
	if graphics: status = "Funde · "+names(bay.finds)
	hud.text = (("Wanderflut %d · "%bay.seed_id if tide else "")+Bay.ZONES[bay.zone].name+" · "+equipment()+"\n" if multi else "Gezeitenbucht   ")+status+" "+warning
	if bay.state==Bay.State.AIM:
		if using_pad: hud.text += "  Stick Ziel · LT/RT Kraft · ✚ Fein · LB/RB Club · A/× Schlag"
		var selected = Bay.CLUBS.keys()[club]
		for id in Bay.CLUBS:
			var spec = Bay.CLUBS[id]
			show_action(id,("• " if id==selected else "")+spec[0]+" "+str(spec[1]),bay.free_stamina or spec[1]<=bay.stamina)
		update_preview()
		show_action("hit","Abschlag",not board.trail.is_empty())
	elif using_pad: hud.text += "  X/□ Bremse · Y/△ Schub"
	for id in bay.chain.skills: show_action(id,bay.chain.cfg.skills[id].name+(" "+str(int(bay.chain.cfg.skills[id].cost)) if graphics else ""),bay.chain.can(bay,id))
	show_action("pause","Options" if using_pad else "Pause")
	if graphics:
		if bay.state==Bay.State.AIM: show_action("center","\nUmsehen")
		hud.text = "TEST · kein Speichern" if bay.practice else "Funde · "+names(bay.finds)+"  "+warning
		meter.get_child(0).text = "  Kraft" if bay.state==Bay.State.AIM else "  Schlag"
		var cost = Bay.CLUBS.values()[club][1]
		controls.hit.text = "Zu teuer −%d"%cost if cost>bay.stamina and not bay.free_stamina else ("Abschlag ∞" if bay.free_stamina else "Abschlag  −%d"%cost)
		queue_sort()

func update_preview():
	meter.value = board.power_fraction*100
	board.trail = bay.predict(Bay.CLUBS.keys()[club],board.direction,board.power_fraction,graphics,graphics,true)
	controls.hit.disabled = board.trail.is_empty()
	board.queue_redraw()

func layout_overlay():
	if not vitals.visible or options(): return
	# Only the world extends through the harbor's safe area.
	board.position = -global_position
	board.size = get_viewport_rect().size.max(size)
	vitals.position = Vector2(4,2)
	vitals.size = vitals.get_combined_minimum_size()
	hud.position = Vector2(size.x-250,4)
	hud.clip_text = true
	hud.size = Vector2(185,24)
	hud.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	meter.position = Vector2(4,size.y-77)
	meter.size = Vector2(208,22)
	row.position = Vector2(0,size.y-46)
	row.size = Vector2(size.x,46)
	layout_buttons()

func layout_buttons():
	if not vitals.visible or options(): return
	var x = 0
	for id in Bay.CLUBS:
		var button = controls[id]
		button.position = Vector2(x,0)
		button.size = Vector2(86,46)
		x += button.size.x+4
	controls.center.position = Vector2(size.x-68,48)-board.position
	controls.center.size = Vector2(68,46)
	controls.pause.position = Vector2(size.x-60,46-size.y)
	controls.pause.size = Vector2(60,46)
	controls.hit.position = Vector2(size.x-112,0)
	controls.hit.size = Vector2(112,46)
	for i in bay.chain.skills.size():
		var button = controls[bay.chain.skills[i]]
		button.position = Vector2(size.x-112, -52*(i+1))
		button.size = Vector2(112,46)

func draw_vitals():
	if not bay: return
	for item in [[stamina_text,bay.stamina/10.0],[energy_text,float(bay.chain.energy)/bay.chain.value("capacity")]]:
		var label = item[0]
		var track = Rect2(label.position.x,27,92,6)
		vitals.draw_rect(track.grow(2),Color("092e38cf"))
		track.size.x *= clampf(item[1],0,1)
		vitals.draw_rect(track,label.get_theme_color("font_color"))
