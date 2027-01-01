extends SceneTree
const Bay = preload("res://app/bay.gd")
func _initialize():
	var f = FileAccess.open(OS.get_environment("TRACE"),FileAccess.WRITE)
	for key in [7029,7061]:
		for club in Bay.CLUBS:
			for power in [0.1,0.54,0.55,0.56,0.93,1.0]:
				for dir in [Vector2.RIGHT,Vector2.LEFT,Vector2.UP,Vector2.DOWN,Vector2(1,-0.12).normalized()]:
					var b = Bay.new(key,true,true,true)
					assert(b.launch(club,dir,power))
					while b.state==Bay.State.ROLL:
						b.tick()
						f.store_var([b.ball,b.velocity,b.z,b.vz,b.impacts,b.crab.pos,b.crab.hp,b.events,b.finds,b.stamina,b.state,b.result])
	print("bytes ",f.get_position())
	quit()
