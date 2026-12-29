extends Control

const Sim = preload("res://app/hole_simulation.gd")
const Hole := preload("res://app/hole.gd")
const TURF := Color("#67af79")
const SUN := Color("#fbda93")
var hole: Hole
var direction := Vector2.RIGHT
var power_fraction := 0.68
var fast_pass := false
var practice_target := Vector2.INF
signal drop_finished
const DROP_DURATION := 0.40
var drop_time := DROP_DURATION
var entry_point := Vector2.ZERO
var entry_velocity := Vector2.ZERO

func start_drop(point: Vector2, velocity: Vector2) -> void:
	entry_point = point
	entry_velocity = velocity
	drop_time = 0.0
	set_process(true)
	queue_redraw()

func _process(delta: float) -> void:
	drop_time = minf(drop_time + delta, DROP_DURATION)
	queue_redraw()
	if drop_time >= DROP_DURATION:
		set_process(false)
		drop_finished.emit()
var origin := Vector2.ZERO
var view_scale := 1.0

func _ready() -> void:
	set_process(false)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	resized.connect(layout_board)
	layout_board()

func layout_board() -> void:
	view_scale = maxf(0.05, minf((size.x - 32.0) / 164.0, (size.y - 22.0) / 51.0))
	origin = (size - Vector2(134.6, 46.1) * view_scale) / 2.0
	queue_redraw()

const COURSE_PROJECTION := Transform2D(Vector2.RIGHT, Vector2(-0.21, 0.72), Vector2.ZERO)

func unproject_direction(offset: Vector2) -> Vector2:
	var basis := COURSE_PROJECTION
	if hole is Sim and hole.ground:
		var grade: Vector2 = hole.ground.gradient(hole.ball)
		basis.x.y -= grade.x
		basis.y.y -= grade.y
	return (basis.affine_inverse() * offset).normalized()

func project(point: Vector2) -> Vector2:
	# Slight sideways shear and foreshortening preserve a clear playing surface.
	var ground_height: float = hole.ground.height(point) if hole is Sim and hole.ground else 0.0
	return origin + (COURSE_PROJECTION * point - Vector2.DOWN * ground_height) * view_scale

func quad(left: float, top: float, right: float, bottom: float, offset := Vector2.ZERO) -> PackedVector2Array:
	return PackedVector2Array([project(Vector2(left, top)) + offset, project(Vector2(right, top)) + offset,
		project(Vector2(right, bottom)) + offset, project(Vector2(left, bottom)) + offset])

