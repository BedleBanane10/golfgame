extends "res://tests/contact81.gd"

func game(at,seed_id=7029):
	var b = Bay.new(seed_id,true,true,true)
	b.explore(true,true,true,true,true)
	b.ball = at
	return b

func route(seed_id,goals,loot):
	var b = game(Vector2(10,27),seed_id)
	for goal in goals:
		if b.result=="cache": assert(b.decide("skip"))
		shoot(b,b.ball.direction_to(goal),minf(1,sqrt(46*b.ball.distance_to(goal))/32))
	assert(b.result=="main.v1" and loot in b.secured and b.stamina>=2)
	assert(b.cup_ticks==66 and b.z==-2.5)
	var replay = Bay.replay([Bay.FEEL,seed_id,b.history,b.zones])
	assert(replay.vertical and replay.secured==b.secured and replay.stamina==b.stamina)
	assert(replay.ball==b.ball and replay.z==b.z)

func sequences():
	for index in 3:
		for start in [Vector3(32,23,0),Vector3(32,23,3),Vector3(32,19,0),Vector3(23,23,0),Vector3(30,21.12,0)]:
			var b = game(Vector2(start.x,start.y))
			b.deck = start.z==3
			b.z = start.z
			b.crab.hp = 0
			assert(b.select_preset(index))
			for dir in [Vector2.RIGHT,Vector2.LEFT,Vector2.DOWN]:
				var club = WEDGE if dir==Vector2.RIGHT else PUTT
				var guide = b.predict(club,dir,0.36,true,true)
				assert(b.launch(club,dir,0.36))
				assert(not b.select_preset(0))
				var count = 0
				while b.state==Bay.State.ROLL:
					b.tick()
					if count<guide.size(): assert(guide[count][0]==b.ball and guide[count][1]==b.z)
					count += 1
					assert(count<600)
					var p = Vector3(b.ball.x,b.ball.y,b.z+b.ground(b.ball)+0.55)
					for box in Bay.Motion81.bridge(b):
						assert(p.distance_to(p.clamp(box.position,box.end))>=0.5499)
				assert(b.velocity.is_zero_approx())
		for id in Bay.CLUBS:
			var b = game(Vector2(51,3))
			assert(b.select_preset(index))
			assert(b.launch(id,Vector2.DOWN,0.5))
			var land = 0
			var speed = 0.0
			while b.state==Bay.State.ROLL:
				b.tick()
				if b.landed and not land:
					land = b.chain.ticks
					speed = b.velocity.length()
			print("MEASURE ",index," ",id," ",land," ",speed," ",b.ball.y-3," ",b.chain.ticks)

func zero_time():
	for index in 3:
		var b = game(Vector2(32,23))
		assert(b.select_preset(index))
		b.z = Bay.CEILING
		assert(b.launch(WEDGE,Vector2.DOWN,0.5))
		var initial = b.velocity.length_squared()+b.vz*b.vz
		b.tick()
		assert(b.impacts==1 and b.vz<0 and b.ball.y>23.14 and b.z<Bay.CEILING)
		assert(b.velocity.length_squared()+b.vz*b.vz<initial)
		assert(b.hit_point[0]==Vector2(32,23))
		var r = game(Vector2(10,27))
		assert(r.select_preset(index))
		shoot(r,Vector2.RIGHT,0.25)
		assert(r.select_preset((index+1)%3))
		shoot(r,Vector2.RIGHT,0.25)
		var copy = Bay.replay([Bay.FEEL,7029,r.history,r.zones])
		assert(copy.ball==r.ball and copy.preset==r.preset)

func _initialize():
	zero_time()
	sequences()
	for power in [0.2,0.5,0.8]: check_clubs(power)
	for power in [0.45,0.8,1.0]:
		var ramp = game(Vector2(24,22))
		ramp.crab.hp = 0
		assert(ramp.launch(PUTT,Vector2.RIGHT,power) and ramp.vz==0)
		var lifted = false
		for tick in 80:
			ramp.tick()
			if ramp.z>0:
				lifted = true
				assert(ramp.ball.x>=26 and ramp.vz>0)
				break
		assert(lifted)
		var wall = game(Vector2(41,20))
		shoot(wall,Vector2.RIGHT,power)
		assert(wall.impacts>0)
		var driver = game(Vector2(10,27))
		assert(driver.launch("driver.v1",Vector2.RIGHT,power))
		assert(driver.vz==8*power and driver.stamina==7)
		shoot(game(Vector2(10,27)),Vector2.RIGHT,power,"driver.v1")
	for key in [7029,7061]:
		route(key,[Vector2(24,36),Vector2(32,34),Vector2(32,23),Vector2(32,37),Vector2(48,38),Vector2(64,34),Vector2(80,29),Vector2(89,27)],"amber:hollow")
		route(key,[Vector2(24,36),Vector2(45,38),Vector2(64,34),Vector2(80,29),Vector2(86,21),Vector2(86,6),Vector2(86,22),Vector2(89,27)],"shell.v1:bay1")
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
	print("CONTACT82_OK")
	quit()
