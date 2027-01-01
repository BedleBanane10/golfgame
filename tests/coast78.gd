extends SceneTree
const Bay = preload("res://app/bay.gd")

func _initialize():
	var changed = 0
	var wet = 0
	for key in [7029,7061]:
		for route in [
			[Vector2(22,15),Vector2(37,7),Vector2(56,7),Vector2(72,7)],
			[Vector2(22,15),Vector2(37,7),Vector2(56,7),Vector2(70,15),Vector2(76,24),Vector2(89,27)],
			[Vector2(26,38),Vector2(45,38),Vector2(64,34),Vector2(78,29),Vector2(86,21),Vector2(86,6),Vector2(86,22),Vector2(89,27)],
			[Vector2(26,38),Vector2(45,38),Vector2(64,34),Vector2(78,29),Vector2(89,27)]]:
			var game = Bay.new(key,true,true,true)
			game.explore(true)
			for goal in route:
				if game.result=="cache": game.decide("skip")
				var power = minf(1,sqrt(46*game.ball.distance_to(goal))/32)
				assert(game.launch("putter.v1",game.ball.direction_to(goal),power))
				while game.state==Bay.State.ROLL: game.tick()
			assert(game.result==("side.v1" if route.size()==4 else "main.v1"))
			if route.size()==8:
				assert("shell.v1:bay1" in game.secured and game.stamina>=2)
			else: assert(game.stamina>=3)
			assert(game.zones.bay.modules.size()==12)
			for part in game.zones.bay.modules: assert(not game.water(part.footprint.get_center()))
		for club in Bay.CLUBS:
			for power in [0.1,0.54,0.55,0.56,0.93,1.0]:
				for dir in [Vector2.RIGHT,Vector2.LEFT,Vector2.UP,Vector2.DOWN,Vector2(1,-0.12).normalized()]:
					var b = Bay.new(key,true,true,true)
					b.explore(true)
					for i in 23: b.tick()
					var old = Bay.new(key,true,true,true)
					old.explore()
					for i in 23: old.tick()
					assert(old.launch(club,dir,power))
					while old.state==Bay.State.ROLL: old.tick()
					var points = b.predict(club,dir,power,true,true)
					assert(not points.is_empty())
					assert(b.stamina==10 and b.waiting==23)
					assert(b.launch(club,dir,power))
					for pt in points:
						b.tick()
						assert(pt[0]==(b.splash if b.splash.is_finite() else b.ball) and pt[1]==b.z)
					while b.state==Bay.State.ROLL: b.tick()
					if old.ball!=b.ball or old.splash!=b.splash or old.chain.ticks!=b.chain.ticks: changed += 1
					if b.splash.is_finite():
						wet += 1
						assert(b.ball==b.safe_ball)
					assert(b.stamina<=10-Bay.CLUBS[club][1])
			var fall = Bay.new(key,true,true,true)
			fall.explore(true)
			assert(fall.ground(fall.ball)>1.5)
			var path = fall.predict(club,Vector2.LEFT,1.0,true,true)
			assert(fall.launch(club,Vector2.LEFT,1.0))
			var frames = 0
			while fall.state==Bay.State.ROLL:
				fall.tick()
				if fall.falling: frames += 1
				if fall.sink_ticks==1:
					assert(is_equal_approx(fall.z+fall.ground(fall.ball),-2.0))
					assert(path.back()==[fall.ball,fall.z])
			assert(frames>42 and fall.ball==fall.safe_ball and fall.stamina==10-Bay.CLUBS[club][1])
		var sim = Bay.new(key,true,true,true)
		var crossing = Bay.new(key,true,true,true)
		crossing.explore(true)
		crossing.ball = Vector2(10,6)
		assert(crossing.launch("wedge.v1",Vector2.RIGHT,0.55))
		while crossing.state==Bay.State.ROLL: crossing.tick()
		assert(crossing.ball.x>21 and not crossing.splash.is_finite())
		sim.explore(true)
		assert(sim.launch("wedge.v1",Vector2.LEFT,1.0))
		while sim.state==Bay.State.ROLL:
			var x = sim.ball.x
			sim.tick()
			if sim.z>0: assert(sim.ball.x<x)
		assert(sim.splash.x<3 and sim.stamina==8)
		assert(sim.checkpoint("user://test78"))
		var replay = Bay.replay(FileAccess.open("user://test78",FileAccess.READ).get_var())
		assert(replay.exploring and replay.ball==sim.ball and replay.stamina==8)
	var board = preload("res://app/coast/board.gd").new()
	board.adjust_zoom(3)
	assert(board.zoom==1.6)
	board.adjust_zoom(0.1)
	assert(board.zoom==0.65)
	board.center_aim()
	assert(board.zoom==1)
	for node in [board.sea.land,board.sea.golf,board.sea.camera,board.sea.path]: node.free()
	board.sea.free()
	board.ambient.free()
	board.free()
	print("changed=",changed," wet=",wet)
	print("B78 180 shots passed")
	quit()
