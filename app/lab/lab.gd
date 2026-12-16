extends Node3D

const Course = preload("res://app/lab/course.gd")
const CREAM := Color("fff2d2")
const TEAL := Color("31e5c8")
var sim = Course.new()
var host
var cam := Camera3D.new()
var top := false
var ball
var shadow
var markers := {}
var dots := []
var hud := CanvasLayer.new()
var status := Label.new()
var meter := ProgressBar.new()
var row := HBoxContainer.new()
var header := HBoxContainer.new()
var slots := {}
var hit
var mode
var view
var owner_id := -3
var start := Vector2.ZERO
var shot := Vector3.ZERO
var frames := []
var physics := []
var last := 0
var metrics := ""

func open(ui):
	host = ui
	ui.hide()
	ui.process_mode = Node.PROCESS_MODE_DISABLED
	ui.get_parent().add_child(self)

func leave():
	if host:
		host.show()
		host.process_mode = Node.PROCESS_MODE_INHERIT
	queue_free()

func block(pos:Vector3,extent:Vector3,color:Color,round_shape:=false):
	var node := MeshInstance3D.new()
	if round_shape:
		node.mesh = SphereMesh.new()
	else:
		node.mesh = BoxMesh.new()
	node.scale = extent
	node.position = pos
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	if color.a<1:
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	node.material_override = mat
	add_child(node)
	return node

func button(parent,title,action,fill:=Color("125054")):
	var b := Button.new()
	b.text = title
	b.custom_minimum_size = Vector2(55,44)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.add_theme_font_size_override("font_size",14)
	b.add_theme_color_override("font_color",CREAM)
	for state in ["normal","hover","pressed","disabled"]:
		var style := StyleBoxFlat.new()
		style.bg_color = fill.darkened(0.4) if state in ["pressed","disabled"] else fill
		style.set_corner_radius_all(8)
		style.set_border_width_all(1)
		style.border_color = CREAM.darkened(0.55)
		b.add_theme_stylebox_override(state,style)
	b.pressed.connect(action)
	parent.add_child(b)
	return b

func _ready():
	add_child(cam)
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	var light := DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-55,-25,0)
	add_child(light)
	var env := Environment.new()
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color.WHITE
	env.ambient_light_energy = 0.58
	cam.environment = env
	for side in [-1,1]:
		block(Vector3(11.08*side,0.04,0),Vector3(0.16,0.88,8),CREAM)
		block(Vector3(0,0.04,4.08*side),Vector3(22,0.88,0.16),CREAM)
	block(Vector3(0,-0.21,0),Vector3(22,0.42,8),Color("778e91"))
	block(Vector3(1.5,0,2.75),Vector3(3,0.025,2.5),Color("107aa3"))
	for id in Course.TRACK:
		var area:Rect2 = Course.TRACK[id][0]
		var x := area.get_center().x
		var angle := atan(sim.grade(id))
		var deck = block(Vector3(x,sim.height(id,x),area.get_center().y),Vector3(area.size.x/cos(angle),0.09,area.size.y),Color("b3cac6aa") if id=="bridge" else Color("a7b3b2"))
		deck.rotation.z = angle
		deck.translate_object_local(Vector3(0,-0.5,0))
	block(Course.CUP,Vector3(0.8,0.06,0.8),Color("05222a"),true)
	block(Course.CUP+Vector3(0,0.85,0),Vector3(0.05,1.7,0.05),CREAM)
	block(Course.CUP+Vector3(0.42,1.55,0),Vector3(0.84,0.48,0.06),Color.CORAL)
	for id in Course.PICKUPS:
		markers[id] = block(Course.PICKUPS[id]+Vector3.UP*0.22,Vector3.ONE*0.43,Color.GOLD if id=="coin" else TEAL,true)
	for x in range(-10,11,2):
		block(Vector3(x,0.005,3.68),Vector3(0.055,0.018,0.3),CREAM)
	for id in ["ramp","slope"]:
		var area:Rect2 = Course.TRACK[id][0]
		for i in 4:
			var x := area.position.x+(i+0.5)*area.size.x/4
			var stripe = block(Vector3(x,sim.height(id,x)+0.01,area.get_center().y),Vector3(0.07,0.02,2.8),CREAM)
			stripe.rotation.z = atan(sim.grade(id))
	shadow = block(Vector3.ZERO,Vector3(0.45,0.02,0.45),Color("123c45"),true)
	ball = block(Vector3.ZERO,Vector3.ONE*Course.R*2,Color.WHITE,true)
	ball.material_override.no_depth_test = true
	for i in 8:
		var dot = block(Vector3.ZERO,Vector3.ONE*0.12,CREAM,true)
		dot.hide()
		dots.append(dot)
	add_child(hud)
	for control in [header,meter,status,row]: hud.add_child(control)
	button(header,"Zurück",leave)
	view = button(header,"Draufsicht",toggle)
	mode = button(header,"Ball",swap)
	button(header,"Neu",restart)
	meter.max_value = 6
	meter.show_percentage = false
	var style := StyleBoxFlat.new()
	style.bg_color = TEAL
	meter.add_theme_stylebox_override("fill",style)
	status.add_theme_font_size_override("font_size",12)
	status.add_theme_color_override("font_color",CREAM)
	status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	for id in Course.ACTIONS:
		slots[id] = button(row,{"jump":"Sprung","boost":"Schub","brake":"Bremse"}[id]+" · %d"%sim.cfg.skills[id].cost,use.bind(id))
	hit = button(row,"Abschlag",fire,Color("d54638"))
	get_viewport().size_changed.connect(layout)
	layout()
	refresh()

