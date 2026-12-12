extends MarginContainer

const Hole := preload("res://app/hole.gd")
const Fairway := preload("res://app/pull_aim.gd")
const Checkpoint := preload("res://app/hole_checkpoint.gd")
const Marker := preload("res://app/marker.gd")
const CREAM := Color("#fff2d6")
const PALE := Color("#b9d3c6")

const START_ITEMS: Array[Hole.Equipment] = [Hole.GLOVE, Hole.REBOUND]

var equipment_buttons: Array[Button] = []
var contract_pick := OptionButton.new()
var bank_line := Button.new()
const PRACTICE_DISTANCES := [4, 24, 8, 40, 12, 60]
var practice := ""
var trial := 0
var trial_done := false
var errors: Array[float] = [0.0, 0.0]

# Fine putts use the original response. Blend the distance slope continuously
# over 25–45% pull; thereafter each unit of pull adds the same distance.
static func launch_power(fraction: float) -> float:
	return preload("res://app/aim_state.gd").launch_power(fraction)

func set_launch_power(target: float) -> void:
	var low := 0.0
	var high := 1.0
	for i in 32:
		var mid := (low + high) * 0.5
		if launch_power(mid) < target:
			low = mid
		else:
			high = mid
	power.value = high * 100.0

var tee_angle := -12.0
var tee_power := 68.0
var previous_angle := 0.0
var previous_power := 0.0
var hole := Hole.new()
var board := Fairway.new()
var status := Label.new()
var angle := HSlider.new()
var power := HSlider.new()
var angle_label := Label.new()
var power_label := Label.new()
var stroke_button := Button.new()
var rail_pick := OptionButton.new()
var restart_button := Button.new()
var marker_button := Button.new()
var checkpoint_path := Checkpoint.PATH
var checkpoint_error := false
var build := ""

