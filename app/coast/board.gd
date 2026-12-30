extends "res://app/bay_board.gd"

var sea = preload("res://app/coast/shore.gd").new()
var effects = []
var reduced = false
var volume = 0.65
var ambient = AudioStreamPlayer.new()
const CUES = {"putter":preload("putter.wav"),"driver":preload("driver.wav"),"pickup":preload("pickup.wav"),"hit":preload("crab_hit.wav")}
const ICONS = {"shell.v1":"muschel","amber":"bernstein","gear":"zahnrad","gold":"hauptziel","copper":"kupfer","brass.v1":"messing"}

func _ready():
	super()
	add_child(sea)
	add_child(ambient)
	ambient.stream = preload("surf.wav")
	ambient.volume_db = -12
	ambient.finished.connect(ambient.play)
	if AudioServer.get_driver_name()!="Dummy": ambient.play()
	texture_filter = TEXTURE_FILTER_NEAREST
	set_process(true)

func _process(dt):
	if get_parent().paused: return
	if hole: follow(dt)
	for e in effects: e.age += dt
	effects = effects.filter(func(e): return e.age<0.35)
	if hole: queue_redraw()

func cue(id,point,damage=0):
	effects.append({"id":id,"at":point,"age":0.0,"damage":damage})
	if AudioServer.get_driver_name()=="Dummy": return
	var sound = AudioStreamPlayer.new()
	var clip = {"warning":"hit","wedge":"putter","boost":"pickup","brake":"putter","push":"hit","defeat":"hit","land":"putter","exit":"pickup"}.get(id,id)
	sound.stream = CUES[clip]
	sound.pitch_scale = {"warning":1.7,"wedge":0.72,"boost":1.5,"brake":0.51,"push":0.65,"defeat":0.5,"land":0.6,"exit":0.8}.get(id,1.22 if damage>1 else 1.0)
	sound.volume_db = linear_to_db(maxf(volume,0.00001))- (14 if id=="land" else 6)
	add_child(sound)
	sound.finished.connect(sound.queue_free)
	sound.play()

var textures = {}
func icon(id,at):
	if not textures.has(id): textures[id] = load("res://app/coast/icons/"+id+".png")
	var extent = Vector2.ONE*clampf(scale_at(at)*1.65,6,17)
	draw_texture_rect(textures[id],Rect2(project(at)-extent,extent*2),false)

func ring(at,r,color,dashed=false):
	for i in 48:
		if dashed and i%2: continue
		draw_line(project(at+Vector2.from_angle(i*TAU/48)*r),project(at+Vector2.from_angle((i+1)*TAU/48)*r),color,3)

func _draw():
	var b = hole
	if not b or size.y<=1: return
	sea.sync(self,b)
	draw_texture_rect(sea.get_texture(),Rect2(Vector2.ZERO,size),false)
	var area = b.zones[b.zone]
	for id in area.exits:
		var at = area.exits[id]
		if not Rect2(Vector2.ZERO,size).grow(70).has_point(project(at)): continue
		var edge = PackedVector2Array()
		for i in 48: edge.append(project(at+Vector2.from_angle(i*TAU/48)*3.5))
		draw_colored_polygon(edge,Color("092d32"))
		ring(at,3.5,Color("fff0cf"))
		if at.distance_to(b.ball)>34: continue
		var label = "Leuchtturm" if id=="main.v1" else "Boje"
		var pos = project(at)+Vector2(0,scale_at(at)*2.6+3)
		if not Rect2(Vector2.ZERO,size).has_point(project(at)): continue
		pos = pos.clamp(Vector2(46,2),size-Vector2(46,20))
		if Rect2(pos-Vector2(56,12),Vector2(112,42)).has_point(project(b.ball)): continue
		draw_rect(Rect2(pos-Vector2(44,0),Vector2(88,18)),Color("073b46"))
		draw_string(ThemeDB.fallback_font,pos+Vector2(-44,14),label,HORIZONTAL_ALIGNMENT_CENTER,88,13)
	if b.zone=="bay":
		if not b.found: icon("muschel",b.shell)
		if not b.cache_taken or not b.chain.gone.has("orb.v1"): icon("energiezelle",b.CACHE)
	for id in area.loot:
		if id in b.finds: continue
		if id.begins_with("gold"):
			draw_circle(project(area.loot[id]),10,Color("643722"))
			draw_circle(project(area.loot[id]),7,Color("ffc132"))
		else: icon(ICONS[id.get_slice(":",0)],area.loot[id])
	if b.level("mag"): ring(b.ball,b.radius(),Color.CYAN)
	if not reduced:
		for i in 46:
			var t = Time.get_ticks_msec()*0.001+i*7.3
			var y = -3.4 if i%2 else 47.5
			var pos = project(Vector2(i*2.3+sin(t),y+0.38*cos(t)))
			draw_rect(Rect2(pos,Vector2(view_scale*(1.3+sin(t)),2)),Color(0.8,1,1,0.56))
	var c = b.crab
	if c.hp or active("defeat"): sprite(c)
	if not c.hp and b.drop_id() not in b.finds: icon(ICONS[b.drop_id()],c.pos)
	for e in effects:
		var t = e.age/0.35
		var color = Color("ffd045") if e.damage>1 or e.id=="pickup" else Color("4ce8e3") if e.id in ["brake","boost"] else Color("fff0cf")
		color.a = 1-t
		for i in (2 if reduced else 9):
			var p = project(e.at)+Vector2.from_angle(i*2.4)*(6+32*t)+Vector2.UP*32*t*(1-t)
			draw_rect(Rect2(p,Vector2.ONE*4),color)
		if e.damage>1 and not reduced and t<0.9:
			var star = PackedVector2Array()
			for i in 12: star.append(project(e.at)+Vector2.from_angle(i*TAU/12)*(6 if i%2 else 22)*(1-t))
			draw_colored_polygon(star,color)
		if e.damage: draw_string(ThemeDB.fallback_font,project(e.at)-Vector2(9,28+30*t),"−"+str(e.damage),0,-1,18,color)
	if b.state==b.State.AIM and aiming:
		for pt in trail:
			var p = project_height(pt[0],pt[1])
			draw_circle(p,3,Color("073b46"))
			draw_circle(p,1.9,Color.GOLD if pt[1]>0 else Color.WHITE)
	var ball = project(b.ball)
	draw_circle(ball,7,Color(0,0,0,0.38))
	ball = project_height(b.ball,b.z)+Vector2.UP*5
	draw_circle(ball,9,Color("073b46"))
	draw_circle(ball,7,Color("fff0cf"))
	draw_circle(ball-Vector2(2,2),4,Color.WHITE)

