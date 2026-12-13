extends RefCounted
const Inventory = preload("res://app/inventory.gd")
var variant := {}
var offers := {}
var contracts := []
var attack: int

static func stream(key: int, name: String):
	var rng := RandomNumberGenerator.new()
	rng.seed = ("%d/%s" % [key,name]).sha256_text().left(15).hex_to_int()
	return rng

func _init(key: int, rules := 3):
	var layouts = stream(key,"layout")
	for name in ["yard","lagoon"]:
		variant[name] = layouts.randi_range(0,1)
	attack = stream(key,"boss").randi_range(0,1)
	var jobs = stream(key,"contracts")
	contracts = ["", "zone.stroke", "master" if jobs.randi_range(0,1) else "zone.coins"]
	var rewards = stream(key,"rewards")
	for room in ["SHOP","CHEST","REWARD"]:
		var pool = Inventory.Effects.passive_ids() if rules >= 3 else Inventory.PASSIVES.duplicate()
		var order = []
		while pool.size():
			order.append(pool.pop_at(rewards.randi_range(0,pool.size()-1)))
		offers[room] = order

func snapshot():
	return [variant,offers,contracts,attack]