var preview := -1
var planned := ""
var prediction := {}
var metrics
const Preview = preload("res://app/trajectory_preview.gd")

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("#184552"))
	if hole == null or size.x <= 1 or size.y <= 1:
		return
	for column in range(8):
		for row in range(3):
			var wave := Vector2(size.x * (column + 0.35 * (row % 2)) / 8.0, size.y * (row + 0.6) / 3.0)
			draw_line(wave, wave + Vector2(10, 0), Color("#29606b"), 1.0, true)
	var platform := quad(-1.4, -1.4, 149.4, 65.4)
	draw_colored_polygon(quad(-1.4, -1.4, 149.4, 65.4, Vector2(0, 3.0 * view_scale)), Color("#423f37"))
	draw_colored_polygon(platform, Color("#dbbc82"))
	for x in [0,37,74,111,148]:
		for y in [-1,65]:
			var post = project(Vector2(x,y))
			draw_circle(post,view_scale*1.45,Color("#493731"))
			draw_circle(post,view_scale*0.85,SUN)
	draw_colored_polygon(quad(0, 0, Hole.SIZE.x, Hole.SIZE.y), TURF)
	for stripe in range(0, 8, 2):
		draw_colored_polygon(quad(stripe * 18.5, 0, (stripe + 1) * 18.5, Hole.SIZE.y), Color("#78bd86"))
	if hole is Sim and hole.ground: draw_dock_ground(hole.ground)
	if hole.practice_slope:
		var r := Hole.RAMP
		draw_colored_polygon(quad(r.position.x, r.position.y, r.end.x, r.end.y), Color("#a8cb80"))
		for y in [22, 32, 42]:
			draw_polyline(PackedVector2Array([project(Vector2(84,y-2)), project(Vector2(80,y)), project(Vector2(84,y+2))]), TURF, 2, true)
	if practice_target.is_finite():
		draw_arc(project(practice_target), 2.0 * view_scale, 0, TAU, 24, Color.WHITE, 2, true)
	var sim = hole if hole is Sim else null
	var layout := preview if preview >= 0 else hole.layout
	if preview >= 0:
		draw_circle(project(Hole.TEE), Hole.RADIUS * view_scale, hole.equipment.ball_color)
	var segments := []
	if sim:
		segments = sim.rails
		if sim.chain:
			draw_chain(sim.chain)
			if sim.chain.contacts: draw_solids(sim,false)
	elif layout>0:
		var axis: Vector2 = Hole.RAILS[layout]
		segments.append([Hole.QUAY-axis,Hole.QUAY+axis])
	for segment in segments:
		var a := project(segment[0])
		var b := project(segment[1])
		draw_line(a, b, Color("#52392f"), 2.0 * view_scale, true)
		draw_line(a, b, Color("#f4cf86"), view_scale, true)
		for point in [a, b]:
			draw_circle(point, view_scale, Color("#52392f"))
			draw_circle(point, 0.55 * view_scale, Color("#f4cf86"))
	if hole.contract_id not in ["","master"] and preview < 0:
		var zone := hole.contracts.zone
		var corners := quad(zone.position.x, zone.position.y, zone.end.x, zone.end.y)
		var tint := Color("#f1cd78") if not hole.paid else Color("#c4dcc5")
		draw_colored_polygon(corners, Color(tint, 0.45))
		corners.append(corners[0])
		draw_polyline(corners, tint, 2, true)
	var targets: Dictionary = sim.cups if sim else {"":Hole.CUP}
	if sim and sim.boss and sim.boss.armored:
		var boss = sim.boss
		targets = {}
		var a = project(boss.plate[0])
		var b = project(boss.plate[1])
		draw_line(a,b,Color("#463b38"),view_scale*3,true)
		draw_line(a,b,SUN,view_scale*1.8,true)
		for i in 5:
			draw_circle(a.lerp(b,(i+0.5)/5),view_scale*0.55,Color("#72402a"))
		var start := project(boss.origin)
		if hole.state==Hole.State.AIM:
			draw_dashed_line(start,project(hole.ball),Color("#863727"),2,6)
		if boss.active or hole.state==Hole.State.AIM:
			var pos := project(boss.pos) if boss.active else start
			draw_circle(pos,view_scale*boss.R,Color("#2c3441"))
			draw_circle(pos-Vector2.ONE*view_scale,view_scale*0.75,SUN)
	for id in targets:
		var rim = draw_target(targets[id])
		if targets.size()>1:
			var title := "Shop" if id=="shop" else "Truhe"
			if id==planned: draw_arc(project(targets[id]),6*view_scale,0,TAU,32,SUN,3,true)
			draw_string(get_theme_default_font(),project(targets[id])+Vector2(-60,-9),title,HORIZONTAL_ALIGNMENT_LEFT,-1,15,Color("#0c323b"))
		if hole.state==Hole.State.HOLED and drop_time<DROP_DURATION and hole.ball==targets[id]:
			draw_drop(rim)
	if hole.state==Hole.State.HOLED: return
	var center := project(hole.ball)
	if impact>0: draw_arc(center,(6-4*impact)*view_scale,0,TAU,24,Color(SUN,impact),2)
	if hole.state == Hole.State.AIM and power_fraction>0:
		var start = Time.get_ticks_usec()
		prediction = Preview.predict(hole,direction,power_fraction)
		if metrics: metrics.measure("preview",start)
		if sim and sim.trial and sim.trial.range_m:
			var mark = project(sim.trial.target(sim,direction))
			draw_arc(mark,4*view_scale,0,TAU,36,Color("#8affee"),2,true)
			draw_circle(mark,3,Color("#063d48"))
		var tip = project(prediction.point)
		var radius = maxf(4,1.25*view_scale)
		var guide = project(hole.ball+direction*prediction.guide)
		var tint = SUN.lerp(Color("#ff784b"),prediction.effect)
		if prediction.has("path"):
			var path := PackedVector2Array()
			for point in prediction.path: path.append(project(point))
			if path.size()>1: draw_polyline(path,tint,2.0+prediction.effect,true)
		else:
			draw_line(center,guide,tint,1.6+prediction.effect*1.6,true)
		var ticks = 1+int(prediction.effect>=0.25)+int(prediction.effect>=0.65)
		var side = center.direction_to(guide).orthogonal()*3
		if center.distance_to(guide)>24:
			for i in ticks:
				var mark=center.lerp(guide,0.55+i*0.15)
				draw_line(mark-side,mark+side,Color.WHITE,1.5,true)
		var marker := Color(SUN,prediction.alpha)
		if prediction.kind=="contact":
			draw_polyline(chain_ring(prediction.point,Hole.RADIUS),Color.WHITE,1.3,true)
			var touch := project(prediction.contact)
			draw_line(tip,touch,Color.WHITE,1.5,true)
			draw_circle(touch,2.5,SUN)
			for point in prediction.banks: draw_line(tip,project(point),SUN,2,true)
		elif prediction.kind=="stop":
			if marker.a>0: draw_arc(tip,radius,0,TAU,32,marker,2,true)
			if sim and sim.trial and sim.trial.effects.has("preview"):
				var gap = INF
				for cup in targets.values(): gap = minf(gap,prediction.point.distance_to(cup))
				var pos = tip + Vector2(-30,-10)
				pos = pos.clamp(Vector2(2,17),size-Vector2(70,3))
				draw_string(get_theme_default_font(),pos,"%.1f m" % snappedf(gap,sim.trial.effects.preview.amount),HORIZONTAL_ALIGNMENT_LEFT,-1,15,Color("#092e34"))
		elif prediction.kind=="bank" and (prediction.reflection!=null or guide.distance_to(tip)<0.01):
			var a = Vector2.RIGHT*radius
			var b = Vector2.DOWN*radius
			draw_polyline(PackedVector2Array([tip-a,tip-b,tip+a,tip+b,tip-a]),SUN,2,true)
			for point in prediction.banks:
				draw_line(tip,project(point),SUN,2,true)
				tip=project(point)
		elif prediction.kind in ["cup","rim"]:
			if marker.a>0: draw_arc(tip,radius,0,PI,16,marker,2,true)
		elif prediction.kind in ["dynamic","slope"] and not prediction.has("path"):
			for i in range(-2,3):
				draw_line(tip+Vector2(i*3-2,4),tip+Vector2(i*3+2,-4),SUN,1.5)
	if sim and sim.chain and sim.chain.contacts:
		draw_contact_ball(sim)
		return
	draw_circle(center + Vector2(1.1, 1.3) * view_scale, (Hole.RADIUS + 0.1) * view_scale, Color("#4a7953"), true, -1, true)
	var ball_color = hole.equipment.ball_color
	if sim and sim.chain:
		if sim.chain.trait_id()=="break": ball_color = Color("#ff8659")
		if sim.chain.s.rules!=5 and sim.chain.jump>0:
			draw_circle(center,view_scale*2.5,Color(0,0,0,0.4))
			center.y -= view_scale*5*sin(PI*sim.chain.jump/(120*sim.chain.strength("jump")))
		if sim.chain.core>0:
			draw_arc(center,view_scale*3.2,0,TAU*sim.chain.core/(sim.chain.cfg.duration if sim.chain.s.rules==5 else sim.chain.strength("core")*120),24,Color("#ffeaac"),3,true)
	draw_circle(center, Hole.RADIUS * view_scale, ball_color, true, -1, true)

