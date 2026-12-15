extends Node
var reduced := false
var vibration := true
var sounds := {}
var profile
var volume := 100
const CUES = {"water":170,"switch":520,"blast":95,"bumper":330,"bank":330,"ability":520,"destroy":95,"coin":780,"energy":990,"precision":780,"miss":170,"cup":990,"hit":170}

func cue(kind):
	if kind in CUES: tone(CUES[kind])

var player := AudioStreamPlayer.new()
const PATH = "user://settings.cfg"

func _ready():
	var settings = profile.config if profile else ConfigFile.new()
	if profile or settings.load(PATH)==OK:
		var level = settings.get_value("ui","volume",100)
		if level is int: volume = clampi(level,0,100)
		reduced = settings.get_value("ui","reduced",false)==true
		vibration = settings.get_value("ui","vibration",true)==true
	player.max_polyphony = 4
	add_child(player)
	for hz in [170,330,95,520,780,990]:
		var sound := AudioStreamWAV.new()
		sound.mix_rate = 22050
		sound.format = AudioStreamWAV.FORMAT_16_BITS
		var data := PackedByteArray()
		data.resize(8820)
		for i in 4410:
			var t := i/22050.0
			var wave := sin(TAU*t*hz*(1.0-0.4*t))+0.3*sin(TAU*t*hz*2.02)
			data.encode_s16(i*2,int(9200*wave*exp(-26*t)*minf(t*600,1)))
		sound.data = data
		sounds[hz] = sound

func tone(hz):
	if DisplayServer.get_name()=="headless": return
	if volume:
		player.volume_db = linear_to_db(volume/100.0)
		player.stream = sounds[hz]
		player.play()
	if vibration and hz in [170,95,990] and OS.get_name() in ["iOS","Android"]:
		Input.vibrate_handheld(25)

func store():
	var settings = profile.config if profile else ConfigFile.new()
	settings.set_value("ui","volume",volume)
	settings.set_value("ui","reduced",reduced)
	settings.set_value("ui","vibration",vibration)
	if profile: profile.store()
	else: settings.save(PATH)

func _exit_tree():
	player.stop()
	player.stream = null
