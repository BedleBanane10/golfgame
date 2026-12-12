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

const LegacyUI = preload("res://app/main.gd")
var fx := preload("res://app/feedback.gd").new()
var screen := "menu"
var previous := Vector2.ZERO
var transient := false
var stats
var metrics_enabled := bool(ProjectSettings.get_setting("application/config/test_metrics",false))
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
		box.content_margin_left = 14
		box.content_margin_right = 14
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

func setup(seed_value):
	screen = "setup"
	clear()
	key = seed_value
	line("Hafenrunde · Startausrüstung",24)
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
	line("In der markierten Zone anhalten")
	bar()
	button("Ohne Auftrag",begin.bind(""))
	button("+2 Münzen",begin.bind("zone.coins"))
	button("+1 Schlag",begin.bind("zone.stroke"))
	bar()
	button("Hafenmeister · Über Bande einlochen +2 Münzen",begin.bind("master"))

func begin(id):
	saved_aim = Vector2(-12.3,60.6)
	run = Run.new()
	if run.start(key,gear,id):
		save()
		play()

func save():
	if not repo.save(run):
		repo.warning = "Speichern fehlgeschlagen"
		pulse(repo.warning)

func play():
	screen = "game"
	clear()
	var s = run.s
	if s.phase in ["VICTORY","DEFEAT"]:
		screen = "result"
		line("Sieg" if s.phase=="VICTORY" else "Keine Schläge mehr",28)
		line("Seed %d · %d Abschläge · %d Münzen" % [s.key,s.shots,s.coins])
		line("Route · "+route_label()+"   /   "+build_label())
		if s.phase=="DEFEAT":
			line("Tipp · "+("Mit voller Kraft auf die dunkle Kugel zielen." if s.course==4 and s.armor else "Reserve im Zonenstopp verdienen oder im Shop kaufen."))
		bar()
		button("Neue Runde",setup.bind(randi()))
		button("Gleiche Runde",setup.bind(s.key))
		button("Menü",menu)
		return
	hud = line("%d · %s   |   %d Schläge   ·   %d Münzen" % [s.course,Run.Hole.Courses.data[run.hole.course].name,s.strokes,s.coins])
	if s.phase in ["SHOP","CHEST","REWARD"]:
		line("Shop · Mehrfachkauf möglich" if s.phase=="SHOP" else ("Truhe · Wähle einen Fund" if s.phase=="CHEST" else "Vor der Schleuse · Wähle einen Fund"),20)
		for id in s.offers:
			var item = Run.Rules.data.stock[id]
			bar()
			var price = int(item[2]) if s.phase=="SHOP" else 0
			button("%s · %s   %s" % [item[0],item[1],str(price)+" Münzen" if price else "Gratis"],choose.bind(id)).disabled = price>s.coins
		if s.phase=="SHOP":
			bar()
			button("Verlassen",choose.bind("leave")).grab_focus()
		else: bar()
		button("Pause",pause_game)
		return
	if s.phase=="CONTRACT":
		line("Zusatzauftrag · "+("Werft" if s.route=="shop" else "Lagune"),22)
		line("In der Zone anhalten oder ohne Auftrag spielen")
		bar()
		button("Ohne",choose.bind(""))
		button("Zone · +1 Schlag",choose.bind("zone.stroke"))
		bar()
		if "master" in run.plan.contracts:
			button("Über Bande einlochen · +2 Münzen",choose.bind("master"))
		else:
			button("Zone · +2 Münzen",choose.bind("zone.coins"))
		button("Pause",pause_game)
		return
	board = Board.new()
	board.hole = run.hole
	board.size_flags_vertical = SIZE_EXPAND_FILL
	column.add_child(board)
	if s.phase=="PLANNING":
		board.hole = Run.Hole.new()
		board.set_process_input(false)
		board.power_fraction = 0.0
		hud.text = "Planungshalt   ·   Vorschau Kai   ·   %d Schläge" % s.strokes
		preview(0)
		line("Kai   ›   Shop → Werft    /    Truhe → Lagune")
		bar()
		for i in 3:
			button(["Keine","Flach","Steil"][i],preview.bind(i))
		button("Zum Kai",depart)
		button("Pause",pause_game)
		return
	if run.hole.boss:
		line("Angriff beim Abschlag · Kugel zurückspielen oder über Bande zur Platte" if s.armor else "Schleuse offen · Jetzt einlochen!")
	else:
		var job = {"":"Gegen die Spielrichtung ziehen","zone.coins":"Zonenstopp +2 Münzen","zone.stroke":"Zonenstopp +1 Schlag","master":"Über Bande einlochen +2 Münzen"}[run.hole.contract_id]
		line(("Erfüllt · " if run.hole.paid else "")+job+"   /   "+route_hint(),14)
	bar()
	caption("Winkel")
	angle = slider(-180,180,saved_aim.x,0.1)
	caption("Kraft")
	power = slider(1,100,saved_aim.y,0.1)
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
	control.custom_minimum_size = Vector2(90,44)
	control.size_flags_horizontal = SIZE_EXPAND_FILL
	row.add_child(control)
	return control

