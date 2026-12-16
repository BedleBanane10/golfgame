extends SceneTree
## Run in an OpenGL window. Arguments select an existing local output directory.
const Lab = preload("res://app/lab/lab.tscn")
var failed := false

func _initialize():
	capture.call_deferred()

func frame(lab,path:String,name:String,expected_occluded:bool):
	lab.refresh()
	await physics_frame
	await process_frame
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	if image == null or image.is_empty() or image.save_png(path.path_join(name+".png"))!=OK:
		push_error("Missing rendered screenshot: "+name)
		failed = true
	if lab.hidden_ball.visible!=expected_occluded:
		push_error("Unexpected occlusion: "+name)
		failed = true

func capture():
	var path := OS.get_cmdline_user_args()[0]
	var lab := Lab.instantiate()
	root.add_child(lab)
	for i in 18: await process_frame
	await frame(lab,path,"01-kuestenbahn",false)
	lab.sim.p = Vector3(2.75,1.5,-2.3)
	await frame(lab,path,"02-auf-dem-holzsteg",false)
	lab.sim.p = Vector3(2.75,0,-2.3)
	await frame(lab,path,"03-unter-dem-holzsteg",true)
	lab.sim.p = Vector3(6.5,-0.62,2.4)
	await frame(lab,path,"04-in-der-senke",false)
	root.size = Vector2i(1024,768)
	await process_frame
	await process_frame
	lab.sim.p = lab.Course.TEE
	await frame(lab,path,"05-tablet",false)
	quit(int(failed))
