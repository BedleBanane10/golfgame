extends SceneTree
const Run = preload("res://app/run.gd")
const Saves = preload("res://app/save_repository.gd")
const Routes = preload("res://tests/routes.gd")

func _initialize():
	var repo = Saves.new("user://test-shop")
	for gear in ["brake_glove","rebound_ball"]:
		var r = Run.new()
		assert(r.start(1,gear,"zone.coins"))
		Routes.putt(r,Vector2(58,32))
		assert(r.s.coins==3)
		Routes.putt(r,Run.Hole.CUP)
		assert(r.s.coins==4 and r.decide("0"))
		Routes.putt(r,r.hole.cups.shop)
		assert(repo.save(r))
		r = repo.resume()
		var id = r.s.offers[2]
		assert(r.decide(id) and not r.decide(id) and repo.save(r))
		r = repo.resume()
		assert(r.s.coins==2 and not r.decide(id))
		assert(r.decide("stroke") and not r.decide("stroke"))
		assert(not r.decide(r.s.offers[0]) and r.s.coins==1)
		assert(r.decide("leave") and r.decide(""))
		if gear=="brake_glove":
			assert(r.hole.equipment.brake_retention==0.18)
			assert(r.shoot(Vector2.RIGHT,0.6) and r.brake() and not r.brake())
		else:
			assert(r.hole.equipment.wall_retention==0.98)
	var r = Run.new()
	assert(r.start(1,"rebound_ball",""))
	r.s.items = Run.Inventory.PASSIVES.duplicate()
	Run.Inventory.apply(r.s,r.hole)
	assert(r.hole.drag>45 and r.hole.capture>22 and r.hole.equipment.wall_retention==0.99)
	assert(r.hole.compass and r.hole.projection(Vector2.UP,100)[1].y>2)
	r.s.strokes=1
	for i in 2:
		assert(r.shoot(Vector2.LEFT,0.01))
		while r.s.phase=="ROLLING": r.tick()
		assert(r.s.strokes==1-i)
	assert(r.s.phase=="DEFEAT")
	print("ECONOMY OK")
	quit()
