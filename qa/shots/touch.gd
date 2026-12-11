extends SceneTree

const Main := preload("res://app/main.gd")
const Scene := preload("res://app/main.tscn")
const Hole := preload("res://app/hole.gd")

var failed := false

func _initialize() -> void:
	call_deferred("run")

func expect(value: bool, detail: String) -> void:
	if not value:
		failed = true
		push_error(detail)

func tap(button: Control) -> void:
	var point := button.get_global_rect().get_center()
	for down in [true, false]:
		var event := InputEventScreenTouch.new()
		event.index = 0
		event.position = point
		event.pressed = down
		root.push_input(event, true)
		await process_frame

func test_layout(size: Vector2i) -> bool:
	root.size = size
	var game: Main = Scene.instantiate()
	game.checkpoint_path = ""
	root.add_child(game)
	await process_frame
	await process_frame
	var ball := game.board.get_global_transform_with_canvas() * game.board.project(game.hole.ball)
	touch(ball, true)
	var drag := InputEventScreenDrag.new()
	drag.position = ball + Vector2(20, 0)
	root.push_input(drag, true)
	var weak := game.power.value
	drag.position = ball + Vector2(65, 0)
	root.push_input(drag, true)
	expect(game.power.value > weak and game.board.direction.x < -0.99, "Longer pull should aim further in the opposite direction")
	touch(drag.position, false)
	expect(game.hole.strokes_taken == 0 and not game.stroke_button.disabled, "Release only sets aim")
	var kept := game.power.value
	touch(ball, true)
	drag.position = ball - Vector2(10, 0)
	root.push_input(drag, true)
	touch(drag.position, false, true)
	expect(game.power.value == kept and game.board.direction.x < -0.99, "Cancel should restore the previous aim")
	# A pull of the same length near the left edge and in open space
	# must yield the same strength even while aiming toward the right.
	var limits := game.board.get_global_rect()
	var edge_start := Vector2(limits.position.x + 41, limits.get_center().y)
	for origin: Vector2 in [edge_start, limits.get_center()]:
		touch(origin, true)
		drag.position = origin - Vector2(35, 0)
		root.push_input(drag, true)
		touch(drag.position, false)
		expect(absf(game.power.value - 100.0 * 31 / 141) < 0.001, "Pull scale changed at screen edge")
	await tap(game.equipment_buttons[1])
	expect(game.hole.equipment == Hole.REBOUND, "Tap should choose the rebound ball")
	await tap(game.bank_line)
	expect(game.angle.value == -22 and is_equal_approx(game.board.power_fraction, 0.81) and game.hole.strokes_left == 4, "Bank line must only aim")
	await tap(game.stroke_button)
	expect(game.hole.strokes_left == 3 and game.hole.state == Hole.State.ROLL, "A tap should strike once")
	await tap(game.restart_button)
	await tap(game.equipment_buttons[0])
	await tap(game.stroke_button)
	expect(game.hole.brake_ready and game.hole.state == Hole.State.ROLL and game.hole.strokes_left == 3, "Lifting the finger must not also brake")
	await tap(game.stroke_button)
	expect(not game.hole.brake_ready and game.hole.strokes_left == 3, "A second tap must use one brake")
	game.free()
	return true

func run() -> void:
	for size: Vector2i in [Vector2i(640, 360), Vector2i(640, 1100)]:
		var completed: bool = await test_layout(size)
		expect(completed, "Touch sequence did not finish")
	print("TOUCH_SEQUENCES ", "failed" if failed else "passed")
	quit(1 if failed else 0)

func touch(point: Vector2, pressed: bool, cancelled := false) -> void:
	var event := InputEventScreenTouch.new()
	event.position = point
	event.pressed = pressed
	event.canceled = cancelled
	root.push_input(event, true)
