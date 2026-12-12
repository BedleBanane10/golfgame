extends SceneTree
const Run = preload("res://app/run.gd")
const Plan = preload("res://app/route_plan.gd")
const Route = preload("res://tests/routes.gd")

func _initialize():
	for key in 1000:
		var plan = Plan.new(key)
		assert(plan.snapshot()==Plan.new(key).snapshot())
		for room in plan.offers:
			var pool = plan.offers[room]
			assert(pool.size()==6)
			for id in Run.Inventory.PASSIVES: assert(pool.count(id)==1)
		assert(plan.attack in [0,1] and plan.variant.yard in [0,1] and plan.variant.lagoon in [0,1])
	for key in 30:
		for gear in ["brake_glove","rebound_ball"]:
			for route in ["shop","chest"]:
				var r = Run.new()
				assert(r.start(key,gear,""))
				Route.putt(r,Run.Hole.CUP)
				assert(r.decide("0"))
				Route.putt(r,r.hole.cups[route])
				if route=="shop":
					assert(r.decide(r.s.offers[0]))
					assert(r.decide("leave"))
				else:
					assert(r.decide(r.s.offers[0]))
				assert(r.decide("zone.stroke"))
				putt(r,Vector2(62,11) if route=="shop" else Vector2(60,41))
				assert(r.hole.paid)
				putt(r,r.hole.cups.fund)
				assert(r.s.phase=="REWARD" and r.s.offers.size()==2)
				for id in r.s.offers: assert(id not in r.s.items and id!="cash")
				assert(r.decide(r.s.offers[0]))
				assert(r.s.phase=="BOSS")
				var returning = (route=="shop") == (gear=="brake_glove")
				var dir = r.hole.boss.origin-r.hole.ball if returning else Vector2(103,-60)
				assert(r.shoot(dir,0.90))
				while r.s.phase=="ROLLING": r.tick()
				assert(not r.s.armor and r.hole.boss.solution==("return" if returning else "bank"))
				putt(r,r.hole.cups.exit)
				assert(r.s.phase=="VICTORY")
	print("SEEDS 1000 · ROUTES 120")
	quit()

func putt(r,target):
	var d = target-r.hole.ball
	assert(r.shoot(d,sqrt(2*r.hole.drag*d.length())/148))
	while r.s.phase=="ROLLING": r.tick()
