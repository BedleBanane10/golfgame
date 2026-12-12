extends SceneTree

const Hole := preload("res://app/hole.gd")
const Marker := preload("res://app/marker.gd")
const MainScene := preload("res://app/main.tscn")
const DT := 1.0 / 120.0

var checks := 0
var issues: Array[String] = []

func _initialize() -> void:
	call_deferred("run")

func check(value: bool, message: String) -> void:
	checks += 1
	if not value:
		issues.append(message)
		push_error(message)

func rest(hole: Hole) -> void:
	for i in 1000:
		hole.step(DT)
		if hole.state != Hole.State.ROLL:
			return
	check(false, "Ball must settle within the simulated time budget")

func run() -> void:
	var hole := Hole.new()
	check(not hole.brake(), "Cannot brake during setup")
	check(not hole.shoot(Vector2.ZERO, 1), "Zero aim must be rejected")
	check(hole.shoot(Vector2.RIGHT, 0.7), "Strike accepted")
	check(not hole.shoot(Vector2.RIGHT, 0.5), "Cannot strike a rolling ball")
	check(hole.brake() and not hole.brake(), "Only one brake per hole")
	rest(hole)
	check(hole.state == Hole.State.AIM and hole.strokes_left == 3, "Can take the second stroke")
	for i in 3:
		hole.shoot(Vector2.DOWN, 0.05)
		rest(hole)
	check(hole.state == Hole.State.EMPTY and not hole.brake_ready, "Stroke budget and spent brake persist")
	hole = Hole.new()
	hole.shoot(Vector2.LEFT, 1)
	for i in 25:
		hole.step(DT)
	check(hole.velocity.x > 0 and hole.ball.x >= Hole.RADIUS, "Wall rebounds inward")
	hole = Hole.new()
	var distance := Hole.TEE.distance_to(Hole.CUP)
	hole.shoot(Hole.CUP - Hole.TEE, sqrt(2 * Hole.DRAG * distance) / Hole.SPEED)
	rest(hole)
	check(hole.state == Hole.State.HOLED and hole.ball == Hole.CUP, "Reachable cup and stopped ball")

	var path := "user://marker-test-%d-%d.cfg" % [OS.get_process_id(), Time.get_ticks_usec()]
	check(Marker.keep("build-a", path) == OK and Marker.read(path) == "build-a", "Persist original build")
	check(Marker.keep("build-b", path) == OK and Marker.read(path) == "build-a", "Upgrade preserves original build")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	var game = MainScene.instantiate()
	game.checkpoint_path = ""
	root.add_child(game)
	await process_frame
	check(game.stroke_button.text == "Abschlagen" and game.board.hole == game.hole, "Default scene and HUD")
	game.stroke_button.pressed.emit()
	check(game.hole.state == Hole.State.ROLL, "Active HUD reaches game rules")
	game.stroke_button.pressed.emit()
	check(not game.hole.brake_ready, "Second action brakes")
	game.restart_button.pressed.emit()
	check(game.hole.state == Hole.State.AIM and game.hole.brake_ready, "Restart refreshes the UI and state")
	game.equipment_buttons[1].pressed.emit()
	game.bank_line.pressed.emit()
	check(game.hole.equipment == Hole.REBOUND and game.hole.ball == Hole.TEE and game.hole.strokes_left == Hole.STROKES, "Setup does not strike")
	check(game.angle.value == -22 and is_equal_approx(game.board.power_fraction, 0.81), "Reference line sets aim and power")
	game.stroke_button.pressed.emit()
	check(game.equipment_buttons[0].disabled and game.bank_line.disabled and game.stroke_button.disabled, "Passive ball locks choice and has no active action")
	check(not game.hole.choose(Hole.GLOVE) and not game.hole.brake(), "Cannot equip or brake the rolling rebound ball")
	rest(game.hole)
	game.restart_button.pressed.emit()
	check(game.hole.equipment == Hole.REBOUND and game.angle.value == -22 and is_equal_approx(game.board.power_fraction, 0.81), "Restart preserves the first shot for comparison")
	game.equipment_buttons[0].pressed.emit()
	game.stroke_button.pressed.emit()
	game.stroke_button.pressed.emit()
	rest(game.hole)
	check(not game.hole.choose(Hole.REBOUND) and not game.hole.brake_ready, "Stopping does not unlock the gear or refund the brake")
	game.restart_button.pressed.emit()
	check(game.hole.brake_ready and not game.equipment_buttons[1].disabled, "Fresh hole restores the glove charge and tee selection")
	game.free()
	print("GOLF_SMOKE ", checks - issues.size(), "/", checks)
	quit(0 if issues.is_empty() else 1)
