extends RefCounted
const Events = preload("res://app/chain_events.gd")
const DOCK_HINT = "2.5D · Oben Holz und Münzen · Unten Stein und Präzisionsfeld"
const ICONS = {"brake":"Ⅱ","boost":"»","core":"◆","jump":"↑","magnet":"⊕","steer":"↗"}

static func chain_play(ui):
	ui.clear()
	ui.screen = "game"
	var c = ui.run.chain
	ui.cr_buttons.clear()
	ui.cr_controls.clear()
	if ui.run.s.phase in ["VICTORY","DEFEAT"]:
		ui.screen = "chain"
		if ui.run.dock_pilot and not c.sandbox:
			ui.line("Abbruch" if ui.run.s.abandoned else ("Sieg" if ui.run.s.phase=="VICTORY" else "Niederlage"),25)
			if ui.run.job: ui.line(ui.run.job_text()+(" · +1 Marke enthalten" if ui.run.fulfilled() and ui.settled else ""))
			if ui.settled:
				ui.line("+%d Clubmarken · Clubkasse %d"%[ui.profile.reward(ui.run),ui.profile.balance()])
				ui.menu_button("Zum Clubhaus",ui.club_home)
			else:
				ui.line("Abschluss noch nicht bestätigt.")
				ui.menu_button("Speichern wiederholen",ui.retry_result)
			return
		ui.line((ui.Catalog.text("hud.holed") if c.sandbox else ui.Catalog.text("hud.win")) if ui.run.s.phase=="VICTORY" else ui.Catalog.text("hud.loss"),25)
		ui.line("%d Schläge · %d Münzen"%[ui.run.s.shots,ui.run.s.coins])
		ui.bar()
		if c.sandbox: ui.button(ui.Catalog.text("hud.again"),ui.chain_start.bind(ui.run.s.gear,c.skills))
		ui.button(ui.Catalog.text("ui.menu"),ui.chain_menu if c.sandbox else ui.menu)
		if ui.developer and ui.metrics_enabled and ui.run.s.rules==7: ui.button("Diagnose",ui.diagnose)
		return
	if ui.run.s.phase in ["CR_SHOP","CR_REWARD"]:
		ui.screen = "chain"
		ui.cr_offer(ui.offer_index)
		return
	ui.hud = ui.line("",15)
	ui.bar()
	ui.cr_meter.clear()
	ui.caption(ui.Catalog.text("hud.energy"))
	for i in int(c.cfg.capacity if ui.run.s.rules==5 else c.value("capacity")):
		var segment = ColorRect.new()
		segment.custom_minimum_size = Vector2(16,10)
		segment.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		ui.row.add_child(segment)
		ui.cr_meter.append(segment)
	ui.board = ui.Board.new()
	ui.board.hole = ui.run.hole
	ui.board.size_flags_vertical = Control.SIZE_EXPAND_FILL
	ui.column.add_child(ui.board)
	ui.cr_notice = ui.line(DOCK_HINT if ui.run.hole.ground else c.course.hint,14)
	if c.log_events and c.log_events.any(func(e): return e[Events.KIND]=="water"): ui.cr_notice.text = ui.Catalog.text("hud.water")
	if c.log_events.any(func(e): return e[Events.KIND]=="landing"): ui.cr_notice.text = ui.Catalog.text("hud.landing")
	if ui.bag_aim!=null:
		ui.saved_aim = ui.bag_aim
		ui.bag_aim = null
	elif not c.sandbox:
		ui.saved_aim = Vector2(rad_to_deg((ui.run.hole.cups.finish-ui.run.hole.ball).angle()),55.0)
	ui.bar()
	ui.angle = ui.slider(-180,180,ui.saved_aim.x,0)
	ui.power = ui.slider(1,100,ui.saved_aim.y,0)
	ui.action = ui.button(ui.Catalog.text("hud.shoot"),ui.strike)
	ui.cr_controls = [ui.angle,ui.power,ui.action,ui.button(ui.Catalog.text("ui.back"),ui.chain_menu if c.sandbox else ui.menu)]
	if ui.run.s.rules!=5: ui.cr_controls.append(ui.button(ui.Catalog.text("ui.bag"),ui.bag))
	ui.board.pull_started.connect(ui.begin_drag)
	ui.board.pull_finished.connect(ui.end_drag)
	ui.board.aim_changed.connect(ui.aim)
	ui.angle.value_changed.connect(ui.update_aim)
	ui.power.value_changed.connect(ui.update_aim)
	ui.bar()
	for id in c.skills:
		if ui.run.s.rules!=5 and id in c.off: continue
		var a = c.cfg.skills[id]
		var b = ui.button("",ui.chain_action.bind(id))
		b.tooltip_text = a.hint
		b.custom_minimum_size.x = 72
		b.add_theme_font_size_override("font_size",14)
		ui.cr_buttons[id] = b
	ui.update_aim(0)
	ui.chain_hud()

static func chain_action(ui,id):
	if ui.run.activate_ability(id):
		ui.chain_feedback()
		ui.chain_hud()

static func chain_hud(ui):
	var start = Time.get_ticks_usec()
	var c = ui.run.chain
	var rolling = ui.run.s.phase=="ROLLING"
	var n = c.energy if rolling else int(c.cfg.start if ui.run.s.rules==5 else c.value("start"))
	for i in ui.cr_meter.size():
		ui.cr_meter[i].color = Color("#63efd8") if i<n else Color("#345667")
	var meter = "%d/%d Energie"%[n,ui.cr_meter.size()]
	var info = "%.1f° · %.1f %%"%[ui.angle.value,ui.power.value]
	if rolling: info = "%.0f m/s"%ui.run.hole.velocity.length()
	var title = "%s  ·  %s  ·  %s  ·  %d Münzen"%[c.course.name,meter,info,ui.run.s.coins]
	if not c.sandbox: title += "  ·  %d Schläge"%ui.run.s.strokes
	if ui.run.job: title += "  ·  "+ui.run.job_text()
	if title!=ui.hud.text: ui.hud.text = title
	for id in ui.cr_buttons:
		var a = c.cfg.skills[id]
		var b = ui.cr_buttons[id]
		b.disabled = not c.can(ui.run.hole,id)
		var used = ui.run.s.rules==5 and rolling and c.uses.get(id,0)>=a.limit
		if b.text=="" or ui.run.s.rules==5: b.text = "%s %s %s"%[ICONS[a.get("handler",id)],a.name,"–" if used else str(int(a.cost))]
	if ui.run.s.rules==5 and c.window: ui.cr_notice.text = "Ziel erreicht! Jetzt Schub  ·  %.1f s"%(c.window/120.0)
	elif c.core: ui.cr_notice.text = "◆ %s aktiv  ·  %.1f s"%[c.cfg.skills.core.name,c.core/120.0]
	elif ui.cr_notice.text.begins_with("◆ ") or ui.cr_notice.text.begins_with("Ziel erreicht!"): ui.cr_notice.text = DOCK_HINT if ui.run.hole.ground else c.course.hint
	if ui.stats: ui.stats.measure("hud",start)