func aim(dir,fraction):
	angle.value = rad_to_deg(dir.angle())
	power.value = fraction*100

func update_aim(_v):
	board.direction = Vector2.from_angle(deg_to_rad(angle.value))
	board.power_fraction = LegacyUI.launch_power(power.value/100)
	saved_aim = Vector2(angle.value,power.value)
	var distance = Run.Hole.free_roll_distance(board.power_fraction)*Run.Hole.DRAG/run.hole.drag
	hud.text = "%d/4  %s    ·    %d Schläge    ·    %d Münzen    |    %.1f°    ·    %.1f m frei" % [run.s.course,Run.Hole.Courses.data[run.hole.course].name,run.s.strokes,run.s.coins,angle.value,distance]
	action.text = "Abschlagen %d%%" % roundi(power.value)
	board.queue_redraw()

func choose(id):
	if run.decide(id):
		if Run.Rules.data.stock.has(id): fx.tone(780)
		save()
		play()

func strike():
	if transient: return
	if run.s.phase=="ROLLING":
		if run.brake():
			fx.tone(95)
			pulse("Bremse")
	elif board.pointer == Board.NONE:
		save()
		if not run.shoot(board.direction,board.power_fraction): return
		fx.tone(170)
		hud.text = "Noch %d Schläge    ·    %d Münzen" % [run.s.strokes,run.s.coins]
	if run.s.phase=="ROLLING":
		for c in row.get_children():
			if c is Slider:
				c.editable = false
			elif c is Button:
				c.disabled = c!=action or not run.hole.brake_ready
		action.text = "Bremsen" if run.hole.brake_ready else "Rollt …"

func _physics_process(_dt):
	if not run or run.s.phase!="ROLLING" or transient: return
	var h = run.hole
	var banks = h.banks
	var armor = h.boss and h.boss.armored
	var coins = run.s.coins
	var strokes = run.s.strokes
	var pos = h.ball
	var velocity = h.velocity
	var active := 2 if h.boss and h.boss.active else 1
	var count = h.events.size()
	var start = Time.get_ticks_usec()
	run.tick()
	if stats: stats.record(Time.get_ticks_usec()-start,active,maxi(h.events.size()-count,h.banks-banks))
	board.queue_redraw()
	if h.banks>banks:
		fx.tone(330)
		if not fx.reduced: board.flash()
	if armor and not h.boss.armored:
		fx.tone(990)
		pulse("Schleuse offen!")
	if run.s.phase!="ROLLING":
		save()
		transient = true
		if h.lip_out and h.state!=Run.Hole.State.HOLED: pulse("Lochkante · Weniger Kraft versuchen")
		if h.state==Run.Hole.State.HOLED:
			fx.tone(520)
			if not fx.reduced:
				board.start_drop(pos,velocity)
				await board.drop_finished
		if coins!=run.s.coins or strokes!=run.s.strokes:
			fx.tone(780)
			pulse("+%d Münzen    +%d Schläge" % [run.s.coins-coins,run.s.strokes-strokes])
		transient = false
		play()

var selected := 0
func preview(i):
	selected = i
	board.hole.configure("quay",0,i)
	board.queue_redraw()

func depart():
	choose(str(selected))

func route_label():
	return {"shop":"Shop → Werft","chest":"Truhe → Lagune","":"Hafengrün → Kai"}[run.s.route]

func build_label():
	var parts = ["Handschuh" if run.s.gear=="brake_glove" else "Abprall-Ball"]
	for id in run.s.items: parts.append(Run.Rules.data.stock[id][0])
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
	label.mouse_filter = MOUSE_FILTER_IGNORE
	label.add_theme_color_override("font_color",Color("#ffe29d"))
	label.add_theme_color_override("font_outline_color",Color("#0c3439"))
	label.add_theme_constant_override("outline_size",5)
	label.set_anchors_preset(Control.PRESET_CENTER_TOP)
	add_sibling(label)
	label.position = Vector2((size.x-label.get_minimum_size().x)/2,48)
	var tween := label.create_tween()
	if not fx.reduced: tween.tween_property(label,"position:y",27,0.45)
	tween.tween_interval(0.5)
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
		angle.value = previous.x
		power.value = previous.y
	action.disabled = false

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
		match screen:
			"game": pause_game()
			"pause","confirm": play()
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
		if event.button_index==JOY_BUTTON_X: strike()
		return
	match event.button_index:
		JOY_BUTTON_A: strike()
		JOY_BUTTON_DPAD_LEFT: angle.value -= 0.2
		JOY_BUTTON_DPAD_RIGHT: angle.value += 0.2
		JOY_BUTTON_DPAD_UP: power.value += 0.5
		JOY_BUTTON_DPAD_DOWN: power.value -= 0.5

func _process(_dt):
	if stats: stats.sample()

func metrics(paused):
	clear()
	var report = stats.report(build,run.s.key if run else key)
	line("Testvariante · lokale Messung",21)
	line(report)
	bar()
	button("Kopieren",copy_report.bind(report))
	button("Zurück",settings.bind(paused))

func copy_report(report):
	DisplayServer.clipboard_set(report)
	pulse("Protokoll kopiert")
