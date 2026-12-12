extends RefCounted
const PATH="user://harbor-hints.cfg"
const TIPS={
	"pull":"Gegen die Spielrichtung ziehen. Für kleine Korrekturen „Fein“ antippen.",
	"stop":"Ring = freier Stopp ohne Bremse. Die Zahl zeigt den freien Rollweg.",
	"bank":"Raute = erster Kontakt. Danach kann der Ball die Richtung ändern.",
	"cup":"Halbkreis = Lochkontakt. Tempo und Eintritt entscheiden.",
	"dynamic":"Schraffur = unsicherer Weg durch die bewegliche Kugel.",
	"brake":"Handschuh · Während des Rollens einmal pro Bahn bremsen.",
	"zone":"Für den Auftrag in der Zone anhalten. Durchrollen zählt nicht.",
	"master":"Beim Einlochen muss derselbe Schlag eine Bande berühren.",
	"coins":"Münzen nur im Shop am Kai ausgeben. Eine Reserve kostet 1 Münze.",
	"kai":"Das Loch entscheidet. Ein Plan auf der Karte markiert dein Ziel.",
	"fund":"Details antippen und vergleichen. Gewählte Änderungen bleiben dauerhaft.",
	"boss":"Erst die Platte aktivieren, dann mit einem neuen Schlag einlochen."
}
var config=ConfigFile.new()
var path=PATH

func _init(file=PATH):
	path=file
	config.load(path)

func seen(id):
	return config.get_value("seen",id,false)

func finish(id):
	if id!="" and not seen(id):
		config.set_value("seen",id,true)
		config.save(path)

func reset():
	config.clear()
	config.save(path)
