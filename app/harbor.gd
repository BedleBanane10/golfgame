extends MarginContainer

const Run = preload("res://app/run.gd")
const Saves = preload("res://app/save_repository.gd")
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
var metrics_enabled := bool(ProjectSettings.get_setting("application/config/test_metrics",false)) or (OS.has_feature("editor") and "--script" in OS.get_cmdline_args())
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

const Catalog = preload("res://app/content_catalog.gd")
var profile = preload("res://app/club.gd").new("user://profile.v1",false,true)

func _ready():
	TranslationServer.set_locale(str(profile.config.get_value("ui","language","de")))
	fx.profile = profile
	if hints.path==hints.PATH:
		hints.profile = profile
		hints.config = profile.config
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
	if testing:
		line("TEST · "+build,14).add_theme_color_override("font_color",CORAL)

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

var testing := false
var developer := false
var taps := 0
var normal_repo = Saves.new(Saves.NORMAL)
var normal_profile
var test_profile
const CORAL = Color("#ff927c")

func set_test(active):
	if active == testing: return
	if active:
		normal_profile = profile
		if not test_profile:
			test_profile = preload("res://app/club.gd").new("user://immersion73-profile.v1")
	testing = active
	profile = test_profile if active else normal_profile
	fx.profile = profile
	hints.profile = profile
	hints.config = profile.config

func menu_button(title,callback):
	bar()
	var b = button(title,callback)
	b.custom_minimum_size.x = 244
	b.add_theme_color_override("font_color",Color("#fff0cf"))
	return b

func unlock(event):
	if event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT:
		taps += 1
		if taps == 7: developer_menu()

func developer_menu():
	developer = true
	metrics_enabled = true
	if not stats: stats = preload("res://app/run_metrics.gd").new()
	clear()
	line("Entwickleroptionen",22)
	menu_button("Sandbox",chain_menu)
	menu_button("Neuer Run",chain_home)
	menu_button("Testprotokoll",metrics.bind(false))
	menu_button("Zurück",menu)

func menu():
	set_test(false)
	developer = false
	taps = 0
	comparison_start = false
	screen = "menu"
	clear()
	run = null
	var art = preload("res://app/harbor_art.gd").new()
	art.reduced = fx.reduced
	column.add_child(art)
	art.custom_minimum_size.y = 24
	line("Hafengrün",32)
	var version = line(build,13)
	version.mouse_filter = Control.MOUSE_FILTER_STOP
	version.gui_input.connect(unlock)
	var saved = normal_repo.resume()
	if normal_repo.completed: profile.complete(normal_repo.completed)
	var legacy = resume_chain()
	if not normal_repo.blocked: menu_button("Spielen",club_home)
	if saved or legacy: menu_button("Fortsetzen",choose_resume.bind(saved,legacy))
	var test = menu_button("Testmodus",test_menu)
	var box = test.get_theme_stylebox("normal").duplicate()
	box.bg_color = CORAL
	test.add_theme_stylebox_override("normal",box)
	test.add_theme_color_override("font_color",Color("#10343b"))
	menu_button("Einstellungen",settings.bind(false))
	for store in [normal_repo,cr_repo]:
		if store.warning: line(store.warning,13)

func choose_resume(saved,legacy):
	if not saved or not legacy:
		resume_cr(saved if saved else legacy)
		return
	clear()
	menu_button("Flipperdock",resume_cr.bind(saved))
	menu_button("2D-Runde",resume_cr.bind(legacy))
	menu_button("Zurück",menu)

func test_menu(combat=true):
	clear()
	set_test(combat)
	screen = "bay"
	var bay = preload("res://app/bay_view.gd").new()
	bay.combat = true
	bay.multi = true
	bay.tide = true
	bay.graphics = combat
	bay.save_path = "user://graphics73.v4" if combat else "user://club_bay.v4"
	bay.closed.connect(menu if combat else club_home)
	column.add_child(bay)