func active(id):
	return effects.any(func(e): return e.id==id)

func sprite(c):
	var p = project(c.pos)
	if not Rect2(Vector2.ZERO,size).grow(90).has_point(p): return
	var unit = clampf(scale_at(c.pos)*0.32,1.3,7)
	if c.flash and not reduced: p.x += sin(c.flash*0.75)*c.flash*0.12
	var step = roundi(sin(c.clock*0.15))
	if c.warning: ring(c.pos,c.SPEC.reach,Color("f16a53"),true)
	draw_circle(p,unit*8,Color(0,0,0,0.25))
	draw_set_transform(p,0,Vector2(unit,unit))
	for side in [-1,1]:
		for i in 3:
			pixel(side*(5+i*2),i+step*side,3,4,"70362c")
	var y = 3 if not c.hp else 0 if c.warning else -3+step
	var rust = "fff0cf" if c.flash>23 and not reduced else "c54e30"
	pixel(0,y,16,10,"342538")
	pixel(0,y,18,6,"342538")
	pixel(0,y,15,7,rust)
	pixel(0,y-5,12,4,"462b31")
	pixel(0,y-5,10,2,"cf884a")
	for i in range(-4,5,2): pixel(i,y-5,1,3,"ffbe71")
	pixel(5,y-8,1,5,"332638")
	pixel(6+step,y-10,4,2,"ed673b")
	pixel(-5,y-7,3,3,"6a983d")
	for side in [-1,1]:
		pixel(side*3,y,5,5,"351f29")
		pixel(side*3,y,3,3,"fff0cf")
		pixel(side*3,y+1,2,2,"201c2d")
		var cy = y+side*step-(6 if c.warning else 0)
		var x = side*(14 if active("push") else 10)
		if active("push"): pixel(side*10,cy,7,3,"85352a")
		pixel(x,cy,6,7,"342538")
		pixel(x,cy,5,5,rust)
		pixel(x,cy-2,2,3,"342538")
		pixel(x+side*2,cy-2,1,3,"ff9960")
	for i in c.SPEC.hp: pixel(-6+i*3,-15,2.5,1.5,"ef5941" if i<c.hp else "42283a")
	draw_set_transform(Vector2.ZERO)
	# The crab faces the viewer, but its brass target belongs to world west.
	var plate = project_height(c.pos+c.HIT.weak*c.SPEC.radius,1.1)
	draw_set_transform(plate,0,Vector2.ONE*unit)
	pixel(0,0,5,6,"402838")
	pixel(0,0,4,5,"ffbf30")
	pixel(0,-2,2,1,"402838")
	pixel(0,-1,1,1,"402838")
	draw_set_transform(Vector2.ZERO)

func pixel(x,y,w,h,tint):
	draw_rect(Rect2(x-w/2.0,y-h/2.0,w,h),Color(tint))

