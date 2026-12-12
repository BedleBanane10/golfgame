extends SceneTree
const Run = preload("res://app/run.gd")
const Metrics = preload("res://app/run_metrics.gd")
var stats = Metrics.new()
var group := 1
var signature := []

func stroke(r,dir,force):
	assert(r.shoot(dir,force))
	while r.s.phase=="ROLLING":
		for i in group:
			var n = r.hole.events.size()
			var start = Time.get_ticks_usec()
			r.tick()
			stats.record(Time.get_ticks_usec()-start,2 if r.hole.boss and r.hole.boss.active else 1,r.hole.events.size()-n)
			if r.s.phase!="ROLLING": break
	signature.append([r.ticks,r.s.phase,r.s.coins,r.s.strokes,r.hole.ball.snapped(Vector2(0.001,0.001)),r.hole.banks])

func putt(r,target):
	var d = target-r.hole.ball
	stroke(r,d,sqrt(2*r.hole.drag*d.length())/148)

func _initialize():
	var base
	for fps in [30,60,120]:
		group = int(120.0/fps)
		signature = []
		for gear in ["brake_glove","rebound_ball"]:
			for route in ["shop","chest"]:
				var r = Run.new()
				assert(r.start(17,gear,"zone.coins"))
				putt(r,Vector2(59,33))
				putt(r,Run.Hole.CUP)
				assert(r.decide("0"))
				putt(r,r.hole.cups[route])
				if route=="shop":
					assert(r.decide(r.s.offers[2]))
					assert(r.decide("leave"))
				else: assert(r.decide(r.s.offers[0]))
				assert(r.decide("zone.stroke"))
				putt(r,Vector2(62,11) if route=="shop" else Vector2(60,41))
				putt(r,r.hole.cups.fund)
				assert(r.decide(r.s.offers[0]))
				var method = "return" if (route=="shop")== (gear=="brake_glove") else "bank"
				stroke(r,r.hole.boss.origin-r.hole.ball if method=="return" else Vector2(103,-60),0.9)
				assert(r.hole.boss.solution==method)
				putt(r,r.hole.cups.exit)
				assert(r.s.phase=="VICTORY" and r.s.shots==7)
				signature.append(r.snapshot())
		if fps==30: base = signature
		assert(signature==base)
		print("4 RUNS OK ",fps," fps")
	print(stats.report("Headless",17))
	quit()
