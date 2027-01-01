extends SceneTree
const Bay = preload("res://app/bay.gd")
const View = preload("res://app/bay_view.gd")

func _initialize():
	check.call_deferred()

func check():
	var changed = 0
	var shore = 0
	for seed_id in [7029,7061]:
		for club in Bay.CLUBS:
			for power in [0.1,0.54,0.55,0.56,0.93,1.0]:
				for dir in [Vector2.RIGHT,Vector2.LEFT,Vector2.UP,Vector2.DOWN,Vector2(1,-0.12).normalized()]:
					var old = Bay.new(seed_id,true,true,true)
					var b = old.snapshot()
					b.camera_rules = true
					assert(b.launch(club,dir,power) and old.launch(club,dir,power))
					var same = true
					while b.state==Bay.State.ROLL:
						b.tick()
						old.tick()
						assert(b.ball.x>=1 and b.ball.x<=99 and b.ball.y>=1 and b.ball.y<=43)
						if same and [b.ball,b.velocity]!=[old.ball,old.velocity]:
							assert(club=="wedge.v1" and b.z>0)
							if old.boundary_hit: shore += 1
							else:
								var rock = b.zones.bay.wall
								assert(b.z<=rock.height and old.ball.distance_to(Bay.Sweep.nearest(old.ball,rock.a,rock.b))<2)
							changed += 1
							same = false
					if same: assert(b.events==old.events and b.stamina==old.stamina)
		for y in [16.9,17.1,23.0]:
			var edge = Bay.new(seed_id,true,true,true)
			edge.camera_rules = true
			edge.ball = Vector2(39,y)
			assert(edge.launch("putter.v1",Vector2.RIGHT,0.85))
			while edge.state==Bay.State.ROLL: edge.tick()
			assert(edge.impacts==(0 if y<17 else 1))
		for current in [false,true]:
			var sample = Bay.new(seed_id,true,true,true)
			sample.camera_rules = current
			for i in 13: sample.tick()
			assert(sample.launch("wedge.v1",Vector2.LEFT,1.0))
			while sample.state==Bay.State.ROLL: sample.tick()
			assert(sample.checkpoint("user://shore76.v4"))
			var saved = Bay.replay(FileAccess.open("user://shore76.v4",FileAccess.READ).get_var())
			assert(saved.camera_rules==current and saved.ball==sample.ball and saved.history==sample.history)
		for zone in ["bay","coast"]:
			var sim = Bay.new(seed_id,true,true,true)
			sim.zone = zone
			sim.camera_rules = true
			var area = sim.zones[zone]
			var ramp = sim.snapshot()
			ramp.ball = area.slope.get_center()
			assert(ramp.launch("putter.v1",Vector2.RIGHT,0.8))
			ramp.tick()
			assert(ramp.velocity.y*area.gravity>0)
			var wall = area.wall
			sim.ball = (wall.a+wall.b)/2
			assert(sim.launch("wedge.v1",Vector2.RIGHT,1.0))
			sim.z = wall.height+0.001
			sim.vz = -4
			sim.tick()
			assert(sim.ball.distance_to(Bay.Sweep.nearest(sim.ball,wall.a,wall.b))>=1.999)
			sim.ball = Vector2(1,1)
			sim.velocity = Vector2(-10,-12)
			sim.tick()
			assert(sim.ball==Vector2.ONE and not sim.boundary_hit)
	assert(changed==22 and shore==18)
	print("Changed shots ",changed," shoreline ",shore)
	var v = View.new()
	v.graphics = true
	v.tide = true
	v.combat = true
	v.multi = true
	v.save_path = "user://probe77.v4"
	root.add_child(v)
	v.size = Vector2(640,360)
	v.set_physics_process(false)
	await process_frame
	await process_frame
	var board = v.board
	board.follow(0)
	for angle in 16:
		board.orbit(Vector2(TAU/16,3 if angle%2 else -3))
		for frame in 30: board.follow(1.0/60)
		assert(board.pitch>=12 and board.pitch<=70)
		assert(Rect2(Vector2.ZERO,board.size).has_point(board.project(v.bay.ball)))
	var command = [board.direction,board.power_fraction]
	var p = Vector2(200,140)
	board.handle_button(1,p,true,false)
	board.handle_button(2,p,true,false)
	board.handle_motion(2,p+Vector2(80,60))
	assert(board.zoom==0.65)
	board.handle_button(1,p,false,false)
	board.handle_motion(2,p+Vector2(90,60))
	board.handle_button(2,p,false,false)
	assert(board.manual and board.pointer==board.NONE and command==[board.direction,board.power_fraction])
	var yaw = board.yaw
	for i in 60: board.follow(0.016)
	assert(board.yaw==yaw)
	v.action("center")
	v.action("center")
	assert(board.center_left>0 and not board.looking)
	assert(board.zoom==1.0)
	var stick = InputEventJoypadMotion.new()
	stick.axis = JOY_AXIS_RIGHT_X
	stick.axis_value = 0.8
	v._input(stick)
	v._process(0.016)
	assert(board.manual and board.yaw!=yaw)
	var click = InputEventJoypadButton.new()
	click.button_index = JOY_BUTTON_LEFT_STICK
	click.pressed = true
	v._input(click)
	stick.axis = JOY_AXIS_RIGHT_Y
	v._input(stick)
	v._process(0.016)
	assert(board.zoom>1 and command==[board.direction,board.power_fraction])
	click.pressed = false
	v._input(click)
	click.button_index = JOY_BUTTON_RIGHT_STICK
	click.pressed = true
	v._input(click)
	assert(board.center_left>0 and board.zoom==1)
	v.bay.tick()
	var patrol = v.bay.crab.clock
	var energy = v.bay.chain.energy
	v.action("hit")
	assert(v.bay.state==Bay.State.ROLL)
	v.bay.tick()
	v.bay.ability("brake")
	v.action("pause")
	v.test_action("Wiederholen")
	assert(v.bay.practice and v.bay.history.is_empty() and v.bay.state==Bay.State.AIM)
	assert(v.bay.crab.clock==patrol and v.bay.chain.energy==energy and v.bay.waiting==1)
	assert(not v.bay.checkpoint(v.save_path))
	v.bay.crab.hp = 0
	v.test_action("Gegner")
	assert(v.bay.crab.hp==5)
	v.bay.ball = Vector2(70,10)
	v.test_action("Ball")
	assert(v.bay.ball==v.bay.zones.bay.spawn)
	for title in ["Kamera","Tempo","Neigung","Linie"]: v.test_action(title)
	assert(board.guide==2 and board.base_pitch==25)
	await process_frame
	print("Lab ",v.lab.get_combined_minimum_size()," view ",v.size)
	v.queue_free()
	quit()
