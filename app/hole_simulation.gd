extends "res://app/hole.gd"
const Sweep = preload("res://app/sweep.gd")
const Boss = preload("res://app/boss_encounter.gd")
const Courses = preload("res://content/courses.json")
var chain
var ground
var rails := []
var cups := {}
var course := ""
var exit_id := ""
var boss
var locked_shot := false
var compass := false
var banks := 0
var legacy := false
var drag := DRAG
var capture := CAPTURE_SPEED
var events := []
var surfaces := []
var first_contact := Vector2.INF
var first_center := Vector2.INF
var last_hit := Vector2.ZERO

func configure(id: String, variant:=0, extra:=0):
	course = id
	var data = Courses.data[id]
	ball = Vector2(data.tee[0],data.tee[1])
	cups.clear()
	for name in data.cups:
		var xy = data.cups[name]
		cups[name] = Vector2(xy[0],xy[1])
	rails.clear()
	if data.has("zone"):
		contracts.zone = Rect2(data.zone[0],data.zone[1],data.zone[2],data.zone[3])
	var segments = data.rails.duplicate()
	if data.has("variants"): segments.append_array(data.variants[variant])
	for r in segments:
		rails.append([Vector2(r[0],r[1]),Vector2(r[2],r[3])])
	if extra>0:
		rails.append([QUAY-RAILS[extra],QUAY+RAILS[extra]])
	boss = Boss.new(data,variant) if id=="lock" else null
	surfaces.clear()
	for pair in rails:
		surfaces.append([pair[0],pair[1],RADIUS+1])
	for ends in [[Vector2.ZERO,Vector2(SIZE.x,0)],[Vector2.ZERO,Vector2(0,SIZE.y)],[SIZE,Vector2(SIZE.x,0)],[SIZE,Vector2(0,SIZE.y)]]:
		surfaces.append([ends[0],ends[1],RADIUS])

func shoot(dir: Vector2, power: float) -> bool:
	if not super.shoot(dir,power): return false
	first_contact = Vector2.INF
	banks = 0
	events.clear()
	if boss:
		locked_shot = boss.armored
		boss.attack(ball)
	return true

func step(dt: float) -> void:
	if state!=State.ROLL or dt<=0: return
	if chain and chain.before_step(self): return
	if not trial and course=="green" and drag==DRAG and capture==CAPTURE_SPEED:
		var before := velocity
		super.step(dt)
		if before.x*velocity.x<0 or before.y*velocity.y<0: banks+=1
		if state==State.HOLED: exit_id = "stop"
		return
	var speed := velocity.length()
	var resistance: float = trial.step_drag(self,speed) if trial else drag
	var next := maxf(0,speed-resistance*dt)
	var delta := velocity.normalized()*((speed+next)*0.5*minf(dt,speed/resistance))
	if ground:
		var roll: Vector4 = ground.roll(self,dt)
		delta = Vector2(roll.x,roll.y)
		speed = roll.z
		resistance = roll.w
	else:
		velocity = velocity.normalized()*next
	var remaining := dt
	for iteration in 6:
		var t := 1.000001
		var kind := ""
		var normal := Vector2.ZERO
		if boss and boss.armored:
			var plate = boss.plate
			if boss.active:
				var back := Sweep.rail(boss.pos,boss.velocity*remaining,plate[0],plate[1],Boss.R+1)
				if back.x<t:
					t = back.x
					kind = "return"
				var contact := Sweep.circle(ball-boss.pos,delta-boss.velocity*remaining,RADIUS+Boss.R)
				if contact<t:
					t = contact
					kind = "ball"
			var hit := Sweep.rail(ball,delta,plate[0],plate[1],RADIUS+1)
			if hit.x<t:
				t = hit.x
				normal = Vector2(hit.y,hit.z)
				kind = "plate"
		# Resolve residual penetration before comparing times from one origin.
		if chain and chain.contacts:
			for surface in surfaces:
				if inactive(surface): continue
				var foot := Sweep.nearest(ball,surface[0],surface[1])
				var depth: float = surface[2]-ball.distance_to(foot)
				if depth>0:
					var outward := foot.direction_to(ball)
					if outward==Vector2.ZERO:
						outward = (surface[1]-surface[0]).orthogonal().normalized()
						if outward==Vector2.ZERO: outward = -delta.normalized() if delta else Vector2.RIGHT
						if outward.dot(delta)>0: outward = -outward
					ball += outward*(depth+0.0001)
		var target
		for surface in surfaces:
			if chain and inactive(surface): continue
			var hit: Vector3
			if chain and chain.contacts:
				hit = Sweep.capsule(ball,delta,surface[0],surface[1],surface[2])
			else:
				hit = Sweep.rail(ball,delta,surface[0],surface[1],surface[2])
			if hit.x<t:
				t = hit.x
				normal = Vector2(hit.y,hit.z)
				kind = "rail"
				target = surface
		var travel := delta * minf(t,1)
		if not locked_shot and not old_contact:
			for id in cups:
				if check_cup(cups[id],ball,travel,speed,resistance if iteration==0 else 0.0,capture):
					exit_id = id
					return
		ball += travel
		if boss: boss.advance(remaining*minf(t,1))
		if kind=="": break
		events.append(kind)
		match kind:
			"return": boss.unlock("return")
			"ball": boss.impulse(self)
			_:
				if kind=="plate" and banks>0:
					boss.unlock("bank")
				elif kind=="rail":
					banks+=1
					last_hit = ball
					if chain and chain.contacts and not first_contact.is_finite():
						first_center = ball
						first_contact = ball-normal*RADIUS
				if chain and chain.contact(self,target,normal):
					remaining *= 1-t
					speed = velocity.length()
					delta = velocity*remaining
					continue
				velocity -= (1+equipment.wall_retention)*velocity.dot(normal)*normal
				if chain and chain.s.rules==5: chain.rebound(self)
				if trial and kind=="rail": trial.bank(self)
				ball += normal*0.0001
		remaining *= 1-t
		speed = velocity.length()
		delta = velocity*remaining
	if chain and chain.after_move(self): return
	if trial: trial.after_move(self)
	if old_contact and not locked_shot:
		var limit := OLD_LIMIT * (capture / CAPTURE_SPEED)
		for id in cups:
			if replay_contact(cups[id],velocity.normalized(),limit,limit if legacy else OLD_LIMIT):
				exit_id = id
				return
	if velocity.is_zero_approx() and (not boss or not boss.active):
		settle_contract()
		state = State.AIM if strokes_left>0 else State.EMPTY

func _init():
	contracts.offers["master"] = preload("res://content/economy.json").data.master

func settle_contract() -> void:
	if contract_id!="master": super.settle_contract()

func projection(dir: Vector2, distance: float) -> Array:
	var best := 1.0
	var normal := Vector2.ZERO
	for surface in surfaces:
		if chain and chain.gone.has(surface[3]): continue
		var hit := Sweep.rail(ball,dir*distance,surface[0],surface[1],surface[2])
		if hit.x<best:
			best = hit.x
			normal = Vector2(hit.y,hit.z)
	var point := ball+dir*distance*best
	var reflected := dir-normal*(1+equipment.wall_retention)*dir.dot(normal)
	return [point,point+reflected.normalized()*minf(25,distance*(1-best)*reflected.length_squared())]

var trial

func inactive(surface) -> bool:
	return chain.gone.has(surface[3]) or (chain.s.rules!=5 and chain.jump>0 and surface.size()>4 and surface[4][1]=="crate")