func _ready() -> void:
	var saved := Checkpoint.restore(checkpoint_path) if not checkpoint_path.is_empty() else null
	if saved != null:
		hole = saved
	build = "%s · %s" % [ProjectSettings.get_setting("application/config/version"),
		ProjectSettings.get_setting("application/config/build_number", "local")]
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 4)
	add_child(column)
	var header := HBoxContainer.new()
	column.add_child(header)
	var title := Label.new()
	title.text = "Hafengrün"
	title.add_theme_font_size_override("font_size", 25)
	title.add_theme_color_override("font_color", CREAM)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(title)
	contract_pick.add_item("Ohne Auftrag")
	contract_pick.set_item_metadata(0, "")
	for id: String in hole.contracts.offers:
		contract_pick.add_item("Zonenstopp  " + hole.contracts.label(id))
		contract_pick.set_item_metadata(contract_pick.item_count - 1, id)
		if id == hole.contract_id:
			contract_pick.select(contract_pick.item_count - 1)
	for mode: String in ["Putt-Test A", "Putt-Test B", "Rampe"]:
		contract_pick.add_item(mode)
		contract_pick.set_item_metadata(contract_pick.item_count - 1, mode)
	header.add_child(contract_pick)
	for label in ["Ohne Bande", "Flache Bande", "Steile Bande"]:
		rail_pick.add_item(label)
	rail_pick.custom_minimum_size.y = 44
	header.add_child(rail_pick)
	rail_pick.item_selected.connect(func(_index): refresh_round())
	contract_pick.item_selected.connect(select_contract)
	var version_label := Label.new()
	version_label.text = build
	version_label.add_theme_color_override("font_color", PALE)
	header.add_child(version_label)
	board.hole = hole
	board.pull_started.connect(begin_pull)
	board.drop_finished.connect(refresh_round)
	board.aim_changed.connect(set_pull_aim)
	board.pull_finished.connect(end_pull)
	board.custom_minimum_size = Vector2(0, 80)
	board.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(board)
	var choices := HBoxContainer.new()
	column.add_child(choices)
	var selected := StyleBoxFlat.new()
	selected.bg_color = Color("#315c50")
	selected.border_color = Color("#f4cf86")
	selected.set_border_width_all(2)
	selected.set_corner_radius_all(5)
	var group := ButtonGroup.new()
	for item in START_ITEMS:
		var button := Button.new()
		button.text = item.display_name
		button.toggle_mode = true
		button.button_group = group
		button.add_theme_stylebox_override("pressed", selected)
		button.custom_minimum_size.y = 44
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		choices.add_child(button)
		equipment_buttons.append(button)
		button.pressed.connect(select_equipment.bind(item))
	bank_line.text = "Bandenlinie"
	bank_line.tooltip_text = "Vergleichsschlag über zwei Banden einstellen"
	bank_line.custom_minimum_size.y = 44
	choices.add_child(bank_line)
	bank_line.pressed.connect(set_bank_line)
	status.add_theme_color_override("font_color", CREAM)
	column.add_child(status)
	var settings := HBoxContainer.new()
	settings.add_theme_constant_override("separation", 16)
	column.add_child(settings)
	var fine=Button.new()
	fine.text="Fein"
	fine.toggle_mode=true
	fine.custom_minimum_size=Vector2(48,44)
	fine.toggled.connect(func(enabled): board.fine=enabled)
	board.fine_changed.connect(func(delta): angle.value=fposmod(previous_angle+delta+180,360)-180)
	settings.add_child(fine)
	add_slider(settings, angle, angle_label, -180, 180, -12)
	add_slider(settings, power, power_label, 1, 100, 68)
	power.step = 0
	power.scrollable = false
	power.gui_input.connect(power_shortcut)
	set_launch_power(0.68)
	tee_power = power.value
	angle.value_changed.connect(func(_v): update_aim())
	power.value_changed.connect(func(_v): update_aim())
	var actions := HBoxContainer.new()
	column.add_child(actions)
	for button: Button in [stroke_button, restart_button, marker_button]:
		button.custom_minimum_size.y = 46
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		actions.add_child(button)
	stroke_button.pressed.connect(activate)
	restart_button.text = "Neu starten"
	restart_button.pressed.connect(restart)
	marker_button.pressed.connect(save_marker)
	var fill := StyleBoxFlat.new()
	fill.bg_color = Color("#f4cf86")
	fill.set_corner_radius_all(5)
	stroke_button.add_theme_stylebox_override("normal", fill)
	stroke_button.add_theme_color_override("font_color", Color("#243a36"))
	# Keep sliders and action buttons in one keyboard/controller focus ring.
	var controls: Array[Control] = [contract_pick, rail_pick, equipment_buttons[0], equipment_buttons[1], bank_line, angle, power, stroke_button, restart_button, marker_button]
	for i in controls.size():
		controls[i].focus_next = controls[i].get_path_to(controls[(i + 1) % controls.size()])
		controls[i].focus_previous = controls[i].get_path_to(controls[posmod(i - 1, controls.size())])
	stroke_button.grab_focus()
	refresh_marker()
	refresh_round()
	update_aim()
	get_viewport().size_changed.connect(update_insets)
	update_insets()
	print("GOLF_PROBE_READY ", build)

func add_slider(parent: Control, slider: HSlider, label: Label, low: int, high: int, initial: int) -> void:
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 0)
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(box)
	box.add_child(label)
	slider.min_value = low
	slider.max_value = high
	slider.step = 0
	slider.value = initial
	slider.custom_minimum_size.y = 35
	box.add_child(slider)

func power_shortcut(event: InputEvent) -> void:
	if power.editable and (event.is_action_pressed("ui_right", true) or event.is_action_pressed("ui_left", true)):
		power.value += 1.0 if event.is_action_pressed("ui_right", true) else -1.0
		power.accept_event()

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

func update_aim() -> void:
	board.direction = Vector2.from_angle(deg_to_rad(angle.value))
	board.power_fraction = power.value / 100.0 if practice == "Putt-Test A" else launch_power(power.value / 100.0)
	angle_label.text = "Richtung  %.2f°" % angle.value
	power_label.text = "%d %% · Rollweg %.1f m · Loch %.1f m" % [roundi(power.value), Hole.free_roll_distance(board.power_fraction), hole.ball.distance_to(Hole.CUP)]
	board.queue_redraw()

func begin_pull() -> void:
	previous_angle = angle.value
	previous_power = power.value
	stroke_button.disabled = true

func set_pull_aim(direction: Vector2, fraction: float) -> void:
	angle.value = rad_to_deg(direction.angle())
	power.value = fraction * 100.0

func end_pull(cancelled: bool) -> void:
	if cancelled:
		angle.value = previous_angle
		power.value = previous_power
	refresh_round()

