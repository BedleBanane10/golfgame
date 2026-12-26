extends "res://tests/trial_ui.gd"

const Run = preload("res://app/run.gd")
const Repo = preload("res://app/save_repository.gd")
const Preview = preload("res://app/trajectory_preview.gd")
const Events = preload("res://app/chain_events.gd")
const ID = "00000000000000000000000000000060"
const UPPER = [Vector2(-62,0.85),Vector2(1.52,0.39)]
const LOWER = [Vector2(-2,0.39),Vector2(-17.94,0.73)]

func pilot(ball: String = "plain"):
	var run = Run.new()
	assert(run.start_foundation(ball,60,ID,true))
	return run

func settle(run):
	while run.s.phase=="ROLLING": run.tick()

func shot(run, command: Vector2):
	var before: int = run.s.strokes
	var shots: int = run.s.shots
	var direction := Vector2.from_angle(deg_to_rad(command.x))
	assert(run.shoot(direction,command.y))
	assert(not run.shoot(direction,command.y))
	assert(run.s.shots==shots+1 and run.s.strokes==before-1)
	settle(run)

func target(run, point: Vector2):
	var delta: Vector2 = point-run.hole.ball
	shot(run,Vector2(rad_to_deg(delta.angle()),sqrt(2*run.hole.drag*delta.length())/run.chain.value("power")))

func progression():
	var run = pilot()
	var saved = Repo.new("user://build60-test.tmp")
	saved.experimental = true
	saved.pilot = true
	var normal = Repo.new("user://build60-normal-test.tmp")
	normal.experimental = true
	var baseline = Run.new()
	assert(baseline.start_foundation("plain",60,ID) and not baseline.hole.ground)
	assert(normal.save(baseline))
	var baseline_hash := FileAccess.get_sha256(normal.path)
	assert(not normal.save(run) and not saved.save(baseline))
	shot(run,UPPER[0])
	assert(run.chain.gone.has("gold_a") and run.chain.gone.has("gold_b"))
	shot(run,UPPER[1])
	assert(run.s.phase=="CR_REWARD" and run.chain.energy==0 and run.s.coins==10)
	assert(saved.save(run))
	assert(normal.read(saved.path)==null)
	run = saved.resume()
	assert(run.dock_pilot and run.s.coins==10 and run.chain.energy==0)
	assert(run.chain_choice("eye") and run.s.phase=="CR_SHOP")
	assert(saved.save(run))
	run = saved.resume()
	assert(run.s.items==["eye"] and not run.s.offers.has("eye"))
	assert(run.chain_choice("generator"))
	assert(run.chain.route.current=="lock" and not run.hole.ground and run.chain.energy==0)
	assert(run.s.items==["eye","generator"] and run.s.coins==0 and run.s.strokes==6)
	assert(saved.save(run))
	run = saved.resume()
	assert(run.s.items==["eye","generator"] and run.s.strokes==6 and run.chain.value("capacity")==8)
	target(run,Vector2(56,40))
	assert(run.chain.gone.has("tor"))
	target(run,Vector2(135,40))
	assert(run.s.phase=="CR_REWARD")
	assert(run.chain_choice("skip") and run.chain_choice("skip"))
	assert(not run.hole.ground and run.chain.route.current=="yard")
	target(run,Vector2(70,11))
	target(run,Vector2(135,32))
	assert(run.s.phase=="VICTORY" and run.s.shots==6 and run.s.strokes==2)
	assert(saved.save(run) and saved.resume()==null and saved.completed.s.phase=="VICTORY")
	assert(FileAccess.get_sha256(normal.path)==baseline_hash)
	for repo in [saved,normal]:
		for suffix in ["",".bak"]: DirAccess.remove_absolute(repo.path+suffix)

func lower_and_loss():
	var run = pilot()
	shot(run,LOWER[0])
	assert(run.chain.gone.has("ziel") and run.s.coins==1)
	shot(run,LOWER[1])
	assert(run.s.phase=="CR_REWARD" and run.s.coins==8)
	run = pilot()
	for i in run.s.strokes:
		shot(run,Vector2(0,0.01))
	assert(run.s.phase=="DEFEAT" and run.s.strokes==0 and run.chain.energy==0 and run.s.shots==8)

func abilities():
	var cfg = Run.Catalog.get_data()
	for id in cfg.balls:
		var run = pilot(id)
		var skill: String = cfg.balls[id].start
		assert(run.shoot(Vector2.RIGHT,0.5))
		while not run.chain.can(run.hole,skill) and run.s.phase=="ROLLING": run.tick()
		var before: int = run.chain.energy
		assert(run.activate_ability(skill))
		var gained := 0
		for event in run.chain.log_events:
			if event[Events.KIND]=="energy": gained += int(event[Events.VALUE])
		assert(run.chain.energy==before-int(cfg.skills[skill].cost)+gained)
		assert(run.chain.log_events.back()[Events.KIND]=="ability")
		settle(run)
		assert(run.chain.energy==0 and run.s.shots==1)

func preview():
	var run = pilot()
	shot(run,LOWER[0])
	var before = run.snapshot().duplicate(true)
	var direction := Vector2(1,-0.3).normalized()
	var preview_result: Dictionary = Preview.predict(run.hole,direction,0.19)
	assert(run.snapshot()==before)
	assert(run.shoot(direction,0.19))
	var tick := 0
	while run.s.phase=="ROLLING":
		run.tick()
		if run.s.phase=="ROLLING" and tick%3==0:
			assert(run.hole.ball.distance_to(preview_result.path[tick/3+1])<0.001)
		tick += 1
	assert(run.hole.ball.distance_to(preview_result.point)<0.001)

func test():
	progression()
	lower_and_loss()
	abilities()
	preview()
	for dimensions in [Vector2i(640,360),Vector2i(780,360),Vector2i(640,480),Vector2i(1024,768)]:
		var view = SubViewport.new()
		view.size = dimensions
		root.add_child(view)
		ui = UI.instantiate()
		view.add_child(ui)
		await bounds("home")
		ui.pilot_menu()
		await bounds("pilot start")
		ui.run = pilot()
		ui.chain_play()
		await bounds("pilot HUD")
		var board = ui.board
		var start: Vector2 = board.get_global_rect().get_center()
		board.handle_button(0,start,true,false)
		board.handle_motion(0,start-Vector2(42,4))
		board.handle_button(0,start-Vector2(42,4),false,false)
		assert(ui.run.s.shots==0 and ui.run.s.phase=="AIM" and board.direction.x>0.9)
		ui.action.pressed.emit()
		assert(ui.run.s.shots==1 and ui.run.s.phase=="ROLLING")
		await bounds("rolling HUD")
		view.free()
	print("DOCK PILOT layout issues=",issues)
	quit(int(issues>0))
