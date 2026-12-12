extends RefCounted
const Sweep = preload("res://app/sweep.gd")
const R := 2.6
var armored := true
var active := false
var origin: Vector2
var pos: Vector2
var velocity: Vector2
var plate: Array
var speed: float
var mass: float
var age := 0.0
var solution := ""
var contacts := 0

func _init(data,variant):
	var point = data.launch[variant]
	origin = Vector2(point[0],point[1])
	speed = data.speed
	mass = data.mass
	plate = [Vector2(data.plate[0],data.plate[1]),Vector2(data.plate[2],data.plate[3])]

func attack(ball: Vector2):
	if not armored: return
	active = true
	pos = origin
	age = 0
	velocity = origin.direction_to(ball)*speed

func unlock(method):
	armored = false
	active = false
	solution = method

func impulse(hole):
	var normal := pos.direction_to(hole.ball)
	if normal.is_zero_approx(): normal = -hole.velocity.normalized()
	var relative: float = (hole.velocity-velocity).dot(normal)
	if relative<0:
		var j := -1.92*relative/(1.0+1.0/mass)
		hole.velocity += j*normal
		velocity -= j*normal/mass
		contacts += 1

func advance(dt):
	if not active: return
	pos += velocity*dt
	age += dt
	if age>=5 or not Rect2(-R,-R,148+2*R,64+2*R).has_point(pos):
		active = false
