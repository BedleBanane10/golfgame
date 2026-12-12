extends SceneTree
const Run = preload("res://app/run.gd")
const Saves = preload("res://app/save_repository.gd")
const Route = preload("res://tests/routes.gd")
func _initialize():
	var repo = Saves.new("user://test-final")
	for reserve in [0,1,2]:
		var r = Run.new()
		assert(r.start(32,"brake_glove",""))
		Route.putt(r,Run.Hole.CUP)
		assert(r.decide("0"))
		Route.putt(r,r.hole.cups.shop)
		assert(r.decide("leave") and r.decide(""))
		Route.putt(r,Vector2(62,11))
		if reserve==0:
			while r.s.strokes>0: tap(r)
			assert(r.s.phase=="DEFEAT" and r.s.course==3)
			continue
		Route.putt(r,r.hole.cups.fund)
		var id = r.s.offers[0]
		if id=="ring": id=r.s.offers[1]
		assert(r.decide(id))
		assert(repo.save(r))
		var before = r.s.strokes
		assert(r.shoot(r.hole.boss.origin-r.hole.ball,0.9))
		while r.s.phase=="ROLLING": r.tick()
		assert(not r.s.armor and repo.save(r))
		r = repo.resume()
		assert(not r.s.armor and not r.hole.boss.armored and r.s.strokes==before-1)
		while r.s.strokes>1: tap(r)
		var d = r.hole.cups.exit-r.hole.ball
		assert(r.shoot(d,sqrt(2*r.hole.drag*d.length())/148))
		while r.s.phase=="ROLLING": r.tick()
		assert(r.s.phase=="VICTORY" and r.s.strokes==0)
		assert(repo.save(r) and not repo.resume())
	var r = Run.new()
	assert(r.start(11,"brake_glove","zone.stroke"))
	for i in 7: tap(r)
	Route.putt(r,Vector2(58,32))
	assert(r.s.strokes==1 and r.hole.paid)
	Route.putt(r,Run.Hole.CUP)
	assert(r.s.strokes==1 and r.s.phase=="PLANNING")
	assert(r.decide("0"))
	Route.putt(r,r.hole.cups.shop)
	assert(r.decide("leave") and r.decide(""))
	Route.putt(r,Vector2(62,11))
	assert(r.s.phase=="DEFEAT")
	r = Run.new()
	assert(r.start(1,"rebound_ball",""))
	r.new_hole("lock",0,"")
	r.s.strokes=1
	assert(r.shoot(Vector2(103,-60),0.9))
	while r.s.phase=="ROLLING": r.tick()
	assert(r.s.phase=="DEFEAT" and not r.s.armor)
	print("FINALE OK")
	quit()

func tap(r):
	assert(r.shoot(Vector2.LEFT,0.01))
	while r.s.phase=="ROLLING": r.tick()
