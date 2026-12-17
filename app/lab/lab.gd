extends Node3D

const Course = preload("res://app/lab/course.gd")
const Coast = preload("res://app/lab/coast.gd")
const CREAM := Color("fff2d2")
const TEAL := Color("31e5c8")
var sim = Course.new()
var host
var cam := Camera3D.new()
var coast := Coast.new()
var ball
var hidden_ball := Label.new()
var markers := {}
var dots := []
var hud := CanvasLayer.new()
var variant:Button
var status := Label.new()
var meter := ProgressBar.new()
var row := HBoxContainer.new()
var header := HBoxContainer.new()
var slots := {}
var hit
var mode
var owner_id := -3
var start := Vector2.ZERO
var shot := Vector3.ZERO
var frames := []
var physics := []
var last := 0
var metrics := ""
var occlusion_dirty := true
var occlusion_position := Vector3.ZERO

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
	cam.position = Vector3(3.6,25,24)
	cam.look_at(Vector3.ZERO)
	var light := DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-58,-32,0)
	light.light_color = Color("fff0d8")
	light.light_energy = 0.72
	light.shadow_enabled = true
	light.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	light.directional_shadow_max_distance = 65.0
	light.shadow_bias = 0.15
	light.shadow_normal_bias = 1.1
	add_child(light)
	var env := Environment.new()
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("afcfcd")
	env.ambient_light_energy = 0.50
	cam.environment = env
	add_child(coast)
	coast.build(sim)
	for id in Course.PICKUPS:
		var at:Vector3 = Course.PICKUPS[id]+Vector3.UP*0.22
		markers[id] = coast.sphere(at,0.19,Color("edb853") if id=="coin" else TEAL)
	ball = coast.sphere(Vector3.ZERO,Course.R,Color("fffbec"))
	ball.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for i in 8:
		var dot = coast.sphere(Vector3.ZERO,0.06,CREAM)
		dot.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		dot.hide()
		dots.append(dot)
	add_child(hud)
	for control in [hidden_ball,header,meter,status,row]: hud.add_child(control)
	hidden_ball.text = "◎"
	hidden_ball.add_theme_font_size_override("font_size",25)
	hidden_ball.add_theme_color_override("font_color",CREAM)
	hidden_ball.add_theme_color_override("font_outline_color",Color("244541"))
	hidden_ball.add_theme_constant_override("outline_size",6)
	hidden_ball.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hidden_ball.hide()
	button(header,"Zurück",leave)
	var title := Label.new()
	title.text = "Visual Lab"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_font_size_override("font_size",16)
	title.add_theme_color_override("font_color",CREAM)
	header.add_child(title)
	variant = button(header,"Böden",switch_course)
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
	var plate := StyleBoxFlat.new()
	plate.bg_color = Color("164341eb")
	plate.set_corner_radius_all(6)
	status.add_theme_stylebox_override("normal",plate)
	for id in Course.ACTIONS:
		slots[id] = button(row,{"jump":"Sprung","boost":"Schub","brake":"Bremse"}[id]+" · %d"%sim.cfg.skills[id].cost,use.bind(id))
	hit = button(row,"Abschlag",fire,Color("d54638"))
	get_viewport().size_changed.connect(layout)
	layout()
	refresh()

func layout():
	owner_id = -3
	occlusion_dirty = true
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
	cam.size = maxf(27.8*s.y/s.x,8.8*s.y/maxf(1.0,s.y-144))
	cam.v_offset = -26*cam.size/s.y

func swap():
	if owner_id==-3 and sim.command("ball") and not shot.is_zero_approx(): preview()

func switch_course():
	if owner_id!=-3 or sim.moving: return
	sim = Course.new(not sim.trial)
	coast.patches.visible = sim.trial
	cancel()

