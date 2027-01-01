extends SceneTree
const Bay = preload("res://app/bay.gd")
const PUTT = "putter.v1"
const WEDGE = "wedge.v1"

func game(at,seed_id=7029):
	var b = Bay.new(seed_id,true,true,true)
	b.explore(true,true)
	b.ball = at
	return b

func shoot(b,dir,p,club=PUTT):
	var trail = b.predict(club,dir,p,true,true)
	assert(not trail.is_empty())
	assert(b.launch(club,dir,p))
	var i = 0
	var wet = 0
	while b.state==Bay.State.ROLL:
		b.tick()
		if i<trail.size():
			assert(b.ball==trail[i][0] and b.z==trail[i][1])
		if b.sink_ticks:
			wet += 1
			assert(not b.result)
		if b.cup and b.cup_ticks<66:
			assert(not b.result and b.secured.is_empty())
			if b.cup_ticks>24: assert(b.z<0 and b.ball==b.zones.bay.exits[b.cup])
		i += 1
		assert(i<1600)
	assert(i>=trail.size())
	if b.splash.is_finite():
		assert(wet==41 and b.ball==b.safe_ball and b.deck==b.safe_deck)
	return trail.back()

func route(seed_id,goals,loot):
	var b = game(Vector2(10,27),seed_id)
	for goal in goals:
		if b.result=="cache": assert(b.decide("skip"))
		shoot(b,b.ball.direction_to(goal),minf(1,sqrt(46*b.ball.distance_to(goal))/32))
	assert(b.result=="main.v1" and loot in b.secured and b.stamina>=2)
	assert(b.cup_ticks==66 and b.z==-2.5)
	var replay = Bay.replay([Bay.VERTICAL,seed_id,b.history,b.zones])
	assert(replay.vertical and replay.secured==b.secured and replay.stamina==b.stamina)
	assert(replay.ball==b.ball and replay.z==b.z)

func _initialize():
	for key in [7029,7061]:
		route(key,[Vector2(25,38),Vector2(32,34),Vector2(32,23),Vector2(32,37),Vector2(48,38),Vector2(64,34),Vector2(78,29),Vector2(89,27)],"amber:hollow")
		route(key,[Vector2(26,38),Vector2(45,38),Vector2(64,34),Vector2(78,29),Vector2(86,21),Vector2(86,6),Vector2(86,22),Vector2(89,27)],"shell.v1:bay1")
	var b = game(Vector2(26,23))
	assert(b.ground(Vector2(24,23))==2 and b.ground(b.ball)==3)
	shoot(b,Vector2.RIGHT,0.55)
	assert(b.deck and b.z==3 and b.finds.is_empty())
	shoot(b,Vector2.LEFT,0.72)
	assert(not b.deck and b.ball.x<26 and b.z==0)
	b = game(Vector2(37,23))
	shoot(b,Vector2.LEFT,0.5)
	assert(b.deck and b.z==3)
	b = game(Vector2(26,23))
	var hit = shoot(b,Vector2.RIGHT,0.34,WEDGE)
	assert(hit[1]==3 and b.deck and b.finds.is_empty())
	b = game(Vector2(32,33))
	shoot(b,Vector2.UP,0.68)
	assert(not b.deck and b.z==0 and "amber:hollow" in b.finds)
	shoot(b,Vector2.UP,0.56)
	assert(b.ball.y<21 and not b.water_cost)
	for power in [0.6,0.8]:
		b = game(Vector2(32,23))
		b.deck = true
		b.z = 3
		shoot(b,Vector2.DOWN,power)
		if power==0.6: assert(not b.deck and b.ball.y>32 and b.stamina==9)
		else: assert(b.deck and b.z==3 and b.stamina==8)
	for start in [1,2,10]:
		b = game(Vector2(10,27))
		b.stamina = start
		shoot(b,Vector2.LEFT,1.0)
		assert(b.stamina==maxi(0,start-2) and b.water_cost==mini(1,start-1))
		assert((b.result=="empty")==(start<=2))
	b = game(Vector2(10,27))
	b.free_stamina = true
	shoot(b,Vector2.LEFT,1.0)
	assert(b.stamina==10 and b.splash.is_finite() and not b.water_cost)
	b = game(Vector2(10,6))
	shoot(b,Vector2.RIGHT,0.55,WEDGE)
	assert(b.ball.x>21 and not b.splash.is_finite() and b.stamina==8)
	b = game(Vector2(85.5,27))
	shoot(b,Vector2.RIGHT,0.01)
	assert(b.result=="main.v1" and b.cup_ticks==66)
	b = game(Vector2(85.4,27))
	shoot(b,Vector2.RIGHT,0.01)
	assert(not b.result and not b.cup)
	print("VERTICAL79_OK")
	quit()
