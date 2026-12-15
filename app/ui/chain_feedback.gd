extends RefCounted
const Events = preload("res://app/chain_events.gd")

static func chain_feedback(ui):
	var c = ui.run.chain
	while ui.cr_seen<c.log_events.size():
		var e = c.log_events[ui.cr_seen]
		ui.cr_seen += 1
		ui.fx.cue(e[Events.KIND])
		if e[Events.KIND]=="rescue": ui.cr_notice.text = ui.Catalog.text("feedback.rescue")%[c.value("rescues")-c.used_rescues]
		if e[Events.KIND]=="energy": ui.cr_notice.text = ui.Catalog.text("feedback.energy")%e[Events.VALUE]
		if e[Events.KIND]=="ability": ui.cr_notice.text = c.cfg.skills[e[Events.SOURCE]].name+"  ·  −%d Energie"%c.cfg.skills[e[Events.SOURCE]].cost
		if e[Events.KIND]=="miss": ui.cr_notice.text = ui.Catalog.text("feedback.miss")
		if e[Events.KIND]=="coin": ui.cr_notice.text = ui.Catalog.text("feedback.coins")%e[Events.VALUE]
		if e[Events.KIND]=="switch": ui.cr_notice.text = ui.Catalog.text("feedback.switch")
		if e[Events.KIND]=="bumper": ui.cr_notice.text = ui.Catalog.text("feedback.bumper")
		if e[Events.KIND]=="amplify": ui.cr_notice.text = ui.Catalog.text("feedback.amplify")
