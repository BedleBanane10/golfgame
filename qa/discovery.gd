extends SceneTree

func _initialize():
	run.call_deferred()

func run():
	var view = preload("res://app/bay_view.gd").new()
	view.graphics = true
	view.tide = true
	view.multi = true
	view.combat = true
	view.save_path = "user://camera-qa.v4"
	root.add_child(view)
	view.set_physics_process(false)
	view.size = Vector2(640,360)
	var board = view.board
	var out = OS.get_environment("TRACE_DIR")
	assert(not out.is_empty())
	if OS.get_environment("OVERVIEW")=="1": board.overview = true
	for key in [7029,7061]:
		var b = preload("res://app/bay.gd").new(key,true,true,true)
		view.bay = b
		board.hole = b
		view.club = 1
		view.aim(Vector2(1,-0.12).normalized(),0.93)
		await process_frame
		await process_frame
		view.size = Vector2(640,360)
		for i in 60: await process_frame
		print(key," wall ",b.zones.bay.wall," preview ",board.trail.back()," board ",board.size)
		var file = FileAccess.open(out+"/%d.tsv"%key,FileAccess.WRITE)
		file.store_line("tick\tball\tz\timpacts\tevents\tzone\tfinds\tshadow_px\tball_px")
		for i in 600:
			if i>0: await process_frame
			var p = board.project(b.ball)
			file.store_line("%d\t%s\t%.7f\t%d\t%s\t%s\t%s\t%s\t%s"%[i,b.ball,b.z,b.impacts,b.events,b.zone,b.finds,p,p-Vector2(0,5+b.z*board.view_scale)])
			if i in [0,115,157]:
				RenderingServer.force_draw()
				RenderingServer.force_draw()
				root.get_texture().get_image().save_png(out+"/%d-%d.png"%[key,i])
			if i==0: view.action("hit")
			elif b.state!=b.State.ROLL: break
			view._physics_process(1.0/120)
	view.queue_free()
	await process_frame
	quit()
