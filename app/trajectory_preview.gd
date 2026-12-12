extends RefCounted

const Hole = preload("res://app/hole.gd")
const Sim = preload("res://app/hole_simulation.gd")
const Sweep = preload("res://app/sweep.gd")

# Work in world space. The free-roll distance is exact until the first contact.
static func opacity(distance: float, extension := 1.0) -> float:
	return 1.0 - smoothstep(12.0, 24.0, distance / maxf(1.0, extension))

static func segment(start:Vector2, delta:Vector2, surfaces, cups, drag:float, limit:float):
	var t := 1.0
	var kind := "stop"
	var normal := Vector2.ZERO
	for surface in surfaces:
		var h = Sweep.rail(start,delta,surface[0],surface[1],surface[2])
		if h.x<=t:
			t=h.x
			kind="bank"
			normal=Vector2(h.y,h.z)
	for cup in cups:
		var hit := Hole.cup_entry(start-cup,delta)
		if hit<=t:
			var speed := sqrt(2.0 * drag * delta.length() * (1.0-hit))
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
	var surfaces = []
	var cups = [Hole.CUP]
	if sim:
		distance *= Hole.DRAG/sim.drag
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
	var result = segment(hole.ball,dir*distance,surfaces,cups,drag,limit)
	result.alpha=opacity(distance) if hole.state==Hole.State.AIM and power>0 else 0.0
	result.reflection=null
	if hole.practice_slope or (sim and sim.boss and sim.boss.armored):
		result.kind="dynamic" if not hole.practice_slope else "slope"
		result.point=hole.ball+dir*minf(16,hole.ball.distance_to(result.point))
	elif result.kind=="bank" and sim and sim.compass:
		var n = result.normal
		var out = dir-(1+hole.equipment.wall_retention)*dir.dot(n)*n
		var remaining = distance*(1-result.fraction)*out.length_squared()
		var end=segment(result.point+n*0.0001,out.normalized()*remaining,surfaces,cups,drag,limit).point
		result.reflection=result.point+(end-result.point).limit_length(25)
	return result