func draw_drop(rim: PackedVector2Array) -> void:
	var t := drop_time / DROP_DURATION
	# Cubic approach preserves the incoming velocity at the lip, then settles inside.
	var point := entry_point.bezier_interpolate(entry_point + entry_velocity * (DROP_DURATION / 3.0),
		hole.ball, hole.ball, t)
	var center := project(point) + Vector2.DOWN * view_scale * (5.5 * t * t)
	var radius := Hole.RADIUS * view_scale * (1.0 - 0.25 * t)
	var ball_shape := PackedVector2Array()
	for i in 32:
		ball_shape.append(center + Vector2.from_angle(i * TAU / 32) * radius)
	# Only the foreground turf hides the sinking ball. The rear edge stays behind it.
	var foreground := rim.slice(0, 17)
	var bottom := maxf(center.y + radius, project(hole.ball).y) + 10.0 * view_scale
	foreground.append(Vector2(foreground[-1].x, bottom))
	foreground.append(Vector2(foreground[0].x, bottom))
	var shade := hole.equipment.ball_color.lerp(Color("#35483b"), smoothstep(0.1, 1.0, t))
	if t < 0.22:
		draw_circle(center, radius, shade, true, -1, true)
	else:
		for visible in Geometry2D.clip_polygons(ball_shape, foreground):
			if visible.size() >= 3:
				draw_colored_polygon(visible, shade)

