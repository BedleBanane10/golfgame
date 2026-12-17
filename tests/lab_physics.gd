extends SceneTree
const C = preload("res://app/lab/course.gd")
const BASE = "res://qa/build55.json"
var failed := false

func check(ok,label):
	if not ok:
		failed = true
		push_error(str(label))

func trace(start,shot,actions,bank):
	var s = C.new()
	s.p = start
	if bank: s.command("ball")
	s.command("hit",shot)
	var samples = []
	while s.moving and s.tick<1500:
		if s.tick in actions: check(s.command(actions[s.tick]),actions)
		var n = s.events.size()
		s.step()
		if n!=s.events.size() or s.tick%60==1:
			samples.append([s.tick,str(s.p),str(s.v)])
	check(not s.moving,s.events)
	return [s.events,samples]

func _initialize():
	var results = {}
	for power in range(10,101,10):
		results[str(power)] = trace(C.TEE,Vector3.RIGHT*(power/100.0),{},false)
	results.cup = trace(C.TEE,Vector3(0.88,0,0),{},false)
	results.angle = trace(C.TEE,Vector3(0.5,0,0.65),{},false)
	results.bridge = trace(C.TEE,Vector3(0.94,0,-0.205),{},false)
	results.skills = trace(C.TEE,Vector3(0.6,0,0),{1:"boost",2:"brake"},false)
	results.jump = trace(C.TEE,Vector3(0.45,0,0),{5:"jump"},false)
	results.basin = trace(Vector3(6.5,0,0.9),Vector3.BACK*0.26,{},false)
	results.pier = trace(Vector3(-0.5,0,-1.35),Vector3.RIGHT*0.4,{},true)
	results.side = trace(Vector3(-2,0,0),Vector3.FORWARD*0.4,{},true)
	var expected = JSON.parse_string(FileAccess.get_file_as_string(BASE))
	var changes = JSON.parse_string(FileAccess.get_file_as_string("res://qa/build56_changes.json"))
	expected.merge(changes,true)
	expected.merge(JSON.parse_string(FileAccess.get_file_as_string("res://qa/build57_changes.json")),true)
	expected.merge(JSON.parse_string(FileAccess.get_file_as_string("res://qa/build59_changes.json")),true)
	check(expected.size()==results.size(),"reference count")
	for key in results:
		var actual = results[key]
		var ref = expected[key]
		check(JSON.parse_string(JSON.stringify(actual[0]))==ref[0],[key,actual[0]])
		check(actual[1].size()==ref[1].size(),key)
		for i in mini(actual[1].size(),ref[1].size()):
			var row = actual[1][i]
			var saved = ref[1][i]
			check(row[0]==saved[0],key)
			for col in [1,2]:
				var value:Vector3 = str_to_var("Vector3"+row[col])
				check(value.distance_to(str_to_var("Vector3"+saved[col]))<=0.00002,[key,row])
	var corner = C.new()
	corner.p = Vector3(10.8,0,3.8)
	corner.command("hit",Vector3(0.7,0,0.7))
	corner.step()
	check(corner.contacts.size()==2 and corner.v.x<0 and corner.v.z<0,"corner")
	check(corner.contacts[0].time<=corner.contacts[1].time and corner.contacts[1].time<=C.DT,"contact times")
	for bank in [false,true]:
		var s = C.new()
		s.bank = bank
		s.p = Vector3(-0.5,0,-1.35)
		var ghost = s.prediction(Vector3.RIGHT)
		s.command("hit",Vector3.RIGHT)
		for i in 50:
			var speed = s.v.length()
			s.step()
			ghost.step()
			check(s.p==ghost.p and s.v==ghost.v and s.v.length()<=speed,"preview or energy")
			check(Vector2(s.p.x,s.p.z).distance_to(C.PIERS[0])>=C.R+C.PIER_RADIUS-0.00001,"pillar")
	# Cross a complete pillar diameter in one synthetic tick.
	var fast = C.new()
	fast.p = Vector3(-0.25,0,-1.35)
	fast.v = Vector3.RIGHT*160
	fast.moving = true
	fast.step()
	check(fast.contacts.size()==1 and fast.contacts[0].object_id=="pier0" and fast.p.x<0.12 and fast.v.x<0,"tunneling")
	var edge = C.new()
	edge.p = Vector3(2,1.2,-0.42)
	edge.surface = "air"
	edge.v = Vector3.FORWARD*10
	edge.moving = true
	edge.step()
	check(edge.contacts.size()==1 and edge.contacts[0].object_id=="deck_edge" and edge.v.z==0,"deck entry")
	for z in [-1.35,-2.5,-3.7]:
		var approach = C.new()
		approach.p = Vector3(9,0,z)
		var shot := Vector3(-0.98,0,0.03)
		var preview = approach.prediction(shot)
		approach.command("hit",shot)
		for i in 100:
			approach.step()
			preview.step()
		check(approach.surface=="bridge" and approach.p.x<3 and approach.v.x<0,approach.events)
		check(approach.events.slice(0,3).map(func(e): return e[1])==["hit","slope","bridge"],approach.events)
		check(approach.p==preview.p and approach.events==preview.events,"bridge preview")
	polish()
	bench()
	quit(int(failed))

