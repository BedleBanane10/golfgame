extends RefCounted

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
var bank := false
var energy := 2
var coins := 0
var taken := {}
var tick := 0
var strokes := 0
var events := []
var logbook := {"rules":"lab3d-1","course":"pier-2","engine":Engine.get_version_info().string,
	"seed":0,"commands":[],"checks":[]}

func record(id):
	events.append([tick,id])

func checkpoint():
	logbook.checks.append([tick,p,v,surface,energy,coins,taken.keys(),won,events.size()])

func allowed(id):
	return moving and id in ACTIONS and energy>=cfg.skills[id].cost and (id!="jump" or surface!="air") and Vector2(v.x,v.z).length()>0.01

func command(id,shot:=Vector3.ZERO):
	if won: return false
	if id=="hit":
		if moving or not shot.is_finite() or shot.y!=0 or shot.length()>1.001 or shot.is_zero_approx(): return false
		lie = p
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

func support(old:Vector3):
	var point := Vector2(p.x,p.z)
	for id in TRACK:
		if not TRACK[id][0].has_point(point): continue
		if surface=="bridge" and id=="slope": return id
		var gap:float = old.y-height(id,old.x)
		if gap>=-0.001 and p.y<=height(id,p.x)+0.001:
			return id
	if not WATER.has_point(point):
		if Basin.contains(point):
			if p.y<=Basin.sample(point).y+0.001: return "basin"
		elif p.y<=0:
			return "flat"
	return "air"

func contact_banks(old:Vector3):
	var before := Vector2(old.x,old.z)
	var after := Vector2(p.x,p.z)
	for id in ["ramp","slope"]:
		var footprint:Rect2 = TRACK[id][0]
		if footprint.has_point(before) or not footprint.has_point(after): continue
		# The uphill entry is continuous at ground level. Only the exposed
		# rock faces reflect a ball that approaches below their top.
		if surface=="bridge" or maxf(old.y,p.y)+R>=height(id,p.x): continue
		var axis := 0
		if before.y<footprint.position.y or before.y>=footprint.end.y: axis = 2
		var limits := Vector2(footprint.position.x,footprint.end.x) if axis==0 else Vector2(footprint.position.y,footprint.end.y)
		var edge := limits.x if old[axis]<limits.x else limits.y
		p[axis] = edge-(p[axis]-edge)*0.78
		v[axis] *= -0.78
		record("rail")
		return


func stop(id):
	moving = false
	v = Vector3.ZERO
	record(id)
	checkpoint()

func step():
	if not moving: return
	tick += 1
	var old := p
	var slope:float = grade(surface)
	var basin := Basin.sample(Vector2(p.x,p.z)) if surface=="basin" else Vector3.ZERO
	var gradient := Vector3(slope+basin.x,0,basin.z)
	if surface=="air":
		v.y -= G*DT
	else:
		var h := Vector3(v.x,0,v.z)
		if surface=="basin":
			h -= gradient*(G/(1+gradient.length_squared())*DT)
		else:
			h.x -= G*slope/(1+slope*slope)*DT
		v = h.move_toward(Vector3.ZERO,2.8*DT)
		v.y = gradient.dot(v)
	p += v*DT
	# Reflect residual travel at the inset rail plane.
	for axis in [0,2]:
		var edge:float = (11 if axis==0 else 4)-R
		if absf(p[axis])>edge and p.y<0.48:
			var retention := 1.0 if bank else 0.78
			p[axis] = signf(p[axis])*(edge-(absf(p[axis])-edge)*retention)
			v[axis] *= -retention
			record("rail")
	contact_banks(old)
	var point := Vector2(p.x,p.z)
	var underside:float = TRACK.bridge[1]-DECK_THICKNESS
	if TRACK.bridge[0].has_point(point) and old.y+2*R<=underside and p.y+2*R>underside:
		p.y = underside-2*R
		v.y = minf(0,v.y)
	var below_deck := p.y<underside and p.y>=-0.1
	if below_deck:
		for pier in PIERS:
			var delta:Vector2 = point-pier
			var radius := PIER_RADIUS+R
			if delta.length_squared()>=radius*radius or delta.is_zero_approx(): continue
			var normal := Vector3(delta.x,0,delta.y).normalized()
			p += normal*(radius-delta.length())
			if v.dot(normal)<0:
				v -= normal*(1.78*v.dot(normal))
				record("rail")
	point = Vector2(p.x,p.z)
	var floor := Basin.sample(point)
	if absf(p.x)>11 or absf(p.z)>4 or p.y<floor.y-0.45 or WATER.has_point(point) and p.y<=0:
		p = lie
		surface = support(p)
		stop("reset")
		return
	var next = support(old)
	if next!=surface:
		if surface=="air": record("land")
		record(next)
		surface = next
	if surface=="basin":
		p.y = floor.y
		v.y = Vector3(floor.x,0,floor.z).dot(v)
	elif surface!="air":
		p.y = height(surface,p.x)
		v.y = grade(surface)*v.x
	for id in PICKUPS:
		if taken.has(id) or p.distance_to(PICKUPS[id])>0.46: continue
		if id=="coin": coins += 1
		elif energy<6: energy += 1
		else: continue
		taken[id] = true
		record(id)
	if surface=="flat" and v.length()<=4 and Geometry3D.get_closest_point_to_segment(CUP,old,p).distance_to(CUP)<0.32:
		p = CUP-Vector3.UP*0.3
		won = true
		stop("cup")
	elif surface!="air" and gradient.length_squared()==0 and grade(surface)==0 and (surface!="basin" or Vector2(floor.x,floor.z).is_zero_approx()) and v.length()<0.05:
		stop("rest")
	elif tick%120==0: checkpoint()
