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
	sea.path.visible = false
	if get_parent().paused: return
	if hole: follow(dt)
	for e in effects: e.age += dt
	effects = effects.filter(func(e): return e.age<0.35)
	if hole: queue_redraw()

func cue(id,point,damage=0,height=0.0):
	effects.append({"id":id,"at":point,"age":0.0,"damage":damage,"height":height})
	if id=="wall" or AudioServer.get_driver_name()=="Dummy": return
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
		if at.distance_to(b.ball)>4.5:
			draw_colored_polygon(edge,Color("215357"))
			var inset = PackedVector2Array()
			for p in edge: inset.append(p.lerp(project(at),0.16)+Vector2.DOWN*2)
			draw_colored_polygon(inset,Color("081d28"))
		else:
			ring(at,2.95,Color("153942"))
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
	if b.z>0:
		var height = smoothstep(0,5,b.z)
		var shadow = PackedVector2Array()
		for i in 24: shadow.append(project(b.ball+Vector2.from_angle(i*TAU/24)*(0.46+height*0.4)))
		draw_colored_polygon(shadow,Color(0.03,0.15,0.19,0.48-height*0.25))
		if not reduced:
			var tail = b.ball-b.velocity*0.045
			draw_line(project_height(tail,b.z+sea.golf.scale.x/2-b.vz*0.045),project_height(b.ball,b.z+sea.golf.scale.x/2),Color(1,1,0.9,0.36),3,true)
	var c = b.crab
	if c.hp or active("defeat"): sprite(c)
	if not c.hp and b.drop_id() not in b.finds: icon(ICONS[b.drop_id()],c.pos)
	for e in effects:
		var t = e.age/0.35
		var color = Color("ffd045") if e.damage>1 or e.id=="pickup" else Color("4ce8e3") if e.id in ["brake","boost"] else Color("fff0cf")
		color.a = 1-t
		if e.id=="land": ring(e.at,0.5+t*1.2,Color(1,0.95,0.8,0.6*(1-t)))
		for i in (2 if reduced else 5 if e.id in ["land","wall"] else 9):
			var p = project_height(e.at,e.height)+Vector2.from_angle(i*2.4)*(6+32*t)+Vector2.UP*32*t*(1-t)
			draw_rect(Rect2(p,Vector2.ONE*4),color)
		if e.damage>1 and not reduced and t<0.9:
			var star = PackedVector2Array()
			for i in 12: star.append(project_height(e.at,e.height)+Vector2.from_angle(i*TAU/12)*(6 if i%2 else 22)*(1-t))
			draw_colored_polygon(star,color)
		if e.damage: draw_string(ThemeDB.fallback_font,project_height(e.at,e.height)-Vector2(9,28+30*t),"−"+str(e.damage),0,-1,18,color)
	if b.state==b.State.AIM and aiming:
		draw_guide()

func stroke(points,alpha):
	if points.size()<2: return
	draw_polyline(points,Color(0.02,0.14,0.18,alpha),5,true)
	draw_polyline(points,Color(0.23,1,0.9,alpha),3,true)

func tip(point,axis,alpha):
	var wing = axis.orthogonal()*4
	stroke(PackedVector2Array([point-axis*7+wing,point,point-axis*7-wing]),alpha)

func draw_guide():
	if trail.is_empty(): return
	var r = sea.golf.scale.x*0.5
	var origin = project_height(hole.ball,r)
	var launch = origin.direction_to(project_height(hole.ball+direction,r))
	var wall = hole.zones[hole.zone].wall
	var rock = AABB(Vector3(wall.a.x-1,0,wall.a.y),Vector3(2,wall.height,wall.b.y-wall.a.y))
	var cam = sea.camera
	var center = sea.golf.position-cam.position
	if guide!=0:
		hybrid(cam,rock,r,origin,launch)
		return
	var points = PackedVector2Array()
	var alpha = 0.84
	var marker = null
	var close = false
	var obscured = false
	for pt in trail:
		var world = Vector3(pt[0].x,pt[1]+r,pt[0].y)
		if cam.is_position_behind(world): break
		var end = cam.unproject_position(world)
		var hidden = rock.intersects_segment(cam.position,world)!=null
		if hidden: obscured = true
		var inside = center.cross(cam.project_ray_normal(end)).length()<r
		if hidden or inside:
			stroke(points,alpha)
			points.clear()
		else:
			if points.is_empty() and alpha==0.84 and marker==null:
				var axis = origin.direction_to(end)
				var low = 0.0
				var high = origin.distance_to(end)
				for i in 12:
					var mid = (low+high)*0.5
					if center.cross(cam.project_ray_normal(origin+axis*mid)).length()<r: low = mid
					else: high = mid
				var edge = origin+axis*high
				if not obscured: points.append(edge)
			points.append(end)
		if pt.size()==3:
			stroke(points,alpha)
			points.clear()
			close = inside or end.distance_to(origin)<r*view_scale+7
			if not hidden:
				marker = end
				if not inside: points.append(end)
				if pt[2]!=null: ring(pt[2],hole.crab.SPEC.radius,Color("e9b44d"),true)
			alpha = 0.32 if pt[2]!=null else 0.48
		if not Rect2(Vector2.ZERO,size).grow(12).has_point(end): break
	stroke(points,alpha)
	if points.size()>1:
		var axis = points[maxi(0,points.size()-5)].direction_to(points[-1])
		if axis!=Vector2.ZERO: tip(points[-1],axis,alpha)
	if marker!=null:
		draw_circle(marker,5,Color("073b46"))
		draw_circle(marker,3.4,Color("ffcc66"))
	if close: tip(origin+launch*(r*view_scale+11),launch,0.92)

