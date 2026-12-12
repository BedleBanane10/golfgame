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

func _ready():
	add_child(column)
	menu()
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
	if row.get_child_count()==1:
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
	clear()
	run = repo.resume()
	line("Hafengrün",32)
	line(build+" · Marke "+Marker.read())
	if repo.warning:
		line(repo.warning)
	bar()
	if run:
		button("Fortsetzen",play)
	button("Neue Hafenrunde",setup.bind(randi()))
	bar()
	button("Übungsplatz",practice.bind(false))
	if Legacy.restore():
		button("Alte Runde",practice.bind(true))

func practice(legacy):
	clear()
	old = preload("res://app/main.tscn").instantiate()
	if not legacy:
		old.checkpoint_path = ""
	old.size_flags_vertical = SIZE_EXPAND_FILL
	column.add_child(old)
	bar()
	button("Zum Menü",menu)

func setup(seed_value):
	clear()
	key = seed_value
	line("Hafenrunde · Startausrüstung",24)
	bar()
	button("Bremshandschuh",contracts.bind("brake_glove"))
	button("Abprall-Ball",contracts.bind("rebound_ball"))
	bar()
	button("Zurück",menu)

func contracts(id):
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
	run = Run.new()
	if run.start(key,gear,id):
		save()
		play()

func save():
	if not repo.save(run):
		repo.warning = "Speichern fehlgeschlagen"

func play():
	clear()
	var s = run.s
	if s.phase in ["VICTORY","DEFEAT"]:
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
		line("Shop · Mehrfachkauf möglich" if s.phase=="SHOP" else "Ein Fundstück wählen",21)
		for id in s.offers:
			var item = Run.Rules.data.stock[id]
			bar()
			var price = int(item[2]) if s.phase=="SHOP" else 0
			button("%s · %s   %s" % [item[0],item[1],str(price)+" Münzen" if price else "Gratis"],choose.bind(id)).disabled = price>s.coins
		if s.phase=="SHOP":
			bar()
			button("Verlassen",choose.bind("leave"))
		return
	if s.phase=="CONTRACT":
		line("Zusatzauftrag",22)
		bar()
		button("Ohne",choose.bind(""))
		button("Zone · +1 Schlag",choose.bind("zone.stroke"))
		if "master" in run.plan.contracts:
			button("Über Bande einlochen · +2 Münzen",choose.bind("master"))
		else:
			button("Zone · +2 Münzen",choose.bind("zone.coins"))
		return
	board = Board.new()
	board.hole = run.hole
	board.size_flags_vertical = SIZE_EXPAND_FILL
	column.add_child(board)
	if s.phase=="PLANNING":
		board.hole = Run.Hole.new()
		board.set_process_input(false)
		preview(0)
		line("Kai   ›   Shop → Werft    /    Truhe → Lagune")
		bar()
		for i in 3:
			button(["Keine","Flach","Steil"][i],preview.bind(i))
		button("Zum Kai",depart)
		return
	if run.hole.boss:
		line("Angriff beim Abschlag · Kugel zurückspielen oder über Bande zur Platte" if s.armor else "Schleuse offen · Jetzt einlochen!")
	bar()
	angle = slider(-180,180,-12.3,0.1)
	power = slider(1,100,68,0.1)
	action = button("Abschlagen",strike)
	button("Menü",menu)
	board.aim_changed.connect(aim)
	angle.value_changed.connect(update_aim)
	power.value_changed.connect(update_aim)
	update_aim(0)
	action.grab_focus()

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
	board.power_fraction = power.value/100
	action.text = "Abschlagen %d%%" % power.value
	board.queue_redraw()

func choose(id):
	if run.decide(id):
		save()
		play()

func strike():
	if run.s.phase=="ROLLING":
		run.brake()
	elif board.pointer == Board.NONE:
		save()
		run.shoot(board.direction,board.power_fraction)
	if run.s.phase=="ROLLING":
		for c in row.get_children():
			if c is Slider:
				c.editable = false
			elif c is Button:
				c.disabled = c!=action or not run.hole.brake_ready
		action.text = "Bremsen" if run.hole.brake_ready else "Rollt …"

func _physics_process(_dt):
	if run and run.s.phase=="ROLLING":
		run.tick()
		board.queue_redraw()
		if run.s.phase!="ROLLING":
			save()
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
