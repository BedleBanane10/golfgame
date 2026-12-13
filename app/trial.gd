extends RefCounted

const Data = preload("res://content/trial.json")
const Aim = preload("res://app/aim_state.gd")
const Rewards = preload("res://app/rewards.gd")
const BRAKE = "ability.brake"
const ANCHOR = "ability.anchor"
const RUDDER = "ability.rudder"
const BUOY = "ability.buoy"

var roll := ""
var buoy := false
var ready := false
var range_m := 0
var side := -1
var pilot := false
var effects := {}
var point := Vector2.ZERO
var deployed := false
var anchor_ticks := 0
var notices := []
var last := []

func configure(s, h):
	pilot = s.gear == "pilot"
	effects.clear()
	for id in s.items:
		if Data.data.items.has(id):
			var entry = Data.data.items[id]
			effects[entry.on] = entry
	h.trial = self
	h.brake_ready = roll != ""
	ready = buoy
	range_m = 0
	if pilot: h.equipment.ball_color = Color("#97f5d0")

func prepare(distance: int, direction: int) -> bool:
	if direction not in [-1,1] or (direction != side and roll != RUDDER): return false
	if distance != 0 and (not ready or distance < 5 or distance > 145): return false
	if distance == range_m and direction == side: return false
	range_m = distance
	side = direction
	return true

func target(h, dir: Vector2) -> Vector2:
	return (h.ball + dir.normalized()*range_m).clamp(Vector2.ZERO,h.SIZE)

func boost(power: float) -> float:
	if effects.has("launch") and power >= Aim.launch_power(effects.launch.threshold) - 0.0000001:
		return effects.launch.amount
	return 0.0

func launch(h, power: float):
	notices.clear()
	last.clear()
	anchor_ticks = 0
	var extra := boost(power)
	if extra > 0:
		h.velocity += h.velocity.normalized()*extra
		notify_effect("Druckkessel +8 m/s")
	deployed = range_m > 0
	if deployed:
		point = target(h,h.velocity)
		ready = false
		range_m = 0

func notify_effect(text):
	notices.append(text)
	last.append(text)

func activate(h,id: String) -> bool:
	if id != roll or roll == "" or not h.brake_ready or h.velocity.is_zero_approx(): return false
	var a = Data.data.abilities[id]
	match a.op:
		"brake": h.velocity *= h.equipment.brake_retention if h.equipment.brake_retention < 1 else a.factor
		"anchor": anchor_ticks = int(a.ticks)
		"turn": h.velocity = h.velocity.rotated(deg_to_rad(a.degrees * side))*a.factor
		_: return false
	h.brake_ready = false
	notify_effect(a.name)
	if effects.has("brake") and id != RUDDER:
		h.velocity *= effects.brake.amount
		notify_effect("Kettenbremse −15 %")
	return true

func friction(speed: float, drag: float) -> float:
	if pilot and speed < 18: drag *= 1.25
	if effects.has("slow") and speed < effects.slow.threshold: drag *= effects.slow.amount
	return drag

func step_drag(h, speed: float) -> float:
	var drag := friction(speed,h.drag)
	if effects.has("slow") and speed < effects.slow.threshold and "Sandanker" not in last:
		notify_effect("Sandanker")
	if anchor_ticks > 0:
		anchor_ticks -= 1
		drag *= Data.data.abilities[ANCHOR].factor
	return minf(drag,h.DRAG*3)

func after_move(h):
	if deployed:
		var a = Data.data.abilities[BUOY]
		if h.ball.distance_squared_to(point) <= a.radius*a.radius:
			h.velocity *= a.factor
			deployed = false
			notify_effect("Zielboje · 55 % Resttempo")

func bank(h):
	if h.banks == 2 and effects.has("second_bank"):
		h.velocity += h.velocity.normalized()*effects.second_bank.amount
		notify_effect("Fenderkette +12 m/s")

func payout(s,h):
	if h.banks >= 2 and effects.has("bank_cup"):
		Rewards.grant(s,"scrap%d" % s.course,int(effects.bank_cup.amount),0)

# Integrate a straight run in the same 120 Hz steps, without spending charges.
func distance(h, dir: Vector2, power: float, reflected := false, until := INF) -> Vector2:
	var v: float = power*h.SPEED
	if not reflected: v += boost(power)
	var mark := target(h,dir) if range_m > 0 and not reflected else Vector2.ZERO
	var active := range_m > 0 and not reflected
	var d := 0.0
	var a = Data.data.abilities[BUOY]
	for tick in 600:
		if v <= 0 or d >= until: break
		var drag := friction(v,h.drag)
		var next := maxf(0.0,v-drag/120)
		var step := (v+next)*0.5*minf(1.0/120,v/drag)
		if d+step >= until:
			return Vector2(until,sqrt(maxf(0,v*v-2*drag*(until-d))))
		d += step
		v = next
		if active and (h.ball+dir*d).distance_squared_to(mark) <= a.radius*a.radius:
			v *= a.factor
			active = false
	return Vector2(d,v)
