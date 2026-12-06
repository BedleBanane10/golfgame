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
	quit(0 if passed else 1)
