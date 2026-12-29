extends RefCounted

const Run = preload("res://app/run.gd")
const CONTENT = 3
const CHAIN = "user://chain_reaction.v1"
const CLUB = "user://club-run.v1"
const PILOT = "user://dock_pilot.v1"
const NORMAL = "user://dock_normal.v1"
const FORMAT = 8
var blocked := false
var completed
var path: String
var experimental := false
var pilot := false
var warning := ""
var verified_digest := ""

func _init(file := "user://harbor.v3"):
	pilot = file in [PILOT,NORMAL,CLUB]
	experimental = file==CHAIN or pilot
	path = ProjectSettings.globalize_path(file)

func read(file: String):
	if not FileAccess.file_exists(file):
		return null
	var f := FileAccess.open(file,FileAccess.READ)
	if not f or f.get_length()<12 or f.get_length() > 524288 or f.get_32()!=f.get_length()-4:
		return null
	f.seek(0)
	var data = f.get_var(false)
	if not data is Array or data.size()<4 or not data[0] is int or not data[1] is int or not data[2] is Array:
		return null
	if data[0]>FORMAT or data[1]>7 or (data[0]==FORMAT and data.size()==5 and data[4]!=Run.Catalog.Plan.data.revision):
		if file==path:
			blocked = true
			warning = "Unbekannte Spielversion. Spielstand bleibt geschützt."
		return null
	if data.size()!=(5 if data[0]==FORMAT else 4): return null
	if experimental:
		if [data[0],data[1]] not in [[5,5],[6,6],[FORMAT,7]]: return null
		if data[2].size()>(13 if data[1]==5 else 512): return null
	elif data[0] == 3:
		if data[1] not in [1,2] or f.get_length()>65536 or data[2].size()>64:
			return null
	elif data[0] != 4 or data[1] not in [CONTENT,4] or data[2].size()>512:
		return null
	var run := Run.new()
	run.s.rules = data[1]
	for cmd in data[2]:
		if not cmd is Array or not run.replay(cmd):
			return null
	if run.dock_pilot!=pilot or run.history.is_empty() or not data[3] is Array or run.snapshot()!=data[3]:
		return null
	if file==path: verified_digest = FileAccess.get_sha256(path)
	return run

func resume():
	completed = null
	var run = read(path)
	if blocked: return null
	if run == null and (FileAccess.file_exists(path) or FileAccess.file_exists(path+".bak")):
		warning = "Spielstand beschädigt. Sicherung wird geprüft."
		run = read(path+".bak")
	if run: run.playback = false
	if run and run.s.phase in ["VICTORY","DEFEAT"]:
		completed = run
		return null
	return run

func archive_older_chain_saves() -> bool:
	for file in [path, path+".bak"]:
		var previous = read(file)
		if not previous or previous.s.rules>=7:
			continue
		var digest := FileAccess.get_sha256(file)
		var archive := "%s.regel-%d-%s" % [path, previous.s.rules, digest]
		if FileAccess.get_sha256(archive)==digest:
			continue
		if DirAccess.copy_absolute(file,archive)!=OK or FileAccess.get_sha256(archive)!=digest:
			return false
	return not blocked

func save(run) -> bool:
	if run.playback or run.dock_pilot!=pilot or experimental != (run.chain!=null) or (run.chain and run.chain.sandbox): return false
	if run.s.phase == "ROLLING" or run.history.is_empty():
		return false
	if FileAccess.file_exists(path) and verified_digest!=FileAccess.get_sha256(path): read(path)
	if blocked: return false
	var container = run.s.rules if experimental else (4 if run.s.rules>=3 else 3)
	var payload = [container,run.s.rules,run.history,run.snapshot()]
	if run.s.rules==7:
		payload[0] = FORMAT
		payload.append(Run.Catalog.Plan.data.revision)
	var tmp := path+".tmp"
	var f := FileAccess.open(tmp,FileAccess.WRITE)
	if not f or not f.store_var(payload):
		return false
	f.close()
	if FileAccess.file_exists(path):
		if (verified_digest!="" and verified_digest==FileAccess.get_sha256(path)) or read(path):
			if DirAccess.copy_absolute(path,path+".copy") != OK or DirAccess.rename_absolute(path+".copy",path+".bak") != OK:
				return false
		else:
			warning = "Defekte Datei separat gesichert."
			if DirAccess.rename_absolute(path,path+".corrupt-"+str(Time.get_ticks_usec())) != OK:
				return false
	if DirAccess.rename_absolute(tmp,path)!=OK: return false
	verified_digest = FileAccess.get_sha256(path)
	if run.s.phase in ["DEFEAT","VICTORY"]:
		# Never offer a backup from before the terminal shot as a live run.
		if DirAccess.copy_absolute(path,path+".copy") != OK: return false
		return DirAccess.rename_absolute(path+".copy",path+".bak")==OK
	return true