func club_home():
	pending_job = ""
	run = null
	clear()
	screen = "chain"
	var active_repo = club_repo if testing else normal_repo
	var saved = active_repo.resume()
	var ready = profile.writable and not active_repo.blocked
	if active_repo.completed and not profile.complete(active_repo.completed): ready = false
	line("Clubhaus   /   Clubkasse · %d Marken"%profile.balance(),21)
	var view = preload("res://app/club_view.gd").new()
	view.restored = profile.repaired()
	view.board = profile.owned("notice_board")
	view.workshop = profile.owned("workshop")
	view.reduced = fx.reduced
	column.add_child(view)
	if testing: line(ProjectSettings.get_setting("application/config/test_points"),14)
	line("Schuppen repariert · Sprungball bereit" if profile.repaired() else "Schuppen vernagelt · Sprungball gesperrt",16)
	for store in [active_repo,profile]:
		if store.warning: line(store.warning,13)
	bar()
	button("Zurück",menu)
	if not ready:
		button("Erneut prüfen",retry_club)
		return
	if not testing: button("Expedition",test_menu.bind(false))
	button("Ausrüstung",club_equipment)
	button("Ausbau",upgrade)
	if saved:
		if saved.job: line(saved.job_text(),14)
		bar()
		button("Fortsetzen",resume_cr.bind(saved))
		button("Abbruch",confirm_end.bind(saved))
	else: button("Run starten",pilot_menu)

func retry_club():
	if testing:
		test_profile = null
		set_test(false)
		return test_menu()
	profile = preload("res://app/club.gd").new("user://profile.v1",false,true)
	fx.profile = profile
	hints.profile = profile
	hints.config = profile.config
	club_home()

func club_equipment():
	clear()
	line("Ausrüstung · Startbälle",22)
	var data = Catalog.get_data()
	for id in data.balls:
		var ball = data.balls[id]
		line(("Sprungball (Schwimmball)" if id==profile.SHED.unlock else ball.name)+" · "+data.skills[ball.start].name+(" · Schuppen nötig" if not profile.available(id) else ""),15)
	menu_button("Clubhaus",club_home)

func upgrade():
	clear()
	line("Ausbau · %d Clubmarken"%profile.balance(),21)
	for item in profile.UPGRADES.values():
		bar()
		var status = "gebaut" if profile.owned(item.id) else "%d Marken"%item.price
		var b = button(item.name+" · "+item.benefit+" · "+status,confirm_upgrade.bind(item))
		b.disabled = profile.owned(item.id) or profile.balance()<item.price
	line("Sieg +3 · Niederlage nach gelochter Bahn +1",14)
	menu_button("Zurück",club_home)

func confirm_upgrade(item):
	clear()
	line(item.name+" · "+item.benefit,20)
	line("%d von %d Marken ausgeben?"%[item.price,profile.balance()])
	bar()
	button("Zurück",upgrade)
	button("Kauf bestätigen",repair.bind(item.id))

func repair(id):
	profile.buy(id)
	club_home()

func confirm_end(saved):
	clear()
	line("Run abbrechen? Dafür gibt es keine Clubmarken.")
	bar()
	button("Zurück",club_home)
	button("Abbruch bestätigen",end_club.bind(saved))

func end_club(saved):
	run = saved
	if run.abandon(): retry_result()

func retry_result():
	save()
	chain_play()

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

var settled := false

func save():
	settled = false
	if run and run.chain:
		if run.chain.sandbox: return
		var target = (club_repo if testing else normal_repo) if run.dock_pilot else cr_repo
		if not target.save(run):
			pulse("Run konnte nicht gespeichert werden")
		elif run.s.phase in ["VICTORY","DEFEAT"] and run.s.rules==7:
			settled = profile.complete(run)
			if not settled: pulse(profile.warning)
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
		button("Ausrüstung",club_equipment)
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
		if stats: stats.record(Time.get_ticks_usec()-start,1,maxi(h.events.size()-count,h.banks-banks))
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
	button("Ausrüstung",club_equipment)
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
	button("Effekte · %d %%"%fx.volume,cycle_volume.bind(paused))
	button("Hilfe",help_page.bind(paused))
	button("Tipps zurücksetzen",reset_hints)
	bar()
	if developer and stats: button("Testprotokoll",metrics.bind(paused))
	button("Zurück",pause_game if paused else menu)

