extends SceneTree
const Run = preload("res://app/run.gd")
const Saves = preload("res://app/save_repository.gd")

static func putt(r,target):
	var d = target-r.hole.ball
	assert(r.shoot(d,sqrt(90*d.length())/148))
	while r.s.phase=="ROLLING": r.tick()

func _initialize():
	var repo = Saves.new("user://test-route")
	for gear in ["brake_glove","rebound_ball"]:
		for route in ["shop","chest"]:
			var r = Run.new()
			assert(r.start(4,gear,""))
			putt(r,Run.Hole.CUP)
			assert(r.decide("0"))
			putt(r,r.hole.cups[route])
			print(r.s.phase," ",r.hole.ball)
			assert(r.s.route==route and repo.save(r))
			assert(repo.resume().s.phase==route.to_upper())
	quit()
