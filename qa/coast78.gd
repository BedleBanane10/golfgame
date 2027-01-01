extends SceneTree
func _initialize():
	run.call_deferred()
func run():
	var v = preload("res://app/bay_view.gd").new()
	v.tide = true
	v.graphics = true
	v.combat = true
	v.multi = true
	v.save_path = "user://render78-%d"%OS.get_process_id()
	root.add_child(v)
	v.set_physics_process(false)
	await process_frame
	await process_frame
	var b = v.bay
	var board = v.board
	board.set_process(false)
	var x = b.zones.bay.wall.a.x
	b.crab.pos = Vector2(x+4,24)
	b.ball = Vector2(x-6,20)
	for i in 4:
		var cam = board.sea.camera
		cam.position = Vector3(x,0,24)+[Vector3(-16,3,0),Vector3(-16,7,0),Vector3(16,7,0),Vector3(-18,22,19)][i]
		cam.look_at(Vector3(x+4,1,24))
		board.queue_redraw()
		await process_frame
		await process_frame
		await RenderingServer.frame_post_draw
		board.sea.get_texture().get_image().save_png("user://coast78-%d.png"%i)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(v.save_path))
	quit()