func cycle_volume(paused):
	fx.volume = (fx.volume+25)%125
	fx.store()
	settings(paused)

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
	if screen=="bay": return
	if transient:
		get_viewport().set_input_as_handled()
		return
	var pad := event is InputEventJoypadButton
	if (event is InputEventKey and event.pressed and event.keycode==KEY_ESCAPE) or event.is_action_pressed("ui_cancel") or (pad and event.pressed and event.button_index in [JOY_BUTTON_START,JOY_BUTTON_B]):
		get_viewport().set_input_as_handled()
		if screen=="swap":
			cr_offer(offer_index)
			return
		if screen=="bag":
			chain_play()
			return
		if screen=="game" and run.chain:
			if run.s.phase!="ROLLING":
				if run.chain.sandbox: chain_menu()
				else: menu()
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
			if id:
				for skill in run.chain.skills:
					if run.chain.cfg.skills[skill].get("handler",skill)==id:
						chain_action(skill)
						break
		elif event.button_index==JOY_BUTTON_X: strike()
		return
	if run.chain and event.button_index in [JOY_BUTTON_X,JOY_BUTTON_Y]:
		if run.s.rules!=5: bag()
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
	var report = stats.report(build,run.chain.seed_id if run and run.chain and run.s.rules!=5 else (run.s.key if run else key))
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
	button("Ausrüstung",club_equipment)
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
	line("Hilfe · Hafenrunde" if paused else "Hilfe · Chain Reaction",20)
	var scroll=ScrollContainer.new()
	scroll.size_flags_vertical=SIZE_EXPAND_FILL
	scroll.follow_focus=true
	column.add_child(scroll)
	var list=VBoxContainer.new()
	list.size_flags_horizontal=SIZE_EXPAND_FILL
	scroll.add_child(list)
	var tips = hints.TIPS.values() if paused else [
		"Ball zurückziehen, loslassen und Abschlag drücken.",
		"Türkise Kugeln geben Energie für Fähigkeiten. Goldene Münzen kannst du im Shop ausgeben.",
		"Im Golfbag siehst du Fähigkeiten und Ausrüstung."
	]
	for text in tips:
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

func resume_chain():
	var saved = cr_repo.resume()
	if cr_repo.completed and cr_repo.completed.s.rules==7: profile.complete(cr_repo.completed)
	return saved

func profile_view():
	clear()
	screen = "profile"
	var t = profile.totals
	line(Catalog.text("menu.profile"),24)
	line("%d Runs · %d Siege · %d Niederlagen"%[t.runs,t.wins,t.losses])
	line("%d Schläge · %d Münzen gesammelt"%[t.shots,t.coins])
	for id in t.balls:
		if id in Catalog.get_data().balls:
			line("%s · %d / %d Siege"%[Catalog.get_data().balls[id].name,t.balls[id].wins,t.balls[id].runs],14)
	if profile.warning: line(profile.warning)
	bar()
	button(Catalog.text("ui.back"),menu)

var sandbox_seed := 0
var sandbox_coins := 0
var sandbox_strokes := 99
var sandbox_levels := {}
var sandbox_skills := []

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
var club_repo = Saves.new(Saves.CLUB)

var pending_job := ""

func choose_job():
	clear()
	line("Schwarzes Brett · freiwillig · +1 Marke",20)
	for id in Run.JOBS:
		menu_button(Run.JOBS[id].label,select_job.bind(id))
	menu_button("Ohne Auftrag",select_job.bind(""))

func select_job(id):
	pending_job = id
	pilot_menu()

func use_boost():
	return profile.owned("workshop") and profile.config.get_value("club","boost",false)==true

func toggle_boost():
	if profile.set_boost(not use_boost()): pilot_menu()
	else: pulse(profile.warning)

func pilot_menu():
	clear()
	screen = "chain"
	line("Flipperdock",23)
	var store = club_repo if testing else normal_repo
	if store.resume() or store.blocked: return club_home()
	bar()
	button("Zurück",club_home)
	if profile.owned("notice_board"):
		button(Run.JOBS[pending_job].label if pending_job else "Auftrag wählen",choose_job)
	var data = Catalog.get_data()
	if profile.owned("workshop"):
		var skill = "boost" if use_boost() else data.balls.plain.start
		menu_button("Standardball · "+data.skills[skill].name+" wechseln",toggle_boost)
	bar()
	for id in data.balls:
		if not profile.available(id): continue
		if row.get_child_count()==3: bar()
		button("Sprungball" if id==profile.SHED.unlock else data.balls[id].name,start_pilot.bind(id))

