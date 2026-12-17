extends SceneTree
const C = preload("res://app/lab/course.gd")
var failures := 0

func check(valid,label):
	if not valid:
		failures += 1
		push_error(str(label))

func _initialize():
	run.call_deferred()

func replay(shot,actions,group):
	var s = C.new()
	s.command("hit",shot)
	while s.moving and s.tick<1200:
		for i in group:
			if s.tick in actions: check(s.command(actions[s.tick]),actions)
			s.step()
			if not s.moving: break
	check(not s.moving,s.events)
	return s

func run():
	var fps = int(OS.get_cmdline_user_args()[0])
	var shots = [
		[Vector3(0.88,0,0),{},["hit","orb","coin","cup"]],
		[Vector3(0.5,0,0.65),{},["hit","rail","rest"]],
		[Vector3(0.94,0,-0.205),{},["hit","ramp","air","orb_high","land","bounce","land","bridge","slope","flat","rail","rail","slope","flat","rest"]],
		[Vector3(0.95,0,0.3),{},["hit","reset"]],
		[Vector3(0.6,0,0),{1:"boost",2:"brake"},[]],
		[Vector3(0.45,0,0),{5:"jump"},[]]]
	for item in shots:
		var a = replay(item[0],item[1],1)
		var b = replay(item[0],item[1],120/fps)
		check(a.logbook==b.logbook and a.events==b.events and a.p.distance_to(b.p)<=0.001,b.events)
		if item[2]: check(b.events.map(func(e): return e[1])==item[2],b.events)
		print(fps," ",b.p," ",b.events)
	var s = C.new()
	s.p = Vector3(-0.5,0,-2.5)
	s.command("hit",Vector3(0.4,0,0))
	for i in 300: s.step()
	check(s.p.x>2 and s.p.y==0 and s.taken.is_empty(),"underpass")
	s = C.new()
	s.command("hit",Vector3.RIGHT)
	for i in 250: s.step()
	check(s.p.x>9.35 and not s.won and s.energy==3 and s.coins==1,"fast")
	check(s.command("jump") and not s.command("jump") and s.energy==1,"double jump")
	check(s.command("brake") and not s.command("boost") and s.energy==0,"air cost")
	s = C.new()
	s.p = Vector3(8,0,0.4)
	s.command("hit",Vector3(0.25,0,0))
	for i in 200: s.step()
	check(not s.won and s.p.x>9,"side")
	s = replay(Vector3(0.48,0,0),{},1)
	check(s.energy==3 and s.command("hit",Vector3.LEFT) and s.energy==2,"reset energy")
	for i in 500: s.step()
	check(s.energy==2,"duplicate orb")
	s = C.new()
	s.command("ball")
	s.command("hit",Vector3.BACK)
	for i in 50: s.step()
	check(s.v.z< -9,"bank")
	# A short shot from the lip reaches the bottom without triggering water recovery.
	s = C.new()
	s.p = Vector3(6.5,0,0.9)
	check(s.command("hit",Vector3(0,0,0.26)),"basin shot")
	for i in 400: s.step()
	check(s.surface=="basin" and absf(s.p.y+0.62)<0.002 and not s.moving,s.logbook)
	check(not s.events.any(func(e): return e[1]=="reset"),"basin reset")
	# A ball flying upwards reaches the opaque deck's underside.
	s = C.new()
	s.p = Vector3(2,0.84,-2.5)
	s.v = Vector3(0,7,0)
	s.moving = true
	s.surface = "air"
	var max_y:float = s.p.y
	for i in 30:
		s.step()
		max_y = maxf(max_y,s.p.y)
	check(max_y<=1.5-C.DECK_THICKNESS-2*C.R+0.001,max_y)
	var lab = preload("res://app/lab/lab.tscn").instantiate()
	root.add_child(lab)
	for size in [Vector2i(780,360),Vector2i(640,480)]:
		root.content_scale_size = size
		root.size = size
		await process_frame
		lab.layout()
		await process_frame
		var origin = lab.cam.unproject_position(lab.ball.position)
		var box = lab.row.get_global_rect()
		check(box.end.x<=size.x and box.end.y<=size.y and origin.y<box.position.y-40,[size,box,origin])
		touch(lab,0,origin,true)
		touch(lab,1,origin,false)
		check(lab.owner_id==0,"second finger")
		var screen_x = lab.cam.unproject_position(lab.ball.position+Vector3.RIGHT)
		var pull = (screen_x-origin).normalized()*80
		touch(lab,0,origin-pull,false)
		check(lab.shot.x>0.4 and abs(lab.shot.z)<0.001 and lab.sim.tick==0,"aim")
		touch(lab,0,origin,true)
		touch(lab,0,origin-Vector2(80,0),false,true)
		lab.fire()
		check(not lab.sim.moving,"cancel")
		for offset in [Vector2(6,1),Vector2(60,27),Vector2(500,300),origin,origin-Vector2(size)]:
			touch(lab,0,origin,true)
			var drag := InputEventScreenDrag.new()
			drag.position = origin-offset
			lab._input(drag)
			check(lab.dots[0].visible,"drag preview")
			touch(lab,1,origin,true)
			touch(lab,1,origin,false)
			touch(lab,0,drag.position,false)
			var saved = lab.shot
			lab.layout()
			lab.refresh()
			check(lab.dots[0].visible and saved.y==0 and saved==lab.shot and not lab.hit.disabled,"armed")
			for pressed in [true,false]:
				var tap := InputEventScreenTouch.new()
				tap.position = lab.hit.get_global_rect().get_center()
				tap.pressed = pressed
				root.push_input(tap,true)
			check(lab.sim.strokes==1 and lab.sim.moving and not lab.dots[0].visible,"fire")
			lab.restart()
		touch(lab,0,origin,true)
		touch(lab,0,origin-pull,false)
		touch(lab,0,origin,true)
		touch(lab,0,origin+pull,false)
		check(lab.shot.x<0,"re-aim")
		lab.cancel()
	lab.coast.update_ball(lab.sim,1)
	lab.sim.p = Vector3(2,0,-2)
	lab.coast.update_ball(lab.sim,0.05)
	check(lab.coast.deck_alpha<1 and lab.coast.deck_alpha>0.3,"fade")
	lab.coast.update_ball(lab.sim,1)
	check(is_equal_approx(lab.coast.deck_alpha,0.3) and lab.coast.material(lab.coast.WOOD).albedo_color.a==1,"under deck")
	lab.restart()
	lab.coast.update_ball(lab.sim,1)
	check(lab.coast.deck_alpha==1,"restore")
	lab.sim.command("hit",shots[2][0])
	for frame in 6*fps:
		await process_frame
		if not lab.sim.moving: break
	var reference = replay(shots[2][0],{},1)
	check(lab.sim.events==reference.events and lab.sim.logbook==reference.logbook,"engine ticks")
	for route in [[Vector3.RIGHT,Vector3.RIGHT*0.436],
			[Vector3(0.52,0,0.085),Vector3(0.671,0,-0.0763)],
			[Vector3.RIGHT*0.75]]:
		lab.restart()
		if not lab.sim.trial: lab.switch_course()
		for shot in route:
			var ghost = lab.sim.prediction(shot)
			lab.shot = shot
			lab.preview()
			lab.fire()
			var start = lab.sim.tick
			for frame in 6*fps:
				await process_frame
				while ghost.tick<lab.sim.tick-start and ghost.moving: ghost.step()
				check(ghost.p==lab.sim.p and ghost.v==lab.sim.v and ghost.surface==lab.sim.surface,"material preview")
				if not lab.sim.moving: break
			check(not lab.sim.moving and not ghost.moving,"rest")
		if route.size()==1:
			check(lab.sim.floor_id(lab.sim.surface)=="sand","sand stop")
		else: check(lab.sim.won,"two shots")
	print("headless ",fps," p95 ms ",lab.percentile(lab.frames)," step ",lab.percentile(lab.physics)," memory ",OS.get_static_memory_usage())
	lab.free()
	if not failures: print("LAB_OK ",fps)
	quit(int(failures>0))

func touch(lab,id,pos,down,cancelled=false):
	var e = InputEventScreenTouch.new()
	e.index = id
	e.position = pos
	e.pressed = down
	e.canceled = cancelled
	lab._input(e)
