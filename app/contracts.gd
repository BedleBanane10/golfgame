extends RefCounted

const CATALOG := preload("res://content/contracts/hafengruen.json")
var zone: Rect2
var offers: Dictionary = {}

func _init() -> void:
	var data = CATALOG.data
	if not data is Dictionary or not data.get("zone") is Array or data.zone.size() != 4:
		push_error("Invalid landing zone")
		return
	var bounds: Array = data.zone
	zone = Rect2(bounds[0], bounds[1], bounds[2], bounds[3])
	if not zone.has_area() or not data.get("offers") is Array:
		push_error("Invalid contract catalog")
		return
	for offer in data.offers:
		if not valid_offer(offer) or offers.has(offer.id):
			offers.clear()
			push_error("Invalid contract offer")
			return
		offers[offer.id] = offer

func valid_offer(offer: Variant) -> bool:
	if not offer is Dictionary or not offer.get("id") is String or offer.id.is_empty():
		return false
	if offer.get("reward") not in ["coins", "strokes"]:
		return false
	var amount = offer.get("amount")
	return typeof(amount) in [TYPE_INT, TYPE_FLOAT] and amount == floor(amount) and amount >= 1 and amount <= 9

func label(id: String) -> String:
	var offer: Dictionary = offers[id]
	return "+%d Münzen" % int(offer.amount) if offer.reward == "coins" else "+%d Schlag" % int(offer.amount)
