extends SubViewport

var camera := Camera3D.new()
var batch := SurfaceTool.new()
var art := RandomNumberGenerator.new()
var key := ""
var land := MeshInstance3D.new()
var material := ShaderMaterial.new()

var golf := MeshInstance3D.new()
var ball_sphere := Vector4.ZERO
var previous := Vector2.INF

var path = MeshInstance3D.new()
var ink = StandardMaterial3D.new()

func _ready():
	path.mesh = ImmediateMesh.new()
	path.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	ink.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	ink.vertex_color_use_as_albedo = true
	ink.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	ink.cull_mode = BaseMaterial3D.CULL_DISABLED
	add_child(path)
	golf.mesh = SphereMesh.new()
	var surface = ShaderMaterial.new()
	surface.shader = preload("res://app/coast/golf.gdshader")
	golf.material_override = surface
	add_child(golf)
	own_world_3d = true
	camera.set_perspective(56,0.1,340)
	add_child(camera)
	add_child(land)
	material.shader = preload("res://app/coast/foreground.gdshader")
	var sun = DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-52,-36,0)
	sun.light_energy = 0.51
	sun.light_color = Color("fff1d5")
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 210
	add_child(sun)
	var sky = Environment.new()
	sky.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	sky.ambient_light_color = Color("cceaff")
	sky.ambient_light_energy = 0.38
	sky.background_mode = Environment.BG_SKY
	sky.sky = Sky.new()
	var atmosphere = ProceduralSkyMaterial.new()
	atmosphere.sky_horizon_color = Color("99daf6")
	atmosphere.ground_horizon_color = atmosphere.sky_horizon_color
	atmosphere.sky_top_color = Color("348bd5")
	sky.sky.sky_material = atmosphere
	camera.environment = sky
	var sea = MeshInstance3D.new()
	sea.mesh = PlaneMesh.new()
	sea.mesh.size = Vector2(1000,1000)
	sea.position.y = -2
	var mat = ShaderMaterial.new()
	mat.shader = preload("res://app/coast/waves.gdshader")
	sea.material_override = mat
	add_child(sea)

