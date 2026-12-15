extends RefCounted
# A node owns its successor. Offer RNG keys stay independent of dictionary order.
const Catalog = preload("res://app/content_catalog.gd")
var definition
var current:String
var node:Dictionary:
	get: return definition.nodes[current]

func _init(data=Catalog.Plan.data):
	definition = data
	current = data.start

func course_index(cfg):
	return cfg.course_ids.find(node.course)

func is_last_shop():
	var cursor = node
	while cursor.has("next"):
		cursor = definition.nodes[cursor.next]
		if cursor.type=="shop": return false
	return true

func advance(run):
	current = node.next
	var state = run.s
	state.offers = []
	match node.type:
		"finish": state.phase = "VICTORY"
		"shop","reward":
			var shop = node.type=="shop"
			state.phase = "CR_SHOP" if shop else "CR_REWARD"
			state.offers = run.chain.offers(shop)
		"course":
			state.course += 1
			run.hole = run.Hole.new()
			run.chain.configure(run.hole,course_index(run.chain.cfg))
			state.phase = "AIM"
