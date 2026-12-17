extends RefCounted

const Motion = preload("res://app/lab/motion.gd")
const Contacts = preload("res://app/lab/contacts.gd")
var solver := Contacts.new()
var contacts := []
const Basin = preload("res://app/lab/basin.gd")
const Catalog = preload("res://app/content_catalog.gd")
const Stats = preload("res://app/chain_stats.gd")
const DT := 1.0/120
const G := 14.0
const R := 0.18
const TEE := Vector3(-7,0,0)
const CUP := Vector3(9,0,0)
# x,z footprint, elevation at left edge, grade. One-way track surfaces.
const TRACK := {
	"ramp":[Rect2(-4,-4,3,3.36),0.0,0.5],
	"bridge":[Rect2(0,-4,4,3.36),1.5,0.0],
	"slope":[Rect2(4,-4,4,3.36),1.5,-0.375]
}
const PIERS := [Vector2(0.44,-1.35),Vector2(3.56,-1.35),Vector2(0.44,-3.81),Vector2(3.56,-3.81)]
const PIER_RADIUS := 0.14
const DECK_THICKNESS := 0.16
const WATER := Rect2(0,1.5,3,2.5)
const PICKUPS := {"orb":Vector3(-3,0,0),"coin":Vector3(2,0,0),"orb_high":Vector3(2,1.5,-2.5)}
const ACTIONS := ["brake","boost","jump"]
var cfg = Catalog.get_data()
var p := TEE
var v := Vector3.ZERO
var lie := TEE
var surface := "flat"
var moving := false
var won := false
const Sweep = preload("res://app/sweep.gd")
const CUP_RADIUS := 0.32
const SINK_TICKS := 24
var cup_locked := false
var rim_angle := 0.0
var rim_drop := false
var sink_tick := 0
var entry := Vector3.ZERO
var bounced := false
var bank := false
var energy := 2
var coins := 0
var taken := {}
var tick := 0
var strokes := 0
var events := []
var logbook := {"rules":"lab3d-3","course":"pier-2","engine":Engine.get_version_info().string,
	"seed":0,"commands":[],"checks":[]}

const PATCHES := {
	"sand":Rect2(-2,-1.95,4,2.55),
	"stone":Rect2(-5,0.6,9.6,0.84)
}
var trial := false

func _init(material_trial:=false):
	trial = material_trial
	if trial: logbook.course = "materials-1"

func floor_id(layer:String) -> String:
	if layer=="bridge": return "wood"
	if trial and layer=="flat":
		for id in PATCHES:
			if PATCHES[id].has_point(Vector2(p.x,p.z)): return id
	return "grass"

func record(id):
	events.append([tick,id])

func checkpoint():
	logbook.checks.append([tick,p,v,surface,energy,coins,taken.keys(),won,events.size()])

func allowed(id):
	return moving and not sink_tick and not rim_angle and id in ACTIONS and energy>=cfg.skills[id].cost and (id!="jump" or surface!="air") and Vector2(v.x,v.z).length()>0.01

func command(id,shot:=Vector3.ZERO):
	if won: return false
	if id=="hit":
		if moving or not shot.is_finite() or shot.y!=0 or shot.length()>1.001 or shot.is_zero_approx(): return false
		lie = p
		bounced = false
		v = shot*11
		energy = 2
		strokes += 1
		moving = true
	elif id=="ball" and not moving:
		bank = not bank
	elif allowed(id):
		energy -= int(cfg.skills[id].cost)
		var amount = Stats.amount(id,1,cfg)
		var horizontal := Vector3(v.x,0,v.z)
		match id:
			"brake": v -= horizontal*(amount/100.0)
			"boost": v += horizontal.normalized()*minf(amount/10.0,cfg.speed_cap/10.0-horizontal.length())
			"jump":
				v.y = G*amount/2
				surface = "air"
	else: return false
	logbook.commands.append([tick,id,shot])
	record(id)
	return true

func grade(id):
	return TRACK[id][2] if id in TRACK else 0.0

func height(id,x):
	if not id in TRACK: return 0.0
	var part = TRACK[id]
	return part[1]+(x-part[0].position.x)*part[2]

func support(old:Vector3, floor_sample:Vector3):
	var point := Vector2(p.x,p.z)
	for id in TRACK:
		if not TRACK[id][0].has_point(point): continue
		if surface==id: return id
		if surface in ["bridge","slope"] and id in ["bridge","slope"]: return id
		var gap:float = old.y-height(id,old.x)
		if gap>=-0.001 and p.y<=height(id,p.x)+0.001:
			return id
	if not WATER.has_point(point):
		if Basin.contains(point):
			if surface in ["flat","basin"] or p.y<=floor_sample.y+0.001: return "basin"
		elif surface=="basin" or p.y<=0:
			return "flat"
	return "air"

