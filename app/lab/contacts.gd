extends RefCounted
const Sweep = preload("res://app/sweep.gd")
const Motion = preload("res://app/lab/motion.gd")

class Contact:
	var position:Vector3
	var normal:Vector3
	var material_id:String
	var object_id:String
	var time:float
	var velocity := Vector3.ZERO

	func _init(point,n,material,id,seconds):
		position = point
		normal = n
		material_id = material
		object_id = id
		time = seconds

# Earliest time in the remaining segment. Stable iteration resolves ties.
var fraction := INF
var hit:Contact
var center:Vector3

func offer(s,t:float,bottom:Vector3,n:Vector3,id:String,left:float,material:="rail"):
	if t<0 or t>1 or t>=fraction or s.v.dot(n)>=0: return
	fraction = t
	center = bottom+Vector3.UP*s.R
	hit = Contact.new(center-n*s.R,n,material,id,s.tick*s.DT-left*(1-t))

func find_hit(s,d:Vector3,left:float):
	fraction = INF
	var p:Vector3 = s.p
	var end := p+d
	for axis in [0,2]:
		if d[axis]==0: continue
		var edge:float = signf(d[axis])*((11 if axis==0 else 4)-s.R)
		if absf(end[axis])<absf(edge) or end[axis]*edge<0: continue
		var t := maxf(0,(edge-p[axis])/d[axis])
		var point := p+d*t
		if point.y>=0.48: continue
		point[axis] = edge
		var n := Vector3.ZERO
		n[axis] = -signf(edge)
		offer(s,t,point,n,"wall%d/%d"%[axis,signf(edge)],left)
	if minf(p.z,end.z)>s.TRACK.bridge[0].end.y+s.R: return
	var a := Vector2(p.x,p.z)
	var step := Vector2(d.x,d.z)
	var bounds := Rect2(a,Vector2.ZERO).expand(a+step).grow(s.R+0.00001)
	for id in ["ramp","slope"]:
		var r:Rect2 = s.TRACK[id][0]
		if not bounds.intersects(r) or r.has_point(a) or s.surface==id: continue
		var high := r.end.x if id=="ramp" else r.position.x
		for pair in [[r.position,Vector2(r.end.x,r.position.y)],[Vector2(r.position.x,r.end.y),r.end],[Vector2(high,r.position.y),Vector2(high,r.end.y)]]:
			var impact := Sweep.rail(a,step,pair[0],pair[1],s.R)
			if impact.x>1: continue
			var point := p+d*impact.x
			var n := Vector3(impact.y,0,impact.z)
			if point.y+s.R>=s.height(id,clampf(point.x-n.x*s.R,r.position.x,r.end.x)): continue
			offer(s,impact.x,point,n,id,left)
	var deck:Rect2 = s.TRACK.bridge[0]
	if not bounds.intersects(deck): return
	var ceiling:float = s.TRACK.bridge[1]-s.DECK_THICKNESS-2*s.R
	if d.y>0 and p.y<=ceiling+0.00001 and end.y>=ceiling:
		var t := maxf(0,(ceiling-p.y)/d.y)
		if deck.grow(s.R).has_point(a+step*t):
			offer(s,t,p+d*t,Vector3.DOWN,"underside",left,"wood")
	# Side entry into the finite deck slab. A flight above the lip remains free.
	if not deck.has_point(a) and maxf(p.y,end.y)>ceiling and minf(p.y,end.y)<s.TRACK.bridge[1]:
		for axis in [0,1]:
			# The right slope meets the deck flush. Its supported ball overlaps the slab before crossing.
			if axis==0 and s.surface=="slope" and step.x<0: continue
			if step[axis]==0: continue
			var edge:float = deck.position[axis]-s.R if step[axis]>0 else deck.end[axis]+s.R
			var t:float = (edge-a[axis])/step[axis]
			if t<0 or t>1: continue
			var cross_at := a+step*t
			if cross_at[1-axis]<deck.position[1-axis] or cross_at[1-axis]>deck.end[1-axis]: continue
			var point := p+d*t
			if point.y<=ceiling or point.y>=s.TRACK.bridge[1]: continue
			var n := Vector3.ZERO
			n[axis*2] = -signf(step[axis])
			offer(s,t,point,n,"deck_edge",left,"wood")
	if minf(p.y,end.y)>=ceiling+2*s.R: return
	var radius:float = s.PIER_RADIUS+s.R
	for i in s.PIERS.size():
		var delta:Vector2 = a-s.PIERS[i]
		var t := Sweep.circle(delta,step,radius)
		if t>1: continue
		var point := p+d*t
		if point.y>=ceiling+2*s.R: continue
		var normal := (delta+step*t).normalized()
		if normal.is_zero_approx(): normal = -step.normalized()
		var corrected:Vector2 = s.PIERS[i]+normal*radius
		point.x = corrected.x
		point.z = corrected.y
		offer(s,t,point,Vector3(normal.x,0,normal.y),"pier%d"%i,left)

func advance(s):
	var left:float = s.DT
	for iteration in 8:
		var d:Vector3 = s.v*left
		find_hit(s,d,left)
		if fraction>1:
			s.p += d
			return
		s.p = center-Vector3.UP*s.R+hit.normal*0.000001
		s.contacts.append(hit)
		Motion.reflect(s,hit)
		left *= 1-fraction
		if left<=0: return
