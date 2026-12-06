extends "res://app/fairway.gd"

signal pull_started
signal aim_changed(world_direction: Vector2, fraction: float)
signal pull_finished(cancelled: bool)

const NONE := -3
const MOUSE := -2
const HIT_SIZE := 30.0
const DEAD_ZONE := 4.0
const FULL_PULL := 145.0
var pointer := NONE
var start := Vector2.ZERO

func _input(event: InputEvent) -> void:
	if hole == null or not is_visible_in_tree() or event.device == InputEvent.DEVICE_ID_EMULATION:
		return
	if event is InputEventScreenTouch:
		handle_button(event.index, event.position, event.pressed, event.canceled)
	elif event is InputEventScreenDrag:
		handle_motion(event.index, event.position)
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		handle_button(MOUSE, event.position, event.pressed, event.canceled)
	elif event is InputEventMouseMotion and pointer == MOUSE:
		handle_motion(MOUSE, event.position)

func handle_button(id: int, point: Vector2, down: bool, cancelled: bool) -> void:
	if pointer != NONE and id != pointer:
		get_viewport().set_input_as_handled()
		return
	if down and not cancelled and pointer == NONE and hole.state == Hole.State.AIM:
		var local := get_global_transform_with_canvas().affine_inverse() * point
		if not Rect2(Vector2.ZERO, size).has_point(local) or local.distance_to(project(hole.ball)) > HIT_SIZE:
			return
		pointer = id
		start = point
		pull_started.emit()
	elif pointer == id and (not down or cancelled):
		var too_short := start.distance_to(point) <= DEAD_ZONE
		if not cancelled and not too_short:
			update_pull(point)
		finish_pull(cancelled or too_short)
	else:
		return
	get_viewport().set_input_as_handled()

func handle_motion(id: int, point: Vector2) -> void:
	if pointer == NONE:
		return
	if id == pointer:
		update_pull(point)
	get_viewport().set_input_as_handled()

func update_pull(point: Vector2) -> void:
	var offset := point - start
	if offset.length() <= DEAD_ZONE:
		return
	var backward := offset.normalized()
	var available := FULL_PULL
	var bounds := get_viewport_rect()
	for axis: int in [0, 1]:
		if absf(backward[axis]) > 0.001:
			var edge := bounds.end[axis] - 2.0 if backward[axis] > 0 else bounds.position[axis] + 2.0
			available = minf(available, (edge - start[axis]) / backward[axis])
	var fraction := clampf((offset.length() - DEAD_ZONE) / maxf(1.0, available - DEAD_ZONE), 0.01, 1.0)
	var inverse := get_global_transform_with_canvas().affine_inverse()
	aim_changed.emit(unproject_direction(inverse * start - inverse * point), fraction)

func finish_pull(cancelled: bool) -> void:
	if pointer != NONE:
		pointer = NONE
		pull_finished.emit(cancelled)

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		finish_pull(true)
