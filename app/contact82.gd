extends "res://app/contact81.gd"

const MODE = [
	{g=20,drag=23,launch=1.0,putt=1.0,lift=1.0,land=0.62,bounce=0.22,side=0.55},
	{g=30,drag=25,launch=1.12,putt=1.043,lift=1.14,land=0.58,bounce=0.13,side=0.42},
	{g=26,drag=21,launch=1.05,putt=0.956,lift=1.24,land=0.68,bounce=0.34,side=0.68}
]

# Recover even when the centre is inside a box and closest() has no normal.
static func separate(b,p,solids):
	var moved = false
	for iteration in 32:
		moved = false
		for box in solids:
			var delta = p-closest(box,p,box==solids[0])
			if delta.length()>=R-SKIN: continue
			if delta.is_zero_approx():
				var best = INF
				for axis in 3:
					for signum in [-1,1]:
						var face = box.position if signum<0 else box.end
						var depth = absf(p[axis]-face[axis])
						if depth<best:
							best = depth
							delta = Vector3.ZERO
							delta[axis] = signum*(depth+R+SKIN)
				p += delta
			else:
				p += delta.normalized()*(R+SKIN-delta.length())
			moved = true
		var xy = Vector2(p.x,p.y)
		var rise = b.ground(xy)+R-p.z
		if rise>SKIN:
			# In the narrowing gap under the deck, move downhill out of the wedge.
			var n = normal(b,xy)
			p += n*rise*n.z
			moved = true
		if not moved: break
	# A pillar and bank can trap alternating projections. The central channel is clear.
	if moved and b.DECK.grow(R).has_point(Vector2(p.x,p.y)):
		p.x = clampf(p.x,31,33)
		p.z = minf(p.z,b.TOP-0.39-R-SKIN)
	return p

static func advance(b,wall):
	var cfg = MODE[b.preset]
	b.hit_point = null
	var h = b.ground(b.ball)+b.z
	var p = Vector3(b.ball.x,b.ball.y,h+R)
	var v = Vector3(b.velocity.x,b.velocity.y,b.vz)
	var solids = [AABB(Vector3(wall.a.x-1,wall.a.y-1,0),Vector3(2,wall.b.y-wall.a.y+2,wall.height))]
	if b.DECK.grow(0.1+R+v.length()*b.DT).has_point(b.ball): solids.append_array(bridge(b))
	p = separate(b,p,solids)
	b.ball = Vector2(p.x,p.y)
	var steps = maxi(1,ceili(v.length()*b.DT/0.2))
	for i in steps:
		var dt = b.DT/steps
		for attempt in 16:
			var rolling = b.rolling
			var n = Vector3(0,0,1) if b.deck else normal(b,b.ball)
			if rolling and not b.deck and b.chain.ticks==1 and i==0:
				n = normal(b,b.ball+b.velocity.normalized()*0.01)
			var gravity = Vector3(0,0,-cfg.g)
			var initial = v
			var d
			if rolling:
				v = v.slide(n)
				v = (v+gravity.slide(n)*dt).move_toward(Vector3.ZERO,cfg.drag*dt)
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
			v = initial.lerp(v,first)
			p += d*first
			b.ball = Vector2(p.x,p.y)
			var floor_h = b.ground(b.ball)
			b.deck = b.on_bridge(b.ball) and p.z>=b.TOP+R-SKIN and p.z<=b.TOP+R+SKIN
			if contact!=null and contact.z<0.9999:
				v -= (1+cfg.side)*minf(0,v.dot(contact))*contact
				p += contact*SKIN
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
					if b.hit_point==null: b.hit_point = [b.ball,support-floor_h]
					v = v.slide(n)*cfg.land
					if speed>9:
						v += n*speed*cfg.bounce
						b.rolling = false
						b.deck = false
				elif not rolling and speed<0:
					b.rolling = false
					b.deck = false
				elif rolling:
					v = v.slide(n)
			b.z = maxf(0,p.z-R-floor_h)
			if absf(p.z-R-support)<SKIN: b.z = support-floor_h
			# A rolling ball cannot climb into a pinched floor/ceiling gap.
			if b.rolling and contact!=null and contact.z<0 and n.z<0.999:
				var uphill = Vector3(0,0,1).slide(n).normalized()
				v -= uphill*maxf(0,v.dot(uphill))
			if contact!=null and b.hit_point==null: b.hit_point = [b.ball,b.z]
			dt *= 1-first
			if dt<0.0000001: break
	b.velocity = Vector2(v.x,v.y)
	b.vz = v.z