func active(id):
	return effects.any(func(e): return e.id==id)

func sprite(c):
	var p = project(c.pos)
	if not Rect2(Vector2.ZERO,size).grow(90).has_point(p): return
	var unit = clampf(scale_at(c.pos)*0.29,1.3,5.6)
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

var elapsed := 0.0
var blocked_time := 0.0
var turning := false
var calm = false
var pitch := 20.0
var radius := 13.0
var yaw := -PI/2
var heading := Vector2.RIGHT
var scene_key := ""
var aiming := false
var last_aim := Vector3(1,0,0.68)
var last_club := 0
var putt_weight := 0.0
var lift := 0.22
var side_shift := 0.0
var dragging := false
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

func update_pull(point: Vector2) -> void:
	var delta = point.distance_to(start)
	if delta<=7:
		if dragging: aim_changed.emit(direction,0.0)
		return
	dragging = pointer!=NONE
	super(point)

func finish_pull(cancelled: bool) -> void:
	fingers.clear()
	orbiting = false
	dragging = false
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

var center_left := 0.0
var center_start := 0.0
var center_turn := 0.0

var looking := false
var manual := false
var sensitivity := 1.0
var base_pitch := 20.0
var target_pitch := 20.0
var orbit_radius := 13.0
var fingers := {}
var orbiting := false
var guide := 1
var last_eye := -1000

func toggle_eye():
	var now = Time.get_ticks_msec()
	if now-last_eye<350:
		looking = not looking
		center_aim()
		last_eye = -1000
	else:
		looking = not looking
		last_eye = now
		if looking: orbit(Vector2.ZERO)

var zoom := 1.0

func adjust_zoom(factor):
	zoom = clampf(zoom*factor,0.65,1.6)

func orbit(delta):
	if not manual:
		target_pitch = pitch
		orbit_radius = radius/zoom
	manual = true
	center_left = 0
	yaw -= delta.x*sensitivity
	target_pitch = clampf(target_pitch+rad_to_deg(delta.y)*sensitivity,12,70)

func center_aim():
	zoom = 1.0
	manual = false
	center_start = yaw
	center_turn = wrapf(-direction.angle()-PI/2-yaw,-PI,PI)
	center_left = 1.0