func select_contract(index: int) -> void:
	var id: String = contract_pick.get_item_metadata(index)
	if id in ["Putt-Test A", "Putt-Test B", "Rampe"]:
		practice = id
		trial = 0
		errors.fill(0.0)
		start_trial()
		return
	hole.select_contract(id)
	refresh_round()

func start_trial() -> void:
	hole = Hole.new()
	board.hole = hole
	hole.practice_slope = practice == "Rampe"
	hole.ball = Vector2(56,32) if hole.practice_slope else Vector2(40,32)
	board.practice_target = Vector2.INF if hole.practice_slope else hole.ball + Vector2.RIGHT * float(PRACTICE_DISTANCES[trial])
	board.fast_pass = false
	board.drop_time = board.DROP_DURATION
	board.set_process(false)
	trial_done = false
	angle.value = 0
	power.value = 15
	update_aim()
	refresh_round()

func set_bank_line() -> void:
	if hole.strokes_taken == 0:
		angle.value = -22
		set_launch_power(0.81)

func select_equipment(item: Hole.Equipment) -> void:
	hole.choose(item)
	refresh_round()

func activate() -> void:
	if board.drop_time < board.DROP_DURATION:
		return
	if board.pointer != Fairway.NONE:
		return
	if trial_done:
		if practice != "Rampe":
			trial += 1
		if trial >= PRACTICE_DISTANCES.size():
			restart()
		else:
			start_trial()
		return
	if hole.state == Hole.State.AIM:
		board.fast_pass = false
		if hole.strokes_taken == 0 and practice.is_empty():
			tee_angle = angle.value
			tee_power = power.value
		if not checkpoint_path.is_empty() and practice.is_empty():
			checkpoint_error = Checkpoint.save(hole, checkpoint_path) != OK
		hole.shoot(board.direction, board.power_fraction)
	elif hole.state == Hole.State.ROLL:
		hole.brake()
	elif practice.is_empty() and hole.depart(rail_pick.selected):
		board.fast_pass = false
		angle.value = tee_angle
		power.value = tee_power
		update_aim()
		if not checkpoint_path.is_empty():
			checkpoint_error = Checkpoint.save(hole, checkpoint_path) != OK
	else:
		restart()
	refresh_round()

func restart() -> void:
	board.drop_time = board.DROP_DURATION
	board.set_process(false)
	board.finish_pull(true)
	board.fast_pass = false
	var was_practice := not practice.is_empty()
	practice = ""
	trial_done = false
	board.practice_target = Vector2.INF
	if not was_practice and not checkpoint_path.is_empty() and Checkpoint.clear(checkpoint_path) != OK:
		status.text = "Neustart fehlgeschlagen: Spielstand konnte nicht entfernt werden"
		return
	checkpoint_error = false
	var item := hole.equipment
	hole = Hole.new()
	hole.choose(item)
	rail_pick.select(0)
	contract_pick.select(0)
	board.hole = hole
	angle.value = tee_angle
	power.value = tee_power
	update_aim()
	refresh_round()