var calm = false
var pitch := 26.0
var radius := 18.0
var yaw := deg_to_rad(-58)
var heading := Vector2.RIGHT
var lead := Vector2.ZERO
var scene_key := ""
var aiming := false
var last_aim := Vector3(1,0,0.68)
var last_club := 0
var short_putt := false
var input_basis := Transform2D.IDENTITY
var locked := false

func project_height(point: Vector2,h: float) -> Vector2:
	var world = Vector3(point.x,h,point.y)
	if sea.camera.is_position_behind(world): return Vector2(-4096,-4096)
	return sea.camera.unproject_position(world)

func project(point: Vector2) -> Vector2:
	return project_height(point,0)

func scale_at(point):
	var depth = -sea.camera.to_local(Vector3(point.x,0,point.y)).z
	return size.y/(2*tan(deg_to_rad(sea.camera.fov/2))*maxf(depth,1))

func ground_at(screen: Vector2):
	var cam = sea.camera
	var hit = Plane(Vector3.UP).intersects_ray(cam.project_ray_origin(screen),cam.project_ray_normal(screen))
	return Vector2(hit.x,hit.z) if hit!=null else Vector2.INF

func finish_pull(cancelled: bool) -> void:
	super(cancelled)
	locked = false

func unproject_direction(offset: Vector2) -> Vector2:
	# Equal screen steps on each axis have different perspective depths.
	if not locked:
		var p = project(hole.ball)
		var ray = sea.camera.project_ray_normal(p)
		var right = sea.camera.basis.x
		var down = -sea.camera.basis.y
		down -= ray*(down.y/ray.y)
		input_basis = Transform2D(Vector2(right.x,right.z),Vector2(down.x,down.z),Vector2.ZERO)
		locked = pointer!=NONE or get_parent().pad.stick().length()>get_parent().pad.DEAD
	return (input_basis*offset).normalized()

func layout_board() -> void:
	clip_contents = true
	if hole and sea.is_inside_tree(): follow(0)
	queue_redraw()

func follow(dt):
	if size.x<2 or size.y<2: return
	sea.size = Vector2i(size)
	var b = hole
	var key = str(b.get_instance_id())+b.zone
	if key!=scene_key:
		scene_key = key
		pitch = 26
		radius = 18
		yaw = deg_to_rad(-58)
		heading = Vector2(sin(-yaw),-cos(yaw))
		lead = Vector2.ZERO
		aiming = false
		locked = false
		last_aim = Vector3(1,0,0.68)
		last_club = 0
	var moving = b.state==b.State.ROLL
	var command = Vector3(direction.x,direction.y,power_fraction)
	if not moving and get_parent().pad.stick().length()>get_parent().pad.DEAD: aiming = true
	if moving or (pointer==NONE and get_parent().pad.stick().length()<=get_parent().pad.DEAD):
		locked = false
	if moving:
		aiming = false
	else:
		if command!=last_aim or pointer!=NONE or get_parent().club!=last_club: aiming = true
		last_aim = command
		last_club = get_parent().club
		short_putt = get_parent().club==0 and power_fraction<0.55
	var wall = b.zones[b.zone].wall
	var near_wall = 1-smoothstep(3,11,b.ball.distance_to(Geometry2D.get_closest_point_to_segment(b.ball,wall.a,wall.b)))
	var combat = 1-smoothstep(6,15,b.ball.distance_to(b.crab.pos)) if b.crab.hp else 0.0
	var angle = 26.0
	var distance = 18.0
	var ahead = Vector2.ZERO
	if moving and not short_putt:
		var speed = b.velocity.length()
		var flight = smoothstep(0,4,b.z)
		angle = lerpf(27-10*smoothstep(8,34,speed),43,flight)
		distance += minf(8,speed*0.25)+flight*5
		ahead = b.velocity.limit_length(36)*0.17
		heading = heading.lerp(b.velocity.normalized(),1-exp(-3*dt))
		if speed>7 and heading.length()>0.7 and not calm:
			var turn = wrapf(-heading.angle()-PI/2-yaw,-PI,PI)
			yaw += clampf(turn*2,-0.85,0.85)*dt
	elif aiming:
		angle = 36 if short_putt else 51
		distance = 20 if short_putt else 34
		if not trail.is_empty(): ahead = (trail.back()[0]-b.ball).limit_length(2 if short_putt else 8)
	angle = lerpf(angle,53,combat)
	angle = lerpf(angle,59,near_wall)
	var blend = 1-exp(-4.5*dt)
	pitch = lerpf(pitch,40 if calm else angle,blend)
	radius = lerpf(radius,27 if calm else distance,blend)
	lead = lead.lerp(Vector2.ZERO if calm else ahead,blend)
	var cam = sea.camera
	cam.rotation = Vector3(-deg_to_rad(pitch),yaw,0)
	var focus = b.ball+lead
	cam.position = Vector3(focus.x,b.z*0.45,focus.y)+cam.basis.z*radius
	view_scale = scale_at(b.ball)
