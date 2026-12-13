extends SceneTree
const UI=preload("res://app/harbor.tscn")
const Route=preload("res://tests/routes.gd")
var ui
var issues=0

func _initialize(): call_deferred("test")

func bounds(label):
	for i in 5: await process_frame
	for b in ui.column.find_children("*","Control",true,false):
		if b.is_visible_in_tree() and (b is Label or b is Button or b is Slider):
			var rect=b.get_global_rect()
			if not Rect2(Vector2.ZERO,ui.get_parent().size).grow(1).encloses(rect):
				print(label," ",b.name," ",rect," ",ui.get_parent().size)
				issues+=1

func test():
	for dimensions in [Vector2i(640,360),Vector2i(780,360),Vector2i(640,480),Vector2i(1024,768)]:
		var view=SubViewport.new()
		view.size=dimensions
		root.add_child(view)
		ui=UI.instantiate()
		ui.repo=ui.Saves.new("user://milestone-"+str(Time.get_ticks_usec()))
		ui.hints=preload("res://app/hints.gd").new("user://tips-"+str(Time.get_ticks_usec()))
		view.add_child(ui)
		await bounds("menu")
		ui.setup(1)
		ui.contracts("brake_glove")
		ui.begin("zone.coins")
		await bounds("green")
		ui.apply_aim(179.99,12.6)
		ui.adjust(0.025)
		assert(absf(ui.aim_state.degrees+179.985)<0.0001 and ui.aim_state.strength==12.6)
		# Identical final position with sparse and dense event streams.
		var origin=ui.board.get_global_rect().get_center()
		# Feed real viewport events through projection, HUD state and launch.
		for reach in [5,80]:
			var press=InputEventScreenTouch.new()
			press.position=origin
			press.pressed=true
			view.push_input(press,true)
			var last_tip=Vector2.INF
			var last_angle=0.0
			for i in 101:
				var drag=InputEventScreenDrag.new()
				drag.position=origin+Vector2(reach,i*0.01)
				view.push_input(drag,true)
				var dir=ui.board.direction
				var tip=ui.board.project(ui.run.hole.ball+dir*16)
				assert(tip!=last_tip)
				assert(absf((tip-ui.board.project(ui.run.hole.ball)).angle_to(origin-drag.position))<0.00001)
				if i>0:
					var step=angle_difference(last_angle,dir.angle())
					assert(step>0 and step<0.003)
				last_angle=dir.angle()
				last_tip=tip
				var h=ui.run.Hole.new()
				assert(h.shoot(dir,ui.board.power_fraction) and absf(h.velocity.angle_to(dir))<0.000001)
			press.pressed=false
			press.position=origin+Vector2(reach,1)
			view.push_input(press,true)
			assert(ui.board.pointer==ui.board.NONE)
		var final
		for samples in [1,30,60,120,240]:
			ui.board.handle_button(0,origin,true,false)
			for step in samples:
				ui.board.handle_motion(0,origin+Vector2(51,29)*step/samples)
			ui.board.handle_button(0,origin+Vector2(51,29),false,false)
			if final!=null: assert(final==ui.saved_aim)
			final=ui.saved_aim
		ui.board.handle_button(0,origin,true,false)
		ui.board.handle_motion(0,origin+Vector2(4,80))
		assert(ui.saved_aim!=final)
		ui.board.handle_button(0,origin,true,true)
		assert(ui.saved_aim==final)
		ui.hints.finish("kai")
		var restored=preload("res://app/hints.gd").new(ui.hints.path)
		assert(restored.seen("kai"))
		restored.reset()
		assert(not restored.seen("kai"))
		var r=ui.run
		Route.putt(r,Vector2(58,32))
		Route.putt(r,r.Hole.CUP)
		ui.play()
		await bounds("planning")
		ui.show_map()
		ui.map_view.select(3)
		await bounds("map")
		ui.mark_route()
		assert(ui.planned=="shop" and r.s.route=="")
		ui.choose("0")
		await bounds("kai")
		Route.putt(r,r.hole.cups.shop)
		ui.play()
		await bounds("shop")
		ui.compare("precision",0)
		await bounds("compare")
		ui.choose("precision")
		ui.choose("leave")
		await bounds("contract")
		ui.choose("zone.stroke")
		Route.putt(r,Vector2(62,11))
		Route.putt(r,r.hole.cups.fund)
		ui.play()
		await bounds("reward")
		ui.choose("decline")
		await bounds("boss")
		ui.equipment()
		await bounds("equipment")
		ui.pause_game()
		await bounds("pause")
		view.queue_free()
		await process_frame
	print("LAYOUT issues=",issues)
	quit(int(issues>0))