func restart():
	if owner_id!=-3: return
	sim = Course.new(sim.trial)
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
	if what in [NOTIFICATION_APPLICATION_FOCUS_OUT,NOTIFICATION_APPLICATION_PAUSED]: owner_id = -3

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
		for control in [header,row]:
			if control.get_global_rect().has_point(e.position): return
		owner_id = id
		start = e.position
	get_viewport().set_input_as_handled()
	if id!=owner_id: return
	var length:float = start.distance_to(e.position)
	if press and e.canceled:
		cancel()
		return
	if length>4:
		var screen := get_viewport().get_visible_rect().size
		var reach := clampf(minf(minf(start.x,screen.x-start.x),minf(start.y,screen.y-start.y))-8,44,145)
		var pull:Vector3 = plane(start)-plane(e.position)
		# The command requires an exactly horizontal vector, even after projection.
		pull.y = 0
		shot = pull.normalized()*clampf((length-4)/(reach-4),0,1)
		preview()
	if press and not e.pressed:
		if length<=4:
			cancel()
			return
		owner_id = -3
		hit.disabled = shot.is_zero_approx()

func preview():
	var ghost = sim.prediction(shot)
	var short_pull := shot.length()<0.42
	var index := 0
	for dot in dots:
		index += 1
		for i in 4: ghost.step()
		dot.visible = ghost.moving
		dot.position = ghost.p+Vector3.UP*Course.R
		if short_pull:
			dot.position = sim.p+Vector3.UP*Course.R+shot.normalized()*(0.18+index*0.15)
			dot.position.y += (dot.position.x-sim.p.x)*sim.grade(sim.surface)
			dot.visible = index<=3

func _physics_process(_dt):
	var before := Time.get_ticks_usec()
	sim.step()
	if sim.moving:
		physics.append((Time.get_ticks_usec()-before)/1000.0)
		if physics.size()>600: physics.pop_front()
	if sim.p!=occlusion_position or occlusion_dirty:
		update_occlusion()
		occlusion_position = sim.p
		occlusion_dirty = false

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
	coast.update_ball(sim,_dt)
	refresh()

func update_occlusion():
	var point:Vector3 = sim.p+Vector3.UP*Course.R
	var screen := cam.unproject_position(point)
	var query := PhysicsRayQueryParameters3D.create(cam.project_ray_origin(screen),point,2)
	if coast.beneath_deck(sim.p): query.exclude = coast.deck_bodies
	hidden_ball.visible = not sim.won and not get_world_3d().direct_space_state.intersect_ray(query).is_empty()
	hidden_ball.position = screen-hidden_ball.size/2

func refresh():
	ball.position = sim.p+Vector3.UP*Course.R
	ball.visible = not sim.won
	for id in markers: markers[id].visible = not sim.taken.has(id)
	mode.text = "Abprall" if sim.bank else "Standard"
	variant.disabled = sim.moving
	variant.text = "Küste" if sim.trial else "Böden"
	mode.disabled = sim.moving or sim.won
	hit.disabled = shot.is_zero_approx() or owner_id!=-3 or sim.moving
	for id in slots: slots[id].disabled = not sim.allowed(id)
	meter.value = sim.energy
	var info = "Eingelocht!" if sim.won else ("Flug" if sim.surface=="air" else ("Rollt" if sim.moving else ("Ball ziehen" if shot.is_zero_approx() else "%d %%"%roundi(shot.length()*100))))
	if sim.trial and not sim.moving and not sim.won:
		info += " · Sand bremst · Stein schnell"
	if metrics.is_empty() or Engine.get_process_frames()%15==0:
		metrics = "%d FPS   ·   p95 %.1f / 16,7 ms   ·   Physik %.3f ms   ·   RAM %.1f MB"%[Engine.get_frames_per_second(),percentile(frames),percentile(physics),OS.get_static_memory_usage()/1e6]
	status.text = "%s   ·   Energie %d/6   ·   Münzen %d   ·   Schläge %d   ·   Tick %d\n%s"%[info,sim.energy,sim.coins,sim.strokes,sim.tick,metrics]
