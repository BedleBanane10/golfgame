extends RefCounted

static func cr_offer(ui,index):
	ui.clear()
	ui.screen = "chain"
	var s = ui.run.s
	var cfg = ui.run.chain.cfg
	var shop = s.phase=="CR_SHOP"
	var n = s.offers.size()-int("skip" in s.offers)
	if n<=0:
		ui.line(ui.Catalog.text("shop.empty"))
		ui.bar()
		ui.button("Weiter",ui.cr_pick.bind("skip"))
		return
	index = wrapi(index,0,n)
	ui.offer_index = index
	var id = s.offers[index]
	var data = cfg.items.get(id,cfg.balls.get(id,cfg.skills.get(id)))
	ui.line(ui.Catalog.text("shop.title")%s.coins if shop else ui.Catalog.text("reward.title"),22)
	var category = ui.Catalog.text("shop.change") if id in cfg.balls else (ui.Catalog.text("shop.skill") if id in cfg.skills else ui.Catalog.text("shop.item"))
	if s.rules==5 and id in cfg.items: category = ui.Catalog.text("shop.passive")
	if data.get("rare",false) or data.get("rarity","")=="rare": category += " · Selten"
	if data.get("special","")!="": category = ui.Catalog.text("shop.special")
	var heading = ui.line(category,15)
	if data.has("icon"):
		var texture = load("res://"+data.icon)
		if texture:
			var icon = TextureRect.new()
			icon.texture = texture
			icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			icon.custom_minimum_size = Vector2(20,20)
			heading.add_child(icon)
	ui.bar()
	ui.button("‹",ui.cr_offer.bind(index-1))
	ui.caption("%s   %d/%d"%[data.name,index+1,n])
	ui.button("›",ui.cr_offer.bind(index+1))
	var price = cfg.shop_price
	var swapping = s.rules==7 and ui.run.chain.Loadout.needs_swap(ui.run.chain,id)
	if swapping:
		price = ui.run.chain.Economy.price(ui.run.chain,id,"shop_price") if shop else 0
		ui.line(data.hint)
		ui.line(ui.Catalog.text("shop.full"),14)
	elif s.rules==5: ui.line(data.hint)
	else:
		var q = ui.run.chain.preview("buy" if shop else "take",id)
		price = q.cost
		ui.describe_change(id,q)
	ui.bar()
	var label = ui.Catalog.text("shop.buy",{"price":price}) if shop else ui.Catalog.text("ui.accept")
	var take = ui.button(label,ui.swap_view.bind(id) if swapping else ui.cr_pick.bind(id))
	take.disabled = shop and s.coins<price
	if shop or s.rules==7: ui.button(ui.Catalog.text("shop.skip" if shop else "reward.skip"),ui.cr_pick.bind("skip"))
	if s.rules!=5: ui.button(ui.Catalog.text("ui.bag"),ui.bag)
	ui.button(ui.Catalog.text("ui.menu"),ui.chain_home)

static func swap_view(ui,id,old_id:=""):
	ui.clear()
	ui.screen = "swap"
	var c = ui.run.chain
	var skill = c.cfg.skills[id]
	ui.line(ui.Catalog.text("bag.replace"),21)
	ui.line("%s · %d Energie · %s"%[skill.name,skill.cost,skill.hint],15)
	if old_id=="":
		for prev in c.skills:
			ui.bar()
			var a = c.cfg.skills[prev]
			ui.button("%s · Stufe %d · %d Energie"%[a.name,c.levels.get(prev,1),a.cost],ui.swap_view.bind(id,prev))
	else:
		var q = c.preview("buy" if ui.run.s.phase=="CR_SHOP" else "take",id,old_id)
		if not q: return ui.cr_offer(ui.offer_index)
		ui.line(ui.Catalog.text("bag.lost")%[c.cfg.skills[old_id].name,c.levels.get(old_id,1)]).modulate = Color("#ff947f")
		ui.line(ui.Catalog.text("bag.received")%skill.name).modulate = Color("#78ffe3")
		ui.line("Münzen %d → %d"%[ui.run.s.coins,ui.run.s.coins-q.cost])
		ui.bar()
		ui.button(ui.Catalog.text("ui.confirm"),ui.cr_pick.bind(id,old_id)).disabled = q.cost>ui.run.s.coins
	ui.bar()
	ui.button(ui.Catalog.text("ui.cancel"),ui.cr_offer.bind(ui.offer_index))

static func cr_pick(ui,id,old_id:=""):
	if ui.run.chain_choice(id,old_id):
		ui.offer_index = 0
		ui.save()
		ui.chain_play()

static func show_diff(ui,before,after,cfg):
	for key in before:
		var a = before[key].value
		var b = after[key].value
		if a==b: continue
		var text = ui.Stats.difference(key,a,b,cfg)
		if key=="luck": text += " · Selten %d → %d %%"%[ui.Stats.chance(a,cfg),ui.Stats.chance(b,cfg)]
		ui.line(text).modulate = Color("#78ffe3" if b>a else "#ff947f")

static func describe_change(ui,id,q):
	var c = ui.run.chain
	var item = ui.Stats.definition(id,c.cfg)
	var level = c.levels.get(id,1)
	ui.line(ui.Stats.describe(id,level,c.cfg))
	if id in c.cfg.balls:
		ui.line("Bisher · "+c.cfg.balls[ui.run.s.gear].hint,14)
		ui.line("%s → %s"%[c.cfg.balls[ui.run.s.gear].name,item.name])
	if item.has("values"):
		var old = c.strength(id) if (id in c.skills or id in ui.run.s.items) and id not in c.off else 0
		var next = ui.Stats.amount(id,q.state.levels.get(id,1),c.cfg) if (id in q.state.skills or id in q.state.items) and id not in q.state.off else 0
		var cost = " · %d Energie"%item.cost if id in c.cfg.skills else ""
		if id=="magnet":
			if old: old += c.value("radius")
			if next: next += q.stats.radius.value
		ui.line("%s → %s %s (%s%s)%s"%[old,next,item.unit,"+" if next>=old else "",next-old,cost]).modulate = Color("#78ffe3" if next>=old else "#ff947f")
	ui.show_diff(c.stats,q.stats,c.cfg)
