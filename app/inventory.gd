extends RefCounted
const Rules = preload("res://content/economy.json")
const Rewards = preload("res://app/rewards.gd")
const Effects = preload("res://app/build_effects.gd")
const PASSIVES = ["cork","brass","net","compass","cash","ring"]

static func price(s,id):
	if s.phase!="SHOP": return 0
	return 2 if id=="cash" and s.rules==1 else int(Rules.data.stock[id][2])

static func values(gear,items,rules := 3):
	if rules >= 3:
		return Effects.modifiers(gear, Effects.compile(items))

	var stock = Rules.data.stock
	var wall = stock.hardened[3] if "hardened" in items else gear.wall_retention
	return {
		"wall":minf(0.99,wall+(stock.brass[3] if "brass" in items else 0.0)),
		"brake":stock.precision[3] if "precision" in items else gear.brake_retention,
		"drag":stock.cork[3] if "cork" in items else 1.0,
		"catch":stock.net[3] if "net" in items else 1.0
	}

static func useful(s,id):
	if id in s.items or (id=="cash" and s.phase=="REWARD"): return false
	if s.rules==1: return true
	if id in ["brass","hardened"]:
		var gear = preload("res://content/equipment/rebound_ball.tres") if s.gear=="rebound_ball" else preload("res://content/equipment/brake_glove.tres")
		return values(gear,s.items+[id],s.rules).wall-values(gear,s.items,s.rules).wall>=0.01999
	return true

static func offer(s, pool):
	s.offers = []
	for id in pool:
		if not useful(s,id): continue
		s.offers.append(id)
		if s.offers.size()==(3 if s.phase=="REWARD" and s.extra_choice else 2): break
	if s.phase=="SHOP":
		var gear_id = "precision" if s.gear=="brake_glove" else "hardened"
		if s.gear!="pilot" and useful(s,gear_id): s.offers.append(gear_id)
		s.offers.append("stroke")

static func take(s,id):
	if id not in s.offers or s.phase not in ["SHOP","CHEST","REWARD"]: return false
	var cost = price(s,id)
	if id=="stroke" and s.strokes>=Rules.data.cap: return false
	if not Rewards.grant(s,"item."+id,-cost,1 if id=="stroke" else 0): return false
	if id!="stroke": s.items.append(id)
	s.offers.erase(id)
	if s.rules>=2:
		for other in s.offers.duplicate():
			if not useful(s,other): s.offers.erase(other)
	return true

static func apply(s,hole):
	var base = hole.GLOVE if s.gear!="rebound_ball" else hole.REBOUND
	var v: Dictionary
	if s.rules >= 3:
		var effects = Effects.compile(s.items)
		if s is Object:
			s.effects = effects
		v = Effects.modifiers(base,effects)
	else:
		v = values(base,s.items,s.rules)
	hole.equipment = base.duplicate()
	hole.equipment.wall_retention = v.wall
	hole.equipment.brake_retention = v.brake
	hole.drag = hole.DRAG*v.drag
	hole.capture = hole.CAPTURE_SPEED*v.catch
	hole.compass = v.get("compass", "compass" in s.items)
	hole.legacy = s.rules==1
