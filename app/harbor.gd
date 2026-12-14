extends MarginContainer

const Run = preload("res://app/run.gd")
const Saves = preload("res://app/save_repository.gd")
const Legacy = preload("res://app/hole_checkpoint.gd")
const Board = preload("res://app/pull_aim.gd")
const Marker = preload("res://app/marker.gd")
var repo := Saves.new()
var run
var board
var column := VBoxContainer.new()
var row
var gear := ""
var key := 0
var build := "%s · Build %s" % [ProjectSettings.get_setting("application/config/version"),ProjectSettings.get_setting("application/config/build_number")]
var action
var angle
var power
var hud
var old
var pending := false
const Trial = Run.Trial
var comparison_start := false

const LegacyUI = preload("res://app/main.gd")
var fx := preload("res://app/feedback.gd").new()
var screen := "menu"
var previous := Vector2.ZERO
var transient := false
var stats
var metrics_enabled := bool(ProjectSettings.get_setting("application/config/test_metrics",false))
const Compare=preload("res://app/comparison.gd")
const Map=preload("res://app/run_map.gd")
var aim_state=preload("res://app/aim_state.gd").new()
var hints=preload("res://app/hints.gd").new()
var hint_button
var hint_id=""
var planned=""
var aim_course=0
var map_info
var layout_note
var map_view
var map_plan_button
var top_row
var hud_dirty=false
var saved_aim := Vector2(-12.3,60.6)

func _ready():
	add_child(fx)
	resized.connect(update_insets)
	update_insets()
	column.alignment = BoxContainer.ALIGNMENT_CENTER
	var theme_ui := Theme.new()
	theme_ui.default_font_size = 15
	for mode in ["normal","pressed","hover","focus","disabled"]:
		var box := StyleBoxFlat.new()
		box.bg_color = Color({"normal":"235360","pressed":"187965","hover":"276d72","disabled":"153641","focus":"00000000"}[mode])
		box.set_corner_radius_all(9)
		box.content_margin_left = 9
		box.content_margin_right = 9
		if mode=="focus":
			box.border_color = Color("#ffda8b")
			box.set_border_width_all(2)
		theme_ui.set_stylebox(mode,"Button",box)
	theme_ui.set_color("font_color","Label",Color("#fff0cf"))
	theme = theme_ui
	add_child(column)
	menu()
	if metrics_enabled: stats = preload("res://app/run_metrics.gd").new()
	print("GOLF_PROBE_READY ",build)
	# Only the update fixture provides this sentinel. Record what the menu rendered.
	if Marker.read()=="0.0.0 · 1":
		var receipt = FileAccess.open("user://menu-update.txt",FileAccess.WRITE)
		if receipt:
			for child in column.get_children():
				if child is Label: receipt.store_line(child.text)

func clear():
	hud_dirty=false
	hint_button=null
	top_row=null
	hint_id=""
	board = null
	row = null
	action = null
	for child in column.get_children():
		column.remove_child(child)
		child.queue_free()

func line(text: String, font := 16):
	var label := Label.new()
	label.text = text
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size",font)
	column.add_child(label)
	return label

func bar():
	row = HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	column.add_child(row)

func button(title: String, callback: Callable):
	var b := Button.new()
	b.text = title
	b.custom_minimum_size = Vector2(48,44)
	b.pressed.connect(invoke.bind(callback))
	row.add_child(b)
	if not get_viewport().gui_get_focus_owner():
		b.grab_focus()
	return b

func invoke(callback):
	if pending:
		return
	pending = true
	callback.call()
	await get_tree().process_frame
	pending = false

func menu():
	comparison_start = false
	screen = "menu"
	clear()
	run = repo.resume()
	var art = preload("res://app/harbor_art.gd").new()
	art.reduced = fx.reduced
	column.add_child(art)
	line("Hafengrün",32)
	line(build+(" · Marke "+Marker.read() if Marker.read() else ""),13)
	if repo.warning:
		line(repo.warning)
	bar()
	if run:
		button("Fortsetzen",play)
	button("Neue Hafenrunde",request_new)
	button("Build-Test · 17",request_trial)
	bar()
	button("Chain Reaction · Experiment",chain_home)
	bar()
	button("Übungsplatz",practice.bind(false))
	button("Einstellungen",settings.bind(false))
	if Legacy.restore():
		button("Alte Runde",practice.bind(true))

func practice(legacy):
	screen = "practice"
	clear()
	old = preload("res://app/main.tscn").instantiate()
	if not legacy:
		old.checkpoint_path = ""
	old.size_flags_vertical = SIZE_EXPAND_FILL
	column.add_child(old)
	bar()
	button("Zum Menü",menu)

func request_trial():
	comparison_start = true
	request_new()

func setup(seed_value):
	if comparison_start:
		screen = "setup"
		clear()
		key = int(Trial.Data.data.seed)
		line("Build-Test · Seed 17",24)
		line("Vier Bahnen · identische Funde · erster Umbau nach dem Grün",15)
		for id in Trial.Data.data.gear:
			bar()
			var b = button(Trial.Data.data.gear[id],contracts.bind(id))
			b.custom_minimum_size.x = 186
			var desc = Label.new()
			desc.text = {"pilot":"Unter 18 m/s +25 % Reibung · Zielboje", "rebound_ball":"95 % Bande · 1 Abprall sichtbar","brake_glove":"Bremse auf 27 % · einmal pro Bahn"}[id]
			desc.add_theme_font_size_override("font_size",14)
			desc.custom_minimum_size.x = 310
			row.add_child(desc)
		bar()
		button("Zurück",menu)
		return
	screen = "setup"
	clear()
	key = seed_value
	line("Hafenrunde · Startausrüstung",24)
	if run and run.s.key==key and run.s.phase in ["VICTORY","DEFEAT"]:
		line("Letzter Versuch · "+route_label()+" · "+("Sieg" if run.s.phase=="VICTORY" else "Abbruch" if run.s.abandoned else "Schläge aufgebraucht"),14)
	line("Handschuh · 1× pro Bahn auf 27 % Tempo bremsen · Bande 75 %",14)
	line("Ball · keine Bremse · Bande 95 % · 1 Abprall sichtbar (bis 25 m)",14)
	line("Bande = Resttempo senkrecht zur Wand. Vorschau nur an festen Banden.",14)
	bar()
	button("Bremshandschuh",contracts.bind("brake_glove"))
	button("Abprall-Ball",contracts.bind("rebound_ball"))
	bar()
	button("Zurück",menu)

func contracts(id):
	screen = "setup"
	clear()
	gear = id
	line("Freiwilliger Auftrag",24)
	line("Zone · Ball darin stoppen    /    Hafenmeister · im Einlochschlag über Bande",14)
	bar()
	button("Ohne Auftrag",begin.bind(""))
	button("+2 Münzen",begin.bind("zone.coins"))
	button("+1 Schlag",begin.bind("zone.stroke"))
	bar()
	button("Hafenmeister · Über Bande einlochen +2 Münzen",begin.bind("master"))

func begin(id):
	saved_aim = Vector2(-12.3,60.6)
	aim_course=1
	selected=0
	planned=""
	run = Run.new()
	if (run.start_trial(gear,id) if comparison_start else run.start(key,gear,id)):
		save()
		play()

