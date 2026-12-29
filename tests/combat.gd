extends SceneTree
const Bay = preload("res://app/bay.gd")

func shot(b,id,dir,p):
	var snapshot = [b.crab.clock,b.crab.hp,b.events.size(),b.stamina]
	var trail = b.predict(id,dir,p)
	assert(snapshot==[b.crab.clock,b.crab.hp,b.events.size(),b.stamina])
	assert(b.launch(id,dir,p))
	while b.state==Bay.State.ROLL: b.tick()
	assert(trail.back()[0]==b.ball)

func _initialize():
	var b = Bay.new(65,true)
	shot(b,"driver.v1",Vector2(25,-18).normalized(),0.55)
	shot(b,"driver.v1",(Bay.EXITS["side.v1"]-b.ball).normalized(),0.6)
	assert(b.result=="side.v1" and b.events.is_empty())
	b = Bay.new(65,true)
	shot(b,"wedge.v1",Vector2(51,10).normalized(),1.0)
	assert(b.crab.hp==5 and b.found and b.stamina==8)
	shot(b,"driver.v1",(Bay.EXITS["main.v1"]-b.ball).normalized(),0.48)
	assert(b.result=="main.v1" and b.secured==b.finds)
	b = Bay.new(65,true)
	shot(b,"putter.v1",Vector2.RIGHT,0.8)
	assert(b.events==[[104,"push","scrap_crab.v1",0]] and b.stamina==8)
	b = Bay.new(65,true)
	shot(b,"putter.v1",Vector2.RIGHT,1.0)
	assert(b.crab.hp==3 and b.ball.x<25)
	for i in 30000: b.tick()
	assert(b.stamina==9)
	assert(b.launch("putter.v1",Vector2.RIGHT,1.0))
	for i in 4: b.tick()
	assert(b.ability("boost"))
	while b.state==Bay.State.ROLL: b.tick()
	for i in 75: b.tick()
	assert(b.checkpoint("user://combat-test"))
	var copy = Bay.replay(FileAccess.open("user://combat-test",FileAccess.READ).get_var())
	assert(copy.ball==b.ball and copy.events==b.events and copy.crab.pos==b.crab.pos and copy.crab.clock==b.crab.clock)
	b = Bay.new(65,true)
	for i in 3:
		shot(b,"putter.v1",(b.crab.pos-b.ball).normalized(),1.0)
		assert(b.crab.hp==[4,2,0][i])
	assert(not b.finds and b.events.size()==5)
	shot(b,"putter.v1",(b.crab.pos-b.ball).normalized(),0.7)
	assert(b.finds==["brass.v1"] and b.events.size()==6)
	for i in 6: shot(b,"putter.v1",Vector2.RIGHT,0.01)
	assert(b.result=="empty" and b.rescue("brass.v1") and not b.rescue("brass.v1"))
	assert(Bay.replay([Bay.COMBAT,65,b.history]).secured==b.secured)
	for exit_id in Bay.EXITS:
		b = Bay.new(65,true)
		b.crab.hp = 0
		b.stamina = 1
		b.shell = Bay.EXITS[exit_id]
		b.crab.pos = b.shell
		b.ball = b.shell-Vector2(10,0)
		shot(b,"putter.v1",Vector2.RIGHT,0.7)
		assert(b.secured.size()==2 and b.result==exit_id)
	b = Bay.new(65,true)
	b.ball = Vector2(24,28)
	b.stamina = 1
	b.crab.hp = 3
	shot(b,"putter.v1",Vector2.RIGHT,1.0)
	assert(b.result=="empty" and not b.crab.hp and not b.rescue("shell.v1"))
	b = Bay.new(65,true)
	b.ball = Vector2(25,28)
	for i in 2:
		b.velocity = Vector2.RIGHT*6
		b.crab.collide(b,Vector2(24.99,28),b.crab.pos)
		assert(b.ball.distance_to(b.crab.pos)>=4)
		b.ball.x = 25.01
	assert(b.crab.hp==3)
	b.ball = Vector2(19,28)
	b.crab.advance(b.ball,true)
	b.ball = b.crab.pos+Vector2.LEFT*3.99
	b.velocity = Vector2.RIGHT*30
	b.crab.collide(b,b.ball-Vector2(0.1,0),b.crab.pos)
	assert(b.crab.hp==0)
	b = Bay.new(65,true)
	b.ball = Vector2(22,27)
	b.stamina = 2
	shot(b,"putter.v1",Vector2.DOWN,0.36)
	assert(b.stamina==0 and b.result=="empty" and b.events.size()==1)
	ui.call_deferred()

func ui():
	var v = preload("res://app/bay_view.gd").new()
	v.combat = true
	v.save_path = "user://combat-input-"+str(Time.get_ticks_usec())
	root.add_child(v)
	v.action("pause")
	v._physics_process(1.0/120)
	assert(v.bay.crab.clock==0)
	v.action("pause")
	v._physics_process(1.0/120)
	assert(v.bay.crab.clock==1)
	v.bay.result = "empty"
	v.bay.finds = ["shell.v1","brass.v1"]
	v.refresh()
	var event = InputEventJoypadButton.new()
	event.button_index = JOY_BUTTON_Y
	event.pressed = true
	v._input(event)
	assert(v.bay.secured==["brass.v1"])
	v.action("new")
	v.action("pause")
	var path = v.save_path
	v.controls.abort.pressed.emit()
	assert(not FileAccess.file_exists(path))
	print("COMBAT_OK")
	quit()
