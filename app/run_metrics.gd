extends RefCounted

const CAPACITY := 65536
var frames := PackedInt32Array()
var physics := PackedInt32Array()
var previous := 0
var start_ms := 0
var peak := 0
var initial := 0
var balls := 0
var contacts := 0
var frame_count := 0
var tick_count := 0

func _init():
	initial = int(OS.get_static_memory_usage())
	peak = initial
	start_ms = Time.get_ticks_msec()

func sample():
	var now := Time.get_ticks_usec()
	if previous and now-previous < 1000000:
		if frames.size()<CAPACITY: frames.append(now-previous)
		else: frames[frame_count%CAPACITY] = now-previous
		frame_count+=1
	if frame_count%60==0: peak = maxi(peak,OS.get_static_memory_usage())
	previous = now

func record(usec: int, active: int, hits: int):
	if physics.size()<CAPACITY: physics.append(usec)
	else: physics[tick_count%CAPACITY] = usec
	tick_count+=1
	balls = maxi(balls,active)
	contacts += hits

static func summary(values):
	if values.is_empty(): return "–"
	var series = values.duplicate()
	series.sort()
	return "%.3f / %.3f ms" % [series[ceili(series.size()*0.95)-1]/1000.0,series[ceili(series.size()*0.99)-1]/1000.0]

var timings := {"preview":[],"input":[],"hud":[],"map":[]}

func measure(id,start):
	var values = timings[id]
	if values.size()<CAPACITY: values.append(Time.get_ticks_usec()-start)

func report(build,key):
	return "\n".join(["Hafengrün · %s · Seed %s" % [build,key],
		"Start %d ms · %d Frames · %d Physikticks" % [start_ms,frame_count,tick_count],
		"Frame p95 / p99   "+summary(frames),
		"Physik p95 / p99   "+summary(physics),
		"Eingabe "+summary(timings.input)+" · HUD "+summary(timings.hud),
		"Vorschau "+summary(timings.preview)+" · Karte "+summary(timings.map),
		"Max. Kugeln %d · Kontakte %d" % [balls,contacts],
		"Godot-Speicher Start / Spitze %.1f / %.1f MiB" % [initial/1048576.0,peak/1048576.0] if initial else "Speichermessung nicht verfügbar"])
