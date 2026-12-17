extends Node3D
## The visible course follows the support planes in Course and the triangles in Basin.

const Course = preload("res://app/lab/course.gd")
const Basin = Course.Basin
const GRASS := Color("7da86a")
const ROUGH := Color("567c54")
const SAND := Color("d5b17a")
const ROCK := Color("766957")
const WOOD := Color("ab724b")
const SEA := Color("236962")
var materials := {}
var deck_finishes := {}
var deck_alpha := 1.0
var deck_bodies:Array[RID] = []
var contact := ShaderMaterial.new()

func _init():
	contact.shader = preload("res://app/lab/contact.gdshader")
	contact.render_priority = -1

func receiver(node:MeshInstance3D):
	var finish := node.material_override.duplicate() as StandardMaterial3D
	finish.next_pass = contact
	node.material_override = finish

func deck_part(node:MeshInstance3D,plank:bool):
	deck_bodies.append(node.get_child(0).get_rid())
	var base := node.material_override
	if not deck_finishes.has(base):
		var finish := base.duplicate() as StandardMaterial3D
		finish.cull_mode = BaseMaterial3D.CULL_BACK
		if plank: finish.next_pass = contact
		deck_finishes[base] = finish
	node.material_override = deck_finishes[base]

func beneath_deck(p:Vector3) -> bool:
	return Course.TRACK.bridge[0].has_point(Vector2(p.x,p.z)) and p.y+Course.R < Course.TRACK.bridge[1]

func update_ball(sim,dt:float):
	var point := Vector2(sim.p.x,sim.p.z)
	var floor_y := Basin.sample(point).y
	for id in Course.TRACK:
		if Course.TRACK[id][0].has_point(point):
			var top:float = sim.height(id,point.x)
			if sim.p.y >= top-0.001: floor_y = top
	var gap := clampf(sim.p.y-floor_y,0,3)
	contact.set_shader_parameter("foot",sim.p)
	contact.set_shader_parameter("radius",Course.R*(1.52+gap*0.22))
	contact.set_shader_parameter("strength",0.0 if sim.won else 0.68/(1.0+gap*0.48))
	var below := beneath_deck(sim.p)
	var target := 0.3 if below else 1.0
	if deck_alpha == target: return
	deck_alpha = move_toward(deck_alpha,target,dt*4.5)
	for finish in deck_finishes.values():
		finish.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA if deck_alpha<1 else BaseMaterial3D.TRANSPARENCY_DISABLED
		finish.albedo_color.a = deck_alpha


func material(color:Color) -> StandardMaterial3D:
	if not materials.has(color):
		var finish := StandardMaterial3D.new()
		finish.albedo_color = color
		finish.roughness = 0.95
		finish.cull_mode = BaseMaterial3D.CULL_DISABLED
		materials[color] = finish
	return materials[color]

func mesh(shape:Mesh,position:Vector3,color:Color,occludes:=false) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.mesh = shape
	instance.position = position
	instance.material_override = material(color)
	add_child(instance)
	if occludes:
		var body := StaticBody3D.new()
		body.collision_layer = 2
		body.collision_mask = 0
		var hitbox := CollisionShape3D.new()
		hitbox.shape = shape.create_trimesh_shape()
		instance.add_child(body)
		body.add_child(hitbox)
	return instance

func box(position:Vector3,size:Vector3,color:Color,occludes:=false) -> MeshInstance3D:
	var shape := BoxMesh.new()
	shape.size = size
	return mesh(shape,position,color,occludes)

func sphere(position:Vector3,radius:float,color:Color) -> MeshInstance3D:
	var shape := SphereMesh.new()
	shape.radius = radius
	shape.height = radius*2
	shape.radial_segments = 16
	shape.rings = 8
	return mesh(shape,position,color)

func cylinder(position:Vector3,radius:float,height:float,color:Color,occludes:=false) -> MeshInstance3D:
	var shape := CylinderMesh.new()
	shape.top_radius = radius
	shape.bottom_radius = radius
	shape.height = height
	shape.radial_segments = 12
	return mesh(shape,position,color,occludes)

