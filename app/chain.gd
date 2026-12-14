extends RefCounted
const Data = preload("res://content/chain.json")
const Rewards = preload("res://app/rewards.gd")
var cfg = Data.data
var s
var course
var skills := []
var energy := 0
var ticks := 0
var spent := {}
var gone := {}
var inside := {}
var core := 0
var log_events := []
var sandbox := false
var flash := {}
const Stats = preload("res://app/chain_stats.gd")
var stats := {}
var levels := {}
var off := []
var origin := Vector2.ZERO
var jump := 0
var protected_water := {}
var used_rescues := 0
var remainder := 0
var seed_id := 0
var pickups := []
var zones := []

func loadout():
	return {"ball":s.gear,"items":s.items.duplicate(),"skills":skills.duplicate(),"levels":levels.duplicate(),"off":off.duplicate()}

func equip():
	stats = Stats.calculate(loadout())

func value(id):
	return stats[id].value

func strength(id):
	return Stats.amount(id,levels.get(id,1))

func preview(op,id):
	var state = loadout()
	var owned = id in state.items or id in state.skills
	var cost = 0
	var level = levels.get(id,1)
	match op:
		"take","buy":
			if id not in s.offers or id=="skip" or owned: return {}
			if op=="take" and s.phase!="CR_REWARD": return {}
			if op=="buy":
				if s.phase!="CR_SHOP": return {}
				cost = Stats.price(cfg.shop_price,value("discount"))
			if id in cfg.skills: state.skills.append(id)
			elif id in cfg.items: state.items.append(id)
			elif id in cfg.balls: state.ball = id
			else: return {}
		"upgrade","sell","on","off":
			if not owned or s.phase not in ["AIM","CR_SHOP","CR_REWARD"]: return {}
			if op=="upgrade":
				if level>=3 or id in off or s.phase!="CR_SHOP": return {}
				state.levels[id] = level+1
				cost = Stats.price(cfg.upgrade_price,value("discount"))
			elif op=="sell":
				if s.phase!="CR_SHOP": return {}
				state.items.erase(id)
				state.skills.erase(id)
				state.levels.erase(id)
				state.off.erase(id)
				cost = -int(cfg.sell_price)
			elif op=="off" and id not in off: state.off.append(id)
			elif op=="on" and id in off: state.off.erase(id)
			else: return {}
		_: return {}
	return {"state":state,"cost":cost,"stats":Stats.calculate(state)}

func apply(q):
	s.coins -= int(q.cost)
	s.gear = q.state.ball
	s.items = q.state.items
	skills = q.state.skills
	levels = q.state.levels
	off = q.state.off
	stats = q.stats

func offers(shop):
	var rng = RandomNumberGenerator.new()
	rng.seed = seed_id + s.course*2 + int(shop)
	var result = []
	if shop:
		for id in cfg.balls:
			if id!=s.gear: result.append(id)
	for id in cfg.skills:
		if id not in skills: result.append(id)
	var rare = []
	var common = []
	for id in cfg.items:
		if id in s.items: continue
		if shop and s.course==cfg.courses.size()-2 and not cfg.items[id].get("last_shop",true): continue
		if id=="fine" and shop and s.course==cfg.courses.size()-2: continue
		if cfg.items[id].rare: rare.append(id)
		else: common.append(id)
	var pool = rare if rng.randi_range(1,100)<=Stats.chance(value("luck")) and not rare.is_empty() else common
	if pool: result.push_front(pool.pop_at(rng.randi_range(0,pool.size()-1)))
	for i in mini(3,common.size()):
		result.append(common.pop_at(rng.randi_range(0,common.size()-1)))
	if shop: result.append("skip")
	return result


func configure(h,index):
	course = cfg.courses[index]
	log_events.clear()
	spent.clear()
	equip()
	gone.clear()
	used_rescues = 0
	protected_water.clear()
	inside.clear()
	flash.clear()
	h.configure("green")
	h.course = "chain"
	h.cups = {"finish":point(course.cup)}
	h.ball = point(course.tee)
	h.strokes_left = s.strokes
	h.choose(h.REBOUND if s.gear=="bank" else h.GLOVE)
	h.equipment = h.equipment.duplicate()
	if s.gear=="bank": h.equipment.wall_retention = 1.0
	h.drag = h.DRAG*(cfg.stop_drag if s.gear=="stop" else 1.0)
	h.brake_ready = false
	h.chain = self
	for i in h.surfaces.size(): h.surfaces[i].append("edge%d"%i)
	pickups.clear()
	zones.clear()
	for o in course.objects:
		if o[1] in ["orb","coin"]: pickups.append(o)
		if o[1] in ["water","precision","switch"]: zones.append(o)
		if o[1] in ["bank","crate","gate"]:
			h.surfaces.append([point(o,2),point(o,4),h.RADIUS+1,o[0],o])
		if o[1] in ["bumper","barrel"]:
			h.surfaces.append([point(o,2),point(o,2),h.RADIUS+o[4],o[0],o])

func point(a,i:=0) -> Vector2:
	return Vector2(a[i],a[i+1])

func begin(h):
	ticks = 0
	jump = 0
	core = 0
	energy = value("start")
	h.velocity *= value("power")/h.SPEED
	spent.clear()
	log_events.clear()
	flash.clear()
	origin = h.ball
	event("start","tee",h.ball)

func event(kind,id,pos,value:=0):
	log_events.append([s.shots,ticks,log_events.size(),kind,id,pos,value])
	flash[id] = ticks

