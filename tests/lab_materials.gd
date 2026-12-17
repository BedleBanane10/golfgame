extends SceneTree

const C = preload("res://app/lab/course.gd")
var failed := false

func check(ok,label):
	if not ok:
		failed = true
		push_error(str(label))

func _initialize():
	var starts = {"grass":C.TEE,"wood":Vector3(0.75,1.5,-2.5),
		"stone":Vector3(-4,0,1),"sand":Vector3(-1,0,0)}
	var ratios = {"grass":1.0,"wood":1.15,"stone":1.30,"sand":0.30}
	var heights = {"grass":0.033,"wood":0.049,"stone":0.089,"sand":0.0003}
	for id in starts:
		var s = C.new(true)
		s.p = starts[id]
		if id=="wood": s.surface = "bridge"
		check(s.command("hit",Vector3.RIGHT*0.30),id)
		for i in 300:
			s.step()
			check(s.floor_id(s.surface)==id,id)
		var distance = s.p.x-starts[id].x
		check(absf(distance/1.931-ratios[id])<0.01,distance)
		check(not s.moving and s.command("hit",Vector3.LEFT),id)
		s.p = starts[id]+Vector3.UP*0.001
		s.surface = "air"
		s.v = Vector3(1,-5,0)
		s.step()
		check(s.contacts.back().material_id==id,id)
		check(is_equal_approx(s.v.x,C.Motion.FLOORS[id].retain),id)
		var peak := 0.0
		for i in 150:
			s.step()
			peak = maxf(peak,s.p.y-starts[id].y)
		print(id," ",distance," ",peak)
		check(absf(peak-heights[id])<0.002 and not s.moving,id)
	for direction in [-1,1]:
		for z in [0.6,1.44]:
			var s = C.new(true)
			s.p = Vector3(-1,0,z-direction*0.01)
			s.command("hit",Vector3.BACK*direction*0.4)
			var before = s.floor_id("flat")
			for i in 2:
				var speed = s.v.length()
				var drag = C.Motion.FLOORS[s.floor_id("flat")].drag
				s.step()
				check(is_equal_approx(speed-s.v.length(),drag*C.DT),"seam")
			check(before!=s.floor_id("flat"),"cross")
	var under = C.new(true)
	under.p = Vector3(1,0,-1.7)
	check(under.floor_id("flat")=="sand" and under.floor_id("bridge")=="wood","layers")
	under.p = Vector3(-2.02,0.05,0)
	under.v = Vector3(6,-4,0)
	under.surface = "air"
	under.moving = true
	under.step()
	check(under.v.x==6 and under.surface=="air","flight")
	under.step()
	check(is_equal_approx(under.v.x,3.6),"sand landing")
	quit(int(failed))
