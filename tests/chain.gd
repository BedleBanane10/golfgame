extends SceneTree
const Run = preload("res://app/run.gd")
const Data = preload("res://content/chain.json")
const Stats = preload("res://app/chain_stats.gd")

func _initialize():
	for gear in Data.data.balls:
		var r = Run.new()
		assert(r.start_chain(gear,Data.data.skills.keys()))
		var h = r.hole
		var c = r.chain
		assert(not r.brake())
		assert(r.shoot(Vector2.RIGHT,1) and c.energy==2)
		c.contact(h,h.surfaces[4],Vector2.UP)
		assert(c.energy==2)
		c.collect(Vector2(30,40),4)
		c.collect(Vector2(30,40),4)
		assert(c.energy==3 and r.s.coins==0)
		assert(r.brake() and c.energy==2)
		assert(r.activate_ability("core") and c.energy==0 and not r.brake())
		c.gain("test",h.ball,10)
		assert(c.energy==6)
		c.collect(Vector2(53,28),4)
		assert("orb_1" not in c.gone)
		while r.s.phase=="ROLLING": r.tick()
		assert(c.energy==0 and c.ticks<=2400)
		assert(r.shoot(Vector2.LEFT,0.1) and c.energy==2)
		c.collect(Vector2(30,40),4)
		assert(c.energy==2)
		assert(h.equipment.wall_retention==(1.0 if gear=="bank" else 0.75))
	world()
	stats()
	print("CHAIN OK")
	quit()

func world():
	for gear in ["plain","break"]:
		var r = Run.new()
		r.s.items = ["scrap"]
		assert(r.start_chain(gear,Data.data.skills.keys()))
		var c = r.chain
		var h = r.hole
		assert(r.shoot(Vector2.RIGHT,0.2))
		if gear=="plain": assert(r.activate_ability("core"))
		h.ball = Vector2(80.25,20)
		r.tick()
		assert("holz" in c.gone and h.velocity.x>0 and r.s.coins==2)
		c.demolish(h,c.course.objects[3])
		assert(r.s.coins==2)
		c.demolish(h,c.course.objects[7])
		assert("last" in c.gone and r.s.coins==4)
		h.ball = Vector2(54,16)
		r.tick()
		assert("tor" in c.gone)
	var r = Run.new()
	assert(r.start_chain("plain",Data.data.skills.keys()))
	assert(r.shoot(Vector2.DOWN,1))
	assert(r.activate_ability("magnet") and r.chain.energy==2)
	assert(r.activate_ability("steer") and r.hole.velocity.x>0)
	assert(not r.activate_ability("jump"))
	r.chain.energy = 6
	assert(r.activate_ability("jump"))
	assert(r.activate_ability("boost") and r.hole.velocity.length()<=175.001)
	assert(r.brake() and is_equal_approx(r.hole.velocity.length(),175*0.27))

func stats():
	var r = Run.new()
	r.s.items = ["wave","fine","gold","card","generator","regen","drive","eye","amp"]
	assert(r.start_chain("magnetic",["brake"]))
	var c = r.chain
	c.levels.wave = 3
	c.equip()
	assert(c.stats.radius.sources.size()==2 and c.value("radius")==23)
	assert(c.value("capacity")==8 and c.value("start")==3)
	assert(c.value("guide")==125 and c.value("gain")==2)
	assert(Stats.price(5,c.value("discount"))==4 and Stats.price(1,80)==1)
	assert(Stats.chance(c.value("luck"))==30 and Stats.chance(50)==100)
	for i in 5:
		c.coin(str(i),r.hole.ball)
		c.coin(str(i),r.hole.ball)
	assert(r.s.coins==6)
	assert(r.shoot(Vector2.RIGHT,1) and r.hole.velocity.length()==157)
	var state = c.loadout()
	state.levels.drive = 99
	assert(Stats.calculate(state).power.value==175)
	var improved = 0
	for i in 200:
		c.seed_id = i
		c.stats.luck.value = 0
		var low = c.offers(false)
		assert(low==c.offers(false))
		c.stats.luck.value = 9
		var high = c.offers(false)
		if c.cfg.items[low.front()].rare: assert(c.cfg.items[high.front()].rare)
		elif c.cfg.items[high.front()].rare: improved+=1
	assert(improved>0)
