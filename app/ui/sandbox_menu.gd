extends RefCounted

static func chain_menu(ui):
	ui.clear()
	ui.screen = "chain"
	ui.line("Sandbox · Test",21)
	var cfg = ui.Catalog.get_data()
	ui.bar()
	ui.button("3D-Labor",func(): preload("res://app/lab/lab.tscn").instantiate().open(ui))
	ui.button("‹",ui.cycle_course.bind(-1))
	ui.button(cfg.courses[ui.cr_index].name,ui.cycle_course.bind(1))
	ui.button("›",ui.cycle_course.bind(1))
	ui.select_ball(true)
	ui.bar()
	ui.button("Passiv · %d"%ui.cr_items.size(),ui.chain_items)
	ui.button("Konfiguration",ui.sandbox_options)
	if ui.sandbox_skills: ui.button("Test starten",ui.chain_start.bind(cfg.balls.keys()[ui.ball_index],ui.sandbox_skills))
	ui.button("Zurück",ui.chain_home)

static func sandbox_options(ui,index:=0):
	ui.clear()
	var cfg = ui.Catalog.get_data()
	var ids = cfg.skills.keys()+cfg.items.keys()
	index = wrapi(index,0,ids.size())
	var id = ids[index]
	ui.line("Sandbox · Testkonfiguration",21)
	ui.bar()
	for field in ["sandbox_seed","sandbox_coins","sandbox_strokes"]:
		var control = SpinBox.new()
		control.min_value = 1 if field=="sandbox_strokes" else 0
		control.max_value = 99 if field=="sandbox_strokes" else (99999 if field=="sandbox_coins" else 4294967295)
		control.value = ui.get(field)
		control.prefix = {"sandbox_seed":"Seed","sandbox_coins":"Münzen","sandbox_strokes":"Schläge"}[field]
		control.value_changed.connect(ui.set_sandbox_value.bind(field))
		ui.row.add_child(control)
	ui.bar()
	ui.button("‹",ui.sandbox_options.bind(index-1))
	ui.caption(ui.Stats.definition(id,cfg).name)
	ui.button("›",ui.sandbox_options.bind(index+1))
	ui.bar()
	var owned = ui.sandbox_skills if id in cfg.skills else ui.cr_items
	ui.button("Ablegen" if id in owned else "Ausrüsten",ui.sandbox_toggle.bind(owned,id,index))
	ui.button("Stufe %d"%ui.sandbox_levels.get(id,1),ui.sandbox_level.bind(id,index))
	ui.line("%d aktiv · %d passiv"%[ui.sandbox_skills.size(),ui.cr_items.size()])
	ui.bar()
	ui.button("Zurück",ui.chain_menu)

static func set_sandbox_value(ui,value,field):
	ui.set(field,int(value))

static func sandbox_toggle(ui,owned,id,index):
	if id in owned: owned.erase(id)
	elif not is_same(owned,ui.sandbox_skills) or owned.size()<3: owned.append(id)
	ui.sandbox_options(index)

static func sandbox_level(ui,id,index):
	ui.sandbox_levels[id] = ui.sandbox_levels.get(id,1)%3+1
	ui.sandbox_options(index)

static func chain_items(ui,index:=0):
	ui.clear()
	var cfg = ui.Catalog.get_data()
	var ids = cfg.items.keys()
	index = wrapi(index,0,ids.size())
	var id = ids[index]
	ui.line("Sandbox · Passive Ausrüstung",21)
	ui.bar()
	ui.button("‹",ui.chain_items.bind(index-1))
	ui.caption("%s  %d/%d"%[cfg.items[id].name,index+1,ids.size()])
	ui.button("›",ui.chain_items.bind(index+1))
	ui.line(ui.Stats.describe(id,ui.sandbox_levels.get(id,1),cfg))
	var state = {"ball":cfg.balls.keys()[ui.ball_index],"items":ui.cr_items.duplicate(),"off":[],"levels":ui.sandbox_levels}
	var before = ui.Stats.calculate(state,cfg)
	if id in ui.cr_items: state.items.erase(id)
	else: state.items.append(id)
	ui.show_diff(before,ui.Stats.calculate(state,cfg),cfg)
	ui.bar()
	ui.button("Ablegen" if id in ui.cr_items else "Ausrüsten",ui.toggle_sandbox.bind(id,index))
	ui.button("Fertig",ui.chain_menu)

static func toggle_sandbox(ui,id,index):
	if id in ui.cr_items: ui.cr_items.erase(id)
	else: ui.cr_items.append(id)
	ui.chain_items(index)

static func cycle_course(ui,delta):
	ui.cr_index = wrapi(ui.cr_index+delta,0,ui.Catalog.get_data().courses.size())
	ui.chain_menu()

static func chain_start(ui,id,skills):
	ui.run = ui.Run.new()
	var levels = {}
	for key in ui.cr_items+skills: levels[key] = ui.sandbox_levels.get(key,1)
	if ui.run.start_sandbox(id,skills,ui.cr_index,ui.cr_items,levels,ui.sandbox_seed,ui.sandbox_coins,ui.sandbox_strokes,skills.size()>3):
		ui.saved_aim = Vector2(rad_to_deg((ui.run.hole.cups.finish-ui.run.hole.ball).angle()),60)
		ui.chain_play()
