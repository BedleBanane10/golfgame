extends RefCounted

const Hole := preload("res://app/hole.gd")
const PATH := "user://landing_contract.cfg"

static func save(hole: Hole, path: String = PATH) -> Error:
	if hole.state == Hole.State.ROLL:
		return ERR_INVALID_DATA
	var file := ConfigFile.new()
	file.set_value("hole", "v2", [hole.contract_id, hole.equipment.id, hole.ball, hole.strokes_taken,
		hole.strokes_left, hole.brake_ready, hole.paid, hole.coins, hole.state, hole.layout])
	var result := file.save(path + ".tmp")
	if result != OK:
		return result
	return DirAccess.rename_absolute(ProjectSettings.globalize_path(path + ".tmp"), ProjectSettings.globalize_path(path))

static func restore(path: String = PATH) -> Hole:
	var file := ConfigFile.new()
	if not FileAccess.file_exists(path) or file.load(path) != OK:
		return null
	var legacy := not file.has_section_key("hole", "v2")
	var s = file.get_value("hole", "v1" if legacy else "v2", [])
	if not s is Array or s.size() != (9 if legacy else 10):
		return null
	var layout = -1 if legacy else s[9]
	if not layout is int or layout < -1 or layout >= Hole.RAILS.size():
		return null
	var hole := Hole.new()
	if not s[0] is String or (s[0] != "" and not hole.contracts.offers.has(s[0])) or s[1] not in [Hole.GLOVE.id, Hole.REBOUND.id]:
		return null
	if not s[2] is Vector2 or not Rect2(Vector2.ZERO, Hole.SIZE).has_point(s[2]):
		return null
	if not s[3] is int or not s[4] is int or not s[5] is bool or not s[6] is bool or not s[7] is int or not s[8] is int:
		return null
	if (layout >= 0 and s[0] != "") or (s[0] == "" and s[6]):
		return null
	var offer: Dictionary = hole.contracts.offers.get(s[0], {"reward": "", "amount": 0})
	var bonus := int(offer.amount) if s[6] else 0
	if s[3] < 0 or s[4] < 0 or s[4] != Hole.STROKES - s[3] + (bonus if offer.reward == "strokes" else 0):
		return null
	if layout == -1 and s[7] != (bonus if offer.reward == "coins" else 0):
		return null
	if layout >= 0 and s[7] not in [0, int(hole.contracts.offers["zone.coins"].amount)]:
		return null
	if s[8] not in [Hole.State.AIM, Hole.State.HOLED, Hole.State.EMPTY]:
		return null
	if (s[8] == Hole.State.AIM and s[4] == 0) or (s[8] == Hole.State.EMPTY and s[4] != 0) or (s[1] == Hole.REBOUND.id and s[5]):
		return null
	hole.choose(Hole.GLOVE if s[1] == Hole.GLOVE.id else Hole.REBOUND)
	hole.layout = layout
	hole.contract_id = s[0]
	hole.ball = s[2]
	hole.strokes_taken = s[3]
	hole.strokes_left = s[4]
	hole.brake_ready = s[5]
	hole.paid = s[6]
	hole.coins = s[7]
	hole.state = s[8]
	return hole

static func clear(path: String = PATH) -> Error:
	if not FileAccess.file_exists(path):
		return OK
	return DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
