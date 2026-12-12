extends SceneTree
const Run = preload("res://app/run.gd")
const Sim = Run.Hole

func _initialize():
	for variant in 2:
		for gear in ["brake_glove","rebound_ball"]:
			var r = Run.new()
			assert(r.start(123,gear,""))
			r.s.course = 2
			r.s.items = ["cash"]
			r.new_hole("yard",variant,"master")
			var dir = Vector2.from_angle(deg_to_rad(41 if variant==0 else -27))
			assert(r.shoot(dir,0.95 if variant==0 else 0.94))
			while r.s.phase=="ROLLING": r.tick()
			print(variant," ",gear," ",r.hole.banks," ",r.hole.ball)
			if gear=="rebound_ball":
				assert(r.hole.banks>=2 and r.hole.paid and r.s.coins==1 and r.s.strokes==10 and r.s.extra_choice)
				r.tick()
				assert(r.s.coins==1 and r.s.strokes==10 and r.s.extra_choice)
			else:
				assert(not r.hole.paid and r.s.coins==1)
	for layout in 3:
		var h = Sim.new()
		h.configure("quay",0,layout)
		var d = h.cups.shop-h.ball
		assert(h.shoot(d,sqrt(90*d.length())/148))
		while h.state==Sim.State.ROLL: h.step(1./120)
		assert((h.exit_id=="shop")== (layout==0))
	print("BUILDS OK")
	quit()
