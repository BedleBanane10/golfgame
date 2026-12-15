extends "res://tests/trial_ui.gd"

func test():
	for dimensions in [Vector2i(640,360),Vector2i(780,360),Vector2i(640,480),Vector2i(1024,768)]:
		var view = SubViewport.new()
		view.size = dimensions
		root.add_child(view)
		ui = UI.instantiate()
		view.add_child(ui)
		ui.chain_home()
		await bounds("start")
		ui.chain_menu()
		await bounds("sandbox")
		ui.sandbox_options()
		await bounds("configuration")
		ui.chain_items()
		await bounds("passives")
		var data = preload("res://content/chain.json").data
		ui.cr_items = data.items.keys()
		ui.chain_start("magnetic",data.skills.keys())
		await bounds("six skills")
		ui.bag()
		await bounds("bag")
		for group in 4:
			ui.stat_page(group)
			await bounds("group %d"%group)
		for key in data.stats:
			ui.stat_detail(key)
			await bounds(key)
		ui.run.s.phase = "CR_SHOP"
		ui.run.s.offers = ui.run.chain.offers(true)
		ui.cr_offer(0)
		await bounds("shop")
		ui.bag_confirm("upgrade","fine",0)
		await bounds("luck")
		ui.bag_confirm("sell","boost",0)
		await bounds("sale")
		ui.run = ui.Run.new()
		assert(ui.run.start_foundation("bank",1))
		ui.run.chain.skills = ["brake","core","boost"]
		ui.run.s.phase = "CR_REWARD"
		ui.run.s.offers = ["magnet"]
		var before = ui.run.snapshot().duplicate(true)
		ui.cr_offer(0)
		await bounds("fourth")
		ui.swap_view("magnet")
		await bounds("choose")
		ui.swap_view("magnet","core")
		await bounds("confirm")
		ui.cr_offer(0)
		assert(ui.run.snapshot()==before)
		ui.run.s.offers = []
		ui.cr_offer(0)
		await bounds("empty")
		ui.profile_view()
		await bounds("profile")
		view.queue_free()
		await process_frame
	print("Chain layout issues=",issues)
	quit(int(issues>0))
