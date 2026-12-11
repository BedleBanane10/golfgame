extends SceneTree

const Hole := preload("res://app/hole.gd")
const Main := preload("res://app/main.gd")
const Scene := preload("res://app/main.tscn")

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var passed := true
	for percent: int in [10, 20, 30]:
		var game: Main = Scene.instantiate()
		game.checkpoint_path = ""
		root.add_child(game)
		game.hole.ball = Hole.CUP - Vector2(8, 0)
		game.angle.value = 0
		game.power.value = percent
		game.activate()
		for tick in 600:
			game._physics_process(1.0 / 120.0)
			if game.hole.state != Hole.State.ROLL:
				break
		var offset := game.hole.ball.x - Hole.CUP.x
		var holed := game.hole.state == Hole.State.HOLED
		var message := game.status.text.contains("Zu schnell")
		if holed:
			passed = passed and game.board.drop_time == 0 and game.stroke_button.disabled
			game.activate()
			passed = passed and game.hole.state == Hole.State.HOLED and game.hole.strokes_taken == 1
			game.board._process(game.board.DROP_DURATION)
			passed = passed and game.status.text.contains("Eingelocht") and not game.stroke_button.disabled
		print("PUTT ", percent, "% offset=", offset, " holed=", holed, " fast=", message)
		passed = passed and holed == (percent == 20) and message == (percent == 30)
		passed = passed and ((percent == 10 and offset < 0) or (percent == 20 and offset == 0) or (percent == 30 and offset > 0))
		game.free()
	for offset_y: float in [3.6, 4.4]:
		var hole := Hole.new()
		hole.ball = Hole.CUP + Vector2(-2.0, offset_y)
		hole.shoot(Vector2.RIGHT, 0.1)
		for tick in 120:
			hole.step(1.0 / 120.0)
		passed = passed and ((hole.state == Hole.State.HOLED) == (offset_y < 4.0))
	# Same entry speed, different lateral offset: only the graze lips out.
	for lateral: float in [0.0, 3.5, -3.5]:
		var shot := Hole.new()
		shot.ball = Hole.CUP + Vector2(-4.1, lateral)
		shot.shoot(Vector2.RIGHT, 0.145)
		for tick in 200:
			shot.step(1.0 / 120.0)
		passed = passed and (shot.lip_out == (lateral != 0.0))
		passed = passed and ((shot.state == Hole.State.HOLED) == (lateral == 0.0))
		if lateral != 0.0:
			passed = passed and absf(shot.ball.y - Hole.CUP.y) < absf(lateral)
	for mode: String in ["Putt-Test A", "Putt-Test B"]:
		var practice_game: Main = Scene.instantiate()
		practice_game.checkpoint_path = ""
		root.add_child(practice_game)
		for index in practice_game.contract_pick.item_count:
			if practice_game.contract_pick.get_item_metadata(index) == mode:
				practice_game.contract_pick.select(index)
				practice_game.contract_pick.item_selected.emit(index)
		for index in 6:
			practice_game.activate()
			for tick in 600:
				practice_game._physics_process(1.0 / 120.0)
				if practice_game.trial_done:
					break
			passed = passed and practice_game.trial == index and practice_game.trial_done
			if index == 5:
				passed = passed and practice_game.status.text.contains("Ø kurz")
			practice_game.activate()
		passed = passed and practice_game.practice.is_empty() and practice_game.hole.ball == Hole.TEE
		practice_game.free()
	var ramp := Hole.new()
	ramp.practice_slope = true
	ramp.ball = Vector2(68, 32)
	ramp.shoot(Vector2.RIGHT, 0.15)
	for tick in 600:
		ramp.step(1.0 / 120.0)
	passed = passed and ramp.state == Hole.State.AIM and ramp.ball.x < Hole.RAMP.position.x
	var last_distance := -1.0
	for step in 101:
		var distance := Hole.free_roll_distance(Main.launch_power(step / 100.0))
		passed = passed and distance > last_distance
		last_distance = distance
	var mid := Hole.free_roll_distance(Main.launch_power(0.6)) - Hole.free_roll_distance(Main.launch_power(0.5))
	var long := Hole.free_roll_distance(Main.launch_power(0.9)) - Hole.free_roll_distance(Main.launch_power(0.8))
	passed = passed and is_equal_approx(mid, long) and is_equal_approx(Main.launch_power(1.0), 1.0)
	print("PUTT_CURVE_RIM_RAMP ", "passed" if passed else "failed")
	quit(0 if passed else 1)
