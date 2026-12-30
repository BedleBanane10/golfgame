extends SubViewport

var camera := Camera3D.new()
var batch := SurfaceTool.new()
var art := RandomNumberGenerator.new()
var key := ""
var land := MeshInstance3D.new()
var material := ShaderMaterial.new()

func _ready():
	own_world_3d = true
	camera.set_perspective(58,0.1,340)
	add_child(camera)
	add_child(land)
	material.shader = preload("res://app/coast/foreground.gdshader")
	var sun = DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-52,-36,0)
	sun.light_energy = 0.64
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
	material.set_shader_parameter("shadow_uv",board.project(bay.ball)/board.size)
	material.set_shader_parameter("ball_depth",-camera.to_local(Vector3(bay.ball.x,0,bay.ball.y)).z)
	var next = str(bay.seed_id)+bay.zone
	if next==key: return
	key = next
	art.seed = bay.seed_id ^ 701
	batch.begin(Mesh.PRIMITIVE_TRIANGLES)
	var area = bay.zones[bay.zone]
	for m in area.modules:
		var r = m.footprint
		var kind = m.tags[0]
		var p = r.get_center()
		if kind=="rock":
			for i in range(int(r.position.y),int(r.end.y),2):
				var h = minf(2,r.end.y-i)
				block(p.x,i+h/2,0,2,h,m.height,art_choice(["776457","887a69","625960"]))
				block(p.x,i+h/2,m.height,1.65,h*0.82,0.04,"b3a282")
			continue
		var tint = {"pier":"684032","grass":"6da358","sand":"e7c68e","grade":"ecd199","cache":"88af53"}[kind]
		block(p.x,p.y,-2.2,r.size.x,r.size.y,2.2,tint)
		if kind=="pier":
			for i in 44:
				block(p.x,i+0.5,0,6,0.91,0.04,art_choice(["b9824e","da9958","cb8956"]))
				for side in [-2.55,2.55]: block(p.x+side,i+0.5,0.04,0.21,0.21,0.02,"513b32")
			continue
		for i in int(r.get_area()*0.28):
			var x = art.randf_range(r.position.x+0.45,r.end.x-0.45)
			var y = art.randf_range(0.3,43.7)
			var shade = Color(tint).lerp(Color("fff7aa") if i%3 else Color("264b36"),0.17)
			block(x,y,0,art.randf_range(0.25,0.85),0.32,0.01,shade)
			if i%4==0: block(x+0.32,y+0.27,0,0.3,0.22,0.011,shade)
	var s = area.slope
	for i in range(int(s.position.y)+2,int(s.end.y),5):
		for j in range(-2,3):
			block(s.get_center().x+j*0.65,i-sign(area.gravity)*abs(j)*0.42,0,0.68,0.66,0.04,"c19260")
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
	for id in area.exits:
		var p = area.exits[id]+Vector2(0,-3.7)
		var main = id=="main.v1"
		var z = 0.0
		for layer in ([[5,1,"42515b"],[4,2,"fff0cf"],[3.7,1.6,"e14a37"],[3.4,2,"fff0cf"],[3,1.5,"e14a37"],[2.8,1,"fff0cf"],[4,0.6,"284253"],[2.3,1.7,"ffbf47"],[3,0.55,"b4322a"],[1.8,0.65,"ee6741"],[0.4,1,"243e47"]] if main else [[3,0.7,"144959"],[2.6,1,"ffa225"],[2,0.7,"fff0cf"],[1.6,1,"e4523e"],[0.3,2.8,"254057"]]):
			block(p.x,p.y,z,layer[0],layer[0],layer[1],layer[2])
			z += layer[1]
		if main:
			for h in [2,5.3,7.4]: block(p.x,p.y+1.73,h,0.8,0.65,0.95,"243f49")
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
