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
	var cases = preload("res://qa/cases81.gd")
	var cam = board.sea.camera
	for id in cases.CASES:
		for speed in [6,16,32]:
			board.hole = cases.sample(id,speed)
			var ball = board.hole.ball
			var focus = Vector3(ball.x,board.hole.ground(ball)+board.hole.z,ball.y)
			cam.position = focus+Vector3(4,5,-7)
			cam.look_at(focus)
			await capture(board,id+str(speed))
	board.hole = b
	b.ball = Vector2(51,12)
	board.direction = Vector2.RIGHT
	board.aiming = true
	for power in [0.01,0.19,0.68]:
		board.trail = b.predict("putter.v1",Vector2.RIGHT,power,true,true)
		for angle in 3:
			var focus = Vector3(51,0,12)
			cam.position = focus+[Vector3(-9,5,0),Vector3(0,12,9),Vector3(7,14,-5)][angle]
			cam.look_at(focus)
			await capture(board,"guide"+str(power)+"-"+str(angle))
	quit()

func capture(board,id):
	board.queue_redraw()
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("user://"+id+".png")
