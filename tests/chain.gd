extends SceneTree
const Run = preload("res://app/run.gd")
func _initialize():
	call_deferred("test")

func test():
	world()
	var ui = load("res://app/harbor.tscn").instantiate()
	root.add_child(ui)
	ui.chain_menu()
	ui.chain_start("bank",["boost","core","brake"])
	await process_frame
	ui.strike()
	ui.chain_action("boost")
	assert(ui.run.chain.energy==0)
	assert(not ui.run.brake())
	while ui.run.s.phase=="ROLLING": ui._physics_process(0)
	await process_frame
	ui.menu()
	for gear in ["bank","stop","break"]:
		var r = Run.new()
		assert(r.start_chain(gear,["boost","brake","core"]))
		var h = r.hole
		var c = r.chain
		assert(not r.brake())
		assert(r.shoot(Vector2.RIGHT,1))
		assert(c.energy==2)
		if gear=="bank":
			c.contact(h,h.surfaces[4],Vector2.UP)
			c.contact(h,h.surfaces[4],Vector2.UP)
			assert(c.energy==3)
			c.gain("a",h.ball,10)
			assert(c.energy==6)
			assert(r.brake() and r.brake() and not r.brake() and c.energy==4)
		if gear=="stop":
			h.ball = Vector2(62,39)
			h.velocity = Vector2.ZERO
			r.tick()
			assert(c.window>0 and c.energy==4 and r.activate_ability("boost"))
		if gear=="break":
			h.ball = Vector2(79.9,20)
			r.tick()
			assert("holz" in c.gone and h.velocity.x>0 and c.energy==4)
		while r.s.phase=="ROLLING": r.tick()
		assert(c.energy==0 and c.ticks<=2400)
		if r.s.phase=="AIM":
			assert(r.shoot(Vector2.LEFT,0.1) and c.energy==2)
	print("CHAIN OK")
	quit()

func world():
	var r = Run.new()
	r.s.items = ["wave","scrap","generator","regen","fine","amp"]
	assert(r.start_chain("break",["brake","core","boost"]))
	assert(r.shoot(Vector2.RIGHT,1))
	var c = r.chain
	var h = r.hole
	assert(r.brake() and c.energy==2)
	c.demolish(h,c.course.objects[3])
	assert(c.gone.has("holz") and c.gone.has("fass") and c.gone.has("last"))
	assert(r.s.coins==4 and c.energy==6)
	c.demolish(h,c.course.objects[3])
	assert(r.s.coins==4)
	h.ball = Vector2(54,16)
	r.tick()
	assert(c.gone.has("tor"))
	assert(r.activate_ability("boost") and c.armed)
	c.contact(h,h.surfaces[7],Vector2.UP)
	assert(not c.armed and h.velocity.y<0 and h.velocity.length()<=c.cfg.speed_cap)