func save():
	if run and run.chain:
		if not run.chain.sandbox and not cr_repo.save(run): pulse("Experiment konnte nicht gespeichert werden")
		return
	if not repo.save(run):
		repo.warning = "Speichern fehlgeschlagen"
		pulse(repo.warning)

func play():
	screen = "game"
	clear()
	var s = run.s
	comparison_start = run.trial != null
	if s.phase in ["FIRST","HALT","MANEUVER","BUOY"]:
		trial_offers()
		return
	if s.phase in ["VICTORY","DEFEAT"]:
		screen = "result"
		line("Sieg" if s.phase=="VICTORY" else ("Abgebrochen" if s.abandoned else "Keine Schläge mehr"),26)
		line("Seed %d · %d Abschläge · %d Münzen übrig" % [s.key,s.shots,s.coins])
		line(route_label()+"   /   "+build_label(),14)
		if s.course==4: line("Vor der Schleuse · %d Abschläge · %d Schläge übrig" % [shots_before_boss(),s.boss_entry],14)
		if s.phase=="DEFEAT" and not s.abandoned: line(lessons(),15)
		bar()
		if not run.trial: button("Neue Runde",setup.bind(randi()))
		button("Gleiche Runde",setup.bind(s.key))
		button("Menü",menu)
		return
	if s.phase in ["SHOP","CHEST","REWARD"]:
		offers()
		return
	if s.phase=="CONTRACT":
		line("Zusatzauftrag · "+("Werft" if s.route=="shop" else "Lagune"),22)
		line("Zone · darin stoppen    /    Hafenmeister · beim Einlochen über Bande",14)
		if "cash" in s.items and s.rules>=2: line("Auftragsbonus · bei Erfolg zusätzlich +1 Schlag",14)
		bar()
		button("Ohne",choose.bind(""))
		button("Zone · +1 Schlag",choose.bind("zone.stroke"))
		bar()
		var job=run.plan.contracts[2]
		button(job_text(job),choose.bind(job))
		bar()
		button("Karte",show_map)
		button("Ausrüstung",equipment)
		button("Pause",pause_game)
		return
	if aim_course!=s.course:
		aim_course=s.course
		saved_aim=Vector2(0,55)
	bar()
	top_row=row
	hud=Label.new()
	hud.size_flags_horizontal=SIZE_EXPAND_FILL
	hud.add_theme_font_size_override("font_size",14)
	hud.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	row.add_child(hud)
	button("Karte",show_map)
	button("Golfbag" if run.trial else "Ausrüstung · %d" % s.items.size(),equipment)
	board = Board.new()
	board.hole = run.hole
	board.metrics=stats
	board.planned=planned
	board.size_flags_vertical = SIZE_EXPAND_FILL
	column.add_child(board)
	if s.phase=="PLANNING":
		board.hole = Run.Hole.new()
		board.set_process_input(false)
		board.power_fraction = 0.0
		hud.text = "Halt · Vorschau Kai   /   %d Schläge · %d Münzen" % [s.strokes,s.coins]
		layout_note=line("",14)
		preview(selected)
		line("Shop → Werft · einziger Einkauf    /    Truhe → Lagune · %d Münzen ungenutzt" % s.coins,14)
		show_hint(["coins","kai"])
		bar()
		for i in 3:
			button(["Keine","Flach","Steil"][i],preview.bind(i))
		button("Zum Kai",depart).grab_focus()
		button("Pause",pause_game)
		return
	if run.hole.boss:
		line("1 · Kugel zur Platte zurückspielen oder über Bande zur Platte    2 · Einlochen" if s.armor else "Schleuse offen · Jetzt einlochen!",14)
		show_hint(["boss","dynamic"])
	elif s.course==2:
		line("Shop oben · einziger Einkauf    /    Truhe unten · %d Münzen ungenutzt" % s.coins,14)
		show_hint(["kai","coins"])
	else:
		var job=run.hole.contract_id
		var next=route_hint()
		if s.course==3 and s.reserve()<=3: next="Schleuse · mind. 2 Schläge, besser 4"
		line(("Erfüllt · " if run.hole.paid else "")+job_text(job)+"   /   "+next,14)
		var ids=["pull","brake" if run.hole.brake_ready and (not run.trial or run.trial.roll==Trial.BRAKE) else ""]
		if job!="": ids.push_front("master" if job=="master" else "zone")
		show_hint(ids)
	bar()
	angle = slider(-180,180,saved_aim.x,0)
	caption("Kraft")
	power = slider(1,100,saved_aim.y,0)
	action = button("Abschlagen",strike)
	button("Pause",pause_game)
	board.pull_started.connect(begin_drag)
	board.pull_finished.connect(end_drag)
	board.aim_changed.connect(aim)
	angle.value_changed.connect(update_aim)
	power.value_changed.connect(update_aim)
	update_aim(0)
	action.grab_focus()

func caption(text):
	var label = Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size",13)
	row.add_child(label)

func slider(lo,hi,value,step_size):
	var control := HSlider.new()
	control.min_value = lo
	control.max_value = hi
	control.step = step_size
	control.value = value
	control.custom_minimum_size = Vector2(64,44)
	control.scrollable=false
	control.size_flags_horizontal = SIZE_EXPAND_FILL
	row.add_child(control)
	return control

func aim(dir,fraction):
	apply_aim(rad_to_deg(dir.angle()),fraction*100)

func update_aim(_v):
	apply_aim(angle.value,power.value)

func apply_aim(degrees,strength):
	var start=Time.get_ticks_usec()
	aim_state.set_aim(degrees,strength,run.hole.drag)
	if run.trial: aim_state.distance = run.trial.distance(run.hole,aim_state.direction,aim_state.speed/Run.Hole.SPEED).x
	angle.set_value_no_signal(180 if degrees==180 else aim_state.degrees)
	power.set_value_no_signal(aim_state.strength)
	board.direction=aim_state.direction
	board.power_fraction=aim_state.speed/Run.Hole.SPEED
	saved_aim=Vector2(aim_state.degrees,aim_state.strength)
	hud_dirty=true
	board.queue_redraw()
	if stats: stats.measure("input",start)

func update_hud():
	var start=Time.get_ticks_usec()
	hud_dirty=false
	if run.chain:
		chain_hud()
		return
	var s=run.s
	var wallet=" · %d Münzen" % s.coins if s.course<=2 else ""
	var ability=""
	if s.gear=="brake_glove": ability=" · Bremse "+("1" if run.hole.brake_ready else "0")
	if run.trial:
		ability = ""
		if run.trial.roll: ability += " · "+roll_title()+(" 1" if run.hole.brake_ready else " 0")
		if run.trial.ready: ability += " · Boje "+("%d m" % run.trial.range_m if run.trial.range_m else "aus")
		if run.trial.boost(board.power_fraction): ability += " · +8 m/s"
	if "ring" in s.items and not s.rescued: ability+=" · Ring"
	hud.text="%d/4 %s · %d Schläge%s%s
%.2f°   /   %.2f %% Kraft   /   %.1f m frei" % [s.course,Run.Hole.Courses.data[run.hole.course].name,s.strokes,wallet,ability,aim_state.degrees,aim_state.strength,aim_state.distance]
	if run.trial:
		hud.text = "%d/4 · %d Schläge%s%s\n%.2f°   /   %.2f %% Kraft   /   %.1f m frei" % [s.course,s.strokes,wallet,ability,aim_state.degrees,aim_state.strength,aim_state.distance]
	if stats: stats.measure("hud",start)