func follow(dt):
	if size.x<2 or size.y<2: return
	sea.size = Vector2i(size)
	var b = hole
	var key = str(b.get_instance_id())+b.zone
	if key!=scene_key:
		scene_key = key
		manual = false
		looking = false
		center_left = 0
		elapsed = 0
		blocked_time = 0
		turning = false
		pitch = base_pitch
		radius = 13
		yaw = -PI/2
		heading = Vector2(sin(-yaw),-cos(yaw))
		aiming = false
		locked = false
		lift = 0.22
		side_shift = 0
		putt_weight = 0
		input_basis = Transform2D.IDENTITY
		last_aim = Vector3(1,0,0.68)
		last_club = 0
	var moving = b.state==b.State.ROLL
	if moving:
		center_left = 0
		manual = false
		looking = false
	if center_left>0:
		var duration = maxf(0.45,absf(center_turn)/(1.0 if calm else 1.65))
		center_left = maxf(0,center_left-dt/duration)
		yaw = center_start+center_turn*smoothstep(0,1,1-center_left)
	var command = Vector3(direction.x,direction.y,power_fraction)
	if not moving and get_parent().pad.stick().length()>get_parent().pad.DEAD and not get_parent().pad.blocked.has("stick"): aiming = true
	if moving or (pointer==NONE and get_parent().pad.stick().length()<=get_parent().pad.DEAD):
		locked = false
	if moving:
		aiming = false
	else:
		if command!=last_aim or dragging or get_parent().club!=last_club: aiming = true
		last_aim = command
		last_club = get_parent().club
		if power_fraction==0: aiming = false
		putt_weight = 1-smoothstep(0.32,0.78,power_fraction) if get_parent().club==0 else 0.0
	var combat = 1-smoothstep(6,14,b.ball.distance_to(b.crab.pos)) if b.crab.hp else 0.0
	var angle = base_pitch
	var distance = 13.0
	var forward = Vector2(-sin(yaw),-cos(yaw))
	var side = direction.dot(forward.rotated(PI/2))
	var back_aim = maxf(0,-direction.dot(forward))
	var reach = power_fraction*(1-putt_weight*0.7)
	var aim_pitch = 37-5*putt_weight+back_aim*24
	var aim_distance = 22-6*putt_weight+reach*(absf(side)*13+back_aim*19)
	# Fit the playable lateral span, independent of a patrolling enemy.
	var speed_limit = b.CLUBS.values()[get_parent().club][2]*power_fraction
	var span = minf(43.0,speed_limit*speed_limit/46)
	if get_parent().club==1: span = minf(43.0,speed_limit*1.4*power_fraction)
	if absf(direction.y)>0.001:
		span = minf(span,absf(((43 if direction.y>0 else 1)-b.ball.y)/direction.y))
	var half_width = tan(deg_to_rad(sea.camera.fov/2))*size.x/size.y
	aim_distance = maxf(aim_distance,span*absf(side)/(half_width*0.67+0.25*reach))
	var shift = 0.0
	if not moving:
		elapsed = 0
		turning = false
		heading = forward
		if aiming:
			angle = aim_pitch
			distance = aim_distance
			shift = side*reach*0.25
	else:
		elapsed += dt
		var speed = b.velocity.length()
		var flight = smoothstep(0,3,b.z)
		angle = lerpf(lerpf(18,31,flight),aim_pitch,putt_weight)
		distance = lerpf(distance+smoothstep(5,30,speed)*4+flight*5,aim_distance,putt_weight)
		shift = side*reach*0.25*putt_weight
		heading = heading.lerp(b.velocity.normalized(),1-exp(-2.6*dt))
		var target = heading
		# Blend towards the interior when approaching a shoreline.
		var inside = (Vector2(50,22)-b.ball)
		for axis in 2:
			target[axis] += signf(inside[axis])*smoothstep((36 if axis==0 else 10),(48 if axis==0 else 21),absf(inside[axis]))*1.4
		var turn = wrapf(-target.angle()-PI/2-yaw,-PI,PI)
		turning = absf(turn)>deg_to_rad(4 if turning else 12)
		if elapsed>0.46 and turning and speed>7 and target.length()>0.65 and not calm:
			yaw += clampf(turn*1.4,-0.68,0.68)*dt*(1-putt_weight)
	angle = lerpf(angle,36,combat)
	distance = lerpf(distance,17,combat*(1-reach if aiming else 1))
	if calm:
		angle = 32
		distance = 19
		shift = 0
	if manual and not moving:
		angle = target_pitch
		distance = orbit_radius
		shift = 0
	distance *= zoom
	# Test the unobstructed camera pose so lifting the eye cannot cause oscillation.
	var wall = b.zones[b.zone].wall
	var back = Vector2(sin(yaw),cos(yaw))
	var eye = b.ball+back*distance*cos(deg_to_rad(angle))+forward.rotated(PI/2)*shift*distance
	var hit = Geometry2D.segment_intersects_segment(b.ball,eye,wall.a,wall.b)
	if hit!=null and b.z+0.45+b.ball.distance_to(hit)*tan(deg_to_rad(angle))<wall.height:
		blocked_time = 0.24
	else:
		blocked_time = maxf(0,blocked_time-dt)
	if blocked_time>0 and not calm: angle = maxf(angle,44)
	var blend = 1-exp(-4*dt)
	if absf(pitch-angle)>0.08: pitch = lerpf(pitch,angle,blend)
	if absf(radius-distance)>0.04: radius = lerpf(radius,distance,blend)
	lift = lerpf(lift,0.22-(0.36*back_aim+0.14*absf(side))*float(not calm and not manual)*(1.0 if aiming else putt_weight if moving else 0.0),blend)
	side_shift = lerpf(side_shift,shift,blend)
	var cam = sea.camera
	cam.rotation = Vector3(-deg_to_rad(pitch),yaw,0)
	cam.position = Vector3(b.ball.x,b.z*0.52,b.ball.y)+cam.basis.z*radius+cam.basis.y*radius*lift+cam.basis.x*radius*side_shift
	view_scale = scale_at(b.ball)

