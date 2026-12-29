extends "res://app/player_profile.gd"

const RULES = {"VICTORY":3,"DEFEAT":1}
const SHED = {"id":"equipment_shed","price":2,"unlock":"float","name":"Schuppen","benefit":"Sprungball","requires":[]}
const UPGRADES = {
	"equipment_shed":SHED,
	"notice_board":{"id":"notice_board","price":2,"unlock":"jobs","name":"Schwarzes Brett","benefit":"Aufträge für +1 Marke","requires":[]},
	"workshop":{"id":"workshop","price":3,"unlock":"boost","name":"Werkstatt","benefit":"Standardball mit Schub","requires":[]}
}
var extended := true
var upgrades_enabled := false
signal changed(event: String, id: String)

func _init(file:="user://club-profile.v1",expanded:=true,approved:=false):
	extended = expanded
	upgrades_enabled = expanded or approved
	var target = ProjectSettings.globalize_path(file)
	var backup = target+".bak"
	var probe = ConfigFile.new()
	if FileAccess.file_exists(backup) and (not FileAccess.file_exists(target) or probe.load(target)!=OK or probe.get_sections().is_empty()):
		if probe.load(backup)!=OK or probe.get_value("club","version",0)!=1 or DirAccess.copy_absolute(backup,target+".restore")!=OK or DirAccess.rename_absolute(target+".restore",target)!=OK:
			writable = false
			warning = "Clubsicherung nicht lesbar."
			return
	if extended: super(file,"user://club-settings.cfg","user://club-hints.cfg")
	else: super(file)
	if not extended and writable and not config.has_section("club"): store()
	if not writable: return
	if config.get_value("club","version",0)!=1 or not balance() is int or balance()<0 or not repaired() is bool or not owned("notice_board") is bool or not owned("workshop") is bool:
		config.clear()
		writable = false
		warning = "Unbekannter Clubstand bleibt geschützt."

func store():
	if not writable: return false
	config.set_value("club","version",1)
	if not super.store(): return false
	if DirAccess.copy_absolute(path,path+".copy")!=OK or DirAccess.rename_absolute(path+".copy",path+".bak")!=OK:
		warning = "Club gespeichert, Sicherung fehlgeschlagen."
	return true

func balance():
	return config.get_value("club","tokens",0)

func repaired():
	return config.get_value("upgrades",SHED.id,false)

func available(ball):
	return ball!=SHED.unlock or repaired()

func owned(id):
	return config.get_value("upgrades",id,false)

func buy(id:="equipment_shed"):
	if not writable or not UPGRADES.has(id) or owned(id) or (not upgrades_enabled and id!=SHED.id): return false
	var item = UPGRADES[id]
	for required in item.requires:
		if not owned(required): return false
	var before = balance()
	if before<item.price: return false
	config.set_value("club","tokens",before-item.price)
	config.set_value("upgrades",id,true)
	if store():
		changed.emit("upgrade",id)
		return true
	config.set_value("club","tokens",before)
	config.erase_section_key("upgrades",id)
	return false

func set_boost(active):
	if not upgrades_enabled or not owned("workshop"): return false
	var old = config.get_value("club","boost",false)
	config.set_value("club","boost",active)
	if store(): return true
	config.set_value("club","boost",old)
	return false

func reward(run):
	if run.playback or run.s.abandoned or run.chain.sandbox or not RULES.has(run.s.phase): return 0
	var bonus = int(upgrades_enabled and owned("notice_board") and run.fulfilled())
	if run.s.phase=="DEFEAT" and run.s.course<=1 and run.hole.state!=run.hole.State.HOLED: return bonus
	return RULES[run.s.phase]+bonus

# The live coordinator calls this only after committing the terminal club save.
# Receipt, statistics and balance share one atomic profile replacement.
func complete(run,_receipt=true):
	if run.playback: return false
	if not run.dock_pilot: return not extended and super.complete(run)
	if not writable or run.chain.sandbox or not RULES.has(run.s.phase): return false
	if config.has_section_key("completed",run.run_id): return true
	var before = balance()
	var amount = reward(run)
	config.set_value("club","tokens",before+amount)
	if super.complete(run,{"amount":amount,"job":run.job,"bonus":int(upgrades_enabled and owned("notice_board") and run.fulfilled())}):
		changed.emit("result",run.run_id)
		return true
	config.set_value("club","tokens",before)
	return false
