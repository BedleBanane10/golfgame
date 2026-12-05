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
		print("PUTT ", percent, "% offset=", offset, " holed=", holed, " fast=", message)
		passed = passed and holed == (percent == 20) and message == (percent == 30)
		passed = passed and ((percent == 10 and offset < 0) or (percent == 20 and offset == 0) or (percent == 30 and offset > 0))
		game.free()
	quit(0 if passed else 1)
