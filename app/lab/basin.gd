extends RefCounted
## A triangulated depression. Both ball support and the rendering use these vertices.

const X := [4.7,5.75,7.25,8.25]
const Z := [1.15,1.95,2.9,3.7]
const LEVELS := [
	[0.0,0.0,0.0,0.0],
	[0.0,-0.62,-0.62,0.0],
	[0.0,-0.62,-0.62,0.0],
	[0.0,0.0,0.0,0.0],
]

static func vertex(col:int,row:int) -> Vector3:
	return Vector3(X[col],LEVELS[row][col],Z[row])

static func contains(point:Vector2) -> bool:
	return point.x>=X[0] and point.x<X[-1] and point.y>=Z[0] and point.y<Z[-1]

static func sample(point:Vector2) -> Vector3:
	# Return (dH/dX, height, dH/dZ) on the same diagonal as the mesh.
	if not contains(point): return Vector3.ZERO
	var col := 0
	var row := 0
	while point.x>=X[col+1]: col += 1
	while point.y>=Z[row+1]: row += 1
	var a := vertex(col,row)
	var b := vertex(col+1,row)
	var c := vertex(col,row+1)
	var d := vertex(col+1,row+1)
	var u := (point.x-a.x)/(b.x-a.x)
	var v := (point.y-a.z)/(c.z-a.z)
	var dx := b.y-a.y if u>=v else d.y-c.y
	var dz := d.y-b.y if u>=v else c.y-a.y
	return Vector3(dx/(b.x-a.x),a.y+u*dx+v*dz,dz/(c.z-a.z))
