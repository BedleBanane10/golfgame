extends RefCounted

# Physics axes are map x, map y, elevation. Boxes store minimum and extent.
const R = 0.55
const G = 20.0
const DRAG = 23.0
const SKIN = 0.00001

static func bridge(b):
	var d = b.DECK
	var parts = [AABB(Vector3(d.position.x,d.position.y,b.TOP-0.25),Vector3(d.size.x,d.size.y,0.25))]
	for y in [d.position.y+0.12,d.end.y-0.12]:
		parts.append(AABB(Vector3(d.position.x,y-0.09,b.TOP-0.39),Vector3(d.size.x,0.18,0.16)))
		for x in [d.position.x+2,d.end.x-2]:
			parts.append(AABB(Vector3(x-0.17,y-0.17,0),Vector3(0.34,0.34,b.TOP)))
	return parts

static func normal(b,p):
	if b.DECK.grow(0.006).has_point(p) and b.ground(p)>=b.TOP-0.006: return Vector3(0,0,1)
	var dx = Vector2(0.005,0)
	var dy = Vector2(0,0.005)
	return Vector3(b.ground(p-dx)-b.ground(p+dx),b.ground(p-dy)-b.ground(p+dy),0.01).normalized()

static func closest(box,q,reef):
	var point = q.clamp(box.position,box.end)
	if reef:
		# The reef has round ends of radius one at the two wall anchors.
		var axis = Vector2(box.get_center().x,clampf(q.y,box.position.y+1,box.end.y-1))
		var edge = axis+(Vector2(q.x,q.y)-axis).limit_length(1)
		point.x = edge.x
		point.y = edge.y
	return point

# Advance to the separating plane of the closest point, including rounded edges.
static func sweep(box,p,d,limit,reef):
	var t = 0.0
	for i in 16:
		var q = p+t*d
		var delta = q-closest(box,q,reef)
		var n = delta.normalized()
		var approach = -n.dot(d)
		if approach<=0: return null
		var gap = delta.length()-R
		if gap<=SKIN: return [t,n]
		t += gap/approach
		if t>limit: return null
	return null

static func step(b,wall):
	var h = b.ground(b.ball)+b.z
	var p = Vector3(b.ball.x,b.ball.y,h+R)
	var v = Vector3(b.velocity.x,b.velocity.y,b.vz)
	var solids = [AABB(Vector3(wall.a.x-1,wall.a.y-1,0),Vector3(2,wall.b.y-wall.a.y+2,wall.height))]
	if b.DECK.grow(0.1+R+v.length()*b.DT).has_point(b.ball): solids.append_array(bridge(b))
	var steps = maxi(1,ceili(v.length()*b.DT/0.2))
	var dt = b.DT/steps
	for i in steps:
		var rolling = b.rolling
		var n = Vector3(0,0,1) if b.deck else normal(b,b.ball)
		if rolling and not b.deck and b.chain.ticks==1 and i==0:
			n = normal(b,b.ball+b.velocity.normalized()*0.01)
		var gravity = Vector3(0,0,-G)
		var d
		if rolling:
			v = v.slide(n).normalized()*v.length()
			v = (v+gravity.slide(n)*dt).move_toward(Vector3.ZERO,DRAG*dt)
			d = v*dt
		else:
			d = (v+gravity*dt*0.5)*dt
			v += gravity*dt
		var first = 1.0
		var contact = null
		for box in solids:
			if p.z>=box.end.z+R-SKIN and d.z>=0: continue
			if not box.grow(R+d.length()+SKIN).has_point(p): continue
			var hit: Variant = sweep(box,p,d,first,box==solids[0])
			if hit:
				first = hit[0]
				contact = hit[1]
		# Resolve the first terrain crossing inside the substep. In particular,
		# a descending shot must not be lifted to the far side of a ramp.
		if not rolling:
			var end = p+d*first
			if end.z<R+b.ground(Vector2(end.x,end.y)):
				var low = 0.0
				for j in 14:
					var mid = (low+first)*0.5
					var q = p+d*mid
					if q.z>R+b.ground(Vector2(q.x,q.y)): low = mid
					else: first = mid
				contact = null
			v -= gravity*dt*(1-first)
		p += d*first
		b.ball = Vector2(p.x,p.y)
		var floor_h = b.ground(b.ball)
		b.deck = b.on_bridge(b.ball) and p.z>=b.TOP+R-SKIN and p.z<=b.TOP+R+SKIN
		if contact!=null and contact.z<0.9999:
			v -= 1.55*minf(0,v.dot(contact))*contact
			b.impacts += 1
		var support = b.TOP if b.deck else floor_h
		if absf(p.z-wall.height-R)<SKIN and b.ball.distance_to(b.Sweep.nearest(b.ball,wall.a,wall.b))<=1:
			support = wall.height
		b.rolling = p.z<=support+R+0.0001
		if b.rolling:
			p.z = support+R
			n = Vector3(0,0,1) if b.deck else normal(b,b.ball)
			var speed = -v.dot(n)
			if not rolling and speed>0:
				b.landed = true
				v = v.slide(n)*0.62
				if speed>9:
					v += n*speed*0.22
					b.rolling = false
					b.deck = false
			elif rolling:
				v = v.slide(n)
		b.z = maxf(0,p.z-R-floor_h)
		if absf(p.z-R-support)<SKIN: b.z = support-floor_h
		if b.landed or contact!=null: break
	b.velocity = Vector2(v.x,v.y)
	b.vz = v.z