func layout():
	cancel()
	var s := get_viewport().get_visible_rect().size
	var w := minf(s.x-80,740)
	header.position = Vector2((s.x-w)/2,6)
	header.size = Vector2(w,44)
	row.position = Vector2(header.position.x,s.y-60)
	row.size = header.size
	status.position = row.position-Vector2(0,43)
	status.size = Vector2(w,34)
	meter.position = row.position-Vector2(0,9)
	meter.size = Vector2(w,6)
	cam.size = maxf(28*s.y/s.x,(9.0 if top else 8.0)*s.y/(s.y-170))
	cam.position = Vector3(0,30,0 if top else 23)
	cam.look_at(Vector3.ZERO,Vector3.FORWARD if top else Vector3.UP)
	cam.v_offset = -22*cam.size/s.y

func toggle():
	if owner_id!=-3: return
	top = not top
	view.text = "Schräg" if top else "Draufsicht"
	layout()

func swap():
	if owner_id==-3: sim.command("ball")

func restart():
	if owner_id!=-3: return
	sim = Course.new()
	cancel()

func use(id):
	if owner_id==-3: sim.command(id)

func fire():
	if owner_id==-3 and sim.command("hit",shot): cancel()

func cancel():
	owner_id = -3
	shot = Vector3.ZERO
	for dot in dots: dot.hide()

func _notification(what):
	if what in [NOTIFICATION_APPLICATION_FOCUS_OUT,NOTIFICATION_APPLICATION_PAUSED]: cancel()

func plane(point):
	return Plane(Vector3.UP,sim.p.y).intersects_ray(cam.project_ray_origin(point),cam.project_ray_normal(point))

func _input(e):
	if e.device==InputEvent.DEVICE_ID_EMULATION or sim.moving or sim.won: return
	var touch := e is InputEventScreenTouch or e is InputEventScreenDrag
	if not touch and not (e is InputEventMouseMotion or (e is InputEventMouseButton and e.button_index==1)): return
	var id:int = e.index if touch else -2
	var press := e is InputEventScreenTouch or e is InputEventMouseButton
	if owner_id==-3:
		if not press or not e.pressed or e.position.distance_to(cam.unproject_position(ball.position))>24: return
		cancel()
		owner_id = id
		start = e.position
	get_viewport().set_input_as_handled()
	if id!=owner_id: return
	var length:float = start.distance_to(e.position)
	if press and (e.canceled or (not e.pressed and length<=4)):
		cancel()
		return
	var screen := get_viewport().get_visible_rect().size
	var reach := clampf(minf(minf(start.x,screen.x-start.x),minf(start.y,screen.y-start.y))-8,44,145)
	shot = (plane(start)-plane(e.position)).normalized()*clampf((length-4)/(reach-4),0,1)
	if press and not e.pressed:
		owner_id = -3
		for dot in dots: dot.hide()
		return
	var ghost = Course.new()
	ghost.p = sim.p
	ghost.surface = sim.surface
	ghost.bank = sim.bank
	ghost.command("hit",shot)
	for dot in dots:
		for i in 4: ghost.step()
		dot.visible = ghost.moving
		dot.position = ghost.p+Vector3.UP*Course.R

func _physics_process(_dt):
	var before := Time.get_ticks_usec()
	sim.step()
	if sim.moving:
		physics.append((Time.get_ticks_usec()-before)/1000.0)
		if physics.size()>600: physics.pop_front()

func percentile(data):
	if data.is_empty(): return 0.0
	var ordered = data.duplicate()
	ordered.sort()
	return ordered[ceili(ordered.size()*0.95)-1]

func _process(_dt):
	var now := Time.get_ticks_usec()
	if last:
		frames.append((now-last)/1000.0)
		if frames.size()>300: frames.pop_front()
	last = now
	refresh()

func refresh():
	ball.position = sim.p+Vector3.UP*Course.R
	shadow.position = Vector3(sim.p.x,0.025,sim.p.z)
	for id in Course.TRACK:
		if Course.TRACK[id][0].has_point(Vector2(sim.p.x,sim.p.z)) and sim.height(id,sim.p.x)<=sim.p.y+0.01:
			shadow.position.y += sim.height(id,sim.p.x)
	shadow.visible = not sim.won
	for id in markers: markers[id].visible = not sim.taken.has(id)
	mode.text = "Abprall" if sim.bank else "Standard"
	mode.disabled = sim.moving or sim.won
	hit.disabled = shot.is_zero_approx() or owner_id!=-3 or sim.moving
	for id in slots: slots[id].disabled = not sim.allowed(id)
	meter.value = sim.energy
	var info = "Eingelocht!" if sim.won else ("Flug" if sim.surface=="air" else ("Rollt" if sim.moving else ("Ball ziehen" if shot.is_zero_approx() else "%d %%"%roundi(shot.length()*100))))
	if metrics.is_empty() or Engine.get_process_frames()%15==0:
		metrics = "%d FPS   ·   p95 %.1f / 16,7 ms   ·   Physik %.3f ms   ·   RAM %.1f MB"%[Engine.get_frames_per_second(),percentile(frames),percentile(physics),OS.get_static_memory_usage()/1e6]
	status.text = "%s   ·   Energie %d/6   ·   Münzen %d   ·   Schläge %d   ·   Tick %d\n%s"%[info,sim.energy,sim.coins,sim.strokes,sim.tick,metrics]
