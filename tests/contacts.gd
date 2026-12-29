extends SceneTree
const Run = preload("res://app/run.gd")
const Preview = preload("res://app/trajectory_preview.gd")
const Sweep = preload("res://app/sweep.gd")

func _initialize():
	check_routes()
	for dock in [false,true]:
		for power in [0.24,1.0]:
			for angle in [0.0,0.3]:
				var run = Run.new()
				assert(run.start_foundation("plain",62,"",true,true))
				var h = run.hole
				if not dock: h.ground = null
				h.ball = Vector2(42,23)
				var dir := Vector2.from_angle(angle)
				var p = Preview.predict(h,dir,power)
				assert(run.shoot(dir,power))
				while h.banks==0 and run.s.phase=="ROLLING": run.tick()
				assert(h.banks>0)
				assert(p.kind=="contact")
				assert(p.point.distance_to(h.last_hit)<0.001)
				assert(abs(p.contact.distance_to(Vector2(51,23))-5)<0.001)
	assert(Sweep.capsule(Vector2(1,1.99),Vector2.LEFT,Vector2.ZERO,Vector2(10,0),2).x==INF)
	for kind in ["bank","crate","gate","barrel","bumper"]:
		for bypass in [false,true]:
			var run = Run.new()
			assert(run.start_foundation("plain",62,"",true,true))
			var h = run.hole
			h.ground = null
			h.ball = Vector2(30,30)
			var circle: bool = kind in ["barrel","bumper"]
			var a := Vector2(40,30 if circle else 20)
			var b := a if circle else Vector2(40,40)
			var o = ["fixture",kind,a.x,a.y,3,119]
			h.surfaces = [[a,b,h.RADIUS+(3 if circle else 1),"fixture",o]]
			assert(run.shoot(Vector2.RIGHT,1))
			if bypass and kind=="gate": run.chain.gone.fixture = true
			if bypass and kind=="crate": run.chain.jump = 10
			h.velocity = Vector2(2400,0)
			run.tick()
			if bypass and kind in ["gate","crate"]:
				assert(h.banks==0 and h.ball.x>40)
			elif kind=="barrel":
				assert(h.banks==1 and "fixture" in run.chain.gone)
			else:
				assert(h.banks==1 and h.ball.x<38 and h.velocity.x<0)
	var corner = Run.new()
	assert(corner.start_foundation("plain",62,"",true,true))
	corner.hole.ball = Vector2(3,61)
	assert(corner.shoot(Vector2(-1,1).normalized(),1))
	corner.hole.velocity = Vector2(-400,400)
	corner.tick()
	assert(corner.hole.banks==2 and corner.hole.velocity.x>0 and corner.hole.velocity.y<0)
	print("CONTACTS_OK")
	quit()

func check_routes():
	for pos in [Vector2(31,16),Vector2(82,14),Vector2(62,50)]:
		var run = Run.new()
		assert(run.start_foundation("plain",62,"",true,true))
		var h = run.hole
		h.ball = pos
		var dir := Vector2.DOWN if pos.y>40 else Vector2.UP
		var p = Preview.predict(h,dir,0.65)
		assert(p.kind=="contact" and p.banks.is_empty())
		assert(run.shoot(dir,0.65))
		while h.banks==0 and run.s.phase=="ROLLING": run.tick()
		assert(p.point.distance_to(h.first_center)<0.001)
	for gear in ["plain","bank"]:
		var run = Run.new()
		assert(run.start_foundation(gear,62,"",true,true))
		run.hole.ground = null
		var p = Preview.predict(run.hole,Vector2.DOWN,1)
		assert(p.kind=="contact" and p.banks.size()==int(gear=="bank"))
		assert(Preview.predict(run.hole,Vector2.RIGHT,1).kind!="contact")
