extends RefCounted

const Hole = preload("res://app/hole.gd")
const Sim = preload("res://app/hole_simulation.gd")
const Sweep = preload("res://app/sweep.gd")

# Work in world space. The free-roll distance is exact until the first contact.
static func opacity(distance: float, extension := 1.0) -> float:
	return 1.0 - smoothstep(12.0, 24.0, distance / maxf(1.0, extension))

static func segment(start:Vector2, delta:Vector2, surfaces, cups, drag:float, limit:float, sim=null, power:=0.0, reflected:=false):
	var t := 1.0
	var kind := "stop"
	var normal := Vector2.ZERO
	for surface in surfaces:
		if sim and sim.chain and sim.chain.gone.has(surface[3]): continue
		if sim and sim.chain and sim.chain.s.rules!=5 and sim.chain.trait_id()=="break" and surface.size()>4 and surface[4][1]=="crate": continue
		var h = Sweep.rail(start,delta,surface[0],surface[1],surface[2])
		if h.x<=t:
			t=h.x
			kind="bank"
			normal=Vector2(h.y,h.z)
	for cup in cups:
		var hit := Hole.cup_entry(start-cup,delta)
		if hit<=t:
			var speed := sqrt(2.0 * drag * delta.length() * (1.0-hit))
			if sim and sim.trial:
				speed = sim.trial.distance(sim,delta.normalized(),power,reflected,delta.length()*hit).y
			var offset := (start-Vector2(cup)).cross(delta.normalized()) / Hole.CUP_RADIUS
			var contact := Hole.contact_at(speed,offset,limit)
			if contact==Hole.Contact.DROP:
				t=hit
				kind="cup"
			elif contact==Hole.Contact.LIP:
				t=hit
				kind="rim"
	return {"point":start+delta*t,"kind":kind,"normal":normal,"fraction":t}

static func predict(hole,dir:Vector2,power:float):
	var sim = hole if hole is Sim else null
	if sim and (sim.ground or (sim.chain and sim.chain.contacts)): return dock_preview(sim,dir,power)
	var distance = Hole.free_roll_distance(power)
	var extension = 1.0
	if sim and sim.chain and sim.chain.s.rules!=5:
		distance *= pow(sim.chain.value("power")/Hole.SPEED,2)
		extension = sim.chain.value("guide")/100.0
	var surfaces = []
	var cups = [Hole.CUP]
	if sim:
		distance *= Hole.DRAG/sim.drag
		if sim.trial: distance = sim.trial.distance(sim,dir,power).x
		surfaces=sim.surfaces
		cups=sim.cups.values()
		if sim.boss and sim.boss.armored:
			cups=[]
			surfaces=surfaces+[[sim.boss.plate[0],sim.boss.plate[1],Hole.RADIUS+1]]
	else:
		var size = Hole.SIZE
		var corners = [Vector2.ZERO,Vector2(size.x,0),size,Vector2(0,size.y)]
		for i in 4: surfaces.append([corners[i],corners[(i+1)%4],Hole.RADIUS])
		if hole.layout>0:
			var a = Hole.RAILS[hole.layout]
			surfaces.append([Hole.QUAY-a,Hole.QUAY+a,Hole.RADIUS+1])
	var drag = sim.drag if sim else Hole.DRAG
	var limit = sim.capture if sim else Hole.CAPTURE_SPEED
	var result = segment(hole.ball,dir*distance,surfaces,cups,drag,limit,sim,power)
	result.alpha=opacity(distance) if hole.state==Hole.State.AIM and power>0 else 0.0
	result.reflection=null
	if hole.practice_slope or (sim and sim.boss and sim.boss.armored):
		result.kind="dynamic" if not hole.practice_slope else "slope"
		result.point=hole.ball+dir*minf(16,hole.ball.distance_to(result.point))
	# Compress long rolls continuously after the short-putt range.
	result.effect=clampf(distance/Hole.free_roll_distance(1.0),0,1)
	var reach = distance if distance<=12 else 12+16*(distance-12)/(distance+48)
	result.guide=minf(reach*extension,hole.ball.distance_to(result.point))
	result.banks=[]
	var count = hole.equipment.preview_banks
	if sim and sim.compass:
		count+=int(preload("res://content/economy.json").data.stock.compass[3])
	var hit=result
	var budget=25.0
	var incoming = power
	for i in clampi(count,0,2):
		if hit.kind!="bank" or budget<=0: break
		var n = hit.normal
		var out = dir-(1+hole.equipment.wall_retention)*dir.dot(n)*n
		if sim and sim.trial:
			var speed = sim.trial.distance(sim,dir,incoming,i>0,distance*hit.fraction).y
			var reflected = speed*out.length()
			if i == 1 and sim.trial.effects.has("second_bank"):
				reflected += sim.trial.effects.second_bank.amount
			incoming = reflected / Hole.SPEED
			distance = sim.trial.distance(sim,out.normalized(),incoming,true).x
		else:
			distance *= (1-hit.fraction)*out.length_squared()
		if distance<0.001: break
		dir=out.normalized()
		var origin=hit.point
		hit=segment(origin+n*0.0001,dir*distance,surfaces,cups,drag,limit,sim,incoming,true)
		var leg=(hit.point-origin).limit_length(budget)
		result.banks.append(origin+leg)
		if i==0: result.reflection=origin+leg
		if origin.distance_to(hit.point)>=budget: break
		budget-=leg.length()
	return result

