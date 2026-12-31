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
	view.save_path = "user://coast-test.v4"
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
	view.bay.ball = Vector2(41,26)
	coast.yaw = -PI/2
	coast.follow(0.2)
	assert(coast.blocked_time==0)
	coast.yaw = PI/2
	coast.follow(0.2)
	assert(coast.blocked_time>0)
	print("max px ",worst)
	view.queue_free()
	await process_frame
	await process_frame
	print("COAST_OK")
	quit()