func draw_target(target: Vector2):
	var cup := project(target)
	var rim := PackedVector2Array()
	for i in 32:
		rim.append(project(target + Vector2.from_angle(i * TAU / 32) * Hole.CUP_RADIUS))
	draw_colored_polygon(rim, Color("#172e29"))
	# A lit rear wall and dark floor give the opening a recessed profile.
	var wall := PackedVector2Array()
	for i in range(16, 33):
		wall.append(rim[i % 32])
	for i in range(32, 15, -1):
		var point := rim[i % 32]
		wall.append(point.lerp(cup, 0.22) + Vector2.DOWN * view_scale * 0.55)
	draw_colored_polygon(wall, Color("#665b43"))
	rim.append(rim[0])
	draw_polyline(rim, Color("#ffb366") if fast_pass else Color("#527454"), maxf(1.0, view_scale * 0.28), true)
	var pole_top := cup - Vector2(0, 11 * view_scale)
	draw_line(cup, pole_top, Color("#fff2d4"), maxf(1.2, view_scale * 0.7), true)
	draw_colored_polygon(PackedVector2Array([pole_top, pole_top + Vector2(7.2, 2.1) * view_scale,
		pole_top + Vector2(0, 4.0) * view_scale]), Color("#ec6e50"))
	return rim

var impact := 0.0
func flash():
	impact = 1
	var tween = create_tween()
	tween.tween_property(self,"impact",0.0,0.22)

func chain_ring(pos,r):
	var ring = PackedVector2Array()
	for j in 41: ring.append(project(pos+Vector2.from_angle(TAU*j/40)*r))
	return ring