func sync(board,bay):
	size = Vector2i(board.size).max(Vector2i(2,2))
	var visual_radius = bay.Motion81.R if bay.stable else clampf(7.5/board.view_scale,0.53,1.0)
	golf.scale = Vector3.ONE*visual_radius*2
	golf.position = Vector3(bay.ball.x,bay.ground(bay.ball)+bay.z+visual_radius,bay.ball.y)
	var cut = 0.0 if bay.falling or bay.cup else visual_radius*0.99
	ball_sphere = Vector4(golf.position.x,golf.position.y,golf.position.z,cut)
	material.set_shader_parameter("ball_sphere",ball_sphere)
	var delta = bay.ball-previous
	if previous.is_finite() and delta.length()>0.0001 and delta.length()<3:
		golf.global_rotate(Vector3(delta.y,0,-delta.x).normalized(),delta.length()/visual_radius)
	previous = bay.ball
	var next = str(bay.seed_id)+bay.zone+str(bay.natural)+str(bay.vertical)
	if next==key: return
	key = next
	art.seed = bay.seed_id ^ 701
	batch.begin(Mesh.PRIMITIVE_TRIANGLES)
	var area = bay.zones[bay.zone]
	if bay.natural: landscape(bay,area)
	for m in ([] if bay.natural else area.modules):
		var r = m.footprint
		var kind = m.tags[0]
		var p = r.get_center()
		if kind=="rock":
			for i in range(int(r.position.y),int(r.end.y),2):
				var h = minf(2,r.end.y-i)
				block(p.x,i+h/2,0,2,h,m.height,art_choice(["776457","887a69","625960"]))
				block(p.x,i+h/2,m.height-0.04,1.65,h*0.82,0.04,"b3a282")
			continue
		var tint = {"pier":"684032","grass":"6da358","sand":"d1af77","grade":"daba80","cache":"88af53"}[kind]
		block(p.x,p.y,-2.2,r.size.x,r.size.y,2.2,tint)
		if kind=="pier":
			for i in 44:
				block(p.x,i+0.5,0,6,0.91,0.04,art_choice(["b9824e","da9958","cb8956"]))
				for side in [-2.55,2.55]: block(p.x+side,i+0.5,0.04,0.21,0.21,0.02,"513b32")
			continue
		for i in int(r.get_area()*0.28):
			var x = art.randf_range(r.position.x+0.45,r.end.x-0.45)
			var y = art.randf_range(r.position.y+0.3,r.end.y-0.3)
			var shade = Color(tint).lerp(Color("fff7aa") if i%3 else Color("264b36"),0.17)
			block(x,y,0,art.randf_range(0.25,0.85),0.32,0.01,shade)
			if i%4==0: block(x+0.32,y+0.27,0,0.3,0.22,0.011,shade)
	var s = area.slope
	for i in [] if bay.natural else range(int(s.position.y)+2,int(s.end.y),5):
		for j in range(-2,3):
			block(s.get_center().x+j*0.65,i-sign(area.gravity)*abs(j)*0.42,0,0.68,0.66,0.04,"c19260")
	# Low, submerged shelves follow the same footprints as the playable coast.
	if bay.exploring and not bay.natural:
		for m in area.modules:
			if m.tags[0]=="rock": continue
			var rect = m.footprint
			for edge in [rect.position.y,rect.end.y]:
				for i in int(rect.size.x):
					block(rect.position.x+i+0.5,edge,-2.3,1.2,art.randf_range(0.7,2.2),art.randf_range(0.5,1.8),art_choice(["887a69","ac8973","736572"]))
	elif not bay.natural:
		for y in [-0.85,44.85]:
			for x in range(0,101,2):
				var top = art.randf_range(-0.9,0.3)
				block(x,y,-2.4,2.1,1.65,2.4+top,art_choice(["736572","887a69","545568","ac8973"]))
				block(x,y,top,1.6,1.35,0.15,"c1a681")
				if x%8==0:
					for j in 5:
						block(x+j*0.31,y,top,0.36,0.45,art.randf_range(0.65,1.85),art_choice(["206957","9fc94b","418649"]))
					block(x,y,top+1,0.42,0.42,0.45,"ffaf49")
		for x in [-1.1,101.1]:
			for y in range(0,45,2):
				var w = art.randf_range(1.0,2.1)
				block(x,y,-2.3,w,2.12,2.4,art_choice(["8d7667","645967","9a8774"]))
				block(x,y,0.1,w*0.85,1.65,0.2,"bca077")
				if y%6==0:
					for i in 6:
						block(x+art.randf_range(-0.45,0.45),y+i*0.23,0.2,0.55,0.4,art.randf_range(0.5,2.2),art_choice(["558638","185743","88b33b"]))
		for x in [4,21,62,92]:
			for i in 8:
				var w = art.randf_range(1,3)
				var y = art.randf_range(-7,-3)
				block(x+i*0.9,y,-2.2,w,w,art.randf_range(0.6,2.9),art_choice(["534e5c","726476","967966"]))
		if bay.seed_id==7029 and bay.zone=="bay": coast_sample(area)
	for id in area.exits:
		var main = id=="main.v1"
		var p = area.exits[id]+Vector2(0,(-7 if main else 7) if bay.vertical else -3.7)
		var z = bay.ground(p)
		for layer in ([[5,1,"42515b"],[4,2,"fff0cf"],[3.7,1.6,"e14a37"],[3.4,2,"fff0cf"],[3,1.5,"e14a37"],[2.8,1,"fff0cf"],[4,0.6,"284253"],[2.3,1.7,"ffbf47"],[3,0.55,"b4322a"],[1.8,0.65,"ee6741"],[0.4,1,"243e47"]] if main else [[3,0.7,"144959"],[2.6,1,"ffa225"],[2,0.7,"fff0cf"],[1.6,1,"e4523e"],[0.3,2.8,"254057"]]):
			block(p.x,p.y,z,layer[0],layer[0],layer[1],layer[2])
			z += layer[1]
		if main:
			for h in [2,5.3,7.4]: block(p.x,p.y+1.73,h+bay.ground(p),0.8,0.65,0.95,"243f49")
		else: block(p.x+1,p.y,z-1.4,2,0.25,1.4,"ffdf41")
	batch.generate_normals()
	batch.set_material(material)
	land.mesh = batch.commit()
	batch.clear()

func art_choice(items):
	return items[art.randi_range(0,items.size()-1)]

func block(x,y,z,w,d,h,color):
	var corners = []
	for i in 8:
		var depth = y+d*((i>>1&1)-0.5)
		corners.append(Vector3(x+w*((i&1)-0.5),z+h*(i>>2),depth))
	batch.set_color(Color(color))
	for index in [4,5,7,4,7,6,6,7,3,6,3,2,0,1,5,0,5,4,0,4,6,0,6,2,1,3,7,1,7,5]:
		batch.add_vertex(corners[index])