func adjust(delta):
	if run.s.phase in ["AIM","BOSS"]: apply_aim(aim_state.degrees+delta,aim_state.strength)

func choose(id):
	if run.decide(id):
		hints.finish(hint_id)
		if Run.Rules.data.stock.has(id): fx.tone(780)
		save()
		play()

func strike():
	if run.chain:
		if board.pointer==Board.NONE and run.s.phase=="AIM" and run.shoot(board.direction,board.power_fraction):
			cr_seen = 0
			for b in cr_controls:
				if b is Button: b.disabled = true
				else: b.editable = false
			chain_hud()
		return
	if transient: return
	if run.s.phase=="ROLLING":
		if (run.activate_ability(run.trial.roll) if run.trial else run.brake()):
			fx.tone(95)
			if not run.trial: pulse("Präzisionshandschuh · Bremse verbraucht" if "precision" in run.s.items else "Bremse verbraucht")
	elif board.pointer == Board.NONE:
		save()
		if not run.shoot(board.direction,board.power_fraction): return
		hints.finish(hint_id)
		hud_dirty=false
		if hint_button: hint_button.disabled=true
		for b in top_row.get_children():
			if b is Button: b.disabled=true
		fx.tone(170)
		hud.text = "Noch %d Schläge" % run.s.strokes
	if run.s.phase=="ROLLING":
		for c in row.get_children():
			if c is Slider:
				c.editable = false
			elif c is Button:
				c.disabled = c!=action or not run.hole.brake_ready
		action.text = (roll_title() if run.trial else "Bremsen") if run.hole.brake_ready else "Rollt …"

func _physics_process(_dt):
	if not run or run.s.phase!="ROLLING" or transient: return
	var h = run.hole
	var banks = h.banks
	var armor = h.boss and h.boss.armored
	var prior_events=run.s.events.size()
	var pos = h.ball
	var velocity = h.velocity
	var active := 2 if h.boss and h.boss.active else 1
	var count = h.events.size()
	var start = Time.get_ticks_usec()
	run.tick()
	if run.chain:
		chain_feedback()
		board.queue_redraw()
		if run.s.phase!="ROLLING":
			save()
			chain_play()
		else: chain_hud()
		return
	if run.trial and run.trial.notices:
		hud.text = "%d Schläge · " % run.s.strokes + " + ".join(run.trial.notices)
		run.trial.notices.clear()
	if stats: stats.record(Time.get_ticks_usec()-start,active,maxi(h.events.size()-count,h.banks-banks))
	board.queue_redraw()
	if h.banks>banks:
		fx.tone(330)
		if not fx.reduced: board.flash()
	if armor and not h.boss.armored:
		fx.tone(990)
		pulse("Schleuse offen!")
	if run.s.phase!="ROLLING":
		if run.trial and run.trial.last and prior_events==run.s.events.size():
			pulse(" · ".join(run.trial.last))
		save()
		transient = true
		if h.lip_out and h.state!=Run.Hole.State.HOLED: pulse("Lochkante · Weniger Kraft versuchen")
		if h.state==Run.Hole.State.HOLED:
			fx.tone(520)
			if not fx.reduced:
				board.start_drop(pos,velocity)
				await board.drop_finished
		if prior_events<run.s.events.size():
			show_events(run.s.events.slice(prior_events))
		transient = false
		play()

var selected := 0
func preview(i):
	selected = i
	board.hole.configure("quay",0,i)
	board.preview=i
	layout_note.text=["Keine Zusatzbande · freie Linie zum Shop","Flache Bande · direkter Weg zum Shop blockiert","Steile Bande · direkter Weg zum Shop blockiert"][i]
	board.queue_redraw()

func depart():
	choose(str(selected))

func route_label():
	return {"shop":"Shop → Werft","chest":"Truhe → Lagune","":"Hafengrün → Kai"}[run.s.route]

func build_label():
	var parts = [Trial.Data.data.gear[run.s.gear]]
	for id in run.s.items: parts.append(Compare.title(run.s,id))
	return " · ".join(parts)

func update_insets() -> void:
	var insets := Rect2i()
	if OS.get_name() in ["iOS", "Android"]:
		var physical := DisplayServer.screen_get_size()
		var safe := DisplayServer.get_display_safe_area()
		if physical.x > 0 and physical.y > 0 and safe.size.x > 0 and safe.size.y > 0:
			var ratio := get_viewport_rect().size / Vector2(physical)
			insets.position = Vector2i((Vector2(safe.position) * ratio).ceil())
			insets.size = Vector2i((Vector2(physical - safe.end) * ratio).ceil())
	add_theme_constant_override("margin_left", maxi(12, insets.position.x))
	add_theme_constant_override("margin_top", maxi(5, insets.position.y))
	add_theme_constant_override("margin_right", maxi(12, insets.size.x))
	add_theme_constant_override("margin_bottom", maxi(5, insets.size.y))

func pulse(message):
	var label := Label.new()
	label.text = message
	label.add_theme_font_size_override("font_size",14)
	label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	label.size.x=size.x-40
	label.mouse_filter = MOUSE_FILTER_IGNORE
	label.add_theme_color_override("font_color",Color("#ffe29d"))
	label.add_theme_color_override("font_outline_color",Color("#0c3439"))
	label.add_theme_constant_override("outline_size",5)
	label.set_anchors_preset(Control.PRESET_CENTER_TOP)
	add_sibling(label)
	label.position = Vector2(20,48)
	var tween := label.create_tween()
	if not fx.reduced: tween.tween_property(label,"position:y",27,0.45)
	tween.tween_interval(1.4)
	tween.tween_callback(label.queue_free)

func request_new():
	if not run:
		setup(randi())
		return
	confirm(true)

func confirm(restart):
	clear()
	screen = "confirm"
	line("Laufende Hafenrunde wirklich abbrechen?",21)
	bar()
	button("Abbrechen und neu starten" if restart else "Runde beenden",abandon.bind(restart))
	button("Weiterspielen",play).grab_focus()

func abandon(restart):
	if run.abandon():
		save()
		if restart: setup(randi())
		else: menu()

func pause_game():
	if transient or run.s.phase=="ROLLING": return
	clear()
	screen = "pause"
	line("Hafenrunde   ·   Seed %d" % run.s.key,22)
	line(route_label()+"   /   "+build_label())
	line(route_hint())
	bar()
	button("Fortsetzen",play)
	button("Karte",show_map)
	button("Ausrüstung",equipment)
	button("Einstellungen",settings.bind(true))
	button("Menü",menu)
	bar()
	button("Runde abbrechen",confirm.bind(false))

func route_hint():
	return ["Halt → Kai","Shop → Werft  /  Truhe → Lagune","Fund → Schleuse","Schleuse"][run.s.course-1]

func settings(paused):
	clear()
	screen = "options" if paused else "settings"
	line("Einstellungen",24)
	bar()
	button("Bewegung · "+("reduziert" if fx.reduced else "normal"),toggle.bind(true,paused))
	button("Vibration · "+("an" if fx.vibration else "aus"),toggle.bind(false,paused))
	bar()
	button("Hilfe",help_page.bind(paused))
	button("Tipps zurücksetzen",reset_hints)
	bar()
	if stats: button("Testprotokoll",metrics.bind(paused))
	button("Zurück",pause_game if paused else menu)