func triangle(surface:SurfaceTool,a:Vector3,b:Vector3,c:Vector3,paint_basin:=false):
	var normal := (c-a).cross(b-a).normalized()
	for vertex:Vector3 in [a,b,c]:
		if paint_basin:
			surface.set_color(ROUGH.lerp(SAND,smoothstep(0.0,0.52,-vertex.y)))
		surface.set_normal(normal)
		surface.add_vertex(vertex)

func quad(surface:SurfaceTool,a:Vector3,b:Vector3,c:Vector3,d:Vector3):
	triangle(surface,a,b,c)
	triangle(surface,a,c,d)

func surface() -> SurfaceTool:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	return tool

func rect(tool:SurfaceTool,x0:float,x1:float,z0:float,z1:float,y:float):
	quad(tool,Vector3(x0,y,z0),Vector3(x1,y,z0),Vector3(x1,y,z1),Vector3(x0,y,z1))

var patches := Node3D.new()

func build_patches():
	add_child(patches)
	patches.hide()
	var rng := RandomNumberGenerator.new()
	rng.seed = 59
	for id in Course.PATCHES:
		var area:Rect2 = Course.PATCHES[id]
		var sand:bool = id=="sand"
		var paint := surface()
		var cols := 64 if sand else 16
		var rows := 40 if sand else 3
		var cell := area.size/Vector2(cols,rows)
		for j in rows:
			for i in cols:
				var a := area.position+cell*Vector2(i,j)
				var tone := SAND.lightened(0.18) if sand else Color("8399ac")
				paint.set_color(tone.darkened(rng.randf_range(0,0.13)))
				var gap := 0.0 if sand else 0.016
				rect(paint,a.x,a.x+cell.x-gap,a.y,a.y+cell.y-gap,0.006)
		var tiles := mesh(paint.commit(),Vector3.ZERO,Color.WHITE)
		tiles.reparent(patches)
		receiver(tiles)
		tiles.material_override.vertex_color_use_as_albedo = true
		tiles.material_override.vertex_color_is_srgb = true

func build(sim):
	build_patches()
	var ground := surface()
	var rough := surface()
	var inset := surface()
	var cup_mesh := surface()
	# Split at the inlet, the depression and a square patch around the cup.
	var xs := [-11.0,-8.5,0.0,3.0,4.7,8.25,9.75,10.4,11.0]
	var zs := [-4.0,-0.75,0.75,1.15,1.5,3.7,4.0]
	for i in xs.size()-1:
		for j in zs.size()-1:
			var center := Vector2((xs[i]+xs[i+1])/2,(zs[j]+zs[j+1])/2)
			if Course.WATER.has_point(center) or Basin.contains(center): continue
			if i==5 and j==1: continue
			rect(rough if j==0 or j>=3 or i==0 or i==7 else ground,xs[i],xs[i+1],zs[j],zs[j+1],0)
	for row in Basin.Z.size()-1:
		for col in Basin.X.size()-1:
			var a := Basin.vertex(col,row)
			var b := Basin.vertex(col+1,row)
			var c := Basin.vertex(col+1,row+1)
			var d := Basin.vertex(col,row+1)
			triangle(inset,a,b,c,true)
			triangle(inset,a,c,d,true)
	var cup := Course.CUP
	var liner := surface()
	for i in 32:
		var angle := TAU*i/32
		var next_angle := TAU*(i+1)/32
		var a := Vector3(cos(angle),0,sin(angle))
		var b := Vector3(cos(next_angle),0,sin(next_angle))
		var a_square := a*(0.75/maxf(absf(a.x),absf(a.z)))
		var b_square := b*(0.75/maxf(absf(b.x),absf(b.z)))
		quad(cup_mesh,cup+a*0.32,cup+a_square,cup+b_square,cup+b*0.32)
		quad(liner,cup+a*0.32-Vector3.UP*0.36,cup+a*0.32,
			cup+b*0.32,cup+b*0.32-Vector3.UP*0.36)
	receiver(mesh(ground.commit(),Vector3.ZERO,GRASS,true))
	receiver(mesh(rough.commit(),Vector3.ZERO,ROUGH,true))
	var basin_mesh := mesh(inset.commit(),Vector3.ZERO,Color.WHITE,true)
	var basin_finish := material(Color.WHITE).duplicate() as StandardMaterial3D
	basin_finish.vertex_color_use_as_albedo = true
	basin_mesh.material_override = basin_finish
	receiver(basin_mesh)
	receiver(mesh(cup_mesh.commit(),Vector3.ZERO,GRASS,true))
	mesh(liner.commit(),Vector3.ZERO,Color("403c32"),true)
	cylinder(cup-Vector3.UP*0.365,0.32,0.01,Color("35392d"))
	cylinder(cup+Vector3.UP*0.79,0.025,1.58,Color("fff0cd"))
	var flag := surface()
	triangle(flag,cup+Vector3(0,1.58,0),cup+Vector3(0.76,1.37,0),cup+Vector3(0,1.17,0))
	mesh(flag.commit(),Vector3.ZERO,Color("d44f3f"))
	raised_tracks(sim)
	shore()
	details()