func handle_button(id: int, point: Vector2, down: bool, cancelled: bool) -> void:
	if down and not cancelled and hole.state==hole.State.AIM:
		if fingers.is_empty():
			for button in get_parent().controls.values():
				if button.is_visible_in_tree() and button.get_global_rect().has_point(point): return
			if not get_global_rect().has_point(point): return
		fingers[id] = point
		if looking or fingers.size()>1:
			cancel_aim_keep_fingers()
			orbiting = true
			pointer = id
			pull_started.emit()
	else:
		fingers.erase(id)
	if orbiting:
		if fingers.is_empty(): finish_pull(true)
		else: pointer = fingers.keys()[0]
		get_viewport().set_input_as_handled()
		return
	if not down and id==pointer and dragging and not cancelled and point.distance_to(start)<=DEAD_ZONE:
		aim_changed.emit(direction,0.0)
	super(id,point,down,cancelled)

func cancel_aim_keep_fingers():
	var held = fingers.duplicate()
	finish_pull(true)
	fingers = held

func handle_motion(id: int, point: Vector2) -> void:
	if fingers.has(id):
		var delta = point-fingers[id]
		if orbiting and fingers.size()==2:
			var other = fingers.values()[1 if fingers.keys()[0]==id else 0]
			adjust_zoom(maxf(12,other.distance_to(fingers[id]))/maxf(12,other.distance_to(point)))
		fingers[id] = point
		if orbiting:
			orbit(delta*0.008/fingers.size())
			get_viewport().set_input_as_handled()
			return
	super(id,point)

func hybrid(cam,rock,r,origin,_launch):
	var previous = sea.golf.position
	var phase = 0.0
	var total = 0.0
	for pt in trail:
		var pos = Vector3(pt[0].x,pt[1]+r,pt[0].y)
		total += previous.distance_to(pos)
		previous = pos
	previous = sea.golf.position
	var bounced = false
	var mesh = sea.path.mesh
	mesh.clear_surfaces()
	var started = false
	for pt in trail:
		var world = Vector3(pt[0].x,pt[1]+r,pt[0].y)
		var length = previous.distance_to(world)
		var air = pt[1]>0 or previous.y>r
		var side = (world-previous).cross(cam.position-previous).normalized()
		var offset = 0.0
		while offset<length:
			var dash = fposmod(phase+offset,0.96)
			var step = length-offset
			if air or bounced:
				step = minf(step,maxf(0.0001,(0.62 if dash<0.62 else 0.96)-dash))
			if dash<0.62 or not (air or bounced):
				if not started:
					mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLES,sea.ink)
					started = true
				for layer in 2:
					for index in [0,1,2,2,1,3]:
						var t = offset+step*(index>>1)
						var along = phase+t
						var tail = smoothstep(0,maxf(0.001,minf(2,total*0.25)),total-along)
						var alpha = smoothstep(0.35*r,r,along)*tail*(0.45 if bounced else 1.0)
						var color = Color(0.95,1,0.9,alpha) if layer else Color(0.38,1,0.91,alpha*(0.46 if guide==2 else 0.23))
						var width = 0.095 if layer else (0.32 if guide==2 else 0.22)
						mesh.surface_set_color(color)
						mesh.surface_add_vertex(previous.lerp(world,t/length)+side*width*tail*(1 if index%2 else -1))
			offset += step
		if not cam.is_position_behind(world) and rock.intersects_segment(cam.position,world)==null:
			var end = cam.unproject_position(world)
			if air:
				var foot = Vector3(world.x,0,world.z)
				if end.distance_to(origin)>r*view_scale and rock.intersects_segment(cam.position,foot)==null:
					draw_line(project(Vector2(previous.x,previous.z)),project(pt[0]),Color(0.1,0.32,0.32,0.36),2,true)
				if pt[1]==0: ring(pt[0],0.85,Color(1,0.96,0.77,0.78))
			if pt.size()==3:
				draw_arc(end,5,0,TAU,24,Color("ffd791"),2,true)
				if pt[2]!=null:
					ring(pt[2],hole.crab.SPEC.radius,Color("e9b44d"),true)
					draw_string(ThemeDB.fallback_font,end+Vector2(6,-6),"?",0,-1,16,Color("ffd791"))
		if pt.size()==3: bounced = true
		phase += length
		previous = world
	if total<2*r and not cam.is_position_behind(previous):
		draw_arc(cam.unproject_position(previous),4,0,TAU,16,Color("fff4ce"),1.5,true)
	if started:
		mesh.surface_end()
		sea.path.visible = true
