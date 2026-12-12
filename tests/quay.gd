extends SceneTree

const Hole := preload("res://app/hole.gd")
const Save := preload("res://app/hole_checkpoint.gd")
const Main := preload("res://app/main.tscn")

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var path := "user://quay-%d.cfg" % OS.get_process_id()
	for index in Hole.RAILS.size():
		assert(DirAccess.copy_absolute("res://tests/landing_v1.cfg", path) == OK)
		var game = Main.instantiate()
		game.checkpoint_path = path
		root.add_child(game)
		assert(game.hole.at_stop() and not game.hole.brake_ready)
		game.rail_pick.select(index)
		game.rail_pick.item_selected.emit(index)
		assert(game.board.preview == index)
		game.activate()
		game.free()
		var hole := Save.restore(path)
		assert(hole.layout == index and hole.brake_ready and hole.coins == 2)
		assert(not hole.depart(0) and not hole.choose(Hole.REBOUND))
		assert(not hole.select_contract("zone.stroke"))
		assert(hole.shoot(Hole.CUP - hole.ball, 0.68))
		for frame in 600:
			hole.step(1.0 / 120)
		assert((hole.state == Hole.State.HOLED) == (index == 0))
		if index > 0:
			assert(hole.ball.distance_to(Hole.CUP) > 20)
		assert(Save.clear(path) == OK)
	print("QUAY_OK")
	quit()