func coast_sample(area):
	# All relief outside the playable rectangle. Only flat sand flecks inside.
	for side in [-1,1]:
		for i in 70:
			var x = i*1.45
			var d = 2.8+sin(x*0.27)+0.7*cos(x*0.64)
			var y = (0 if side<0 else 44)+side*(1+d*0.5)
			block(x,y,-2.3,1.8,d,art.randf_range(1.1,2.1),art_choice(["96786a","706575","d4ae79"]))
			if i%13<4:
				for j in 6:
					var h = art.randf_range(0.6,3.9)
					block(x+art.randf(),y+side*art.randf(),-1,0.56,0.69,h,art_choice(["25685c","438756","98b948"]))
	for i in 12:
		var center = Vector2(134+16*sin(i*3.1),i*14-93)
		var height = art.randf_range(3,14)
		for j in 4:
			var pos = center+Vector2.from_angle(j*2.4)*j*2.3
			outcrop(pos,8-j,height*(1-j*0.21))
	for m in area.modules:
		if m.tags[0]!="sand": continue
		for x in [m.footprint.position.x,m.footprint.end.x]:
			for i in 140:
				var y = art.randf_range(0.5,43.5)
				var px = x+sin(y*0.67)*0.55+art.randf_range(-1,1)
				if px>0.6 and px<99.4:
					block(px,y,0.012,0.7,0.37,0.004,art_choice(["d8bd80","dfca91","ccbd73"]))

func outcrop(at,width,height):
	var base = []
	var rim = []
	for i in 8:
		var v = Vector2.from_angle(i*PI/4)*width*art.randf_range(0.8,1.16)
		base.append(Vector3(at.x+v.x,-2.2,at.y+v.y))
		rim.append(Vector3(at.x+v.x*0.6,height*art.randf_range(0.67,0.92),at.y+v.y*0.6))
	for i in 8:
		var j = (i+1)%8
		batch.set_color(Color(art_choice(["527989","59818a","63838d"])))
		for p in [base[i],base[j],rim[j],base[i],rim[j],rim[i]]: batch.add_vertex(p)
		batch.set_color(Color("60957b"))
		for p in [rim[i],rim[j],Vector3(at.x,height,at.y)]: batch.add_vertex(p)

func landscape(bay,area):
	if bay.vertical:
		for center in area.exits.values(): shaft(bay,center)
		var parts = bay.Motion81.bridge(bay)
		var slab = parts.pop_front()
		var width = slab.size.x/16
		for i in 16:
			var x = slab.position.x+width*(i+0.5)
			block(x,slab.get_center().y,slab.position.z,width,slab.size.y,slab.size.z,["bb7944","d59b5e","cc8a50"][i%3])
		for part in parts:
			var c = part.get_center()
			block(c.x,c.y,part.position.z,part.size.x,part.size.y,part.size.z,"754733" if part.size.x>1 else "905832")
	var cells = {}
	for i in 200:
		for j in 88:
			var p = Vector2(i,j)*0.5+Vector2.ONE*0.25
			if not bay.water(p): cells[Vector2i(i,j)] = p
	for cell in cells:
		var p = cells[cell]
		var h = bay.ground(p)
		var dx = absf(p.x-area.wall.a.x)
		var wood = dx<3
		var grass = p.x<area.wall.a.x or p.x>=area.slope.end.x
		var tint = Color("79ae58" if grass else "e2bd80")
		if wood: tint = Color(["bd8051","d49c62","c48b53"][cell.y%3])
		var variation = sin(p.x*1.1+sin(p.y))*cos(p.y*0.75)*0.055+art.randf_range(-0.04,0.05)
		var corners = []
		for v in [Vector2.ZERO,Vector2.RIGHT,Vector2.ONE,Vector2.DOWN]:
			var q = Vector2(cell)*0.5+v*0.5
			corners.append(Vector3(q.x,bay.ground(q),q.y))
		for i in 4:
			if cells.has(cell+[Vector2i.UP,Vector2i.RIGHT,Vector2i.DOWN,Vector2i.LEFT][i]): continue
			var a = corners[i]
			var b = corners[(i+1)%4]
			tint = Color("edcf96") if not wood else tint
			for band in [[0.0,0.26,tint.darkened(0.18)],[0.26,h+1.77,Color("987963")],[h+1.77,h+2.2,Color("75c8b5")]]:
				batch.set_color(band[2])
				var u = Vector3.DOWN*band[0]
				var w = Vector3.DOWN*band[1]
				for vertex in [a+u,a+w,b+w,a+u,b+w,b+u]: batch.add_vertex(vertex)
			if grass and dx>4 and cell.x%3==0 and i==0:
				for k in 4:
					block(p.x+k*0.09-0.14,p.y+art.randf_range(-0.12,0.12),h-0.05,0.1,0.14,art.randf_range(0.23,0.66),art_choice(["426b46","b1cc59","52864c"]))
		var cut = false
		for exit_point in area.exits.values():
			var delta = (p-exit_point).abs()
			if p.distance_to(exit_point)<(bay.CAPTURE_RADIUS if bay.vertical else 3.4):
				tint = Color("478452" if bay.vertical else "154451")
			if bay.vertical and maxf(delta.x,delta.y)<1.5: cut = true
		if cut: continue
		batch.set_color(tint.lightened(variation))
		for i in [0,1,2,0,2,3]: batch.add_vertex(corners[i])
		if not wood and dx<14 and art.randf()<0.12:
			var accent = art_choice(["4b8948","b9d263","679c4a"] if grass else ["eccf95","bd975e","f6dcaa"])
			for k in 3:
				block(p.x+k*0.065,p.y+art.randf_range(-0.16,0.16),h,0.08,0.105,art.randf_range(0.06,0.28) if grass else 0.015,accent)
		if wood and dx==0.25 and p.x>area.wall.a.x:
			block(area.wall.a.x,p.y,0,6,0.46,0.035,art_choice(["d6a363","bb7d47","ca935c"]))
			for side in [-2.65,2.65]: block(area.wall.a.x+side,p.y,0.035,0.11,0.11,0.02,"604339")
	for i in range(int(area.wall.a.y),int(area.wall.b.y)):
		var center = Vector2(area.wall.a.x,i+0.5)
		reef(center,area.wall.height)
	for tip in [area.wall.a,area.wall.b]:
		reef(tip,area.wall.height)
	for side in [-1,1]:
		for i in 8:
			outcrop(Vector2(18+10*i,22+side*(27+art.randf_range(1,6))),art.randf_range(2,5),art.randf_range(1,6))
	for i in 14:
		outcrop(Vector2(26+i*1.3,-3+sin(i)),art.randf_range(0.8,1.9),art.randf_range(0.4,2.6))

