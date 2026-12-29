extends RefCounted

static func bag(ui,index:=0):
	if ui.screen=="game" and ui.board and ui.run.s.phase=="AIM": ui.bag_aim = ui.saved_aim
	ui.clear()
	ui.screen = "bag"
	var c = ui.run.chain
	var ids = c.skills+ui.run.s.items
	ui.line("Golfbag · %s · %d Münzen"%[c.cfg.balls[ui.run.s.gear].name,ui.run.s.coins],20)
	if ids:
		index = wrapi(index,0,ids.size())
		var id = ids[index]
		var item = ui.Stats.definition(id,c.cfg)
		var level = c.levels.get(id,1)
		ui.bar()
		ui.button("‹",ui.bag.bind(index-1))
		ui.caption("%s · Stufe %d  (%d/%d)"%[item.name,level,index+1,ids.size()])
		ui.button("›",ui.bag.bind(index+1))
		ui.line(ui.Stats.describe(id,level,c.cfg))
		var detail = ui.Catalog.text("bag.active")%item.cost if id in c.skills else (ui.Catalog.text("bag.special") if item.has("special") else ui.Catalog.text("bag.stats"))
		if item.has("values"): detail += " · %s %s"%[c.strength(id),item.unit]
		if id=="magnet": detail += " zusätzlich"
		ui.line(detail+(" · abgelegt" if id in c.off else " · ausgerüstet"),15)
		ui.bar()
		if ui.run.s.rules!=7 or id not in c.skills: ui.button(ui.Catalog.text("bag.equip") if id in c.off else ui.Catalog.text("bag.remove"),ui.bag_confirm.bind("on" if id in c.off else "off",id,index))
		if ui.run.s.phase=="CR_SHOP":
			if level<3 and id not in c.off: ui.button(ui.Catalog.text("bag.upgrade"),ui.bag_confirm.bind("upgrade",id,index))
			ui.button(ui.Catalog.text("bag.sell"),ui.bag_confirm.bind("sell",id,index))
	else: ui.line(ui.Catalog.text("bag.empty"))
	ui.bar()
	ui.button(ui.Catalog.text("ui.stats"),ui.stat_page)
	if ui.developer and ui.metrics_enabled and ui.run.s.rules==7: ui.button("Diagnose",ui.diagnose)
	ui.button(ui.Catalog.text("ui.back"),ui.chain_play)

static func bag_confirm(ui,op,id,index):
	var q = ui.run.chain.preview(op,id)
	if not q: return
	ui.clear()
	var title = {"upgrade":ui.Catalog.text("bag.upgrade"),"sell":ui.Catalog.text("bag.sell"),"off":ui.Catalog.text("bag.remove"),"on":ui.Catalog.text("bag.equip")}[op]
	ui.line(title+" · "+ui.Stats.definition(id,ui.run.chain.cfg).name,20)
	ui.describe_change(id,q)
	if q.cost: ui.line("%+d Münzen · Guthaben %d → %d"%[-q.cost,ui.run.s.coins,ui.run.s.coins-q.cost])
	ui.bar()
	ui.button(ui.Catalog.text("ui.confirm"),ui.commit_change.bind(op,id,index)).disabled = q.cost>ui.run.s.coins
	ui.button(ui.Catalog.text("ui.cancel"),ui.bag.bind(index))

static func commit_change(ui,op,id,index):
	if ui.run.chain_change(op,id):
		ui.save()
		ui.bag(index)
