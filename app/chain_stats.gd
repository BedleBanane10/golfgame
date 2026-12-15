extends RefCounted

const CFG = preload("res://content/chain.json")
const GROUPS = ["Energie","Ball und Kontrolle","Wirtschaft und Glück","Run und Schutz"]

static func definition(id,d=CFG.data):
	return d.items.get(id,d.skills.get(id,d.balls.get(id)))

static func amount(id,level,cfg=CFG.data):
	return definition(id,cfg).values[level-1]

static func chance(luck,cfg=CFG.data):
	return mini(100,cfg.rare_chance+luck*cfg.rare_per_luck)

# All modifiers are additive. Only the final total is rounded and clamped.
static func calculate(loadout,cfg=CFG.data):
	var result = {}
	for key in cfg.stats:
		var stat = cfg.stats[key]
		var total = stat.base
		var sources = []
		for id in [loadout.ball]+loadout.items:
			if id in loadout.off: continue
			var item = definition(id,cfg)
			var delta = item.get("mods",{}).get(key,0)*loadout.levels.get(id,1)
			if delta:
				sources.append([id,delta])
				total += delta
		result[key] = {"value":clampi(roundi(total),stat.min,stat.max),"sources":sources}
	result.start.value = mini(result.start.value,result.capacity.value)
	return result

static func price(base,discount):
	return maxi(1,floori(base*(100-discount)/100.0))

static func describe(id,level=1,cfg=CFG.data):
	var item = definition(id,cfg)
	if item.has("hint"): return item.hint
	var parts = []
	for key in item.mods:
		var stat = cfg.stats[key]
		parts.append("+%d%s %s"%[item.mods[key]*level,stat.unit,stat.name])
	return ", ".join(parts)

static func difference(key,before,after,cfg=CFG.data):
	var stat = cfg.stats[key]
	return "%s   %d → %d%s (%+d)"%[stat.name,before,after,stat.unit,after-before]