func toggle(motion,paused):
	if motion: fx.reduced = not fx.reduced
	else: fx.vibration = not fx.vibration
	fx.store()
	settings(paused)

func begin_drag():
	previous = Vector2(angle.value,power.value)
	action.disabled = true

func end_drag(cancelled):
	if cancelled:
		apply_aim(previous.x,previous.y)
	action.disabled = false
	if not cancelled and hint_button and hint_id in ["","pull","stop","bank","cup","rim","dynamic"]:
		hints.finish(hint_id)
		set_hint([board.Preview.predict(run.hole,board.direction,board.power_fraction).kind])

func _notification(what):
	if what==NOTIFICATION_APPLICATION_PAUSED and run and run.s.phase!="ROLLING":
		save()

func _input(event):
	if transient:
		get_viewport().set_input_as_handled()
		return
	var pad := event is InputEventJoypadButton
	if (event is InputEventKey and event.pressed and event.keycode==KEY_ESCAPE) or event.is_action_pressed("ui_cancel") or (pad and event.pressed and event.button_index in [JOY_BUTTON_START,JOY_BUTTON_B]):
		get_viewport().set_input_as_handled()
		if screen=="bag":
			chain_play()
			return
		if screen=="game" and run.chain:
			if run.s.phase!="ROLLING": chain_home()
			return
		match screen:
			"game": pause_game()
			"pause","confirm","info": play()
			"options": pause_game()
			_: menu()
		return
	if pad and event.pressed and event.button_index==JOY_BUTTON_A and (screen!="game" or not action):
		var focus = get_viewport().gui_get_focus_owner()
		if focus is Button and not focus.disabled and screen!="practice":
			get_viewport().set_input_as_handled()
			focus.pressed.emit()
		return
	if screen!="game" or not action or board.pointer!=Board.NONE: return
	if event is InputEventJoypadMotion and event.axis in [JOY_AXIS_LEFT_X,JOY_AXIS_LEFT_Y]:
		get_viewport().set_input_as_handled()
		if run.s.phase=="ROLLING": return
		var stick := Vector2(Input.get_joy_axis(event.device,JOY_AXIS_LEFT_X),Input.get_joy_axis(event.device,JOY_AXIS_LEFT_Y))
		if stick.length()>0.22: angle.value = rad_to_deg(board.unproject_direction(stick).angle())
		return
	if not pad: return
	get_viewport().set_input_as_handled()
	if not event.pressed: return
	if run.s.phase=="ROLLING":
		if run.chain:
			var id = {JOY_BUTTON_X:"brake",JOY_BUTTON_A:"boost",JOY_BUTTON_Y:"core",JOY_BUTTON_LEFT_SHOULDER:"magnet",JOY_BUTTON_RIGHT_SHOULDER:"jump",JOY_BUTTON_DPAD_UP:"steer"}.get(event.button_index,"")
			if id: chain_action(id)
		elif event.button_index==JOY_BUTTON_X: strike()
		return
	if run.chain and event.button_index in [JOY_BUTTON_X,JOY_BUTTON_Y]:
		if run.s.rules==6: bag()
		return
	match event.button_index:
		JOY_BUTTON_A: strike()
		JOY_BUTTON_Y: show_map()
		JOY_BUTTON_X: equipment()
		JOY_BUTTON_DPAD_LEFT: adjust(-0.2)
		JOY_BUTTON_DPAD_RIGHT: adjust(0.2)
		JOY_BUTTON_DPAD_UP: power.value += 0.5
		JOY_BUTTON_DPAD_DOWN: power.value -= 0.5

func _process(_dt):
	if stats: stats.sample()
	if hud_dirty: update_hud()

func metrics(paused):
	clear()
	var report = stats.report(build,run.s.key if run else key)
	line("Testvariante · lokale Messung",21)
	line(report,13)
	bar()
	button("Kopieren",copy_report.bind(report))
	button("Zurück",settings.bind(paused))

func copy_report(report):
	DisplayServer.clipboard_set(report)
	pulse("Protokoll kopiert")

func job_text(id):
	var late=run.s.course>=3 or run.s.phase=="CONTRACT"
	var extra="3 statt 2 Angebote" if run.can_expand() else "+1 Schlag"
	match id:
		"zone.stroke": return "Zone · +1 Schlag"
		"zone.coins": return "Zone · "+(extra if late and run.s.rules>=2 else "+2 Münzen")
		"master": return "Über Bande einlochen · "+("+1 Schlag und "+extra if late and run.s.rules>=2 else "+2 Münzen")
	return "Freies Spiel"

func offers():
	var s=run.s
	var shop=s.phase=="SHOP"
	var heading="Shop · %d Münzen · %d Schläge" % [s.coins,s.strokes] if shop else "Truhe · einen Fund wählen"
	if s.phase=="REWARD": heading="Schleuse · "+s.preparation()
	line(heading,16)
	if shop:
		line("Letzte Gelegenheit · Reserve kaufen!" if s.strokes<=3 and "stroke" in s.offers and s.coins>0 else "Einziger Shop · Mehrfachkauf möglich",14)
	else: show_hint(["fund"])
	var ids=s.offers.duplicate()
	if shop and "stroke" in ids:
		ids.erase("stroke")
		ids.push_front("stroke")
	var first
	for id in ids:
		bar()
		var cost=Run.Inventory.price(s,id)
		var limit=id=="stroke" and s.strokes>=Run.Rules.data.cap
		var amount="Limit 12" if limit else ("1 Münze" if cost==1 else "%d Münzen" % cost if shop else "Gratis")
		var b=button(Compare.title(s,id)+" · "+amount,choose.bind(id))
		b.disabled=limit or cost>s.coins
		b.custom_minimum_size.x=244
		b.add_theme_font_size_override("font_size",14)
		if first==null and not b.disabled: first=b
		var detail=button(Compare.describe(s,id)+"  ›",compare.bind(id,0))
		detail.size_flags_horizontal=SIZE_EXPAND_FILL
		detail.add_theme_font_size_override("font_size",13)
		detail.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		if id in Compare.MODS:
			detail.text="Dauerhaft · "+detail.text
		elif id=="cash" and s.rules>=2 and shop and "stroke" in ids:
			detail.text="Risiko · Reserve sicher, Bonus nur bei Erfolg  ›"
		if shop and cost<=s.coins and not limit: b.text+=" → %d übrig" % (s.coins-cost)
	bar()
	if shop: button("Verlassen",choose.bind("leave"))
	elif s.rules>=2: button("Fund ablehnen",choose.bind("decline"))
	button("Karte",show_map)
	button("Ausrüstung",equipment)
	button("Pause",pause_game)
	if first: first.grab_focus()

func compare(id,example):
	clear()
	screen="info"
	var s=run.s
	line(Compare.title(s,id)+"   /   "+Compare.category(id),19)
	line(Compare.describe(s,id),15)
	line(Compare.detail(id) if s.rules>=2 or id!="cash" else "Regeln der Hafenrunde 0.9",14)
	if id in Compare.MODS:
		var demo=Compare.new()
		demo.compare(run,id,example)
		column.add_child(demo)
		line("Creme · bisher    /    Gold · nach Annahme    /    gleicher Schlag",13)
		bar()
		for i in 3: button(["Nächste Bahn","Kurzer Putt","Bande"][i],compare.bind(id,i))
	bar()
	var cost=Run.Inventory.price(s,id)
	button("Zurück",play).grab_focus()
	var buy=button("Kaufen · %d → %d Münzen" % [s.coins,s.coins-cost] if cost<=s.coins and cost>0 else "Zu wenig Münzen" if cost>0 else "Annehmen",choose.bind(id))
	buy.disabled=cost>s.coins or (id=="stroke" and s.strokes>=Run.Rules.data.cap)

