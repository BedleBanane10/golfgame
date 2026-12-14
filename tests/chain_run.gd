extends SceneTree
const Run = preload("res://app/run.gd")
const Repo = preload("res://app/save_repository.gd")

func _initialize():
	safety()
	protection()
	var repo = Repo.new("user://chain_test.tmp")
	repo.experimental = true
	var old = repo.read("res://tests/fixtures/chain49.bin")
	assert(old and old.s.rules==5 and old.s.course==2)
	assert(repo.save(old) and repo.resume().snapshot()==old.snapshot())
	var cfg = preload("res://content/chain.json").data
	for gear in cfg.balls:
		var r = Run.new()
		assert(r.start_chain(gear,[cfg.balls[gear].start],1,false))
		for target in [Vector2(135,22),Vector2(56,40),Vector2(135,40),Vector2(72,12),Vector2(135,32)]:
			assert(r.s.phase=="AIM")
			var delta = target-r.hole.ball
			assert(r.shoot(delta,sqrt(2*r.hole.drag*delta.length())/148))
			assert(not repo.save(r))
			while r.s.phase=="ROLLING": r.tick()
			assert(repo.save(r))
			var loaded = repo.read(repo.path)
			assert(loaded and loaded.snapshot()==r.snapshot())
			r = loaded
			if r.s.phase=="CR_REWARD":
				assert(r.chain_choice(r.s.offers.front()))
				assert(repo.save(r))
				r = repo.resume()
				assert(r and r.s.phase=="CR_SHOP")
				var id = r.s.items.back()
				var before = r.snapshot().duplicate(true)
				var q = r.chain.preview("upgrade",id)
				assert(q and r.snapshot()==before)
				assert(r.chain_change("upgrade",id) and r.chain.stats==q.stats)
				assert(r.chain_change("off",id))
				assert(r.chain_change("on",id) and r.chain.stats==q.stats)
				var sell = r.chain.preview("sell",id)
				assert(r.chain_change("sell",id) and r.chain.stats==sell.stats)
				assert(not r.chain_change("sell",id))
				assert(repo.save(r))
				r = repo.resume()
				assert(r and r.chain_choice("skip"))
		assert(r.s.phase=="VICTORY" and r.s.strokes==3 and repo.resume()==null)
	var r = Run.new()
	assert(r.start_chain("stop",["brake","boost"],0))
	assert(not repo.save(r))
	for win in [false,true]:
		r = Run.new()
		assert(r.start_chain("stop",["brake"],1,false))
		r.s.strokes = 1
		r.s.course = 3
		r.hole.ball = Vector2(125,22)
		assert(r.shoot(Vector2.RIGHT if win else Vector2.LEFT,0.2))
		while r.s.phase=="ROLLING": r.tick()
		assert(r.s.strokes==0 and r.s.phase==("VICTORY" if win else "DEFEAT"))
	r = Run.new()
	assert(r.start_chain("stop",["brake"],1,false))
	assert(r.shoot(Vector2.RIGHT,1))
	assert(r.brake() and r.brake())
	while r.s.phase=="ROLLING": r.tick()
	assert(repo.save(r) and repo.resume().snapshot()==r.snapshot())
	purchase()
	routes()
	print("CHAIN RUN OK")
	quit()

func safety():
	var r = Run.new()
	assert(r.start_chain("stop",["brake","boost"],2))
	var c = r.chain
	assert(r.shoot(Vector2.RIGHT,1))
	r.hole.ball = Vector2(56,40)
	r.tick()
	assert(not c.gone.has("tor"))
	r.hole.ball = Vector2(65,9)
	r.tick()
	assert(r.s.phase=="AIM" and r.hole.ball==c.origin)
	assert(r.shoot(Vector2.RIGHT,1))
	c.ticks = int(c.cfg.ticks)-1
	r.tick()
	assert(r.s.phase=="AIM" and c.energy==0)
	assert(not r.activate_ability("boost"))
	assert(r.shoot(Vector2.RIGHT,1))
	r.hole.ball = Vector2(56,40)
	r.hole.velocity = Vector2.ZERO
	r.tick()
	assert(c.gone.has("tor") and c.energy==0)
	for i in 150: r.tick()
	assert(r.s.phase=="AIM")

func purchase():
	var r = Run.new()
	assert(r.start_chain("plain",["core"],1,false))
	r.s.phase = "CR_SHOP"
	r.s.offers = ["magnetic"]
	var before = r.snapshot().duplicate(true)
	var q = r.chain.preview("buy","magnetic")
	assert(q.stats.radius.value==11 and q.cost==10)
	assert(not r.chain_choice("magnetic") and r.snapshot()==before)
	r.s.coins = 10
	assert(r.chain_choice("magnetic") and r.chain.stats==q.stats and r.s.coins==0)
	assert(not r.chain_choice("magnetic"))

func routes():
	for gear in ["plain","float"]:
		var r = Run.new()
		assert(r.start_chain(gear,[],2))
		assert(r.shoot(Vector2.RIGHT,0.5))
		r.hole.ball = Vector2(65,9)
		r.tick()
		assert((r.s.phase=="ROLLING")== (gear=="float"))
	for gear in ["plain","break"]:
		var r = Run.new()
		assert(r.start_chain(gear,[],3))
		r.chain.collect(Vector2(82,35),4)
		assert("orb_3" not in r.chain.gone)
		assert(r.shoot(Vector2.RIGHT,sqrt(90*123)/148))
		while r.s.phase=="ROLLING": r.tick()
		assert((r.s.phase=="VICTORY")==(gear=="break"))
		assert(("orb_3" in r.chain.gone)==(gear=="break"))
	var r = Run.new()
	assert(r.start_chain("plain",[],1))
	assert(r.shoot(Vector2(30,-31),0.45))
	while r.s.phase=="ROLLING": r.tick()
	assert(r.s.coins>0)

func protection():
	var r = Run.new()
	r.s.items = ["ring"]
	assert(r.start_chain("plain",[],2))
	for crossing in 2:
		assert(r.shoot(Vector2.RIGHT,0.5))
		r.hole.ball = Vector2(65,9)
		r.tick()
		assert(r.chain.used_rescues==1)
		if crossing==0:
			assert(r.s.phase=="ROLLING")
			r.hole.ball = Vector2(33,24)
			r.hole.velocity = Vector2.ZERO
			r.tick()
			assert(r.chain_change("off","ring") and r.chain_change("on","ring"))
		else: assert(r.s.phase=="AIM" and r.hole.ball==r.chain.origin)
	var water = Run.new()
	assert(water.start_chain("float",[],2))
	var to_switch = Vector2(39,14)-water.hole.ball
	assert(water.shoot(to_switch,sqrt(90*to_switch.length())/148))
	while water.s.phase=="ROLLING": water.tick()
	assert("tor" in water.chain.gone)
	var delta = Vector2(89,10)-water.hole.ball
	assert(water.shoot(delta,sqrt(90*delta.length())/148))
	while water.s.phase=="ROLLING": water.tick()
	assert(water.hole.ball.distance_to(Vector2(89,10))<0.1 and "gold_c" in water.chain.gone)
