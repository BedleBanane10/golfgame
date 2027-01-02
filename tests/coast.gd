extends SceneTree

const View = preload("res://app/bay_view.gd")
const Bay = preload("res://app/bay.gd")

func _initialize():
	check.call_deferred()

var worst = 0.0

func projection(board, b):
	board.sea.sync(board,b)
	assert(board.sea.camera.projection==Camera3D.PROJECTION_PERSPECTIVE)
	for point in [b.ball,b.ball+Vector2(2,1),b.ball-Vector2(1,2)]:
		var screen = board.project(point)
		worst = maxf(worst,board.ground_at(screen).distance_to(point)*board.view_scale)
		assert(worst<0.1,str(worst))
	var inside = Rect2(Vector2.ZERO,board.size).grow(-10)
	assert(inside.has_point(board.project(b.ball)))
	assert(inside.has_point(board.project_height(b.ball,board.sea.golf.position.y)))

func check():
	var view = View.new()
	view.tide = true
	view.graphics = true
	view.multi = true
	view.combat = true
	view.save_path = "user://coast-test-%d.v4"%OS.get_process_id()
	root.add_child(view)
	view.set_physics_process(false)
	for seed_id in [7029,7061]:
		view.bay = Bay.new(seed_id,true,true,true)
		view.board.hole = view.bay
		view.refresh()
		for layout in [Vector2(640,360),Vector2(780,360),Vector2(640,480)]:
			view.size = layout
			await process_frame
			await process_frame
			view.size = layout
			await process_frame
			assert(view.size==layout,str(view.size))
			assert(view.row.get_combined_minimum_size().x<=layout.x,str(view.row.get_combined_minimum_size()))
			var board = view.board
			view.bay = Bay.new(seed_id,true,true,true)
			var reference = Bay.new(seed_id,true,true,true)
			board.hole = view.bay
			view.club = 1
			var dir = Vector2(1,-0.12).normalized()
			view.aim(dir,0.93)
			board.follow(0)
			var initial = board.view_scale
			for i in 60:
				board.follow(1.0/60)
				projection(board,view.bay)
			assert(board.view_scale<initial)
			var offset = (board.project(reference.ball+dir)-board.project(reference.ball)).normalized()
			view.pad.axes.x = offset.x
			view.pad.axes.y = offset.y
			view.pad.dirty = true
			view.pad.advance(0,board)
			var stick = board.direction
			board.start = Vector2(240,140)
			board.update_pull(board.start-offset*100)
			assert(board.direction.distance_to(dir)<0.0001 and stick.distance_to(dir)<0.0001)
			view.aim(dir,0.93)
			view.action("hit")
			assert(reference.launch("wedge.v1",dir,0.93))
			while reference.state==Bay.State.ROLL:
				reference.tick()
				view._physics_process(1.0/120)
				board.follow(1.0/120)
				projection(board,view.bay)
				assert(reference.ball==view.bay.ball and reference.z==view.bay.z)
				assert(reference.events==view.bay.events and reference.impacts==view.bay.impacts)
			assert(reference.zones==view.bay.zones)
			for edge in [Vector2(1,1),Vector2(99,43)]:
				view.bay.ball = edge
				board.follow(0.016)
				projection(board,view.bay)
			board.calm = true
			board.follow(0.25)
			projection(board,view.bay)
			board.calm = false
			view.bay = Bay.new(seed_id,true,true,true)
			board.hole = view.bay
			view.club = 0
			view.aim(Vector2.RIGHT,0.3)
			for i in 90: board.follow(1.0/60)
			var start = board.yaw
			view.action("hit")
			while view.bay.state==Bay.State.ROLL:
				view._physics_process(1.0/120)
				board.follow(1.0/120)
				if view.bay.state==Bay.State.ROLL:
					assert(board.yaw==start)
					assert(view.meter.visible)
			view.bay = Bay.new(seed_id,true,true,true)
			board.hole = view.bay
			view.bay.ball = Vector2(39,24)
			view.aim(Vector2.RIGHT,0.85)
			board.follow(0)
			view.action("hit")
			while view.bay.state==Bay.State.ROLL:
				var before = board.yaw
				view._physics_process(1.0/120)
				board.follow(1.0/120)
				assert(absf(board.yaw-before)<=0.85/120+0.00001)
				projection(board,view.bay)
			assert(view.bay.impacts>0)
			for turn in [-2.9,-1.3,0.4,2.6]:
				board.yaw = turn
				board.follow(0)
				projection(board,view.bay)
				view.pad.axes.x = 0
				view.pad.axes.y = 0
				board.locked = false
				board.pointer = 1
				var drag = board.project(view.bay.ball+dir)-board.project(view.bay.ball)
				var fixed = board.unproject_direction(drag)
				assert(fixed.distance_to(dir)<0.0001)
				board.follow(0.2)
				assert(board.unproject_direction(drag)==fixed and board.yaw==turn)
				board.pointer = board.NONE
	view.bay = Bay.new(7029,true,true,true)
	view.board.hole = view.bay
	view.club = 0
	view.board.direction = Vector2.RIGHT
	view.board.power_fraction = 0.68
	view.refresh()
	await process_frame
	await process_frame
	var coast = view.board
	coast.follow(0)
	assert(coast.size==view.get_viewport_rect().size.max(view.size),str(coast.size,view.size,view.get_viewport_rect()))
	assert(coast.project(view.bay.ball).y/coast.size.y>0.67)
	coast.handle_button(0,view.controls.hit.get_global_rect().get_center(),true,false)
	assert(coast.pointer==coast.NONE)
	# A tap alone must leave the idle camera alone.
	coast.handle_button(1,Vector2(240,140),true,false)
	coast.handle_motion(1,Vector2(243,141))
	coast.follow(0.1)
	assert(not coast.aiming)
	coast.handle_motion(1,Vector2(240,350))
	assert(coast.power_fraction==1)
	coast.handle_motion(1,Vector2(240,140))
	coast.handle_button(1,Vector2(240,140),false,false)
	coast.follow(0.1)
	var stamina = view.bay.stamina
	view.action("hit")
	assert(not coast.aiming and coast.trail.is_empty() and view.bay.stamina==stamina)
	view.pad.repeats.more = 0
	view._process(0)
	assert(is_equal_approx(coast.power_fraction,0.01))
	view.pad.cancel()
	view.pad.motion("lower",1,true)
	view._process(0.2)
	assert(coast.power_fraction==0)
	view.pad.motion("lower",0,true)
	view.pad.motion("raise",1,true)
	view._process(2)
	assert(coast.power_fraction==1)
	view.pad.motion("raise",0,true)
	for layout in [Vector2(780,360),Vector2(640,480)]:
		coast.size = layout
		for dir in [Vector2.UP,Vector2.DOWN,Vector2.LEFT]:
			var last = 0.0
			for power in [0.54,0.55,0.56,1.0]:
				view.aim(dir,power)
				for i in 120: coast.follow(1.0/60)
				assert(coast.direction==dir)
				if last and power<1: assert(absf(coast.radius-last)<0.9)
				last = coast.radius
				var safe = Rect2(0,0,layout.x,layout.y-46)
				assert(safe.has_point(coast.project(view.bay.ball)))
				assert(safe.has_point(coast.project(coast.trail.back()[0])),str(layout,dir,power,coast.project(coast.trail.back()[0])))
	view.club = 2
	view.bay.stamina = 1
	view.refresh()
	view.action("hit")
	assert(view.club==2 and view.bay.stamina==1 and view.controls.hit.disabled)
	view.bay.result = "empty"
	view.action("new")
	assert(view.club==0 and coast.direction==Vector2.RIGHT and coast.power_fraction==0.68)
	assert(coast.yaw==-PI/2 and coast.radius==13 and not coast.aiming)
	var b = view.bay
	var path = b.predict("wedge.v1",Vector2(1,-0.12).normalized(),0.93,true)
	assert(b.natural and path.size()==171 and path.back()[1]>0 and path.back()[1]<0.001)
	var historic = Bay.new(b.seed_id,true,true,true)
	historic.explore()
	path = historic.predict("wedge.v1",Vector2(1,-0.12).normalized(),0.93,true)
	assert(path.size()==157 and path.back()[1]==0)
	b.ball = b.crab.pos-Vector2(7,0)
	path = b.predict("putter.v1",Vector2.RIGHT,1,true)
	assert(b.launch("putter.v1",Vector2.RIGHT,1))
	for point in path:
		assert(not b.crab.touching)
		b.tick()
		assert(point[0]==b.ball)
	assert(b.crab.touching and path.back()[2]==b.crab.pos)
	view.bay = Bay.new(7029,true,true,true)
	coast.hole = view.bay
	coast.follow(0)
	view.bay.ball = Vector2(41,26)
	coast.yaw = -PI/2
	coast.follow(0.2)
	assert(coast.blocked_time==0)
	coast.yaw = PI/2
	coast.follow(0.2)
	assert(coast.blocked_time>0)
	for seed_id in [7029,7061]:
		for dir in [Vector2.RIGHT, Vector2(0.15,1).normalized(), Vector2.LEFT]:
			var sim = Bay.new(seed_id,true,true,true)
			var wall = sim.zones.bay.wall
			sim.ball = Vector2(wall.a.x-2.01,25)
			if dir==Vector2.LEFT: sim.ball = sim.crab.pos+Vector2(7,0)
			var guide = sim.predict("putter.v1",dir,1,true,true)
			assert(sim.launch("putter.v1",dir,1))
			var marks = 0
			for point in guide:
				sim.tick()
				assert(point[0]==sim.ball and point[1]==sim.z)
				if point.size()==3:
					marks += 1
					assert(point!=guide.back())
					if dir==Vector2.LEFT: assert(point[2]==sim.crab.pos)
					else: assert(sim.impacts==1)
			assert(marks==1)
	for calm in [false,true]:
		coast.calm = calm
		for dir in [Vector2.LEFT,Vector2.UP,Vector2.DOWN]:
			view.aim(dir,0.57)
			var event = InputEventJoypadButton.new()
			event.button_index = JOY_BUTTON_RIGHT_STICK
			event.pressed = true
			view._input(event)
			for i in 240:
				var old = coast.yaw
				coast.follow(1.0/60)
				assert(absf(coast.yaw-old)<0.05)
				assert(coast.direction==dir and coast.power_fraction==0.57)
			assert(Vector2(-sin(coast.yaw),-cos(coast.yaw)).is_equal_approx(dir))
			var held = coast.yaw
			view.aim(dir.rotated(0.01),0.57)
			coast.follow(0.2)
			assert(coast.yaw==held)
	view.action("pause")
	var test = view.bay
	assert(not test.practice and not test.free_stamina and not test.chain.free_energy)
	var saved = FileAccess.get_file_as_bytes(view.save_path)
	view.toggle_help(true,"stamina")
	assert(test.free_stamina and not test.chain.free_energy)
	test.stamina = 0
	assert(not test.launch("putter.v1",Vector2.RIGHT,0))
	assert(test.launch("putter.v1",Vector2.RIGHT,1))
	test.chain.energy = 0
	assert(test.stamina==0 and not test.ability("brake"))
	view.toggle_help(false,"stamina")
	view.toggle_help(true,"energy")
	assert(not test.free_stamina and test.ability("brake") and test.chain.energy==0)
	view.toggle_help(false,"energy")
	assert(not test.ability("boost"))
	test.secure("main.v1")
	assert(test.secured.is_empty() and not test.checkpoint(view.save_path))
	assert(FileAccess.get_file_as_bytes(view.save_path)==saved)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(view.save_path))
	print("max px ",worst)
	view.queue_free()
	await process_frame
	await process_frame
	print("COAST_OK")
	quit()