func raised_tracks(sim):
	for id in ["ramp","slope"]:
		var area:Rect2 = Course.TRACK[id][0]
		var a := Vector3(area.position.x,sim.height(id,area.position.x),area.position.y)
		var b := Vector3(area.end.x,sim.height(id,area.end.x),area.position.y)
		var c := Vector3(b.x,b.y,area.end.y)
		var d := Vector3(a.x,a.y,area.end.y)
		var top := surface()
		quad(top,a,b,c,d)
		receiver(mesh(top.commit(),Vector3.ZERO,GRASS.lightened(0.14),true))
		var cliff := surface()
		for edge in [[b,c],[c,d],[d,a]]:
			var from:Vector3 = edge[0]
			var to:Vector3 = edge[1]
			if from.y==0 and to.y==0: continue
			quad(cliff,from,Vector3(from.x,0,from.z),Vector3(to.x,0,to.z),to)
		mesh(cliff.commit(),Vector3.ZERO,ROCK,true)
	var deck:Rect2 = Course.TRACK.bridge[0]
	var plank_width := deck.size.x/16
	var top_y:float = Course.TRACK.bridge[1]
	for i in 16:
		var color := WOOD.lightened(0.07*(i%3))
		deck_part(box(Vector3(deck.position.x+(i+0.5)*plank_width,top_y-Course.DECK_THICKNESS/2,deck.get_center().y),
			Vector3(plank_width+0.001,Course.DECK_THICKNESS,deck.size.y),color,true),true)
	for z in [-3.79,-0.86]:
		deck_part(box(Vector3(2,1.25,z),Vector3(4,0.19,0.16),WOOD.darkened(0.26),true),false)
	for pier in Course.PIERS:
		cylinder(Vector3(pier.x,0.65,pier.y),Course.PIER_RADIUS,1.3,WOOD.darkened(0.25),true)
	# The raised runway ends at X=-1. The sand below the jump is part of the fairway.

