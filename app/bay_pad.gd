extends RefCounted

# Godot normalizes Xbox, PlayStation and mapped generic devices.
const BUTTONS = {
	JOY_BUTTON_A:"hit", JOY_BUTTON_X:"slot1", JOY_BUTTON_Y:"slot2",
	JOY_BUTTON_B:"slot3", JOY_BUTTON_START:"pause",
	JOY_BUTTON_LEFT_SHOULDER:"prev", JOY_BUTTON_RIGHT_SHOULDER:"next",
	JOY_BUTTON_DPAD_UP:"more", JOY_BUTTON_DPAD_DOWN:"less",
	JOY_BUTTON_DPAD_LEFT:"left", JOY_BUTTON_DPAD_RIGHT:"right"
}
const AXES = {JOY_AXIS_LEFT_X:"x", JOY_AXIS_LEFT_Y:"y",
	JOY_AXIS_TRIGGER_RIGHT:"raise", JOY_AXIS_TRIGGER_LEFT:"lower"}
const STEPS = {"more":0.01, "less":-0.01, "left":-PI/180, "right":PI/180}
const DEAD = 0.25
const TRIGGER = 0.08
const DELAY = 0.32
const PERIOD = 0.085
const RAMP = 0.45
const RATE = 0.5
const EXTRA = 0.25

var axes = {"x":0.0,"y":0.0,"raise":0.0,"lower":0.0}
var blocked = {}
var repeats = {}
var held = 0.0
var dirty = false
var partial := 0.0

func stick():
	return Vector2(axes.x,axes.y)

func cancel():
	repeats.clear()
	partial = 0
	held = 0.0
	dirty = false
	for key in ["raise","lower"]:
		if axes[key]>TRIGGER: blocked[key] = true
	if stick().length()>DEAD: blocked.stick = true

func motion(key,value,enabled):
	axes[key] = value
	var aiming = key in ["x","y"]
	var group = "stick" if aiming else key
	if (stick().length()<=DEAD if aiming else value<=TRIGGER):
		blocked.erase(group)
		if aiming: dirty = false
		elif axes.raise<=TRIGGER and axes.lower<=TRIGGER: held = 0.0
		return false
	if not enabled: blocked[group] = true
	if blocked.has(group): return false
	if aiming: dirty = true
	return true

func strength(key):
	if blocked.has(key): return 0.0
	return pow(clampf((axes[key]-TRIGGER)/(1-TRIGGER),0,1),1.6)

func advance(dt,board,allow_zero=false):
	var power = board.power_fraction
	if power==0: power += partial
	var direction = board.direction
	if dirty:
		direction = board.unproject_direction(stick())
		dirty = false
	var pressure = strength("raise")-strength("lower")
	if pressure:
		var ramp_time = minf(dt,RAMP-held)
		var bonus = dt-ramp_time+ramp_time*(held+ramp_time/2)/RAMP
		power += pressure*(RATE*dt+EXTRA*bonus)
		held += ramp_time
	else: held = 0.0
	for key in repeats:
		repeats[key] -= dt
		while repeats[key]<=0:
			repeats[key] += PERIOD
			if key in ["left","right"]: direction = direction.rotated(STEPS[key])
			else: power += STEPS[key]
	power = clampf(power,0.0 if allow_zero else 0.01,1)
	partial = power if power<0.009999 else 0.0
	if partial: power = 0.0
	elif power>0 and power<0.01: power = 0.01
	if power==board.power_fraction and direction==board.direction: return false
	board.direction = direction
	board.power_fraction = power
	return true
