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
		ui.request_trial()
		await bounds("trial")
		ui.contracts("pilot")
		ui.begin("zone.coins")
		await bounds("first")
		ui.choose("boiler")
		ui.equipment()
		await bounds("bag")
		ui.prepare_buoy()
		await bounds("buoy")
		ui.equipment()
		ui.example_shot()
		await bounds("aim")
		assert(ui.run.trial.range_m == 85 and ui.board.power_fraction > 0.8)
		ui.strike()
		for frame in 400:
			if ui.run.s.phase=="HALT" and not ui.transient: break
			await process_frame
		assert(ui.run.s.phase=="HALT")
		await bounds("halt")
		ui.choose("chain")
		await bounds("maneuver")
		ui.choose("ability.rudder")
		await bounds("prepare")
		ui.choose("equip_buoy")
		await bounds("planning")
		ui.choose("0")
		ui.prepare_trial(100,1)
		await bounds("kai")
		ui.equipment()
		await bounds("equipped")
		view.queue_free()
		await process_frame
	print("LAYOUT issues=",issues)
	quit(int(issues>0))
