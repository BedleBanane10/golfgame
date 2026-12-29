extends RefCounted

const PATH = "user://profile.v1"
var path:String
var config := ConfigFile.new()
var totals := {"runs":0,"wins":0,"losses":0,"shots":0,"coins":0,"balls":{}}
var writable := true
var warning := ""

func _init(file:=PATH, settings:="user://settings.cfg", hints:="user://harbor-hints.cfg"):
	path = ProjectSettings.globalize_path(file)
	if FileAccess.file_exists(path):
		if config.load(path)==OK and config.get_value("profile","version",0)==1:
			var saved = config.get_value("profile","totals",null)
			if valid(saved):
				totals = saved
				return
		writable = false
		warning = "Profil nicht lesbar. Datei bleibt erhalten."
		config.clear()
		return
	var old := ConfigFile.new()
	if old.load(settings)==OK:
		for key in ["vibration","reduced"]:
			if old.has_section_key("ui",key): config.set_value("ui",key,old.get_value("ui",key)==true)
	old.clear()
	if old.load(hints)==OK and old.has_section("seen"):
		for id in old.get_section_keys("seen"): config.set_value("seen",id,old.get_value("seen",id)==true)
	config.set_value("ui","language","de")
	store()

func valid(data):
	if not data is Dictionary or not data.get("balls") is Dictionary: return false
	for key in ["runs","wins","losses","shots","coins"]:
		if not data.get(key) is int or data[key]<0: return false
	for record in data.balls.values():
		if not record is Dictionary or not record.get("wins") is int or not record.get("runs") is int: return false
	return true

func store():
	if not writable: return false
	config.set_value("profile","version",1)
	config.set_value("profile","totals",totals)
	if config.save(path+".tmp")!=OK or DirAccess.rename_absolute(path+".tmp",path)!=OK:
		warning = "Profil konnte nicht gespeichert werden."
		return false
	warning = ""
	return true

# Called only by the live save coordinator, never from simulation or replay.
func complete(run,receipt=true):
	if not run or run.s.rules!=7 or run.chain.sandbox or run.s.phase not in ["VICTORY","DEFEAT"]: return false
	if config.has_section_key("completed",run.run_id): return true
	var before = totals.duplicate(true)
	var won = run.s.phase=="VICTORY"
	totals.runs += 1
	totals["wins" if won else "losses"] += 1
	totals.shots += run.s.shots
	for event in run.s.events: totals.coins += maxi(0,event.coins)
	var ball = run.history[0][1]
	var record = totals.balls.get(ball,{"runs":0,"wins":0})
	record.runs += 1
	record.wins += int(won)
	totals.balls[ball] = record
	config.set_value("completed",run.run_id,receipt)
	if store(): return true
	totals = before
	config.erase_section_key("completed",run.run_id)
	return false
