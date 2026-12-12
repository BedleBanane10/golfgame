extends RefCounted
const Rules = preload("res://content/economy.json")
const Rewards = preload("res://app/rewards.gd")
const PASSIVES = ["cork","brass","net","compass","cash","ring"]

static func offer(s, pool):
	s.offers = []
	for id in pool:
		if id in s.items or (id=="cash" and s.phase=="REWARD"): continue
		s.offers.append(id)
		if s.offers.size()==2: break
	if s.phase=="SHOP":
		s.offers.append("precision" if s.gear=="brake_glove" else "hardened")
		s.offers.append("stroke")

static func take(s,id):
	if id not in s.offers or s.phase not in ["SHOP","CHEST","REWARD"]: return false
	var cost := int(Rules.data.stock[id][2]) if s.phase=="SHOP" else 0
	if id=="stroke" and s.strokes>=Rules.data.cap: return false
	if not Rewards.grant(s,"item."+id,-cost,1 if id=="stroke" else 0): return false
	if id!="stroke": s.items.append(id)
	s.offers.erase(id)
	return true

static func apply(s,hole):
	var stock = Rules.data.stock
	hole.equipment = hole.equipment.duplicate()
	if "precision" in s.items: hole.equipment.brake_retention = stock.precision[3]
	if "hardened" in s.items: hole.equipment.wall_retention = stock.hardened[3]
	if "cork" in s.items: hole.drag *= stock.cork[3]
	if "net" in s.items: hole.capture *= stock.net[3]
	if "brass" in s.items: hole.equipment.wall_retention = minf(0.99,hole.equipment.wall_retention+stock.brass[3])
	hole.compass = "compass" in s.items
