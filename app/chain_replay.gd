extends RefCounted

const Run = preload("res://app/run.gd")
const FORMAT = 1

static func export_report(run,metrics,build):
	var report = {"format":FORMAT,"engine":Engine.get_version_info().string,"build":build,
		"rules":run.s.rules,"revision":int(Run.Catalog.Plan.data.revision),
		"seed":run.chain.seed_id,"loadout":run.chain.loadout(),"metrics":metrics,
		"node":run.chain.route.current if run.chain.route else "sandbox"}
	if run.chain.sandbox:
		report.course = run.chain.cfg.course_ids[run.s.course-1]
		return report
	# Variant encoding preserves Vector2 and the int/float distinction in commands.
	report.commands = Marshalls.raw_to_base64(var_to_bytes(run.history))
	report.checks = run.checks
	return report

static func verify(report):
	if not report is Dictionary or report.get("format")!=FORMAT or report.get("rules")!=7 or report.get("revision")!=Run.Catalog.Plan.data.revision or report.get("engine")!=Engine.get_version_info().string:
		return "Inkompatible Version"
	if not report.get("commands") is String or report.commands.length()>700000 or not report.get("checks") is Array:
		return "Fehlendes Replay"
	var commands = bytes_to_var(Marshalls.base64_to_raw(report.commands))
	if not commands is Array or commands.is_empty() or commands.size()>512 or commands.size()!=report.checks.size():
		return "Ungültige Kommandos"
	var run = Run.new()
	run.s.rules = 7
	run.tracing = true
	for i in commands.size():
		if not commands[i] is Array or not run.replay(commands[i]) or run.checks.size()!=i+1:
			return "Ungültiges Kommando %d · Schlag %d · Tick %d"%[i,run.s.shots,run.ticks]
		if run.checks[i]!=report.checks[i]:
			return "Kommando %d · Schlag %d · Tick %d · %s · erwartet %s · erhalten %s"%[i,run.s.shots,run.ticks,run.s.phase,report.checks[i],run.checks[i]]
	return ""