func start_pilot(id):
	var store = club_repo if testing else normal_repo
	if not profile.available(id) or store.resume() or store.blocked: return
	var task = pending_job if profile.owned("notice_board") else ""
	run = Run.new()
	if run.start_foundation(id,randi(),"",true,true,task,id=="plain" and use_boost()):
		save()
		chain_play()


const ChainMenu = preload("res://app/ui/chain_menu.gd")

func chain_home():
	ChainMenu.chain_home(self)

func select_ball(sandbox):
	ChainMenu.select_ball(self,sandbox)

func cycle_ball(delta,sandbox):
	ChainMenu.cycle_ball(self,delta,sandbox)

func resume_cr(saved):
	ChainMenu.resume_cr(self,saved)

func start_mini(id):
	ChainMenu.start_mini(self,id)

const SandboxMenu = preload("res://app/ui/sandbox_menu.gd")

func chain_menu():
	SandboxMenu.chain_menu(self)

func sandbox_options(index:=0):
	SandboxMenu.sandbox_options(self,index)

func set_sandbox_value(value,field):
	SandboxMenu.set_sandbox_value(self,value,field)

func sandbox_toggle(owned,id,index):
	SandboxMenu.sandbox_toggle(self,owned,id,index)

func sandbox_level(id,index):
	SandboxMenu.sandbox_level(self,id,index)

func chain_items(index:=0):
	SandboxMenu.chain_items(self,index)

func toggle_sandbox(id,index):
	SandboxMenu.toggle_sandbox(self,id,index)

func cycle_course(delta):
	SandboxMenu.cycle_course(self,delta)

func chain_start(id,skills):
	SandboxMenu.chain_start(self,id,skills)

const ChainHud = preload("res://app/ui/chain_hud.gd")

func chain_play():
	ChainHud.chain_play(self)

func chain_action(id):
	ChainHud.chain_action(self,id)

func chain_hud():
	ChainHud.chain_hud(self)

const ChainFeedback = preload("res://app/ui/chain_feedback.gd")

func chain_feedback():
	ChainFeedback.chain_feedback(self)

const OfferView = preload("res://app/ui/offer_view.gd")

func cr_offer(index):
	OfferView.cr_offer(self,index)

func swap_view(id,old_id:=""):
	OfferView.swap_view(self,id,old_id)

func cr_pick(id,old_id:=""):
	OfferView.cr_pick(self,id,old_id)

func show_diff(before,after,cfg):
	OfferView.show_diff(self,before,after,cfg)

func describe_change(id,q):
	OfferView.describe_change(self,id,q)

const GolfbagView = preload("res://app/ui/golfbag_view.gd")

func bag(index:=0):
	GolfbagView.bag(self,index)

func bag_confirm(op,id,index):
	GolfbagView.bag_confirm(self,op,id,index)

func commit_change(op,id,index):
	GolfbagView.commit_change(self,op,id,index)

const StatsView = preload("res://app/ui/stats_view.gd")

func stat_page(group:=0):
	StatsView.stat_page(self,group)

func stat_detail(key):
	StatsView.stat_detail(self,key)

func diagnose():
	if not metrics_enabled or not stats or run.s.rules!=7: return
	var report = preload("res://app/chain_replay.gd").export_report(run,stats.report(build,run.chain.seed_id),build)
	var data = JSON.stringify(report)
	var path = "user://dock-pilot-diagnose.json" if run.dock_pilot else "user://diagnose.json"
	var file = FileAccess.open(path,FileAccess.WRITE)
	if file:
		file.store_string(data)
		file.close()
	clear()
	line("Test · Diagnose",20)
	line(report.metrics,13)
	line(path if file else "Speichern fehlgeschlagen",14)
	bar()
	button("JSON kopieren",copy_report.bind(data))
	button("Zurück",chain_play if run.s.phase in ["VICTORY","DEFEAT"] else bag)