func stop(id):
	moving = false
	v = Vector3.ZERO
	record(id)
	checkpoint()

func step():
	if not moving: return
	tick += 1
	contacts.clear()
	if sink_tick or rim_angle:
		advance_cup()
		return
	var old := p
	var slope:float = grade(surface)
	var basin := Basin.sample(Vector2(p.x,p.z)) if surface=="basin" else Vector3.ZERO
	var gradient := Vector3(slope+basin.x,0,basin.z)
	Motion.integrate(self,gradient)
	solver.advance(self)
	var point := Vector2(p.x,p.z)
	var floor := Basin.sample(point)
	if absf(p.x)>11 or absf(p.z)>4 or p.y<floor.y-0.45 or WATER.has_point(point) and p.y<=0:
		p = lie
		surface = support(p,Basin.sample(Vector2(p.x,p.z)))
		stop("reset")
		return
	land(old,floor)
	for id in PICKUPS:
		if taken.has(id) or p.distance_to(PICKUPS[id])>0.46: continue
		if id=="coin": coins += 1
		elif energy<6: energy += 1
		else: continue
		taken[id] = true
		record(id)
	if capture(old): return
	if surface!="air" and v.length()<0.05 and can_rest(local_grade(surface,floor)):
		stop("rest")
	elif tick%120==0: checkpoint()

func can_rest(gradient:Vector3):
	return G*gradient.length()/(1+gradient.length_squared()) <= Motion.FLOORS[floor_id(surface)].drag

func local_grade(id,floor:Vector3) -> Vector3:
	return Vector3(floor.x,0,floor.z) if id=="basin" else Vector3(grade(id),0,0)

func land(old:Vector3,floor:Vector3):
	var next = support(old,floor)
	if next!=surface:
		if surface=="air":
			record("land")
			var normal := (Vector3.UP-local_grade(next,floor)).normalized()
			var point := Vector3(p.x,floor.y if next=="basin" else height(next,p.x),p.z)
			var id := floor_id(next)
			var profile = Motion.FLOORS[id]
			contacts.append(Contacts.Contact.new(point,normal,id,next,tick*DT))
			p = point
			var impact := maxf(0,-v.dot(normal))
			v = v.slide(normal)*profile.retain
			if impact>=3 and not bounced:
				bounced = true
				v += normal*minf(profile.cap,impact*profile.rebound)
				record("bounce")
				return
		record(next)
		surface = next
	if surface=="basin":
		p.y = floor.y
		v.y = Vector3(floor.x,0,floor.z).dot(v)
	elif surface!="air":
		p.y = height(surface,p.x)
		v.y = grade(surface)*v.x

func capture(old:Vector3):
	if cup_locked:
		if p.distance_to(CUP)>CUP_RADIUS+0.001: cup_locked = false
		return false
	if surface!="flat": return false
	var d := Vector2(p.x-old.x,p.z-old.z)
	var relative := Vector2(old.x-CUP.x,old.z-CUP.z)
	var t := Sweep.circle(relative,d,CUP_RADIUS)
	if t>1: return false
	cup_locked = true
	var offset := relative.cross(d.normalized())/CUP_RADIUS
	var speed := sqrt(v.length_squared()+2*Motion.FLOORS[floor_id(surface)].drag*d.length()*(1-t))
	rim_drop = speed<=4*(1-0.77*offset*offset)
	if not rim_drop and (absf(offset)<0.65 or speed>6.4): return false
	p = old.lerp(p,t)
	p.y = 0
	if absf(offset)>=0.65 and speed>0.05:
		rim_angle = -signf(offset)*minf(speed,acos(clampf(absf(offset),0,1))+0.28*absf(offset))
		v *= 0.9
		record("lip")
	else:
		begin_sink()
	return true

func begin_sink():
	entry = p
	sink_tick = 1
	v = Vector3.ZERO

func advance_cup():
	if rim_angle:
		var turn := signf(rim_angle)*minf(absf(rim_angle),v.length()*DT/CUP_RADIUS)
		var radial := (p-CUP).rotated(Vector3.UP,turn)
		p = CUP+radial
		v = Vector3.UP.cross(radial).normalized()*signf(turn)*v.length()
		rim_angle -= turn
		if not rim_angle and rim_drop: begin_sink()
		return
	var t := float(sink_tick)/SINK_TICKS
	p = entry.lerp(CUP,t)-Vector3.UP*0.4*t*t
	sink_tick += 1
	if sink_tick>SINK_TICKS:
		won = true
		stop("cup")

func prediction(shot:Vector3):
	var ghost = get_script().new(trial)
	ghost.p = p
	ghost.surface = surface
	ghost.bank = bank
	ghost.cup_locked = cup_locked
	ghost.taken = taken.duplicate()
	ghost.command("hit",shot)
	return ghost
