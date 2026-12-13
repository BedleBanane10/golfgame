extends RefCounted

var key: int
var phase := "AIM"
var course := 1
var strokes := 8
var coins := 1
var shots := 0
var route := ""
var paid := {}
var gear := ""
var items := []
var offers := []
var layout := 0
var armor := true
var rescued := false

var rules := 3
var effects := {}
var extra_choice := false
var abandoned := false
var events := []
var boss_entry := 0

func event(id: String, coins_delta: int = 0, strokes_delta: int = 0):
	events.append({"id":id,"course":course,"coins":coins_delta,"strokes":strokes_delta})

func reserve():
	return strokes + int("ring" in items and not rescued)

func preparation():
	var count = reserve()
	var label = "Gute Reserve"
	if count < 2: label = "Reicht nicht für beide Phasen"
	elif count == 2: label = "Kein Fehlversuch möglich"
	elif count == 3: label = "Knapp"
	return "Öffnen → Einlochen · Mind. 2 · %d Schläge%s · %s" % [strokes," + Rettungsring" if count>strokes else "",label]
