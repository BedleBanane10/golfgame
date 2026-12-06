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
var tee_angle := -12.0
var tee_power := 68.0
var previous_aim := Vector2.ZERO
var hole := Hole.new()
var board := Fairway.new()
var status := Label.new()
var angle := HSlider.new()
var power := HSlider.new()
var angle_label := Label.new()
var power_label := Label.new()
var stroke_button := Button.new()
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
	header.add_child(contract_pick)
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
	bank_line.tooltip_text = "Richtung −22° und Kraft 81 % einstellen"
	bank_line.custom_minimum_size.y = 44
	choices.add_child(bank_line)
	bank_line.pressed.connect(set_bank_line)
	status.add_theme_color_override("font_color", CREAM)
	column.add_child(status)
	var settings := HBoxContainer.new()
	settings.add_theme_constant_override("separation", 16)
	column.add_child(settings)
	add_slider(settings, angle, angle_label, -180, 180, -12)
	add_slider(settings, power, power_label, 1, 100, 68)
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
	var controls: Array[Control] = [contract_pick, equipment_buttons[0], equipment_buttons[1], bank_line, angle, power, stroke_button, restart_button, marker_button]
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
	slider.step = 1
	slider.value = initial
	slider.custom_minimum_size.y = 35
	box.add_child(slider)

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
	board.power_fraction = power.value / 100.0
	angle_label.text = "Richtung  %d°" % roundi(angle.value)
	power_label.text = "%d %% · Rollweg %.1f m · Loch %.1f m" % [roundi(power.value), Hole.free_roll_distance(board.power_fraction), hole.ball.distance_to(Hole.CUP)]
	board.queue_redraw()

func begin_pull() -> void:
	previous_aim = Vector2(angle.value, power.value)
	stroke_button.disabled = true

func set_pull_aim(direction: Vector2, fraction: float) -> void:
	angle.value = roundi(rad_to_deg(direction.angle()))
	power.value = roundi(fraction * 100.0)

func end_pull(cancelled: bool) -> void:
	if cancelled:
		angle.value = previous_aim.x
		power.value = previous_aim.y
	refresh_round()

func select_contract(index: int) -> void:
	hole.select_contract(contract_pick.get_item_metadata(index))
	refresh_round()

func set_bank_line() -> void:
	if hole.strokes_taken == 0:
		angle.value = -22
		power.value = 81

func select_equipment(item: Hole.Equipment) -> void:
	hole.choose(item)
	refresh_round()

func activate() -> void:
	if board.drop_time < board.DROP_DURATION:
		return
	if board.pointer != Fairway.NONE:
		return
	if hole.state == Hole.State.AIM:
		board.fast_pass = false
		if hole.strokes_taken == 0:
			tee_angle = angle.value
			tee_power = power.value
		if not checkpoint_path.is_empty() and not hole.contract_id.is_empty():
			checkpoint_error = Checkpoint.save(hole, checkpoint_path) != OK
		hole.shoot(board.direction, power.value / 100.0)
	elif hole.state == Hole.State.ROLL:
		hole.brake()
	else:
		restart()
	refresh_round()

func restart() -> void:
	board.drop_time = board.DROP_DURATION
	board.set_process(false)
	board.finish_pull(true)
	board.fast_pass = false
	if not checkpoint_path.is_empty() and Checkpoint.clear(checkpoint_path) != OK:
		status.text = "Neustart fehlgeschlagen: Spielstand konnte nicht entfernt werden"
		return
	checkpoint_error = false
	var item := hole.equipment
	hole = Hole.new()
	hole.choose(item)
	contract_pick.select(0)
	board.hole = hole
	angle.value = tee_angle
	power.value = tee_power
	update_aim()
	refresh_round()

func refresh_round() -> void:
	contract_pick.disabled = hole.strokes_taken > 0
	angle.editable = hole.state == Hole.State.AIM
	power.editable = angle.editable
	for i in START_ITEMS.size():
		var button := equipment_buttons[i]
		button.set_pressed_no_signal(hole.equipment == START_ITEMS[i])
		button.disabled = hole.strokes_taken > 0
	bank_line.disabled = hole.strokes_taken > 0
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
			stroke_button.disabled = not hole.brake_ready
		Hole.State.HOLED:
			var falling := board.drop_time < board.DROP_DURATION
			status.text = "Ball fällt …" if falling else "Eingelocht  ·  Schläge: %d" % hole.strokes_taken
			stroke_button.text = "Rollt …" if falling else "Noch einmal"
			stroke_button.disabled = falling
		Hole.State.EMPTY:
			status.text = "Keine Schläge übrig"
			stroke_button.text = "Noch einmal"
	if not hole.contract_id.is_empty():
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
	if hole.state == Hole.State.HOLED and not velocity.is_zero_approx():
		board.start_drop(before, velocity)
	if fast_inside and not board.fast_pass and hole.ball.distance_squared_to(Hole.CUP) > Hole.CUP_RADIUS * Hole.CUP_RADIUS:
		board.fast_pass = true
		refresh_round()
	board.queue_redraw()
	if hole.state != Hole.State.ROLL:
		if not checkpoint_path.is_empty() and not hole.contract_id.is_empty():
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
