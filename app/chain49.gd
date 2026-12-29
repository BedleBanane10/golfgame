extends RefCounted
var contacts := false # Legacy replay rules never opt in.
const Data = preload("res://content/chain49.json")
const Rewards = preload("res://app/rewards.gd")
var cfg = Data.data
var s
var course
var skills := []
var energy := 0
var ticks := 0
var uses := {}
var spent := {}
var gone := {}
var inside := {}
var core := 0
var window := 0
var heading := Vector2.RIGHT
var log_events := []
var sandbox := false
var flash := {}
var effects := {}
var armed := false
var origin := Vector2.ZERO

func equip():
	effects = preload("res://app/build_effects.gd").chain_ops(s.items,cfg.items)


func configure(h,index):
	course = cfg.courses[index]
	log_events.clear()
	spent.clear()
	equip()
	gone.clear()
	inside.clear()
	flash.clear()
	h.configure("green")
	h.course = "chain"
	h.cups = {"finish":point(course.cup)}
	h.ball = point(course.tee)
	h.strokes_left = s.strokes
	h.choose(h.REBOUND if s.gear=="bank" else h.GLOVE)
	h.brake_ready = false
	h.chain = self
	for i in h.surfaces.size(): h.surfaces[i].append("edge%d"%i)
	for o in course.objects:
		if o[1] in ["bank","crate","gate"]:
			h.surfaces.append([point(o,2),point(o,4),h.RADIUS+1,o[0],o])
		if o[1] in ["bumper","barrel"]:
			h.surfaces.append([point(o,2),point(o,2),h.RADIUS+o[4],o[0],o])

func point(a,i:=0) -> Vector2:
	return Vector2(a[i],a[i+1])

func begin(h):
	ticks = 0
	armed = false
	window = 0
	core = 0
	energy = int(cfg.start)
	uses.clear()
	spent.clear()
	log_events.clear()
	flash.clear()
	origin = h.ball
	heading = h.velocity.normalized()
	event("start","tee",h.ball)

func event(kind,id,pos,value:=0):
	log_events.append([s.shots,ticks,log_events.size(),kind,id,pos,value])
	flash[id] = ticks

func gain(id,pos,n):
	var actual = mini(int(cfg.capacity)-energy,int(n))
	if actual>0:
		energy += actual
		event("energy",id,pos,actual)

func coin(id,pos,n:=1):
	if Rewards.grant(s,"cr%d/"%s.course+id,n,0):
		event("coin",id,pos,n)

func can(h,id) -> bool:
	if s.phase!="ROLLING" or id not in skills: return false
	var a = cfg.skills[id]
	return energy>=a.cost and uses.get(id,0)<a.limit and (id!="core" or core==0) and (not h.velocity.is_zero_approx() or (window>0 and id=="boost"))

func activate(h,id) -> bool:
	if not can(h,id): return false
	energy -= int(cfg.skills[id].cost)
	uses[id] = uses.get(id,0)+1
	event("cost",id,h.ball,-int(cfg.skills[id].cost))
	match id:
		"brake":
			if effects.has("refund") and h.velocity.length()>=cfg.refund_speed and not spent.has("@regen"):
				spent["@regen"] = true
				gain(id,h.ball,1)
			h.velocity *= h.GLOVE.brake_retention
		"boost":
			armed = effects.has("arm")
			window = 0
			h.velocity = heading*minf(cfg.speed_cap,h.velocity.length()+cfg.boost)
		"core": core = int(cfg.duration)
	event("ability",id,h.ball)
	return true

func before_step(h) -> bool:
	ticks += 1
	if ticks>=cfg.ticks:
		h.velocity = Vector2.ZERO
		window = 0
		return false
	if window>0:
		window -= 1
		return window>0
	return false

func contact(h,surface,normal) -> bool:
	var id = surface[3]
	if surface.size()==4:
		event("rail",id,h.ball)
		return false
	var o = surface[4]
	event("hit",id,h.ball)
	if o[1]=="gate": return false
	if o[1]=="barrel":
		demolish(h,o)
		return true
	if o[1]=="crate":
		var impact = -h.velocity.dot(normal)
		if (core>0 and impact>=cfg.core_impact) or (s.gear=="break" and impact>=cfg.impact):
			demolish(h,o)
			return true
	elif not spent.has(id):
		spent[id] = true
		event("bank",id,h.ball)
		if effects.has("third"):
			spent["@count"] = spent.get("@count",0)+1
			if spent["@count"]%int(cfg.bonus_every)==0: gain(id,h.ball,1)
		if o[1]=="bumper": gain(id,h.ball,1)
		elif cfg.balls[s.gear].on=="bank": gain(id,h.ball,cfg.balls[s.gear].gain)
	if o[1]=="bumper":
		h.velocity = normal*minf(o[5],cfg.speed_cap)
		event("bumper",id,h.ball)
		h.ball += normal*0.0001
		rebound(h)
		return true
	return false