func roll_title():
	var t = run.trial
	if not t.roll: return "–"
	if t.roll == Trial.RUDDER: return "Ruder " + ("←" if t.side < 0 else "→")
	return Trial.Data.data.abilities[t.roll].name

func trial_offers():
	var s = run.s
	line({"FIRST":"Am Tee · ein Gratisfund","HALT":"Planungshalt · ein Gratisfund","MANEUVER":"Eine Rolltaste · einmal pro Bahn","BUOY":"Vorbereitung · Zielboje"}[s.phase],21)
	if s.phase == "BUOY":
		line("Vor dem Schlag im Golfbag die Entfernung wählen. Die Boje liegt auf der Ziellinie. Beim Eintritt in 4 m bleiben 55 % Tempo.")
		line("Eine Ladung je Bahn. Der Abschlag verbraucht sie auch bei einem Fehlschlag.",14)
	elif s.phase == "MANEUVER":
		line("Gilt ab dem Kai. Die Ruderseite wählst du vor dem Schlag im Golfbag.",14)
	else:
		line("Seed 17 · "+Trial.Data.data.gear[s.gear]+" · Wirkung bleibt bis zum Ende der Runde",14)
	for id in s.offers:
		bar()
		var a = Trial.Data.data.abilities.get(id)
		var text = ""
		if a: text = a.name+"   ·   "+a.text
		elif id in ["equip_buoy","skip"]: text = "Zielboje ausrüsten" if id=="equip_buoy" else "Ohne Boje weiter"
		else: text = Compare.title(s,id)+"   ·   "+Compare.describe(s,id)
		if id=="compass" and s.gear=="rebound_ball":
			text = "Bandenkompass · zwei Abpraller statt einem, insgesamt bis 25 m"
		var b = button(text,choose.bind(id))
		b.add_theme_font_size_override("font_size",14)
		b.size_flags_horizontal = SIZE_EXPAND_FILL
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	bar()
	button("Golfbag",equipment)
	button("Pause",pause_game)

func prepare_trial(distance,side):
	if run.prepare(distance,side): save()
	play()

func example_shot():
	var t = run.trial
	var example = Vector2(-14,60)
	if run.s.course==2:
		example = Vector2(-55,80)
	elif run.s.gear=="rebound_ball":
		example = Vector2(-60,88)
	elif t.pilot:
		example = Vector2(-12.3,80)
		run.prepare(85,t.side)
	saved_aim = example
	save()
	play()
	if run.s.gear=="brake_glove": pulse("Nach etwa 0,4 s bremsen · in der Zone stoppen")

func trial_bag():
	var s = run.s
	var t = run.trial
	var aiming = s.phase in ["AIM","BOSS"]
	line("Golfbag · "+Trial.Data.data.gear[s.gear]+" · 17",20)
	var roll = roll_title() if t.roll else "Noch keine Rolltaste · Auswahl am Halt"
	if t.roll:
		roll += " · "+Trial.Data.data.abilities[t.roll].text
		if aiming: roll += " · "+("bereit" if run.hole.brake_ready else "verbraucht")
	line(roll,14)
	if t.buoy:
		line("Zielboje · "+(("aus" if not t.range_m else "%d m" % t.range_m) if t.ready else "verbraucht")+" · Eintritt in 4 m bremst auf 55 %",14)
	if t.last: line("Letzter Schlag · "+" + ".join(t.last),13)
	for id in s.items:
		var used = (id=="ring" and s.rescued) or (id=="cash" and s.paid.has("bonus"))
		line(Compare.title(s,id)+" · "+("verbraucht" if used else Compare.describe(s,id)),13)
	bar()
	if aiming and run.hole.strokes_taken==0:
		var demo = {"brake_glove":"sand","rebound_ball":"fender","pilot":"boiler"}[s.gear]
		if demo in s.items and (s.course==1 or (s.course==2 and s.layout==0 and s.gear=="rebound_ball")):
			button("Beispiel ausrichten",example_shot)
	if aiming and t.ready: button("Boje setzen",prepare_buoy)
	if aiming and t.roll==Trial.RUDDER and run.hole.brake_ready:
		button("Ruder wechseln",prepare_trial.bind(t.range_m,-t.side))
	button("Zurück",play)

func prepare_buoy():
	clear()
	var t = run.trial
	line("Zielboje · Abstand auf der Ziellinie",20)
	line("Dreht beim Zielen mit. Am Bahnrand wird die Position begrenzt. Vor dem Abschlag den türkisen Kreis prüfen.",15)
	var readout = line("",18)
	bar()
	var control = slider(5,145,t.range_m if t.range_m else 60,1)
	var refresh = func(value): readout.text = "%d m · Radius 4 m" % value
	control.value_changed.connect(refresh)
	refresh.call(control.value)
	bar()
	button("Aus",prepare_trial.bind(0,t.side))
	button("Setzen",func(): prepare_trial(int(control.value),t.side))
	button("Zurück",equipment)

func equipment():
	clear()
	screen="info"
	if run.trial:
		trial_bag()
		return
	var s=run.s
	var h=run.hole
	var gear=Run.Hole.GLOVE if s.gear=="brake_glove" else Run.Hole.REBOUND
	var v=Run.Inventory.values(gear,s.items)
	line("Ausrüstung · "+gear.display_name,21)
	line("Bande %.0f %% · Reibung %.2f m/s² · Loch %.1f m/s" % [v.wall*100,v.drag*h.DRAG,v.catch*h.CAPTURE_SPEED])
	if s.gear=="brake_glove": line("Bremse · %.0f %% Resttempo · " % (100*v.brake)+("bereit" if h.brake_ready else "verbraucht"),14)
	for id in s.items:
		var state="aktiv"
		if id=="ring": state="verbraucht" if s.rescued else "bereit"
		if id=="cash" and s.rules>=2: state="verbraucht" if s.paid.has("bonus") else ("verfallen" if s.course>=4 or s.phase=="REWARD" or (s.course==3 and h.contract_id=="") else "offen")
		line(Compare.title(s,id)+" · "+state+" · "+Compare.describe(s,id),14)
	if s.items.is_empty(): line("Noch keine Funde",15)
	bar()
	button("Zurück",play)

func show_map():
	clear()
	screen="info"
	line("Hafenkarte   /   Shop am Kai · einziger Einkauf",18)
	var container=HBoxContainer.new() if size.x>=800 or size.y>=450 else VBoxContainer.new()
	container.size_flags_vertical=SIZE_EXPAND_FILL
	column.add_child(container)
	map_view=Map.new()
	map_view.metrics=stats
	map_view.configure(run.s,planned)
	map_view.inspect.connect(map_details)
	container.add_child(map_view)
	map_info=Label.new()
	map_info.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	map_info.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	map_info.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	map_info.add_theme_font_size_override("font_size",14)
	if container is HBoxContainer: map_info.custom_minimum_size.x=minf(220,size.x-542)
	container.add_child(map_info)
	bar()
	map_plan_button=button("Route merken",mark_route)
	button("Zurück",play)
	map_details(map_view.current)

