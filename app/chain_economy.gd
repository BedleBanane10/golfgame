extends RefCounted
const Stats = preload("res://app/chain_stats.gd")

static func price(c,id,field):
	var item = Stats.definition(id,c.cfg)
	var base = item.get(field,c.cfg[field])
	if field=="sell_price": return -int(base)
	return Stats.price(base,c.value("discount"))

static func is_rare(item):
	return item.get("rarity","common")=="rare" or item.get("rare",false)

static func offers(c,shop):
	var cfg = c.cfg
	var s = c.s
	var final_shop = c.route.is_last_shop() if c.route else s.course==cfg.courses.size()-2
	var rng = RandomNumberGenerator.new()
	rng.seed = c.seed_id + (int(c.route.node.get("roll",0)) if c.route else s.course*2 + int(shop))
	var result = []
	if shop:
		for id in cfg.balls:
			if id!=s.gear: result.append(id)
	var handlers = []
	for id in c.skills: handlers.append(cfg.skills[id].get("handler",id))
	for id in cfg.skills:
		if cfg.skills[id].get("handler",id) not in handlers: result.append(id)
	var rare = []
	var common = []
	for id in cfg.items:
		if id in s.items: continue
		if shop and final_shop and not cfg.items[id].get("last_shop",true): continue
		if not c.route and id=="fine" and shop and final_shop: continue
		if is_rare(cfg.items[id]): rare.append(id)
		else: common.append(id)
	var pool = rare if rng.randi_range(1,100)<=Stats.chance(c.value("luck"),cfg) and not rare.is_empty() else common
	if pool: result.push_front(pool.pop_at(rng.randi_range(0,pool.size()-1)))
	for i in mini(3,common.size()):
		result.append(common.pop_at(rng.randi_range(0,common.size()-1)))
	if shop: result.append("skip")
	return result
