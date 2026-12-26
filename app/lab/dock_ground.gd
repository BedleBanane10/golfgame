extends RefCounted

const Motion = preload("res://app/lab/motion.gd")
const Physics = preload("res://app/lab/course.gd")
# Convert Lab metres to Chain Reaction board coordinates.
const SCALE := 12.0
const X := [0.0, 20.0, 44.0, 108.0, 132.0, 148.0]
const Y := [0.0, 16.0, 36.0, 43.0, 54.0, 64.0]
const LIFT := 6.0

static func height(p: Vector2) -> float:
	var along := minf(smoothstep(20, 44, p.x), 1.0 - smoothstep(108, 132, p.x))
	return LIFT * along * (1.0 - smoothstep(16, 36, p.y))

static func material(p: Vector2) -> String:
	if p.x >= 20 and p.x < 132 and p.y < 16: return "wood"
	if p.x >= 44 and p.x < 108 and p.y >= 43 and p.y < 54: return "stone"
	return "grass"

static func gradient(p: Vector2) -> Vector2:
	var dx := Vector2(0.05, 0)
	var dy := Vector2(0, 0.05)
	return Vector2(height(p + dx) - height(p - dx), height(p + dy) - height(p - dy)) / 0.1

static func roll(h, dt: float) -> Vector4:
	var airborne: bool = h.chain.jump > 0
	var grade := Vector2.ZERO if airborne else gradient(h.ball)
	var impulse := Motion.grade_impulse(Vector3(grade.x,0,grade.y),Physics.G * SCALE,dt)
	var velocity: Vector2 = h.velocity - Vector2(impulse.x,impulse.z)
	var resistance: float = Motion.FLOORS[material(h.ball)].drag * SCALE * h.drag / h.DRAG
	if airborne: resistance = h.drag
	# Preserve the Chain Reaction stop rule and use the same swept objects and cup.
	var speed := velocity.length()
	var duration := minf(dt, speed / resistance)
	h.velocity = velocity.move_toward(Vector2.ZERO, resistance * dt)
	var delta: Vector2 = (velocity + h.velocity) * (0.5 * duration)
	return Vector4(delta.x, delta.y, speed, resistance)
