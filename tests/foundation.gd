extends SceneTree
const Run = preload("res://app/run.gd")
const Saves = preload("res://app/save_repository.gd")
const Profile = preload("res://app/player_profile.gd")
const Replay = preload("res://app/chain_replay.gd")
var prefix = "user://foundation-%s"%Time.get_ticks_usec()

func _initialize():
	var repo = Saves.new(prefix+".run")
	repo.experimental = true
	var old = repo.read("res://tests/fixtures/chain50.bin")
	assert(old and old.s.rules==6 and old.s.phase=="CR_SHOP")
	assert(old.s.coins==2 and old.chain.levels.boost==2 and old.s.items==["gold"])
	assert(repo.save(old) and repo.resume().snapshot()==old.snapshot())
	assert(old.chain_choice("skip") and old.s.course==2)
	var r = Run.new()
	assert(r.start_foundation("bank",50))
	assert(r.chain.cfg.balls.keys()==old.chain.cfg.balls.keys())
	assert(r.chain.cfg.skills.keys()==old.chain.cfg.skills.keys())
	assert(r.chain.cfg.items.keys()==old.chain.cfg.items.keys())
	assert(r.chain.cfg.stats==old.chain.cfg.stats)
	assert(r.chain.cfg.courses==old.chain.cfg.courses)
	for target in [Vector2(135,22),Vector2(56,40),Vector2(135,40),Vector2(72,12),Vector2(135,32)]:
		var delta = target-r.hole.ball
		assert(r.shoot(delta,sqrt(2*r.hole.drag*delta.length())/148))
		assert(not repo.save(r))
		while r.s.phase=="ROLLING": r.tick()
		if r.s.phase=="CR_REWARD":
			if r.s.course==1:
				assert(r.chain_choice("brake") and r.chain_choice("skip"))
			else:
				assert(r.chain_choice("core"))
				assert(r.s.coins>=10)
				var before = r.snapshot().duplicate(true)
				assert(not r.chain_choice("magnet") and not r.chain_choice("magnet","jump"))
				var q = r.chain.preview("buy","magnet","brake")
				assert(q.cost==10 and r.snapshot()==before)
				assert(r.chain_choice("magnet","brake"))
				assert(r.chain.skills==["boost","magnet","core"] and not r.chain_choice("magnet"))
		assert(repo.save(r))
		if r.s.phase=="AIM":
			var loaded = repo.resume()
			assert(loaded and loaded.snapshot()==r.snapshot())
			r = loaded
	assert(r.s.phase=="VICTORY" and r.chain.route.current=="end")
	assert(repo.resume()==null and repo.completed.snapshot()==r.snapshot())
	var report = JSON.parse_string(JSON.stringify(Replay.export_report(r,"test","51")))
	var error = Replay.verify(report)
	if error: print(error)
	assert(error=="")
	report.checks[1]="wrong"
	assert("Kommando 1" in Replay.verify(report))
	profile(repo.completed)
	transactions()
	routes()
	var broken = FileAccess.open(repo.path,FileAccess.WRITE)
	broken.store_8(0)
	broken.close()
	assert(not repo.resume() and repo.completed.snapshot()==r.snapshot())
	var future = FileAccess.open(repo.path,FileAccess.WRITE)
	future.store_var([9,8,[],[]])
	future.close()
	assert(not repo.resume() and repo.blocked and not repo.save(r))
	print("FOUNDATION OK")
	quit()

func profile(r):
	var path = prefix+".profile"
	var legacy = ConfigFile.new()
	legacy.set_value("ui","vibration",false)
	legacy.set_value("seen","pull",true)
	assert(legacy.save(path+".old")==OK)
	var p = Profile.new(path,path+".old",path+".old")
	assert(not p.config.get_value("ui","vibration") and p.config.get_value("seen","pull"))
	assert(p.complete(r))
	p = Profile.new(path)
	assert(p.complete(r) and p.totals.runs==1 and p.totals.wins==1)
	assert(p.totals.shots==5 and p.totals.coins>=21 and p.totals.balls.bank.wins==1)
	var bad = FileAccess.open(path,FileAccess.WRITE)
	bad.store_string("[profile]\nversion=99\n")
	bad.close()
	p = Profile.new(path)
	assert(not p.writable and not p.complete(r) and p.totals.runs==0)

func transactions():
	var r = Run.new()
	assert(not r.start_sandbox("bank",["brake","brake"],1,[],{},0,0,1))
	assert(r.start_sandbox("bank",["boost","brake","core"],1,["card"],{"boost":3},5,0,8))
	var c = r.chain
	c.cfg = c.cfg.duplicate(true)
	c.cfg.skills.magnet.shop_price = 19
	r.s.phase = "CR_SHOP"
	r.s.offers = ["magnet","skip"]
	var q = c.preview("buy","magnet","boost")
	assert(q.cost==c.Stats.price(19,c.value("discount")))
	assert(not q.state.levels.has("boost") and c.levels.boost==3)
	assert(not c.preview("off","brake") and not r.chain_choice("magnet","boost"))
	assert(not Profile.new(prefix+".sandbox").complete(r))
	r.s.phase = "CR_REWARD"
	assert(c.preview("take","magnet","boost").cost==0)
	c.cfg.items.extra = {"mods":{"gain":1},"name":"Test","rarity":"common","upgrade_price":4}
	r.s.offers = ["extra"]
	c.apply(c.preview("take","extra"))
	assert(c.value("gain")==2)
	r.s.phase = "CR_SHOP"
	assert(c.preview("upgrade","extra").stats.gain.value==3)

func routes():
	var r = Run.new()
	var plan = Run.Route.new({"start":"a","nodes":{"a":{"type":"course","course":"yard","next":"b"},"b":{"type":"course","course":"dock","next":"end"},"end":{"type":"finish"}}})
	r.s.rules = 7
	assert(r.start_chain("bank",["boost"],plan.course_index(Run.Catalog.get_data()),false,5,plan))
	assert(r.chain.course==r.chain.cfg.courses[3])
	plan.advance(r)
	assert(plan.current=="b" and r.chain.course==r.chain.cfg.courses[1] and r.s.phase=="AIM")
	plan.advance(r)
	assert(r.s.phase=="VICTORY")
