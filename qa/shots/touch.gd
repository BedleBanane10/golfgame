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
	await tap(game.equipment_buttons[1])
	expect(game.hole.equipment == Hole.REBOUND, "Tap should choose the rebound ball")
	await tap(game.bank_line)
	expect(game.angle.value == -22 and game.power.value == 81 and game.hole.strokes_left == 4, "Bank line must only aim")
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
