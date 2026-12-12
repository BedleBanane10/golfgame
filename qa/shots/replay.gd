extends SceneTree

const MainScene := preload("res://app/main.tscn")
const Main := preload("res://app/main.gd")
const Hole := preload("res://app/hole.gd")
const POSITION_TOLERANCE := 0.02
const MAX_TICKS := 600

var failures := 0

func _initialize() -> void:
	call_deferred("run")

func expect(ok: bool, shot_name: String, detail: String) -> void:
	if not ok:
		failures += 1
		push_error("%s: %s" % [shot_name, detail])

func near_position(actual: Vector2, expected: Array) -> bool:
	return actual.distance_to(Vector2(expected[0], expected[1])) <= POSITION_TOLERANCE

func replay(game: Main, shot: Dictionary, fps: int) -> bool:
	await physics_frame
	game.restart_button.pressed.emit()
	var gear_id: String = shot.get("equipment", "brake_glove")
	for i in Main.START_ITEMS.size():
		if Main.START_ITEMS[i].id == StringName(gear_id):
			game.equipment_buttons[i].pressed.emit()
	expect(game.hole.equipment.id == StringName(gear_id), shot.name, "unexpected equipment")
	game.angle.value = shot.angle
	game.set_launch_power(float(shot.power) / 100.0)
	game.stroke_button.pressed.emit()
	var first_frame := Engine.get_process_frames()
	var ticks := 0
	var bounces: Array = []
	var checkpoint := Vector2.INF
	while game.hole.state == Hole.State.ROLL and ticks < MAX_TICKS:
		if ticks > 0 and ticks == shot.brake_after_ticks:
			game.stroke_button.pressed.emit()
		var velocity := game.hole.velocity
		# The scene runs its normal _physics_process between consecutive signals.
		await physics_frame
		ticks += 1
		if velocity.x * game.hole.velocity.x < 0:
			bounces.append("x@%d" % ticks)
		if velocity.y * game.hole.velocity.y < 0:
			bounces.append("y@%d" % ticks)
		if ticks == 96:
			checkpoint = game.hole.ball
	var frames := Engine.get_process_frames() - first_frame
	var expected_frames := ticks * fps / float(Engine.physics_ticks_per_second)
	expect(absf(frames - expected_frames) <= 1, shot.name, "unexpected number of process frames: %d" % frames)
	expect(near_position(checkpoint, shot.point_at_tick_96), shot.name, "tick 96: %s" % checkpoint)
	expect(bounces == shot.bounces, shot.name, "wall contacts: %s" % str(bounces))
	expect(ticks == shot.end_tick, shot.name, "finished at tick %d" % ticks)
	expect(near_position(game.hole.ball, shot.end_position), shot.name, "stopped at %s" % game.hole.ball)
	expect(game.hole.state == Hole.State[shot.end_state], shot.name, "wrong final state")
	expect(game.hole.brake_ready == (gear_id == "brake_glove" and shot.brake_after_ticks == 0), shot.name, "wrong remaining brake charge")
	expect(game.hole.strokes_left == Hole.STROKES - 1, shot.name, "wrong remaining stroke budget")
	print("SHOT %s  %d fps  %d frames  %d ticks  %s  %s" % [shot.name, fps, frames, ticks, game.hole.ball, str(bounces)])

	return true

func run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() != 1:
		push_error("Supply the expected frame rate after --")
		quit(1)
		return
	var fps := int(args[0])
	var definitions = JSON.parse_string(FileAccess.get_file_as_string("res://qa/shots/references.json"))
	if fps not in [30, 60, 120] or not (definitions is Array) or definitions.size() != 5 or Engine.physics_ticks_per_second != 120:
		push_error("Expected five reference shots, a supported frame rate and 120 physics ticks per second")
		quit(1)
		return
	var game: Main = MainScene.instantiate()
	game.checkpoint_path = ""
	root.add_child(game)
	for shot: Dictionary in definitions:
		var completed: bool = await replay(game, shot, fps)
		expect(completed, shot.name, "replay did not finish")
	game.free()
	print("SHOT_REPLAY_DONE failures=", failures)
	quit(0 if failures == 0 else 1)