func bench():
	var rng = RandomNumberGenerator.new()
	rng.seed = 55056
	var ticks = 0
	var stuck = 0
	var memory = OS.get_static_memory_usage()
	var begin = Time.get_ticks_usec()
	for i in 1000:
		var s = C.new()
		s.bank = i%2==0
		s.command("hit",Vector3.RIGHT.rotated(Vector3.UP,rng.randf_range(-PI,PI))*rng.randf_range(0.1,1))
		while s.moving and s.tick<1500:
			s.step()
			check(s.p.is_finite() and s.v.is_finite(),i)
		ticks += s.tick
		if s.moving: stuck += 1
	check(stuck==0,stuck)
	print("ticks=",ticks," us/tick=",float(Time.get_ticks_usec()-begin)/ticks," static_delta=",OS.get_static_memory_usage()-memory," stuck=",stuck)

func polish():
	for item in [[1.4,0.0,true],[1.5,0.25,true],[2.8,0.25,false],[6.0,0.0,false]]:
		var s = C.new()
		s.p = C.CUP+Vector3(-0.35,0,item[1])
		s.command("hit",Vector3.RIGHT*(item[0]/11))
		var rim = 0
		var sinking = 0
		for i in (90 if item[2] else 40):
			s.step()
			if s.rim_angle:
				rim += 1
				check(absf(s.p.distance_to(C.CUP)-C.CUP_RADIUS)<0.0001,"lip radius")
			if s.p.y<0 and not s.won: sinking += 1
		check(s.won==item[2] and (sinking>10)==s.won,item)
		if item[1]:
			check(rim>5 and s.events.filter(func(e): return e[1]=="lip").size()==1,"single lip")
			if not s.won: check(s.v.z<0,"deflection")
		elif not s.won: check(s.p.x>10 and s.v.z==0,"pass")
	for speed in [1.0,5.0]:
		var s = C.new()
		s.surface = "air"
		s.p.y = 0.001
		s.v = Vector3(2,-speed,0)
		s.moving = true
		s.step()
		check(s.v.x<2 and (s.v.y>0)==(speed>3),"landing")
		for i in 100: s.step()
		check(not s.moving and s.events.filter(func(e): return e[1]=="bounce").size()==int(speed>3),"settle")
		check(s.command("hit",Vector3.RIGHT),"replay")
	var hill = C.new()
	check(hill.can_rest(Vector3(0.1,0,0)) and not hill.can_rest(Vector3(0.375,0,0)),"static friction")
	hill.p = Vector3(-3,0.5,-2)
	hill.surface = "ramp"
	hill.command("hit",Vector3.RIGHT*0.02)
	for i in 40: hill.step()
	check(hill.v.x<0 and hill.p.x< -3,"rollback")
	for i in 400: hill.step()
	check(not hill.moving and hill.command("hit",Vector3.LEFT),"hill replay")
	var gentle = Gentle.new()
	gentle.p = Vector3(-3,0.1,-2)
	gentle.surface = "ramp"
	gentle.command("hit",Vector3.RIGHT*0.01)
	for i in 120: gentle.step()
	check(not gentle.moving and gentle.tick<10 and gentle.command("hit",Vector3.LEFT),"gentle rest")

# The actual course has only steep ramps. Exercise static friction on a shallow variant.
class Gentle extends C:
	func grade(id):
		return 0.1 if id=="ramp" else super.grade(id)
	func height(id,x):
		return (x+4)*0.1 if id=="ramp" else super.height(id,x)