func draw_chain(c):
	var k = view_scale
	for o in c.course.objects:
		var id = o[0]
		var p = project(c.point(o,2))
		var done = c.gone.has(id)
		var lit = c.ticks-c.flash.get(id,-100)<20
		if c.contacts and o[1] in ["crate","bank","gate","bumper","barrel"] and not done:
			continue
		if o[1]=="water":
			var water = chain_ring(c.point(o,2),o[4])
			draw_colored_polygon(water,Color("#266486"))
			draw_polyline(water,Color("#afe8ef"),2,true)
			for i in [-1,0,1]:
				draw_line(p+Vector2(-4,i*3)*k,p+Vector2(4,i*3)*k,Color("#7ec9da"),2,true)
			continue
		if o[1]=="orb":
			if done or (o.size()>5 and o[5] not in c.gone): continue
			var r = maxf(5,k*o[4])
			draw_circle(p,r+3,Color("#0d4357"))
			draw_circle(p,r+1,Color("#59f9eb"))
			draw_circle(p,r*0.52,Color("#eeffff"))
			continue
		if o[1] in ["switch","bumper","barrel","coin"]:
			if done: continue
			var tint = Color({"switch":"51edbf","bumper":"eb5474","barrel":"eb6234","coin":"ffce40"}[o[1]])
			var radius = k*o[4]
			if o[1]=="barrel":
				draw_polyline(chain_ring(c.point(o,2),c.cfg.blast),Color(1,0.54,0.26,0.75),2,true)
			draw_circle(p,radius+2,Color("#352f42"))
			draw_circle(p,radius,Color.WHITE if lit else tint)
			draw_arc(p,radius*0.72,0,TAU,32,Color.WHITE,1.5,true)
			var mark = {"switch":"↗","barrel":"!","bumper":"+","coin":"•"}[o[1]]
			draw_string(get_theme_default_font(),p+Vector2(-6,5),mark,0,-1,16,Color("#352f42"))
			continue
		if o[1]=="gate":
			draw_dashed_line(p,project(c.point(o,4)),Color("#84ffdf") if done else Color("#32374c"),2 if done else k*3,6)
			continue
		if o[1]=="precision":
			var tint = Color("#174953") if done else Color("#80ffff")
			var zone = chain_ring(c.point(o,2),o[4])
			draw_colored_polygon(zone,Color(tint,0.24))
			draw_polyline(zone,tint,2,true)
			draw_circle(p,k*1.6,tint)
		elif not done:
			var q = project(c.point(o,4))
			var tint = Color("#ff9050") if o[1]=="crate" else (Color("#93aaaa") if id in c.spent else Color("#ffe35a"))
			draw_line(p,q,Color("#343547"),k*3.4,true)
			draw_line(p,q,Color.WHITE if lit else tint,k*2.3,true)
			for i in 5:
				var m = p.lerp(q,(i+0.5)/5)
				draw_line(m-Vector2.ONE*k,m+Vector2.ONE*k,Color("#774430"),2,true)
				if o[1]=="crate": draw_line(m-Vector2(1,-1)*k,m+Vector2(1,-1)*k,Color("#774430"),2,true)
	for i in range(c.log_events.size()-1,-1,-1):
		var e = c.log_events[i]
		var age = c.ticks-e[1]
		if age>45: break
		var pos = project(e[5])
		if e[3]=="blast":
			draw_arc(pos,k*c.cfg.blast*minf(1,age/20.0),0,TAU,36,Color(1,0.73,0.17,1-age/45.0),4,true)
		if e[3] in ["destroy","bank"]:
			draw_arc(pos,k*(2+age*0.2),0,TAU,24,Color(1,1,1,1-age/45.0),2,true)
		if e[3] in ["coin","energy"]:
			var gold = e[3]=="coin"
			var label = "+%d %s"%[e[6],"M" if gold else "E"]
			var at = pos+Vector2(-12,-age*0.55-(24 if gold else 6))
			draw_string_outline(get_theme_default_font(),at,label,0,-1,16,4,Color("#123440"))
			draw_string(get_theme_default_font(),at,label,0,-1,16,Color.GOLD if gold else Color.CYAN)

