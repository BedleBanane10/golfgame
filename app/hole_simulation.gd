extends "res://app/hole.gd"
const Sweep = preload("res://app/sweep.gd")
const Boss = preload("res://app/boss_encounter.gd")
const Courses = preload("res://content/courses.json")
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
	banks = 0
	events.clear()
	if boss:
		locked_shot = boss.armored
		boss.attack(ball)
	return true

func step(dt: float) -> void:
	if state!=State.ROLL or dt<=0: return
	if course=="green" and drag==DRAG and capture==CAPTURE_SPEED:
		var before := velocity
		super.step(dt)
		if before.x*velocity.x<0 or before.y*velocity.y<0: banks+=1
		if state==State.HOLED: exit_id = "stop"
		return
	var speed := velocity.length()
	var next := maxf(0,speed-drag*dt)
	var delta := velocity.normalized()*((speed+next)*0.5*minf(dt,speed/drag))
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
		for surface in surfaces:
			var hit := Sweep.rail(ball,delta,surface[0],surface[1],surface[2])
			if hit.x<t:
				t = hit.x
				normal = Vector2(hit.y,hit.z)
				kind = "rail"
		ball += delta*minf(t,1)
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
				velocity -= (1+equipment.wall_retention)*velocity.dot(normal)*normal
				ball += normal*0.0001
		remaining *= 1-t
		delta = velocity*remaining
	if not locked_shot:
		var inside := false
		for id in cups:
			var to_cup: Vector2 = cups[id]-ball
			if to_cup.length_squared()>CUP_RADIUS*CUP_RADIUS: continue
			inside = true
			if rim_rejected: continue
			var offset := velocity.normalized().cross(to_cup)/CUP_RADIUS
			if velocity.length()<=capture*(1-0.45*offset*offset):
				exit_id = id
				ball = cups[id]
				velocity = Vector2.ZERO
				state = State.HOLED
				return
			if absf(offset)>=0.65 and velocity.length()<=(capture if legacy else CAPTURE_SPEED)*1.6:
				velocity = velocity.rotated(signf(offset)*deg_to_rad(16)*absf(offset))*0.9
				rim_rejected = true
				lip_out = true
		if not inside: rim_rejected = false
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
		var hit := Sweep.rail(ball,dir*distance,surface[0],surface[1],surface[2])
		if hit.x<best:
			best = hit.x
			normal = Vector2(hit.y,hit.z)
	var point := ball+dir*distance*best
	var reflected := dir-normal*(1+equipment.wall_retention)*dir.dot(normal)
	return [point,point+reflected.normalized()*minf(25,distance*(1-best)*reflected.length_squared())]
