extends RefCounted

const Catalog = preload("res://content/builds.json")
const Economy = preload("res://content/economy.json")
const Rewards = preload("res://app/rewards.gd")

# Definition order is part of the seeded offer pool. Execution order is independent.
static func passive_ids() -> Array:
	var ids := []
	for entry in Catalog.data.definitions:
		if entry.kind == "item":
			ids.append(entry.id)
	return ids

static func compile(items: Array, definitions: Array = Catalog.data.definitions, stock: Dictionary = Economy.data.stock) -> Dictionary:
	var events := {}
	var selected := {}
	for entry in definitions:
		if entry.id in items:
			selected[entry.id] = entry
	var ids := selected.keys()
	ids.sort()
	for kind in ["upgrade", "item"]:
		for id in ids:
			var entry = selected[id]
			if entry.kind != kind:
				continue
			for rule in entry.rules:
				if not events.has(rule.on):
					events[rule.on] = []
				events[rule.on].append({"op":rule.op, "amount":stock[id][3], "once":rule.get("once","")})
	return events

static func modifiers(gear, events: Dictionary) -> Dictionary:
	var result := {"wall":gear.wall_retention, "brake":gear.brake_retention,
		"drag":1.0, "catch":1.0, "compass":false}
	for effect in events.get("equip", []):
		match effect.op:
			"set_wall": result.wall = effect.amount
			"set_brake": result.brake = effect.amount
			"add_wall": result.wall += effect.amount
			"multiply_drag": result.drag *= effect.amount
			"multiply_capture": result.catch *= effect.amount
			"show_bank": result.compass = true
			_: assert(false, "Unknown equipment effect")
	result.wall = minf(0.99, result.wall)
	return result

static func trigger(s, event: String) -> bool:
	var applied := false
	for effect in s.effects.get(event, []):
		if effect.op == "grant_stroke" and Rewards.grant(s, effect.once, 0, int(effect.amount)):
			applied = true
	return applied

static func chain_ops(items:Array, definitions:Dictionary) -> Dictionary:
	var ops = {}
	for id in items:
		if definitions.has(id):
			var rule = definitions[id]
			ops[rule.op] = rule.on
	return ops
