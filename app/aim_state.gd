extends RefCounted
const Hole = preload("res://app/hole.gd")

var degrees := -12.3
var strength := 60.6
var direction := Vector2.RIGHT
var speed := 0.0
var distance := 0.0
var fine := false

static func launch_power(fraction: float) -> float:
	var x := clampf(fraction, 0.0, 1.0)
	if x <= 0.25: return x
	var blend := minf(x - 0.25, 0.20)
	var slope := (1.0 - 0.0625 - 0.05) / 0.65
	var d := 0.0625 + 0.5 * blend + (slope - 0.5) * blend * blend / 0.40
	return sqrt(d + slope * maxf(x - 0.45, 0.0))

func set_aim(angle:float,percent:float,drag:float):
	degrees=fposmod(angle+180.0,360.0)-180.0
	strength=clampf(percent,1,100)
	direction=Vector2.from_angle(deg_to_rad(degrees))
	speed=launch_power(strength/100)*Hole.SPEED
	distance=speed*speed/(2*drag)