func draw_dock_ground(ground):
	for row in range(ground.Y.size()-1):
		for column in range(ground.X.size()-1):
			var left: float = ground.X[column]
			var right: float = ground.X[column+1]
			var top: float = ground.Y[row]
			var bottom: float = ground.Y[row+1]
			var material: String = ground.material(Vector2((left+right)/2,(top+bottom)/2))
			var color := Color("#92bc78")
			match material:
				"wood": color = Color("#d6a16d")
				"stone": color = Color("#89a5b4")
				"grass":
					if row==1: color = Color("#73a57a")
			var shape := PackedVector2Array()
			for i in range(9):
				shape.append(project(Vector2(lerpf(left,right,i/8.0),top)))
			for i in range(8,-1,-1):
				shape.append(project(Vector2(lerpf(left,right,i/8.0),bottom)))
			draw_colored_polygon(shape,color)
			if material=="wood":
				for x in range(int(left)+3,int(right),4):
					draw_line(project(Vector2(x,top)),project(Vector2(x,bottom)),Color("#92674b"),1,true)
			if material=="stone":
				for x in range(int(left)+8,int(right),8):
					draw_line(project(Vector2(x,top)),project(Vector2(x,bottom)),Color("#577787"),1,true)
	# Contours show the falling edge of the raised wooden route.
	for y in [20,25,30]:
		var contour := PackedVector2Array()
		for x in range(24,129,4):
			contour.append(project(Vector2(x,y)))
		draw_polyline(contour,Color("#537d61"),1,true)

# Sample the same capsule in board coordinates before applying slope and shear.
func footprint(a: Vector2,b: Vector2,r: float) -> PackedVector2Array:
	if a==b: return chain_ring(a,r)
	var points := PackedVector2Array()
	var angle := (b-a).angle()
	var steps := ceili(a.distance_to(b)/2)
	for side in 2:
		for i in 17:
			points.append(project(b+r*Vector2.from_angle(angle+PI*(i/16.0-0.5))))
		var offset := r*Vector2.from_angle(angle+PI/2)
		for i in range(1,steps):
			points.append(project(b.lerp(a,float(i)/steps)+offset))
		var swap := a
		a = b
		b = swap
		angle += PI
	return points

func draw_solids(sim,front: bool):
	var c = sim.chain
	for surface in sim.surfaces:
		if surface.size()<5 or surface[3] in c.gone: continue
		var a: Vector2 = surface[0]
		var b: Vector2 = surface[1]
		var near := Sim.Sweep.nearest(sim.ball,a,b)
		var ahead: bool = project(near).y>project(sim.ball).y and c.jump==0 and sim.state==Hole.State.ROLL
		if ahead!=front: continue
		var kind = surface[4][1]
		var tint = Color({"crate":"ff9050","bank":"ffe35a","gate":"32374c","bumper":"eb5474","barrel":"eb6234"}[kind])
		if surface[3] in c.spent: tint = Color("#93aaaa")
		if c.ticks-c.flash.get(surface[3],-100)<20: tint = Color.WHITE
		var r: float = surface[2]-Hole.RADIUS
		if kind=="barrel": draw_polyline(chain_ring(a,c.cfg.blast),Color(1,0.54,0.26,0.75),2,true)
		draw_colored_polygon(footprint(a,b,r),Color("#352f42"))
		draw_colored_polygon(footprint(a,b,r*0.78),tint)
		if a==b:
			draw_string(get_theme_default_font(),project(a)+Vector2(-5,5),"!" if kind=="barrel" else "+",0,-1,15,Color.WHITE)
		elif kind in ["crate","gate"]:
			for i in 5:
				var m := a.lerp(b,(i+0.5)/5)
				var n := (b-a).normalized().orthogonal()*0.65
				draw_line(project(m-n),project(m+n),Color.WHITE,1.5)

func draw_contact_ball(sim):
	var c = sim.chain
	var ring: PackedVector2Array = chain_ring(sim.ball,Hole.RADIUS)
	draw_colored_polygon(ring,Color(0,0,0,0.36))
	var lift := 0.0
	if c.jump>0: lift = 5*sin(PI*c.jump/(120*c.strength("jump")))
	for i in ring.size(): ring[i].y -= lift*view_scale
	if c.core>0:
		draw_arc(project(sim.ball)-Vector2.DOWN*lift*view_scale,view_scale*3.2,0,TAU*c.core/(c.strength("core")*120),24,Color("#ffeaac"),3,true)
	draw_colored_polygon(ring,Color("#ff8659") if c.trait_id()=="break" else sim.equipment.ball_color)
	draw_solids(sim,true)
