extends RefCounted
const German = preload("res://locales/de.json")
const Plan = preload("res://content/foundation/runs.json")
static var cached := {}

static func text(key:String, values:Dictionary={}) -> String:
	var translated = TranslationServer.translate(key)
	var result = German.data.get(key,key) if translated==key else str(translated)
	return result.format(values) if values else result

static func localize(entries):
	var result = entries.duplicate(true)
	for entry in result.values():
		for field in ["name","hint"]:
			if entry.has(field): entry[field] = text(entry[field])
	return result

static func get_data():
	if cached.is_empty():
		var data = preload("res://content/foundation/economy.json").data.duplicate(true)
		data.balls = localize(preload("res://content/foundation/balls.json").data)
		data.skills = localize(preload("res://content/foundation/abilities.json").data)
		data.items = localize(preload("res://content/foundation/items.json").data)
		data.stats = localize(preload("res://content/foundation/stats.json").data)
		var courses = localize(preload("res://content/foundation/courses.json").data)
		data.courses = courses.values()
		data.course_ids = courses.keys()
		data.strokes = Plan.data.strokes
		cached = data
	return cached
