extends RefCounted

const VERSION = "bay.v4"
const GATES = [[42,14],[44,19],[46,16]]
const BANKS = [[52,18],[55,20],[53,23]]

static func module(kind,rect,height=0.0):
	return {"asset":"tide."+kind+".v1","footprint":rect,"pivot":rect.position,
		"orientation":0,"rotations":[0],"tags":[kind],"height":height,
		"sockets":[]}

static func compose(base,coast,g,b,l):
	var a = base.duplicate(true)
	var gate = GATES[g]
	var x = gate[0]+(3 if coast else 0)
	var y = 44-gate[1] if coast else gate[1]
	a.wall.a = Vector2(x,0 if coast else y)
	a.wall.b = Vector2(x,y if coast else 44)
	a.slope.position.x = BANKS[b][0]
	a.slope.size.x = BANKS[b][1]
	var left = a.slope.position.x
	var right = a.slope.end.x
	a.modules = [
		module("grass",Rect2(0,0,x-3,44)),
		module("pier",Rect2(x-3,0,6,44)),
		module("sand",Rect2(x+3,0,left-x-3,44)),
		module("grade",Rect2(left,0,right-left,44)),
		module("cache",Rect2(right,0,100-right,44)),
		module("rock",Rect2(x-1,a.wall.a.y,2,a.wall.b.y-a.wall.a.y),a.wall.height)]
	var lane = 37 if coast else 7
	for m in a.modules:
		m.sockets = [Vector2(m.footprint.position.x,lane),Vector2(m.footprint.end.x,lane)]
	a.modules[5].sockets = []
	a.modules[3].profile = {"bounds":a.slope,"gravity":a.gravity}
	a.offset = Vector2(-2*g, -3*l)
	a.spawn = Vector2(10,34 if coast else 27)
	a.enemy = ("coast" if coast else "bay")+"/crab/0"
	a.loot = {"amber:coast0":Vector2(37+l*2,36),"gear:coast0":Vector2(59+b*3,32),
		"gold:coast0":Vector2(78,10+l*4)} if coast else {"shell.v1:bay1":Vector2(79,17+l*3)}
	a.shell = Vector2(60+b*3,32+l*2)
	return a

# A single boundary-attached barrier leaves two convex halves and a clear cross lane.
static func valid(a,coast):
	var lane = 37 if coast else 7
	var edge = Vector2(0,lane)
	for i in 5:
		var m = a.modules[i]
		if m.sockets[0]!=edge or m.footprint.size.x<=0 or m.footprint.size.y!=44: return false
		edge = m.sockets[1]
	var w = a.wall
	if edge!=Vector2(100,lane) or w.height<=0 or w.height>3.4 or w.a.x!=w.b.x: return false
	if not is_finite(w.height) or w.a.y>=w.b.y: return false
	if a.modules[5].height!=w.height or a.modules[5].footprint!=Rect2(w.a.x-1,w.a.y,2,w.b.y-w.a.y): return false
	if a.modules[3].footprint.position.x!=a.slope.position.x or a.modules[3].footprint.end.x!=a.slope.end.x: return false
	if (44-w.b.y if coast else w.a.y)<10: return false
	var points = [a.spawn,Vector2(29,28)+a.offset]+a.loot.values()+a.exits.values()
	if not coast: points.append_array([a.shell,Vector2(35,9)])
	for i in points.size():
		var p = points[i]
		if not Rect2(4,4,93,37).has_point(p) or absf(p.x-w.a.x)<6: return false
		for j in i:
			if points[j].distance_to(p)<8: return false
	return true

static func world(seed_id,bases):
	var rng = RandomNumberGenerator.new()
	rng.seed = seed_id
	var zones = {}
	for key in ["bay","coast"]:
		var coast = key=="coast"
		var a = compose(bases[key],coast,rng.randi()%3,rng.randi()%3,rng.randi()%3)
		if not valid(a,coast): a = compose(bases[key],coast,0,0,0)
		zones[key] = a
	return zones