func map_details(i):
	var options="Zone oder "+("Hafenmeister" if "master" in run.plan.contracts else "größere Fundauswahl")
	var info=["Hafengrün · Auftrag und erste Münzen","Kai planen · keine, flache oder steile Bande","Oben Shop, unten Truhe. Das Loch entscheidet.","Shop → Werft · Reserve 1 Münze, Ausrüstung 2 Münzen.","Truhe → Lagune · kostenloser Fund. Münzen bleiben ungenutzt.","Werft · viele Banden · "+options,"Lagune · Zone am Südufer · "+options,"Ein Fund vor dem Boss. Ablehnen ist möglich.","Schleuse · erst öffnen, dann einlochen. Mindestens 2 Schläge."]
	if run.s.rules==1:
		info[7]="Ein Fund vor der Schleuse · Regeln 0.9"
	if i==3 and run.s.route=="chest": info[i]="Shop verpasst · das untere Loch führte zur Truhe."
	if i==4 and run.s.route=="shop": info[i]="Truhe verpasst · das obere Loch führte zum Shop."
	map_info.text=map_view.status(i)+"  /  "+info[i]
	map_plan_button.visible=run.s.route=="" and i in [3,4,5,6]
	map_plan_button.text="Shop merken" if i in [3,5] else "Truhe merken"

func mark_route():
	planned="shop" if map_view.selected in [3,5] else "chest"
	play()

func show_hint(ids):
	bar()
	hint_button=button("",dismiss_hint)
	hint_button.add_theme_font_size_override("font_size",13)
	hint_button.gui_input.connect(hint_input)
	set_hint(ids)

func set_hint(ids):
	hint_id=""
	for id in ids:
		if hints.TIPS.has(id) and not hints.seen(id):
			hint_id=id
			break
	hint_button.get_parent().visible=hint_id!=""
	if hint_id!="": hint_button.text=hints.TIPS[hint_id]+"    ×"

func hint_input(e):
	if e is InputEventScreenDrag and absf(e.relative.x)>3: dismiss_hint()

func dismiss_hint():
	hints.finish(hint_id)
	hint_button.get_parent().hide()

func reset_hints():
	hints.reset()
	pulse("Tipps zurückgesetzt")

func help_page(paused):
	clear()
	line("Hilfe · Hafenrunde",20)
	var scroll=ScrollContainer.new()
	scroll.size_flags_vertical=SIZE_EXPAND_FILL
	scroll.follow_focus=true
	column.add_child(scroll)
	var list=VBoxContainer.new()
	list.size_flags_horizontal=SIZE_EXPAND_FILL
	scroll.add_child(list)
	for text in hints.TIPS.values():
		var entry=Label.new()
		entry.text="•  "+text
		entry.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		list.add_child(entry)
	bar()
	button("Zurück",settings.bind(paused))

func show_events(events):
	var labels=[]
	for event in events:
		var name={"rescue":"Rettungsring","bonus":"Auftragsbonus","plate":"Erst über Bande"}.get(event.id,"Auftrag" if event.id.begins_with("contract") else "Loch")
		if event.id.begins_with("scrap"): name = "Altmetallhändler"
		if event.coins: name+=" +%d Münzen" % event.coins
		if event.strokes: name+=" +%d Schlag" % event.strokes
		if event.id=="contract3" and run.s.extra_choice: name+=" · mehr Auswahl"
		labels.append(name)
	fx.tone(780)
	pulse("   /   ".join(labels))

func shots_before_boss():
	return run.s.shots-run.hole.strokes_taken

func lessons():
	var s=run.s
	var tips=[]
	if s.course==4:
		if s.armor and run.hole.events.has("plate"): tips.append("Platte direkt getroffen · erst über eine Bande spielen.")
		elif s.armor: tips.append("Schleuse geschlossen · Kugel zur Platte zurückspielen oder erst eine Bande treffen.")
		else: tips.append("Schleuse geöffnet · für das Einlochen einen weiteren Schlag einplanen.")
	if s.course==2 and s.layout>0: tips.append("Am Planungshalt hält „Keine“ die direkte Linie zum Shop frei.")
	elif s.route=="chest" and s.coins>0: tips.append("Shop verpasst · am Kai oben einlochen. 1 Münze kauft 1 Schlag.")
	elif s.route=="shop" and s.coins>0 and not s.paid.has("item.stroke"): tips.append("Reserve ungenutzt · im Shop 1 Münze gegen 1 Schlag tauschen.")
	elif run.hole.brake_ready: tips.append("Bremse ungenutzt · während des Rollens einmal bremsen.")
	elif run.hole.contract_id.begins_with("zone") and not run.hole.paid: tips.append("Für die Zone darin stehen bleiben.")
	if tips.is_empty(): tips.append("Der Zonenstopp kann einen Schlag zurückgeben.")
	return "\n".join(tips)

const Chain = preload("res://app/chain.gd")
var cr_buttons := {}
var cr_index := 0
var cr_controls := []
const Stats = preload("res://app/chain_stats.gd")
var cr_items := []
var ball_index := 0
var offer_index := 0
var bag_aim = null
var cr_notice
var cr_seen := 0
var cr_meter := []

var cr_repo = Saves.new(Saves.CHAIN)

func chain_home():
	clear()
	screen = "chain"
	line("Chain Reaction · Experiment",23)
	var saved = cr_repo.resume()
	bar()
	if saved: button("Fortsetzen",resume_cr.bind(saved))
	button("Sandbox",chain_menu)
	button("Menü",menu)
	if saved: line("Neustart ersetzt den laufenden Versuch." + (" · Altregeln 49" if saved.s.rules==5 else ""),14)
	else: line("3 Bahnen · 8 Schläge · Türkis +1 Energie · Gold = Münzen",16)
	select_ball(false)

func select_ball(sandbox):
	var cfg = Chain.Data.data
	var id = cfg.balls.keys()[ball_index]
	var a = cfg.balls[id]
	bar()
	button("‹",cycle_ball.bind(-1,sandbox))
	caption("Ball  %d / %d"%[ball_index+1,cfg.balls.size()])
	button("›",cycle_ball.bind(1,sandbox))
	line(a.hint)
	var skill = cfg.skills[a.start]
	line("%s · %d Energie · %s"%[skill.name,skill.cost,skill.hint],14)
	bar()
	button(a.name+"  ·  "+skill.name,chain_start.bind(id,[a.start]) if sandbox else start_mini.bind(id))
	if sandbox: button("Alle Fähigkeiten",chain_start.bind(id,cfg.skills.keys()))

func cycle_ball(delta,sandbox):
	ball_index = wrapi(ball_index+delta,0,Chain.Data.data.balls.size())
	if sandbox: chain_menu()
	else: chain_home()

func resume_cr(saved):
	run = saved
	chain_play()

func start_mini(id):
	run = Run.new()
	if run.start_chain(id,[Chain.Data.data.balls[id].start],1,false,randi()):
		save()
		chain_play()

func chain_menu():
	clear()
	screen = "chain"
	line("Chain Reaction · Experiment",23)
	var cfg = Chain.Data.data
	bar()
	button("‹",cycle_course.bind(-1))
	button(cfg.courses[cr_index].name,cycle_course.bind(1))
	button("›",cycle_course.bind(1))
	select_ball(true)
	bar()
	button("Passiv · %d"%cr_items.size(),chain_items)
	button("Zurück",chain_home)

