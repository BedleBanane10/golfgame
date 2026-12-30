extends SceneTree
const Bay = preload("res://app/bay.gd")
const Tide = preload("res://app/tide.gd")

func strike(b,id,dir,power):
	var path = b.predict(id,dir.normalized(),power)
	assert(b.launch(id,dir.normalized(),power))
	while b.state==Bay.State.ROLL: b.tick()
	assert(b.ball==path.back()[0])

func check_paths(area,name):
	var grid = AStarGrid2D.new()
	grid.region = Rect2i(1,1,99,43)
	grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_NEVER
	grid.update()
	var wall = area.wall
	for x in range(int(wall.a.x)-2,int(wall.a.x)+3):
		for y in range(1,44):
			var point = Vector2(x,y)
			if Geometry2D.get_closest_point_to_segment(point,wall.a,wall.b).distance_to(point)<=2:
				grid.set_point_solid(Vector2i(x,y))
	var goals = area.exits.values()+area.loot.values()
	if name=="bay": goals.append_array([area.shell,Bay.CACHE])
	for goal in goals:
		assert(not grid.get_id_path(Vector2i(area.spawn),Vector2i(goal)).is_empty())
	for m in area.modules:
		assert(preload("res://app/tide_art.gd").MANIFEST.has(m.asset))
		for socket in m.sockets:
			assert(absf(socket.x-wall.a.x)>2 or socket.y<wall.a.y-2 or socket.y>wall.b.y+2)

func _initialize():
	for key in [7029,7061]:
		for y in [16.9,17.1,23.0]:
			var edge = Bay.new(key,true,true,true)
			edge.ball = Vector2(39,y)
			strike(edge,"putter.v1",Vector2.RIGHT,0.85)
			assert(edge.impacts==(0 if y<17 else 1))
		for id in Bay.CLUBS:
			for skill in ["","brake","boost"]:
				var b = Bay.new(key,true,true,true)
				var dir = Vector2(1,-0.12).normalized()
				var path = b.predict(id,dir,0.93)
				assert(b.launch(id,dir,0.93))
				while b.state==Bay.State.ROLL:
					if skill and b.chain.ticks==10: assert(b.ability(skill))
					b.tick()
					if not skill and b.chain.ticks%8==0:
						assert(path[b.chain.ticks/8-1]==[b.ball,b.z])
				if not skill:
					assert(path.back()==[b.ball,b.z])
					if id=="wedge.v1":
						assert(b.impacts==0 and b.chain.ticks==279)
					if id=="driver.v1":
						assert(b.impacts==(0 if key==7029 else 1))
						assert(b.events[0][1]=="shell_hit.v1")
				var copy = Bay.replay([Tide.VERSION,key,b.history,b.zones])
				assert(copy and copy.ball==b.ball and copy.events==b.events and copy.stamina==b.stamina)
	var layouts = {}
	for key in 1024:
		var zones = Tide.world(key,Bay.ZONES)
		assert(zones==Tide.world(key,Bay.ZONES))
		for name in zones:
			var area = zones[name]
			assert(Tide.valid(area,name=="coast"))
			var signature = [name,area.wall.a,area.wall.b,area.slope,area.offset]
			if not layouts.has(signature): check_paths(area,name)
			layouts[signature] = true
	print("layouts ",layouts.size())
	assert(layouts.size()==48)
	var sample = Bay.new(69,true,true,true)
	sample.collect("shell.v1",sample.ball)
	sample.collect("shell.v1:bay1",sample.ball)
	assert(sample.finds.size()==2)
	var broken = sample.zones.bay.duplicate(true)
	broken.wall.a.y = 2
	assert(not Tide.valid(broken,false))
	for key in [69,70,1234]:
		var b = Bay.new(key,true,true,true)
		strike(b,"wedge.v1",Vector2(51,10),1.0)
		strike(b,"driver.v1",Bay.EXITS["main.v1"]-b.ball,0.48)
		print(key," ",b.result," ",b.ball)
		assert(b.result=="route")
		assert(b.decide("continue") and b.decide("cell"))
		strike(b,"driver.v1",Vector2(61,4),0.77)
		assert(b.result=="side.v1" and "amber:coast0" in b.secured)
		assert(b.checkpoint("user://tide-test"))
		var data = FileAccess.open("user://tide-test",FileAccess.READ).get_var()
		var c = Bay.replay(data)
		assert(c and c.events==b.events and c.crab.pos==b.crab.pos and c.bag==b.bag and c.secured==b.secured)
		data[3].bay.offset.x += 1
		assert(Bay.replay(data)==null)
	quit()
