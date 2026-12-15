extends RefCounted

static func stat_page(ui,group:=0):
	ui.clear()
	group = wrapi(group,0,ui.Stats.GROUPS.size())
	var c = ui.run.chain
	ui.bar()
	ui.button("‹",ui.stat_page.bind(group-1))
	ui.caption("Statistiken · "+ui.Stats.GROUPS[group])
	ui.button("›",ui.stat_page.bind(group+1))
	for key in c.stats:
		var stat = c.cfg.stats[key]
		if stat.group!=group: continue
		ui.bar()
		var total = c.value(key)
		var b = ui.button(ui.Stats.difference(key,stat.base,total,c.cfg),ui.stat_detail.bind(key))
		b.custom_minimum_size.x = 320
		if total>stat.base: b.add_theme_color_override("font_color",Color("#78ffe3"))
	if group==1:
		var skills = []
		for id in c.skills:
			if id not in c.off: skills.append("%s %s%s"%[c.cfg.skills[id].name,("+" if id=="magnet" else "")+str(c.strength(id)),c.cfg.skills[id].unit])
		if skills: ui.line(" · ".join(skills),14)
	if group==2: ui.line(ui.Catalog.text("stats.rare")%ui.Stats.chance(c.value("luck"),c.cfg))
	if group==3:
		ui.line(ui.Catalog.text("stats.spent")%c.used_rescues)
		if "scrap" in ui.run.s.items and "scrap" not in c.off: ui.line("Schatzsucher · +%d Münzen pro Kiste"%c.strength("scrap"))
	ui.bar()
	ui.button(ui.Catalog.text("ui.bag"),ui.bag)
	ui.button(ui.Catalog.text("ui.back"),ui.chain_play)

static func stat_detail(ui,key):
	ui.clear()
	var c = ui.run.chain
	var stat = c.cfg.stats[key]
	ui.line(stat.name,22)
	ui.line(stat.hint)
	ui.line(ui.Catalog.text("stats.base")%[stat.base,stat.unit])
	for source in c.stats[key].sources:
		ui.line("%s   %+d %s"%[ui.Stats.definition(source[0],c.cfg).name,source[1],stat.unit])
	ui.line(ui.Catalog.text("stats.total")%[c.value(key),stat.unit],19)
	if key=="luck": ui.line("%d %% + %d × %d %% = %d %%"%[c.cfg.rare_chance,c.value(key),c.cfg.rare_per_luck,ui.Stats.chance(c.value(key))])
	ui.bar()
	ui.button(ui.Catalog.text("ui.back"),ui.stat_page.bind(int(stat.group)))