func shore():
	var inlet := surface()
	rect(inlet,0,3,1.5,4.15,0)
	var water:MeshInstance3D = mesh(inlet.commit(),Vector3.ZERO,Color("418d87"))
	receiver(water)
	water.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var sea := PlaneMesh.new()
	sea.size = Vector2(250,250)
	var ocean := mesh(sea,Vector3(0,-1.55,0),SEA)
	ocean.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var terrain_edge := surface()
	var cliff := surface()
	var foot := surface()
	var foam := surface()
	var channel := surface()
	var inner := [
		Vector3(-11,0,-4),Vector3(-4,0,-4),Vector3(4,0,-4),Vector3(11,0,-4),
		Vector3(11,0,4),Vector3(3,0,4),Vector3(0,0,4),Vector3(-11,0,4)]
	var outer := [
		Vector3(-11.9,-0.32,-4.65),Vector3(-4.2,-0.22,-5.23),Vector3(4.2,-0.32,-5.45),Vector3(11.7,-0.42,-4.58),
		Vector3(11.45,-0.42,4.48),Vector3(3.2,-0.52,4.55),Vector3(-0.1,-0.5,4.58),Vector3(-11.5,-0.35,4.58)]
	for i in inner.size():
		var next := (i+1)%inner.size()
		var a:Vector3 = outer[i]
		var b:Vector3 = outer[next]
		if i==5:
			var mouth_a := Vector3(a.x,-1.542,a.z*1.13)
			var mouth_b := Vector3(b.x,-1.542,b.z*1.13)
			var lip_a := Vector3(inner[i].x,0,4.1)
			var lip_b := Vector3(inner[next].x,0,4.1)
			quad(channel,lip_a,mouth_a,mouth_b,lip_b)
			quad(cliff,inner[i],lip_a,mouth_a,a)
			quad(cliff,inner[next],b,mouth_b,lip_b)
			continue
		quad(terrain_edge,inner[i],a,b,inner[next])
		var ledge_a := Vector3(a.x*1.026,-0.92,a.z*1.045)
		var ledge_b := Vector3(b.x*1.026,-0.92,b.z*1.045)
		quad(cliff,a,ledge_a,ledge_b,b)
		quad(foot,ledge_a,Vector3(a.x*1.06,-1.56,a.z*1.13),
			Vector3(b.x*1.06,-1.56,b.z*1.13),ledge_b)
		if i in [0,2,3,4,6,7]:
			var foam_a := Vector3(a.x*1.069,-1.54,a.z*1.16)
			var foam_b := Vector3(b.x*1.069,-1.54,b.z*1.16)
			var width := Vector3(a.x*0.004,0,a.z*0.012)
			quad(foam,foam_a,foam_b,foam_b+width,foam_a+width)
	mesh(channel.commit(),Vector3.ZERO,Color("418d87")).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mesh(foam.commit(),Vector3.ZERO,Color("7db5a0")).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mesh(terrain_edge.commit(),Vector3.ZERO,ROUGH,true)
	mesh(cliff.commit(),Vector3.ZERO,ROCK)
	mesh(foot.commit(),Vector3.ZERO,SAND)
	for side in [-1,1]:
		box(Vector3(side*11.1,0.24,0),Vector3(0.2,0.48,8),ROCK,true)
	box(Vector3(0,0.24,-4.12),Vector3(22,0.48,0.24),ROCK,true)
	for section in [Vector2(-11,0),Vector2(3,11)]:
		box(Vector3((section.x+section.y)/2,0.24,4.12),Vector3(section.y-section.x,0.48,0.24),ROCK,true)

func details():
	# Short flush guide lines on the turf and the launch lip.
	var markings := surface()
	for i in 8:
		var x := -9.7+i*2.7
		rect(markings,x,x+0.22,-0.36,-0.33,0.008)
	rect(markings,-7.34,-6.66,0.34,0.39,0.008)
	var markings_mesh := mesh(markings.commit(),Vector3.ZERO,GRASS.lightened(0.3))
	markings_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	receiver(markings_mesh)
	var lip := surface()
	quad(lip,Vector3(-1.18,1.42,-3.94),Vector3(-1.02,1.5,-3.94),
		Vector3(-1.02,1.5,-0.7),Vector3(-1.18,1.42,-0.7))
	var lip_mesh := mesh(lip.commit(),Vector3.ZERO,SAND)
	lip_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	receiver(lip_mesh)
	# Reed tufts and bare rocks are entirely outside the playfield.
	var rng := RandomNumberGenerator.new()
	rng.seed = 538
	for i in 21:
		var x := rng.randf_range(-10.4,10.4)
		var z := rng.randf_range(-4.65,-4.25)
		var pos := Vector3(x,-0.02,z)
		if i%3==0:
			var rock := sphere(pos,0.22,ROCK.lightened(0.28))
			rock.scale = Vector3(1.5,0.65,1)
		else:
			for j in 3:
				var reed := box(pos+Vector3(0.07*(j-1),0.14,0),Vector3(0.06,0.37+0.06*j,0.065),GRASS.darkened(0.15))
				reed.rotation.z = (1-j)*0.21
	for item in [
		Vector3(-10.75,-0.04,-4.42),Vector3(-6.0,-0.12,-4.71),Vector3(7.6,-0.13,-4.62),
		Vector3(9.6,-0.18,4.35),Vector3(-7.8,-0.17,4.36)
	]:
		var stone := sphere(item,0.33,ROCK.lightened(0.28))
		stone.scale = Vector3(1.25,0.9,0.78)
		stone.rotation.y = rng.randf()*PI
	var ripples := surface()
	for i in 27:
		var z := rng.randf_range(4.9,8.6)
		var x := rng.randf_range(-14,14)
		rect(ripples,x,x+rng.randf_range(0.28,1.35),z,z+0.027,-1.542)
	mesh(ripples.commit(),Vector3.ZERO,SEA.lightened(0.21)).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
