extends RefCounted

static func grant(s, event: String, coins: int, strokes: int) -> bool:
	if s.paid.has(event) or s.coins + coins < 0:
		return false
	s.paid[event] = true
	s.coins += coins
	s.strokes = mini(12, s.strokes + strokes)
	return true
