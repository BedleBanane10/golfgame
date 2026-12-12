extends Node
var reduced := false
var vibration := true
var sounds := {}
var player := AudioStreamPlayer.new()
const PATH = "user://settings.cfg"

func _ready():
	var settings := ConfigFile.new()
	if settings.load(PATH)==OK:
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
	player.stream = sounds[hz]
	player.play()
	if vibration and hz in [170,95,990] and OS.get_name() in ["iOS","Android"]:
		Input.vibrate_handheld(25)

func store():
	var settings := ConfigFile.new()
	settings.set_value("ui","reduced",reduced)
	settings.set_value("ui","vibration",vibration)
	settings.save(PATH)

func _exit_tree():
	player.stop()
	player.stream = null
