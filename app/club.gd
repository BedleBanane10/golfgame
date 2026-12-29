extends "res://app/player_profile.gd"

const RULES = {"VICTORY":3,"DEFEAT":1}
const SHED = {"id":"equipment_shed","price":2,"unlock":"float"}
signal changed(event: String, id: String)

func _init(file:="user://club-profile.v1"):
	var target = ProjectSettings.globalize_path(file)
	var backup = target+".bak"
	var probe = ConfigFile.new()
	if FileAccess.file_exists(backup) and (not FileAccess.file_exists(target) or probe.load(target)!=OK or probe.get_sections().is_empty()):
		if probe.load(backup)!=OK or probe.get_value("club","version",0)!=1 or DirAccess.copy_absolute(backup,target+".restore")!=OK or DirAccess.rename_absolute(target+".restore",target)!=OK:
			writable = false
			warning = "Clubsicherung nicht lesbar."
			return
	super(file,"user://club-settings.cfg","user://club-hints.cfg")
	if not writable: return
	if config.get_value("club","version",0)!=1 or not balance() is int or balance()<0 or not repaired() is bool:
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

func buy():
	if not writable or repaired() or balance()<SHED.price: return false
	var before = balance()
	config.set_value("club","tokens",before-SHED.price)
	config.set_value("upgrades",SHED.id,true)
	if store():
		changed.emit("upgrade",SHED.id)
		return true
	config.set_value("club","tokens",before)
	config.erase_section_key("upgrades",SHED.id)
	return false

func reward(run):
	if run.s.abandoned or run.chain.sandbox: return 0
	if run.s.phase=="DEFEAT" and run.s.course<=1 and run.hole.state!=run.hole.State.HOLED: return 0
	return RULES.get(run.s.phase,0)

# The live coordinator calls this only after committing the terminal club save.
# Receipt, statistics and balance share one atomic profile replacement.
func complete(run):
	if not writable or not run.dock_pilot or run.chain.sandbox or not RULES.has(run.s.phase): return false
	if config.has_section_key("completed",run.run_id): return true
	var before = balance()
	config.set_value("club","tokens",before+reward(run))
	if super.complete(run):
		changed.emit("result",run.run_id)
		return true
	config.set_value("club","tokens",before)
	return false