func after_move(h) -> bool:
	core = maxi(0,core-1)
	if not h.velocity.is_zero_approx(): heading = h.velocity.normalized()
	for o in course.objects:
		if o[1] not in ["precision","switch","coin","water"] or gone.has(o[0]): continue
		var id = o[0]
		if h.ball.distance_squared_to(point(o,2))>o[4]*o[4]:
			if inside.erase(id): event("miss",id,h.ball)
			continue
		if o[1]=="water":
			h.ball = origin
			h.velocity = Vector2.ZERO
			event("water",id,h.ball)
			break
		if o[1]=="switch":
			unlock(o,h.ball)
			continue
		if o[1]=="coin":
			gone[id] = true
			coin(id,h.ball)
			continue
		if not inside.has(id):
			inside[id] = true
			event("enter",id,h.ball)
		if not h.velocity.is_zero_approx() or ticks>=cfg.ticks: continue
		gone[id] = true
		event("precision",id,h.ball)
		if o.size()>5: unlock(o,h.ball)
		if effects.has("pay"): coin(id+"/fine",h.ball,2)
		if cfg.balls[s.gear].on=="precision" and "boost" in skills and uses.get("boost",0)<cfg.skills.boost.limit:
			gain(id,h.ball,cfg.balls[s.gear].gain)
			window = int(cfg.window)
			return true
		coin(id,h.ball)
	return false

func finish(h):
	var win = h.state==h.State.HOLED
	event("cup" if win else "rest","ball",h.ball)
	if win and not sandbox:
		coin("cup",h.ball,int(cfg.cup_coins))
	event("end","ball",h.ball)
	energy = 0
	core = 0
	if win and (sandbox or s.course==cfg.courses.size()-1):
		s.phase = "VICTORY"
	elif s.strokes==0:
		s.phase = "DEFEAT"
	elif win:
		s.phase = "CR_REWARD"
		s.offers = []
		for id in cfg.skills:
			if id not in skills: s.offers.append(id)
		for id in (["generator","regen","scrap"] if s.course==1 else ["amp","fine","wave"]):
			if id not in s.items: s.offers.append(id)
	else:
		s.phase = "AIM"

func rebound(h):
	if armed:
		armed = false
		h.velocity = h.velocity.normalized()*minf(cfg.speed_cap,h.velocity.length()+cfg.amplify)
		event("amplify","amp",h.ball)

func unlock(o,pos):
	gone[o[0]] = true
	gone[o[5]] = true
	event("switch",o[0],pos)

func center(o):
	return point(o,2).lerp(point(o,4),0.5) if o[1]=="crate" else point(o,2)

# Enqueue once, then process in authored order. At most one entry per object.
func demolish(h,first):
	if first[0] in gone: return
	var queue = [first]
	gone[first[0]] = true
	var cursor = 0
	while cursor<queue.size():
		var o = queue[cursor]
		cursor += 1
		var id = o[0]
		var pos = center(o)
		event("destroy",id,pos)
		if o[1]=="crate": coin(id,pos,2 if effects.has("salvage") else 1)
		if cfg.balls[s.gear].on=="destroy": gain(id,pos,cfg.balls[s.gear].gain)
		var wave = effects.has("wave") and not spent.has("@wave")
		if wave: spent["@wave"] = true
		if o[1]!="barrel" and not wave: continue
		event("blast",id,pos)
		var offset = h.ball-pos
		if offset.length()<=cfg.blast:
			h.velocity = (h.velocity+offset.normalized()*cfg.kick).limit_length(cfg.speed_cap)
		for other in course.objects:
			if other[1] not in ["crate","barrel"] or other[0] in gone: continue
			if pos.distance_to(center(other))<=cfg.blast:
				gone[other[0]] = true
				queue.append(other)

func trait_id():
	return s.gear
