extends RefCounted

# Earliest fraction of a displacement into a circle. Use relative motion for two balls.
static func circle(p: Vector2, d: Vector2, radius: float) -> float:
	var a := d.length_squared()
	var b := p.dot(d)
	if a <= 0 or b >= 0:
		return INF
	var c := p.length_squared()-radius*radius
	if c <= 0:
		return 0
	var disc := b*b-a*c
	return c/(-b+sqrt(disc)) if disc>=0 else INF

# Capsule, including end caps. Result is (time, normal.x, normal.y).
static func rail(p: Vector2, d: Vector2, a: Vector2, b: Vector2, radius: float) -> Vector3:
	var best := INF
	var normal := Vector2.ZERO
	var axis := (b-a).normalized()
	var n := axis.orthogonal()
	if (p-a).dot(n)<0:
		n = -n
	if d.dot(n)<0:
		var t := maxf(0,(radius-(p-a).dot(n))/d.dot(n))
		var x := (p+d*t-a).dot(axis)
		if x>=0 and x<=(b-a).length():
			best = t
			normal = n
	for end in [a,b]:
		var hit := circle(p-end,d,radius)
		if hit < best:
			best = hit
			normal = (p+d*hit-end).normalized()
	return Vector3(best,normal.x,normal.y)

static func nearest(p: Vector2, a: Vector2, b: Vector2) -> Vector2:
	return a if a==b else Geometry2D.get_closest_point_to_segment(p,a,b)

# A cap only blocks on its exposed half. At an existing contact use the
# closest feature of the whole capsule, including zero-length segments.
static func capsule(p: Vector2,d: Vector2,a: Vector2,b: Vector2,r: float) -> Vector3:
	var offset := p-nearest(p,a,b)
	if offset.length_squared()<=r*r:
		var n := offset.normalized()
		if d.dot(n)<0: return Vector3(0,n.x,n.y)
		return Vector3(INF,0,0)
	return rail(p,d,a,b,r)
