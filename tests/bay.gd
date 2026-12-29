extends SceneTree
const Bay = preload("res://app/bay.gd")
func shot(b,id,dir,p):
	var before = b.stamina
	var path = b.predict(id,dir,p)
	assert(b.launch(id,dir,p))
	assert(before-b.stamina==Bay.CLUBS[id][1])
	while b.state==Bay.State.ROLL: b.tick()
	assert(path.back()[0]==b.ball)

func _initialize():
	var b = Bay.new()
	for p in [-0.1,0.0,1.1,NAN]:
		assert(not b.launch("driver.v1",Vector2.RIGHT,p))
	assert(not b.launch("putter.v1",Vector2.ZERO,1.0) and b.stamina==10)
	shot(b,"wedge.v1",Vector2(51,10).normalized(),1.0)
	assert(b.impacts==0 and b.found)
	shot(b,"driver.v1",(Bay.EXITS["main.v1"]-b.ball).normalized(),0.48)
	assert(b.result=="main.v1" and b.stamina==5)
	b = Bay.new()
	shot(b,"wedge.v1",Vector2.RIGHT,0.86)
	assert(b.impacts==1 and b.ball.x<44)
	b = Bay.new()
	shot(b,"driver.v1",Vector2(25,-18).normalized(),0.55)
	assert(b.chain.energy==3 and b.impacts==0)
	shot(b,"driver.v1",(Bay.EXITS["side.v1"]-b.ball).normalized(),0.6)
	assert(b.result=="side.v1")
	b = Bay.new()
	b.stamina = 2
	shot(b,"wedge.v1",Vector2(51,10).normalized(),1.0)
	assert(b.found and b.result=="empty")
	for id in Bay.EXITS:
		b = Bay.new()
		b.stamina = 1
		b.ball = Bay.EXITS[id]-Vector2(10,0)
		assert(not b.launch("wedge.v1",Vector2.RIGHT,1.0))
		shot(b,"putter.v1",Vector2.RIGHT,0.7)
		assert(b.stamina==0 and b.result==id)
	b = Bay.new(467)
	assert(b.launch("driver.v1",Vector2.RIGHT,1.0))
	assert(not b.checkpoint("user://test-bay"))
	for i in 8: b.tick()
	assert(b.ability("boost") and b.ability("brake") and not b.ability("boost"))
	assert(b.chain.energy==0 and b.stamina==7)
	while b.state==Bay.State.ROLL: b.tick()
	assert(b.checkpoint("user://test-bay"))
	var data = FileAccess.open("user://test-bay",FileAccess.READ).get_var()
	var copy = Bay.replay(data)
	assert(copy.ball==b.ball and copy.history==b.history and copy.shell==b.shell and copy.chain.energy==0)
	data[0] = "future"
	assert(Bay.replay(data)==null)
	input_test.call_deferred()

func input_test():
	var view = preload("res://app/bay_view.gd").new()
	view.save_path = "user://bay-ui-test-"+str(Time.get_ticks_usec())
	root.add_child(view)
	view.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	await process_frame
	await process_frame
	for b in view.controls.values():
		if b.visible: assert(view.get_global_rect().encloses(b.get_global_rect()))
	var touch = InputEventScreenTouch.new()
	touch.index = 1
	touch.position = view.board.global_position+view.board.size/2
	touch.pressed = true
	view.board._input(touch)
	touch.position -= Vector2(90,30)
	touch.pressed = false
	view.board._input(touch)
	assert(view.board.direction.y>0 and view.bay.stamina==10)
	var power = view.board.power_fraction
	for code in [JOY_BUTTON_DPAD_UP,JOY_BUTTON_RIGHT_SHOULDER,JOY_BUTTON_START]:
		pad(view,code)
	assert(view.paused and view.club==1 and view.board.power_fraction>power)
	pad(view,JOY_BUTTON_START)
	view.controls.hit.pressed.emit()
	assert(view.bay.stamina==8)
	pad(view,JOY_BUTTON_X)
	assert(view.bay.chain.energy==1)
	pad(view,JOY_BUTTON_B)
	assert(not view.paused and view.bay.chain.energy==1)
	pad(view,JOY_BUTTON_Y)
	assert(view.bay.chain.energy==0)
	check_pad(view)
	print("BAY_OK")
	quit()

func pad(view,code):
	var event = InputEventJoypadButton.new()
	event.button_index = code
	event.pressed = true
	view._input(event)

func axis(view,code,value):
	var event = InputEventJoypadMotion.new()
	event.axis = code
	event.axis_value = value
	view._input(event)

func check_pad(view):
	var board = view.board
	var original = board.power_fraction
	axis(view,JOY_AXIS_TRIGGER_RIGHT,1)
	view._process(1.0)
	assert(board.power_fraction==original)
	while view.bay.state==Bay.State.ROLL: view._physics_process(0.016)
	axis(view,JOY_AXIS_TRIGGER_RIGHT,0)
	for fps in [30,60,120]:
		board.power_fraction = 0.01
		axis(view,JOY_AXIS_TRIGGER_RIGHT,1)
		for i in fps: view._process(1.0/fps)
		assert(is_equal_approx(board.power_fraction,0.70375))
		for i in fps: view._process(1.0/fps)
		assert(board.power_fraction==1)
		axis(view,JOY_AXIS_TRIGGER_RIGHT,0)
		axis(view,JOY_AXIS_TRIGGER_LEFT,1)
		for i in fps*2: view._process(1.0/fps)
		assert(board.power_fraction==0.01)
		axis(view,JOY_AXIS_TRIGGER_LEFT,0)
	axis(view,JOY_AXIS_TRIGGER_RIGHT,0.2)
	view._process(0.05)
	var fine = board.power_fraction
	assert(fine>0.01 and fine<0.012)
	axis(view,JOY_AXIS_TRIGGER_RIGHT,0)
	view._process(1)
	assert(board.power_fraction==fine)
	pad(view,JOY_BUTTON_DPAD_UP)
	assert(is_equal_approx(board.power_fraction,fine+0.01))
	view._process(0.41)
	assert(is_equal_approx(board.power_fraction,fine+0.03))
	view.connection(0,false)
	var last = board.direction
	axis(view,JOY_AXIS_LEFT_Y,0.16)
	view._process(0.1)
	assert(board.direction==last)
	axis(view,JOY_AXIS_LEFT_Y,-1)
	view._process(0.1)
	last = board.direction
	assert(last.y<0)
	axis(view,JOY_AXIS_LEFT_Y,0)
	view._process(0.1)
	assert(board.direction==last)
	pad(view,JOY_BUTTON_DPAD_RIGHT)
	assert(is_equal_approx(last.angle_to(board.direction),PI/180))
	axis(view,JOY_AXIS_TRIGGER_RIGHT,1)
	view.touch()
	axis(view,JOY_AXIS_TRIGGER_RIGHT,0.99)
	view._process(1)
	assert(not view.using_pad and is_equal_approx(board.power_fraction,fine+0.03))
	view.connection(0,false)
	axis(view,JOY_AXIS_TRIGGER_RIGHT,1)
	pad(view,JOY_BUTTON_START)
	view._process(1)
	pad(view,JOY_BUTTON_START)
	view._process(1)
	assert(is_equal_approx(board.power_fraction,fine+0.03))
