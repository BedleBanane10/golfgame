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
