extends RefCounted

const Run = preload("res://app/run.gd")
const CONTENT = 3
const CHAIN = "user://chain_reaction.v1"
var path: String
var experimental := false
var warning := ""
var verified_digest := ""

func _init(file := "user://harbor.v3"):
	experimental = file==CHAIN
	path = ProjectSettings.globalize_path(file)

func read(file: String):
	if not FileAccess.file_exists(file):
		return null
	var f := FileAccess.open(file,FileAccess.READ)
	if not f or f.get_length()<12 or f.get_length() > 524288 or f.get_32()!=f.get_length()-4:
		return null
	f.seek(0)
	var data = f.get_var(false)
	if not data is Array or data.size()!=4 or not data[0] is int or not data[1] is int or not data[2] is Array:
		return null
	if experimental:
		if data[0]!=data[1] or data[1] not in [5,6]: return null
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
	if run.history.is_empty() or not data[3] is Array or run.snapshot()!=data[3]:
		return null
	if file==path: verified_digest = FileAccess.get_sha256(path)
	return run

func resume():
	var run = read(path)
	if run == null and (FileAccess.file_exists(path) or FileAccess.file_exists(path+".bak")):
		warning = "Spielstand beschädigt. Sicherung wird geprüft."
		run = read(path+".bak")
	if run and run.s.phase in ["VICTORY","DEFEAT"]:
		return null
	return run

func save(run) -> bool:
	if experimental != (run.chain!=null) or (run.chain and run.chain.sandbox): return false
	if run.s.phase == "ROLLING" or run.history.is_empty():
		return false
	var tmp := path+".tmp"
	var f := FileAccess.open(tmp,FileAccess.WRITE)
	if not f or not f.store_var([run.s.rules if experimental else (4 if run.s.rules >= 3 else 3),run.s.rules,run.history,run.snapshot()]):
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
