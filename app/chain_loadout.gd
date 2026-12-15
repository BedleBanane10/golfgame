extends RefCounted
const Stats = preload("res://app/chain_stats.gd")
const Economy = preload("res://app/chain_economy.gd")
const SLOTS = 3

static func needs_swap(c,id):
	return c.s.rules==7 and id in c.cfg.skills and c.skills.size()>=SLOTS

static func preview(c,op,id,replace_id):
	var cfg = c.cfg
	var s = c.s
	var state = c.loadout()
	var owned = id in state.items or id in state.skills
	var cost = 0
	var level = c.levels.get(id,1)
	match op:
		"take","buy":
			if id not in s.offers or id=="skip" or owned: return {}
			if id in cfg.skills:
				for skill in state.skills:
					if cfg.skills[id].get("handler",id)==cfg.skills[skill].get("handler",skill): return {}
			if op=="take" and s.phase!="CR_REWARD": return {}
			if op=="buy":
				if s.phase!="CR_SHOP": return {}
				cost = Economy.price(c,id,"shop_price")
			if needs_swap(c,id):
				var slot = state.skills.find(replace_id)
				if slot<0: return {}
				state.skills[slot] = id
				state.levels.erase(replace_id)
				state.off.erase(replace_id)
			elif replace_id!="": return {}
			elif id in cfg.skills: state.skills.append(id)
			elif id in cfg.items: state.items.append(id)
			elif id in cfg.balls: state.ball = id
			else: return {}
		"upgrade","sell","on","off":
			if c.s.rules==7 and id in cfg.skills and op in ["on","off"]: return {}
			if not owned or s.phase not in ["AIM","CR_SHOP","CR_REWARD"]: return {}
			if op=="upgrade":
				if level>=3 or id in state.off or s.phase!="CR_SHOP": return {}
				state.levels[id] = level+1
				cost = Economy.price(c,id,"upgrade_price")
			elif op=="sell":
				if s.phase!="CR_SHOP": return {}
				state.items.erase(id)
				state.skills.erase(id)
				state.levels.erase(id)
				state.off.erase(id)
				cost = Economy.price(c,id,"sell_price")
			elif op=="off" and id not in state.off: state.off.append(id)
			elif op=="on" and id in state.off: state.off.erase(id)
			else: return {}
		_: return {}
	return {"state":state,"cost":cost,"stats":Stats.calculate(state,cfg)}

static func apply(c,q):
	var s = c.s
	s.coins -= int(q.cost)
	s.gear = q.state.ball
	s.items = q.state.items
	c.skills = q.state.skills
	c.levels = q.state.levels
	c.off = q.state.off
	c.stats = q.stats