# Overlapping, bevelled stones along the collision capsule.
func reef(at,height):
	var base = []
	var mid = []
	var cap = []
	var peak = Vector3(at.x,height,at.y)
	for i in 8:
		var a = TAU*i/8
		var v = Vector3(cos(a),0,sin(a))
		base.append(peak+v-Vector3.UP*height)
		mid.append(peak+v*art.randf_range(0.89,1.0)-Vector3.UP*art.randf_range(0.28,1.0))
		cap.append(peak+v*art.randf_range(0.42,0.75)-Vector3.UP*art.randf_range(0,0.24))
	for i in 8:
		var j = (i+1)%8
		batch.set_color(Color(art_choice(["736674","847576","615d6a"])))
		for p in [base[i],base[j],mid[j],base[i],mid[j],mid[i]]: batch.add_vertex(p)
		batch.set_color(Color(art_choice(["a59482","baa890","8e8780"])))
		for p in [mid[i],mid[j],cap[j],mid[i],cap[j],cap[i]]: batch.add_vertex(p)
		batch.set_color(Color(art_choice(["bfae96","95a560","dbbf98"])))
		for p in [cap[i],cap[j],peak]: batch.add_vertex(p)

# Stitch the square terrain boundary to a circular lip with 48 segments.
func shaft(bay,center):
	var h = bay.ground(center)
	for side in [Vector2.RIGHT,Vector2.DOWN,Vector2.LEFT,Vector2.UP]:
		for i in 12:
			var edges = []
			for j in [i,i+1]:
				var d = side*1.5-side.orthogonal()*(j*0.25-1.5)
				var outer = center+d
				var lip = center+d.normalized()*1.34
				var inner = center+d.normalized()*1.25
				edges.append([Vector3(outer.x,bay.ground(outer),outer.y),
					Vector3(lip.x,h,lip.y),Vector3(inner.x,h+0.035,inner.y),
					Vector3(inner.x,h-0.26,inner.y),Vector3(inner.x,h-2.7,inner.y),
					Vector3(center.x,h-2.7,center.y)])
			for band in 5:
				batch.set_color(Color(["478452","dbc58d","805942","233942","102635"][band]))
				for index in ([0,1,3] if band==4 else [0,1,3,0,3,2]):
					batch.add_vertex(edges[index%2][band+(index>>1)])
