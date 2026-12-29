extends SceneTree

const View = preload("res://app/bay_view.gd")
const Bay = preload("res://app/bay.gd")

func _initialize():
	check.call_deferred()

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
		var reference = Bay.new(seed_id,true,true,true)
		view.bay = Bay.new(seed_id,true,true,true)
		view.board.hole = view.bay
		view.refresh()
		for layout in [Vector2(640,360),Vector2(780,360),Vector2(640,480)]:
			view.size = layout
			await process_frame
			await process_frame
			assert(view.row.get_combined_minimum_size().x<=layout.x,str(view.row.get_combined_minimum_size()))
			var board = view.board
			board.sea.sync(board,view.bay)
			for point in [Vector2.ZERO,Vector2(100,44),reference.ball]:
				var world = Vector3(point.x-0.21*point.y,0,point.y)
				assert(board.sea.camera.unproject_position(world).distance_to(board.project(point))<1.5)
		view.club = 1
		view.action("hit")
		assert(reference.launch("wedge.v1",view.board.direction,view.board.power_fraction))
		while reference.state==Bay.State.ROLL:
			reference.tick()
			view._physics_process(1.0/60)
			assert(reference.ball==view.bay.ball and reference.z==view.bay.z)
		assert(reference.events==view.bay.events and reference.zones==view.bay.zones)
	view.queue_free()
	await process_frame
	await process_frame
	print("COAST_OK")
	quit()