func chain_items(index:=0):
	clear()
	var cfg = Chain.Data.data
	var ids = cfg.items.keys()
	index = wrapi(index,0,ids.size())
	var id = ids[index]
	line("Sandbox · Passive Ausrüstung",21)
	bar()
	button("‹",chain_items.bind(index-1))
	caption("%s  %d/%d"%[cfg.items[id].name,index+1,ids.size()])
	button("›",chain_items.bind(index+1))
	line(Stats.describe(id))
	var state = {"ball":cfg.balls.keys()[ball_index],"items":cr_items.duplicate(),"off":[],"levels":{}}
	var before = Stats.calculate(state)
	if id in cr_items: state.items.erase(id)
	else: state.items.append(id)
	show_diff(before,Stats.calculate(state))
	bar()
	button("Ablegen" if id in cr_items else "Ausrüsten",toggle_sandbox.bind(id,index))
	button("Fertig",chain_menu)

func toggle_sandbox(id,index):
	if id in cr_items: cr_items.erase(id)
	else: cr_items.append(id)
	chain_items(index)

func cycle_course(delta):
	cr_index = wrapi(cr_index+delta,0,Chain.Data.data.courses.size())
	chain_menu()

func chain_start(id,skills):
	run = Run.new()
	if run.start_chain(id,skills,cr_index):
		run.s.items = cr_items.duplicate()
		run.chain.equip()
		saved_aim = Vector2(rad_to_deg((run.hole.cups.finish-run.hole.ball).angle()),60)
		chain_play()

func chain_play():
	clear()
	screen = "game"
	var c = run.chain
	cr_buttons.clear()
	cr_controls.clear()
	if run.s.phase in ["VICTORY","DEFEAT"]:
		screen = "chain"
		line(("Eingelocht!" if c.sandbox else "Mini-Run gewonnen!") if run.s.phase=="VICTORY" else "Keine Schläge mehr",25)
		line("%d Schläge · %d Münzen"%[run.s.shots,run.s.coins])
		bar()
		if c.sandbox: button("Erneut",chain_start.bind(run.s.gear,c.skills))
		button("Auswahl",chain_home)
		return
	if run.s.phase in ["CR_SHOP","CR_REWARD"]:
		screen = "chain"
		cr_offer(offer_index)
		return
	hud = line("",15)
	bar()
	cr_meter.clear()
	caption("Energie")
	for i in int(c.cfg.capacity if run.s.rules==5 else c.value("capacity")):
		var segment = ColorRect.new()
		segment.custom_minimum_size = Vector2(16,10)
		segment.size_flags_vertical = SIZE_SHRINK_CENTER
		row.add_child(segment)
		cr_meter.append(segment)
	board = Board.new()
	board.hole = run.hole
	board.size_flags_vertical = SIZE_EXPAND_FILL
	column.add_child(board)
	cr_notice = line(c.course.hint,14)
	if c.log_events and c.log_events.any(func(e): return e[3]=="water"): cr_notice.text = "Wasser · zurück am Abschlag"
	if c.log_events.any(func(e): return e[3]=="landing"): cr_notice.text = "Auf Kiste gelandet · zurück am Abschlag"
	if bag_aim!=null:
		saved_aim = bag_aim
		bag_aim = null
	elif not c.sandbox:
		saved_aim = Vector2(rad_to_deg((run.hole.cups.finish-run.hole.ball).angle()),55.0)
	bar()
	angle = slider(-180,180,saved_aim.x,0)
	power = slider(1,100,saved_aim.y,0)
	action = button("Abschlagen",strike)
	cr_controls = [angle,power,action,button("Zurück",chain_menu if c.sandbox else chain_home)]
	if run.s.rules==6: cr_controls.append(button("Golfbag",bag))
	board.pull_started.connect(begin_drag)
	board.pull_finished.connect(end_drag)
	board.aim_changed.connect(aim)
	angle.value_changed.connect(update_aim)
	power.value_changed.connect(update_aim)
	bar()
	for id in c.skills:
		if run.s.rules==6 and id in c.off: continue
		var a = c.cfg.skills[id]
		var b = button("",chain_action.bind(id))
		b.tooltip_text = a.hint
		b.custom_minimum_size.x = 72
		b.add_theme_font_size_override("font_size",14)
		cr_buttons[id] = b
	update_aim(0)
	chain_hud()

func chain_action(id):
	if run.activate_ability(id):
		chain_feedback()
		chain_hud()

func chain_hud():
	var c = run.chain
	var rolling = run.s.phase=="ROLLING"
	var n = c.energy if rolling else int(c.cfg.start if run.s.rules==5 else c.value("start"))
	for i in cr_meter.size():
		cr_meter[i].color = Color("#63efd8") if i<n else Color("#345667")
	var meter = "%d/%d Energie"%[n,cr_meter.size()]
	var info = "%.1f° · %.1f %%"%[angle.value,power.value]
	if rolling: info = "%.0f m/s"%run.hole.velocity.length()
	hud.text = "%s  ·  %s  ·  %s  ·  %d Münzen"%[c.course.name,meter,info,run.s.coins]
	if not c.sandbox: hud.text += "  ·  %d Schläge"%run.s.strokes
	for id in cr_buttons:
		var a = c.cfg.skills[id]
		var b = cr_buttons[id]
		b.disabled = not c.can(run.hole,id)
		var used = run.s.rules==5 and rolling and c.uses.get(id,0)>=a.limit
		b.text = "%s %s %s"%[{"brake":"Ⅱ","boost":"»","core":"◆","jump":"↑","magnet":"⊕","steer":"↗"}[id],a.name,"–" if used else str(int(a.cost))]
	if run.s.rules==5 and c.window: cr_notice.text = "Ziel erreicht! Jetzt Schub  ·  %.1f s"%(c.window/120.0)
	elif c.core: cr_notice.text = "◆ %s aktiv  ·  %.1f s"%[c.cfg.skills.core.name,c.core/120.0]
	elif cr_notice.text.begins_with("◆ ") or cr_notice.text.begins_with("Ziel erreicht!"): cr_notice.text = c.course.hint

func chain_feedback():
	var c = run.chain
	while cr_seen<c.log_events.size():
		var e = c.log_events[cr_seen]
		cr_seen += 1
		var tones = {"water":170,"switch":520,"blast":95,"bumper":330,"bank":330,"ability":520,"destroy":95,"coin":780,"energy":990,"precision":780,"miss":170,"cup":990,"hit":170}
		if e[3] in tones: fx.tone(tones[e[3]])
		if e[3]=="rescue": cr_notice.text = "Gerettet · noch %d"%[c.value("rescues")-c.used_rescues]
		if e[3]=="energy": cr_notice.text = "+%d Energie"%e[6]
		if e[3]=="ability": cr_notice.text = c.cfg.skills[e[4]].name+"  ·  −%d Energie"%c.cfg.skills[e[4]].cost
		if e[3]=="miss": cr_notice.text = "Durchgerollt · im Ring anhalten"
		if e[3]=="coin": cr_notice.text = "+%d Münzen"%e[6]
		if e[3]=="switch": cr_notice.text = "Tor offen"
		if e[3]=="bumper": cr_notice.text = "Bumper · neuer Impuls"
		if e[3]=="amplify": cr_notice.text = "Verstärkter Abprall"

