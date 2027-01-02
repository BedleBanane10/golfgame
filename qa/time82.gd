extends SceneTree

var b = preload("res://app/bay.gd").new(7029,true,true,true)
var start = 0

func _initialize():
	b.explore(true,true,true,true,true)
	b.ball = Vector2(51,3)

func _physics_process(_delta):
	if Engine.get_physics_frames()<120: return false
	if not start:
		start = Time.get_ticks_usec()
		assert(b.launch("driver.v1",Vector2.DOWN,0.5))
		return false
	b.tick()
	if b.state==b.State.ROLL: return false
	print("simulation ",b.chain.ticks*b.DT," wall ",(Time.get_ticks_usec()-start)*0.000001)
	return true
