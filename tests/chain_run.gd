extends SceneTree
const Run = preload("res://app/run.gd")
const Repo = preload("res://app/save_repository.gd")

func _initialize():
	safety()
	var repo = Repo.new("user://chain_test.tmp")
	repo.experimental = true
	for gear in ["bank","stop","break"]:
		var r = Run.new()
		assert(r.start_chain(gear,[{"bank":"boost","stop":"brake","break":"core"}[gear]],1,false))
		for target in [Vector2(135,22),Vector2(56,40),Vector2(135,40),Vector2(72,12),Vector2(135,32)]:
			assert(r.s.phase=="AIM")
			var delta = target-r.hole.ball
			assert(r.shoot(delta,sqrt(90*delta.length())/148))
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
				if r.s.coins<2:
					assert(not r.chain_choice("scrap"))
					assert(r.chain_choice("skip"))
				else:
					assert(r.chain_choice("scrap"))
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
	assert(c.window==150 and c.gone.has("tor"))
	for i in 150: r.tick()
	assert(r.s.phase=="AIM")
