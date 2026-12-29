extends SceneTree
const Bay = preload("res://app/bay.gd")

func shot(b,id,dir,p):
	var snapshot = [b.crab.clock,b.crab.hp,b.events.size(),b.stamina]
	var trail = b.predict(id,dir,p)
	assert(snapshot==[b.crab.clock,b.crab.hp,b.events.size(),b.stamina])
	assert(b.launch(id,dir,p))
	while b.state==Bay.State.ROLL: b.tick()
	assert(trail.back()[0]==b.ball)

func restore(b):
	assert(b.checkpoint("user://expedition-test"))
	var c = Bay.replay(FileAccess.open("user://expedition-test",FileAccess.READ).get_var())
	assert(c and c.events==b.events and c.bag==b.bag and c.zone==b.zone and c.result==b.result)
	assert(c.finds==b.finds and c.secured==b.secured and c.stamina==b.stamina and c.crab.pos==b.crab.pos)
	return c

func _initialize():
	var b = Bay.new(65,true,true)
	for i in 17: b.tick()
	shot(b,"driver.v1",Vector2(25,-18).normalized(),0.55)
	assert(b.result=="cache")
	for key in Bay.ITEMS.keys()+["skip"]:
		var c = restore(b)
		assert(c.decide(key) and not c.decide(key))
		shot(c,"driver.v1",(Bay.EXITS["side.v1"]-c.ball).normalized(),0.6)
		assert(restore(c).result=="side.v1")
	b = Bay.new(65,true,true)
	shot(b,"wedge.v1",Vector2(51,10).normalized(),1.0)
	shot(b,"driver.v1",(Bay.EXITS["main.v1"]-b.ball).normalized(),0.48)
	assert(b.result=="route" and b.secured.is_empty())
	var home = restore(b)
	assert(home.decide("home") and restore(home).secured==["shell.v1","bonus"])
	assert(b.decide("continue"))
	b = restore(b)
	assert(b.decide("cell") and b.stamina==10 and b.chain.energy==Bay.new().chain.energy+1)
	b = restore(b)
	shot(b,"driver.v1",Vector2(61,4).normalized(),0.77)
	assert(restore(b).secured==["shell.v1","amber"])
	b = Bay.replay([Bay.MULTI,65,b.history.slice(0,-1)])
	shot(b,"driver.v1",Vector2(61,4).normalized(),0.6)
	for i in b.stamina: shot(b,"putter.v1",Vector2.RIGHT,0.01)
	assert(b.result=="empty" and b.rescue("shell.v1") and not b.rescue("amber"))
	restore(b)
	for key in ["mag","cap","cell"]:
		var c = Bay.new(65,true,true)
		c.result = "cache"
		assert(c.decide(key))
		c.result = "route"
		c.stamina = 1
		assert(c.decide("continue") and c.decide(key) and c.stamina==6 and c.level(key)==2)
		assert(c.radius()==(10 if key=="mag" else 4))
		for exit in Bay.EXITS:
			c.result = ""
			c.state = Bay.State.AIM
			c.ball = Bay.ZONES.coast.exits[exit]
			shot(c,"putter.v1",Vector2.RIGHT,0.01)
			assert(c.result==exit and not c.decide("continue"))
	ui.call_deferred()

func ui():
	var v = preload("res://app/bay_view.gd").new()
	v.multi = true
	v.combat = true
	v.save_path = "user://expedition-input-"+str(Time.get_ticks_usec())
	root.add_child(v)
	v.bay.result = "cache"
	v.refresh()
	v.controls.hit.pressed.emit()
	assert(v.bay.level("cap")==1)
	shot(v.bay,"putter.v1",Vector2.RIGHT,1.0)
	assert(v.bay.crab.hp==2)
	v.bay.result = "route"
	v.refresh()
	for button in [JOY_BUTTON_RIGHT_SHOULDER,JOY_BUTTON_A,JOY_BUTTON_LEFT_SHOULDER,JOY_BUTTON_LEFT_SHOULDER,JOY_BUTTON_A]:
		var event = InputEventJoypadButton.new()
		event.pressed = true
		event.button_index = button
		v._input(event)
	assert(v.bay.bag=={"cap":1,"mag":1} and v.bay.zone=="coast")
	v.bay.result = "empty"
	v.bay.finds = ["shell.v1","amber","gold"]
	v.refresh()
	v.controls.prev.pressed.emit()
	v.controls.hit.pressed.emit()
	assert(v.bay.secured==["gold"] and "Verloren" in v.hud.text)
	print("EXPEDITION_OK")
	quit()
