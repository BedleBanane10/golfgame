extends RefCounted

# Metres on a flat board. The view projects these coordinates independently.
const Equipment := preload("res://app/start_equipment.gd")
const GLOVE: Equipment = preload("res://content/equipment/brake_glove.tres")
const REBOUND: Equipment = preload("res://content/equipment/rebound_ball.tres")

enum State { AIM, ROLL, HOLED, EMPTY }
const TEE := Vector2(18, 42)
const CUP := Vector2(128, 18)
const SIZE := Vector2(148, 64)
const RADIUS := 1.7
const CUP_RADIUS := 4.0
const STROKES := 4
const SPEED := 148.0
const DRAG := 45.0
const CAPTURE_SPEED := 22.0

const Contracts := preload("res://app/contracts.gd")
var contracts := Contracts.new()
var contract_id := ""
var paid := false
var coins := 0
var strokes_taken := 0

# -1 is the opening hole. The quay layout is fixed on departure.
const QUAY := Vector2(73, 30)
const RAILS := [Vector2.ZERO, Vector2(18, 5), Vector2(6, 18)]
var layout := -1

func at_stop() -> bool:
	return layout == -1 and state == State.HOLED

func depart(index: int) -> bool:
	if not at_stop() or index < 0 or index >= RAILS.size():
		return false
	layout = index
	ball = TEE
	strokes_left = STROKES
	strokes_taken = 0
	brake_ready = equipment.brake_retention < 1.0
	contract_id = ""
	paid = false
	rim_rejected = false
	lip_out = false
	state = State.AIM
	return true

func bounce_rail() -> void:
	var axis: Vector2 = RAILS[layout]
	var nearest := Geometry2D.get_closest_point_to_segment(ball, QUAY - axis, QUAY + axis)
	var delta := ball - nearest
	var contact := RADIUS + 1.0
	if delta.length_squared() >= contact * contact:
		return
	var normal := delta.normalized() if not delta.is_zero_approx() else -velocity.normalized()
	ball = nearest + normal * contact
	var incoming := velocity.dot(normal)
	if incoming < 0:
		velocity -= normal * incoming * (1.0 + equipment.wall_retention)

func select_contract(id: String) -> bool:
	if layout >= 0 or strokes_taken > 0 or (not id.is_empty() and not contracts.offers.has(id)):
		return false
	contract_id = id
	return true

func settle_contract() -> void:
	if contract_id.is_empty() or paid or not contracts.zone.has_point(ball):
		return
	var offer: Dictionary = contracts.offers[contract_id]
	paid = true
	if offer.reward == "coins":
		coins += int(offer.amount)
	else:
		strokes_left += int(offer.amount)

# An optional practice slope, rising towards +x.
const RAMP := Rect2(65, 16, 32, 32)
var practice_slope := false
var rim_rejected := false
var lip_out := false

var equipment: Equipment = GLOVE
var ball := TEE
var velocity := Vector2.ZERO
var strokes_left := STROKES
var brake_ready := GLOVE.brake_retention < 1.0
var state := State.AIM

static func free_roll_distance(power: float) -> float:
	return pow(SPEED * clampf(power, 0.0, 1.0), 2) / (2 * DRAG)

func choose(item: Equipment) -> bool:
	if layout >= 0 or state != State.AIM or strokes_taken != 0 or item == null:
		return false
	equipment = item
	brake_ready = item.brake_retention < 1.0
	return true

func shoot(direction: Vector2, power: float) -> bool:
	if state != State.AIM or direction.is_zero_approx() or power <= 0.0:
		return false
	rim_rejected = false
	lip_out = false
	strokes_taken += 1
	strokes_left -= 1
	velocity = direction.normalized() * SPEED * clampf(power, 0.0, 1.0)
	state = State.ROLL
	return true

func brake() -> bool:
	if state != State.ROLL or not brake_ready:
		return false
	velocity *= equipment.brake_retention
	brake_ready = false
	return true

func step(dt: float) -> void:
	if state != State.ROLL or dt <= 0.0:
		return
	if practice_slope and RAMP.has_point(ball):
		velocity.x -= 75.0 * dt
	var speed := velocity.length()
	var next_speed := maxf(speed - DRAG * dt, 0.0)
	var moving_time := minf(dt, speed / DRAG)
	var direction := velocity.normalized()
	ball += direction * (speed + next_speed) * 0.5 * moving_time
	velocity = direction * next_speed
	if layout > 0:
		bounce_rail()
	if ball.x < RADIUS or ball.x > SIZE.x - RADIUS:
		ball.x = clampf(ball.x, RADIUS, SIZE.x - RADIUS)
		velocity.x *= -equipment.wall_retention
	if ball.y < RADIUS or ball.y > SIZE.y - RADIUS:
		ball.y = clampf(ball.y, RADIUS, SIZE.y - RADIUS)
		velocity.y *= -equipment.wall_retention
	var to_cup := CUP - ball
	if to_cup.length_squared() > CUP_RADIUS * CUP_RADIUS:
		rim_rejected = false
	elif not rim_rejected:
		var offset := direction.cross(to_cup) / CUP_RADIUS
		var catch_speed := CAPTURE_SPEED * (1.0 - 0.45 * offset * offset)
		if velocity.length() <= catch_speed:
			ball = CUP
			velocity = Vector2.ZERO
			state = State.HOLED
			return
		if absf(offset) >= 0.65 and velocity.length() <= CAPTURE_SPEED * 1.6:
			velocity = velocity.rotated(signf(offset) * deg_to_rad(16) * absf(offset)) * 0.9
			rim_rejected = true
			lip_out = true
	if next_speed == 0.0 and not (practice_slope and RAMP.has_point(ball)):
		settle_contract()
		state = State.AIM if strokes_left > 0 else State.EMPTY
