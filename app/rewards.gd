extends RefCounted

static func grant(s, event: String, coins: int, strokes: int) -> bool:
	if s.paid.has(event) or s.coins + coins < 0:
		return false
	var before = s.strokes
	s.paid[event] = true
	s.coins += coins
	s.strokes = mini(int(preload("res://content/economy.json").data.cap), s.strokes + strokes)
	s.event(event,coins,s.strokes-before)
	return true
