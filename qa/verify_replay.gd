extends SceneTree

func _initialize():
	var args = OS.get_cmdline_user_args()
	if args.size()!=1:
		quit(2)
		return
	var report = JSON.parse_string(FileAccess.get_file_as_string(args[0]))
	var error = preload("res://app/chain_replay.gd").verify(report)
	print("REPLAY OK" if error=="" else error)
	quit(int(error!=""))
