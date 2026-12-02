extends RefCounted

const PATH := "user://install_marker.cfg"

static func read(path: String = PATH) -> String:
	var config := ConfigFile.new()
	if config.load(path) != OK:
		return ""
	return str(config.get_value("probe", "original_build", ""))

static func keep(build: String, path: String = PATH) -> Error:
	# A new build must preserve the original token, including across relaunches.
	if not read(path).is_empty():
		return OK
	if FileAccess.file_exists(path):
		return ERR_FILE_CORRUPT
	var config := ConfigFile.new()
	config.set_value("probe", "original_build", build)
	var temporary := ProjectSettings.globalize_path(path + ".tmp")
	var result := config.save(temporary)
	if result != OK:
		return result
	return DirAccess.rename_absolute(temporary, ProjectSettings.globalize_path(path))