func cr_offer(index):
	clear()
	var s = run.s
	var cfg = run.chain.cfg
	var shop = s.phase=="CR_SHOP"
	var n = s.offers.size()-int(shop)
	index = wrapi(index,0,n)
	offer_index = index
	var id = s.offers[index]
	var data = cfg.items.get(id,cfg.balls.get(id,cfg.skills.get(id)))
	line("Kai-Shop · %d Münzen"%s.coins if shop else "Freier Fund · Wähle eine Belohnung",22)
	var category = "Ball wechseln" if id in cfg.balls else ("Neue Fähigkeit" if id in cfg.skills else "Statistik-Item")
	if s.rules==5 and id in cfg.items: category = "Passiver Gegenstand"
	if data.get("rare",false): category += " · Selten"
	if data.get("special","")!="": category = "Spezial-Item"
	line(category,15)
	bar()
	button("‹",cr_offer.bind(index-1))
	caption("%s   %d/%d"%[data.name,index+1,n])
	button("›",cr_offer.bind(index+1))
	var price = cfg.shop_price
	if s.rules==5: line(data.hint)
	else:
		var q = run.chain.preview("buy" if shop else "take",id)
		price = q.cost
		describe_change(id,q)
	bar()
	var take = button("Kaufen · %d Münzen"%price if shop else "Mitnehmen",cr_pick.bind(id))
	take.disabled = shop and s.coins<price
	if shop: button("Weiter",cr_pick.bind("skip"))
	if s.rules==6: button("Golfbag",bag)
	button("Menü",chain_home)

func cr_pick(id):
	if run.chain_choice(id):
		offer_index = 0
		save()
		chain_play()

func show_diff(before,after):
	for key in before:
		var a = before[key].value
		var b = after[key].value
		if a==b: continue
		var text = Stats.difference(key,a,b)
		if key=="luck": text += " · Selten %d → %d %%"%[Stats.chance(a),Stats.chance(b)]
		line(text).modulate = Color("#78ffe3" if b>a else "#ff947f")

func describe_change(id,q):
	var c = run.chain
	var item = Stats.definition(id)
	var level = c.levels.get(id,1)
	line(Stats.describe(id,level))
	if id in c.cfg.balls:
		line("Bisher · "+c.cfg.balls[run.s.gear].hint,14)
		line("%s → %s"%[c.cfg.balls[run.s.gear].name,item.name])
	if item.has("values"):
		var old = c.strength(id) if (id in c.skills or id in run.s.items) and id not in c.off else 0
		var next = Stats.amount(id,q.state.levels.get(id,1)) if (id in q.state.skills or id in q.state.items) and id not in q.state.off else 0
		var cost = " · %d Energie"%item.cost if id in c.cfg.skills else ""
		if id=="magnet":
			if old: old += c.value("radius")
			if next: next += q.stats.radius.value
		line("%s → %s %s (%s%s)%s"%[old,next,item.unit,"+" if next>=old else "",next-old,cost]).modulate = Color("#78ffe3" if next>=old else "#ff947f")
	show_diff(c.stats,q.stats)

func bag(index:=0):
	if screen=="game" and board and run.s.phase=="AIM": bag_aim = saved_aim
	clear()
	screen = "bag"
	var c = run.chain
	var ids = c.skills+run.s.items
	line("Golfbag · %s · %d Münzen"%[c.cfg.balls[run.s.gear].name,run.s.coins],20)
	if ids:
		index = wrapi(index,0,ids.size())
		var id = ids[index]
		var item = Stats.definition(id)
		var level = c.levels.get(id,1)
		bar()
		button("‹",bag.bind(index-1))
		caption("%s · Stufe %d  (%d/%d)"%[item.name,level,index+1,ids.size()])
		button("›",bag.bind(index+1))
		line(Stats.describe(id,level))
		var detail = "Aktiv · %d Energie"%item.cost if id in c.skills else ("Spezial" if item.has("special") else "Statistik")
		if item.has("values"): detail += " · %s %s"%[c.strength(id),item.unit]
		if id=="magnet": detail += " zusätzlich"
		line(detail+(" · abgelegt" if id in c.off else " · ausgerüstet"),15)
		bar()
		button("Ausrüsten" if id in c.off else "Ablegen",bag_confirm.bind("on" if id in c.off else "off",id,index))
		if run.s.phase=="CR_SHOP":
			if level<3 and id not in c.off: button("Aufwerten",bag_confirm.bind("upgrade",id,index))
			button("Verkaufen",bag_confirm.bind("sell",id,index))
	else: line("Keine Gegenstände im Golfbag")
	bar()
	button("Statistiken",stat_page)
	button("Zurück",chain_play)

func bag_confirm(op,id,index):
	var q = run.chain.preview(op,id)
	if not q: return
	clear()
	var title = {"upgrade":"Aufwerten","sell":"Verkaufen","off":"Ablegen","on":"Ausrüsten"}[op]
	line(title+" · "+Stats.definition(id).name,20)
	describe_change(id,q)
	if q.cost: line("%+d Münzen · Guthaben %d → %d"%[-q.cost,run.s.coins,run.s.coins-q.cost])
	bar()
	button("Bestätigen",commit_change.bind(op,id,index)).disabled = q.cost>run.s.coins
	button("Abbrechen",bag.bind(index))

func commit_change(op,id,index):
	if run.chain_change(op,id):
		save()
		bag(index)

func stat_page(group:=0):
	clear()
	group = wrapi(group,0,Stats.GROUPS.size())
	var c = run.chain
	bar()
	button("‹",stat_page.bind(group-1))
	caption("Statistiken · "+Stats.GROUPS[group])
	button("›",stat_page.bind(group+1))
	for key in c.stats:
		var stat = c.cfg.stats[key]
		if stat.group!=group: continue
		bar()
		var total = c.value(key)
		var b = button(Stats.difference(key,stat.base,total),stat_detail.bind(key))
		b.custom_minimum_size.x = 320
		if total>stat.base: b.add_theme_color_override("font_color",Color("#78ffe3"))
	if group==1:
		var skills = []
		for id in c.skills:
			if id not in c.off: skills.append("%s %s%s"%[c.cfg.skills[id].name,("+" if id=="magnet" else "")+str(c.strength(id)),c.cfg.skills[id].unit])
		if skills: line(" · ".join(skills),14)
	if group==2: line("Seltenes Angebot · %d %%"%Stats.chance(c.value("luck")))
	if group==3:
		line("Auf dieser Bahn verbraucht · %d"%c.used_rescues)
		if "scrap" in run.s.items and "scrap" not in c.off: line("Schatzsucher · +%d Münzen pro Kiste"%c.strength("scrap"))
	bar()
	button("Golfbag",bag)
	button("Zurück",chain_play)

func stat_detail(key):
	clear()
	var c = run.chain
	var stat = c.cfg.stats[key]
	line(stat.name,22)
	line(stat.hint)
	line("Grundwert  %d %s"%[stat.base,stat.unit])
	for source in c.stats[key].sources:
		line("%s   %+d %s"%[source[0],source[1],stat.unit])
	line("Gesamt  %d %s"%[c.value(key),stat.unit],19)
	if key=="luck": line("%d %% + %d × %d %% = %d %%"%[c.cfg.rare_chance,c.value(key),c.cfg.rare_per_luck,Stats.chance(c.value(key))])
	bar()
	button("Zurück",stat_page.bind(int(stat.group)))
