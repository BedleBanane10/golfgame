extends RefCounted

# Metres on a flat board. The view projects these coordinates independently.
enum State { AIM, ROLL, HOLED, EMPTY }
const TEE := Vector2(18, 42)
const CUP := Vector2(128, 18)
const SIZE := Vector2(148, 64)
const RADIUS := 1.7
const CUP_RADIUS := 3.2
const STROKES := 4
const SPEED := 148.0
const DRAG := 45.0
const RESTITUTION := 0.75

var ball := TEE
var velocity := Vector2.ZERO
var strokes_left := STROKES
var brake_ready := true
var state := State.AIM

func shoot(direction: Vector2, power: float) -> bool:
	if state != State.AIM or direction.is_zero_approx() or power <= 0.0:
		return false
	strokes_left -= 1
	velocity = direction.normalized() * SPEED * clampf(power, 0.0, 1.0)
	state = State.ROLL
	return true

func brake() -> bool:
	if state != State.ROLL or not brake_ready:
		return false
	velocity *= 0.27
	brake_ready = false
	return true

func step(dt: float) -> void:
	if state != State.ROLL or dt <= 0.0:
		return
	var speed := velocity.length()
	var next_speed := maxf(speed - DRAG * dt, 0.0)
	var moving_time := minf(dt, speed / DRAG)
	var direction := velocity.normalized()
	ball += direction * (speed + next_speed) * 0.5 * moving_time
	velocity = direction * next_speed
	if ball.x < RADIUS or ball.x > SIZE.x - RADIUS:
		ball.x = clampf(ball.x, RADIUS, SIZE.x - RADIUS)
		velocity.x *= -RESTITUTION
	if ball.y < RADIUS or ball.y > SIZE.y - RADIUS:
		ball.y = clampf(ball.y, RADIUS, SIZE.y - RADIUS)
		velocity.y *= -RESTITUTION
	if ball.distance_squared_to(CUP) <= CUP_RADIUS * CUP_RADIUS and velocity.length() <= 22.0:
		ball = CUP
		velocity = Vector2.ZERO
		state = State.HOLED
	elif next_speed == 0.0:
		state = State.AIM if strokes_left > 0 else State.EMPTY
