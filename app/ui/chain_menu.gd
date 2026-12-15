extends RefCounted

static func chain_home(ui):
	ui.clear()
	ui.screen = "chain"
	ui.line(ui.Catalog.text("menu.title"),23)
	var saved = ui.resume_chain()
	if ui.cr_repo.warning: ui.line(ui.cr_repo.warning,14)
	ui.bar()
	if saved: ui.button(ui.Catalog.text("ui.resume"),ui.resume_cr.bind(saved))
	if ui.metrics_enabled: ui.button("Sandbox",ui.chain_menu)
	ui.button(ui.Catalog.text("ui.menu"),ui.menu)
	if saved: ui.line(ui.Catalog.text("menu.warning") + (" · Regel %d"%saved.s.rules if saved.s.rules<7 else ""),14)
	else: ui.line(ui.Catalog.text("menu.start"),16)
	if not ui.cr_repo.blocked: ui.select_ball(false)

static func select_ball(ui,sandbox):
	var cfg = ui.Catalog.get_data()
	var id = cfg.balls.keys()[ui.ball_index]
	var a = cfg.balls[id]
	ui.bar()
	ui.button("‹",ui.cycle_ball.bind(-1,sandbox))
	ui.caption("Ball  %d / %d"%[ui.ball_index+1,cfg.balls.size()])
	ui.button("›",ui.cycle_ball.bind(1,sandbox))
	ui.line(a.hint)
	var skill = cfg.skills[a.start]
	ui.line("%s · %d Energie · %s"%[skill.name,skill.cost,skill.hint],14)
	ui.bar()
	ui.button(a.name+"  ·  "+skill.name,ui.chain_start.bind(id,[a.start]) if sandbox else ui.start_mini.bind(id))
	if sandbox: ui.button("Alle Fähigkeiten · Test",ui.chain_start.bind(id,cfg.skills.keys()))

static func cycle_ball(ui,delta,sandbox):
	ui.ball_index = wrapi(ui.ball_index+delta,0,ui.Catalog.get_data().balls.size())
	if sandbox: ui.chain_menu()
	else: ui.chain_home()

static func resume_cr(ui,saved):
	ui.run = saved
	ui.chain_play()

static func start_mini(ui,id):
	ui.run = ui.Run.new()
	if ui.run.start_foundation(id,randi()):
		ui.save()
		ui.chain_play()