# Run the short guide on an independent copy. Contact and pickup handlers may
# change the copy without spending a live stroke or collecting an item twice.
static func dock_preview(hole, dir: Vector2, power: float) -> Dictionary:
	var sample = Sim.new()
	var chain = hole.chain.get_script().new()
	var state = hole.chain.s.get_script().new()
	var live = hole.chain
	state.rules = live.s.rules
	state.gear = live.s.gear
	state.items = live.s.items.duplicate()
	state.paid = live.s.paid.duplicate()
	state.course = live.s.course
	state.coins = live.s.coins
	state.shots = live.s.shots
	state.strokes = hole.strokes_left
	chain.s = state
	chain.contacts = live.contacts
	chain.cfg = live.cfg
	chain.skills = live.skills.duplicate()
	chain.levels = live.levels.duplicate()
	chain.off = live.off.duplicate()
	chain.configure(sample, live.route.course_index(live.cfg))
	chain.gone = live.gone.duplicate()
	chain.used_rescues = live.used_rescues
	chain.remainder = live.remainder
	sample.ground = hole.ground
	sample.ball = hole.ball
	sample.rejected_cup = hole.rejected_cup
	var path := PackedVector2Array([sample.ball])
	var kind := "dynamic"
	var budget: float = 24.0 * live.value("guide") / 100.0
	var contact := Vector2.INF
	var banks := []
	if not hole.ground:
		var distance = Hole.free_roll_distance(power)*pow(live.value("power")/Hole.SPEED,2)*Hole.DRAG/hole.drag
		var reach = distance if distance<=12 else 12+16*(distance-12)/(distance+48)
		budget = minf(distance,reach*live.value("guide")/100.0)
	if sample.shoot(dir,power):
		chain.begin(sample)
		var previous: Vector2 = sample.ball
		var travelled := 0.0
		for i in 120:
			sample.step(1.0/120.0)
			if live.contacts:
				var end: Vector2 = sample.first_center if sample.first_contact.is_finite() else sample.ball
				var length := previous.distance_to(end)
				if length>budget-travelled:
					path.append(previous+previous.direction_to(end)*(budget-travelled))
					break
				if sample.first_contact.is_finite():
					contact = sample.first_contact
					path.append(end)
					kind = "contact"
					if not hole.ground and hole.equipment.preview_banks>0:
						banks.append(first_bank(sample,end))
					break
			var leg: float = previous.distance_to(sample.ball)
			travelled += leg
			if (i % 3 == 0 and travelled < budget) or sample.state != Hole.State.ROLL:
				path.append(sample.ball)
			if sample.state != Hole.State.ROLL:
				kind = "cup" if sample.state == Hole.State.HOLED else "stop"
				break
			if travelled >= budget:
				path.append(previous.lerp(sample.ball,1.0 - (travelled-budget)/leg))
				break
			previous = sample.ball
	return {"contact":contact,"point":path[-1],"path":path,"kind":kind,"alpha":1.0,"effect":power*power,
		"guide":0.0,"reflection":null if banks.is_empty() else banks[0],"banks":banks}

# Only the existing 2D rebound upgrade reveals the outgoing leg.
static func first_bank(sample,origin: Vector2) -> Vector2:
	for i in 120:
		if sample.banks>1: return origin+(sample.last_hit-origin).limit_length(25)
		if sample.state!=Hole.State.ROLL or origin.distance_to(sample.ball)>=25: break
		sample.step(1.0/120.0)
	return origin+(sample.ball-origin).limit_length(25)