func gain(id,pos,n):
	var actual = mini(value("capacity")-energy,int(n))
	if actual>0:
		energy += actual
		event("energy",id,pos,actual)

func coin(id,pos,n:=1):
	var bonus = remainder + int(n)*value("bonus")
	var payout = int(n)+floori(bonus/100.0)
	var strokes = s.strokes
	if Rewards.grant(s,"cr%d/"%s.course+id,payout,0):
		if sandbox: s.strokes = strokes
		remainder = bonus%100
		event("coin",id,pos,payout)

func can(h,id) -> bool:
	if s.phase!="ROLLING" or id not in skills or id in off or h.velocity.is_zero_approx(): return false
	if (id=="core" and core>0) or (id=="jump" and jump>0): return false
	return energy>=cfg.skills[id].cost

func activate(h,id) -> bool:
	if not can(h,id): return false
	energy -= int(cfg.skills[id].cost)
	event("cost",id,h.ball,-int(cfg.skills[id].cost))
	var amount = strength(id)
	match id:
		"brake": h.velocity *= (100-amount)/100.0
		"boost": h.velocity = h.velocity.normalized()*minf(cfg.speed_cap,h.velocity.length()+amount)
		"core": core = roundi(amount*120)
		"magnet": collect(h.ball,value("radius")+amount)
		"steer":
			var angle = h.velocity.angle_to(h.cups.finish-h.ball)
			h.velocity = h.velocity.rotated(clampf(angle,-deg_to_rad(amount),deg_to_rad(amount)))
		"jump": jump = roundi(amount*120)
	event("ability",id,h.ball)
	return true

func before_step(h) -> bool:
	ticks += 1
	if ticks>=cfg.ticks:
		h.velocity = Vector2.ZERO
	return false

func collect(pos,radius):
	for o in pickups:
		if o[0] in gone or (o.size()>5 and o[5] not in gone): continue
		if pos.distance_squared_to(point(o,2))>radius*radius: continue
		if o[1]=="orb":
			if energy>=value("capacity"): continue
			gain(o[0],pos,value("gain"))
		else: coin(o[0],pos)
		gone[o[0]] = true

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
		if core>0 or s.gear=="break":
			demolish(h,o)
			return true
	elif not spent.has(id):
		spent[id] = true
		event("bank",id,h.ball)
	if o[1]=="bumper":
		h.velocity = normal*minf(o[5],cfg.speed_cap)
		event("bumper",id,h.ball)
		h.ball += normal*0.0001
		return true
	return false

func after_move(h) -> bool:
	core = maxi(0,core-1)
	var airborne = jump>0
	jump = maxi(0,jump-1) if not h.velocity.is_zero_approx() else 0
	if airborne and jump==0:
		for surface in h.surfaces:
			if surface.size()<5 or surface[4][1]!="crate" or surface[3] in gone: continue
			var nearest = Geometry2D.get_closest_point_to_segment(h.ball,surface[0],surface[1])
			if nearest.distance_to(h.ball)<surface[2]:
				h.ball = origin
				h.velocity = Vector2.ZERO
				event("landing",surface[3],h.ball)
				return false
	collect(h.ball,value("radius"))
	for o in zones:
		if gone.has(o[0]): continue
		var id = o[0]
		if h.ball.distance_squared_to(point(o,2))>o[4]*o[4]:
			protected_water.erase(id)
			if inside.erase(id): event("miss",id,h.ball)
			continue
		if o[1]=="water":
			if s.gear=="float" or id in protected_water: continue
			if airborne and jump>0 and not h.velocity.is_zero_approx(): continue
			if used_rescues<value("rescues"):
				used_rescues += 1
				protected_water[id] = true
				event("rescue",id,h.ball)
				continue
			h.ball = origin
			h.velocity = Vector2.ZERO
			event("water",id,h.ball)
			break
		if o[1]=="switch":
			unlock(o,h.ball)
			continue

		if not inside.has(id):
			inside[id] = true
			event("enter",id,h.ball)
		if not h.velocity.is_zero_approx() or ticks>=cfg.ticks: continue
		gone[id] = true
		event("precision",id,h.ball)
		if o.size()>5: unlock(o,h.ball)

		coin(id,h.ball)
	return false

func finish(h):
	var win = h.state==h.State.HOLED
	event("cup" if win else "rest","ball",h.ball)
	if win and not sandbox:
		coin("cup",h.ball,int(cfg.cup_coins))
	event("end","ball",h.ball)
	energy = 0
	jump = 0
	core = 0
	if win and (sandbox or s.course==cfg.courses.size()-1):
		s.phase = "VICTORY"
	elif s.strokes==0:
		s.phase = "DEFEAT"
	elif win:
		s.phase = "CR_REWARD"
		s.offers = offers(false)
	else:
		s.phase = "AIM"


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
		if o[1]=="crate":
			var extra = strength("scrap") if "scrap" in s.items and "scrap" not in off else 0
			coin(id,pos,1+extra)
		if o[1]!="barrel": continue
		event("blast",id,pos)
		var offset = h.ball-pos
		if offset.length()<=cfg.blast:
			h.velocity = (h.velocity+offset.normalized()*cfg.kick).limit_length(cfg.speed_cap)
		for other in course.objects:
			if other[1] not in ["crate","barrel"] or other[0] in gone: continue
			if pos.distance_to(center(other))<=cfg.blast:
				gone[other[0]] = true
				queue.append(other)