func refresh_round() -> void:
	var planning := practice.is_empty() and hole.at_stop() and board.drop_time >= board.DROP_DURATION
	rail_pick.visible = planning or hole.layout >= 0
	rail_pick.disabled = not planning
	if hole.layout >= 0:
		rail_pick.select(hole.layout)
	board.preview = rail_pick.selected if planning else -1
	contract_pick.visible = not rail_pick.visible
	contract_pick.disabled = hole.layout >= 0 or hole.strokes_taken > 0 or not practice.is_empty()
	angle.editable = hole.state == Hole.State.AIM
	power.editable = angle.editable
	for i in START_ITEMS.size():
		var button := equipment_buttons[i]
		button.set_pressed_no_signal(hole.equipment == START_ITEMS[i])
		button.disabled = hole.layout >= 0 or hole.strokes_taken > 0 or not practice.is_empty()
	bank_line.disabled = hole.layout >= 0 or hole.strokes_taken > 0 or not practice.is_empty()
	var gear_status := "Mehr Rückprall an der Bande"
	if hole.equipment.brake_retention < 1.0:
		gear_status = "Bremse bereit" if hole.brake_ready else "Bremse verbraucht"
	stroke_button.disabled = false
	match hole.state:
		Hole.State.AIM:
			status.text = "%d Schläge · %s" % [hole.strokes_left, "Zu schnell am Loch" if board.fast_pass else "Am Ball ziehen"]
			stroke_button.text = "Abschlagen"
		Hole.State.ROLL:
			status.text = "Zu schnell am Loch" if board.fast_pass else "Ball rollt  ·  %s" % gear_status
			stroke_button.text = "Bremsen" if hole.equipment.brake_retention < 1.0 else "Rollt …"
			stroke_button.disabled = not hole.brake_ready or not practice.is_empty()
		Hole.State.HOLED:
			var falling := board.drop_time < board.DROP_DURATION
			status.text = "Ball fällt …" if falling else "Eingelocht  ·  Schläge: %d" % hole.strokes_taken
			stroke_button.text = "Rollt …" if falling else "Noch einmal"
			stroke_button.disabled = falling
		Hole.State.EMPTY:
			status.text = "Keine Schläge übrig"
			stroke_button.text = "Noch einmal"
	if hole.lip_out and hole.state in [Hole.State.ROLL, Hole.State.AIM]:
		status.text = "Am Lochrand abgelenkt"
	if not practice.is_empty():
		if trial_done:
			status.text = "Rampe · Ball ruht" if hole.practice_slope else "%d m · Abweichung %.1f m" % [PRACTICE_DISTANCES[trial], hole.ball.distance_to(board.practice_target)]
			if board.practice_target.is_finite() and trial == 5:
				status.text += " · Ø kurz %.1f / mittel %.1f m" % [errors[0] / 3.0, errors[1] / 3.0]
			stroke_button.text = "Noch einmal" if hole.practice_slope else ("Fertig" if trial == 5 else "Nächster Putt")
			stroke_button.disabled = false
		elif hole.state == Hole.State.AIM:
			status.text = "Rampe · Pfeile zeigen bergab" if hole.practice_slope else "%d/6 · Zielring bei %d m" % [trial + 1, PRACTICE_DISTANCES[trial]]
	if planning:
		status.text = "Eingelocht · Planungshalt → Kai · %d Münzen" % hole.coins
		stroke_button.text = "Zum Kai"
	elif hole.layout >= 0:
		status.text = "Kai · %d Münzen · " % hole.coins + status.text
		if hole.state == Hole.State.HOLED and not stroke_button.disabled:
			stroke_button.text = "Neue Runde"
	elif not hole.contract_id.is_empty():
		var reward := hole.contracts.label(hole.contract_id)
		status.text += "  ·  %s %s" % ["Erhalten" if hole.paid else "Zonenstopp", reward]
	if checkpoint_error:
		status.text += "  ·  Speichern fehlgeschlagen"
	set_physics_process(hole.state == Hole.State.ROLL)
	board.queue_redraw()

func _physics_process(delta: float) -> void:
	var before := hole.ball
	var velocity := hole.velocity
	var fast_inside := hole.ball.distance_squared_to(Hole.CUP) <= Hole.CUP_RADIUS * Hole.CUP_RADIUS and hole.velocity.length() > Hole.CAPTURE_SPEED
	hole.step(delta)
	if hole.lip_out:
		status.text = "Am Lochrand abgelenkt"
	if hole.state == Hole.State.HOLED and not velocity.is_zero_approx():
		board.start_drop(before, velocity)
	if fast_inside and not board.fast_pass and hole.ball.distance_squared_to(Hole.CUP) > Hole.CUP_RADIUS * Hole.CUP_RADIUS:
		board.fast_pass = true
		refresh_round()
	board.queue_redraw()
	if hole.state != Hole.State.ROLL:
		trial_done = not practice.is_empty()
		if board.practice_target.is_finite():
			errors[trial % 2] += hole.ball.distance_to(board.practice_target)
		if not checkpoint_path.is_empty() and practice.is_empty():
			checkpoint_error = Checkpoint.save(hole, checkpoint_path) != OK
		refresh_round()

func refresh_marker() -> void:
	var original := Marker.read()
	marker_button.text = "Testmarke setzen" if original.is_empty() else "Marke: " + original

func save_marker() -> void:
	if Marker.keep(build) == OK:
		refresh_marker()
	else:
		marker_button.text = "Speichern fehlgeschlagen"
