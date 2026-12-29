extends "res://app/pull_aim.gd"

var trail := []

func layout_board() -> void:
	view_scale = maxf(0.1,minf((size.x-24)/110,(size.y-40)/32))
	origin = size/2-COURSE_PROJECTION*Vector2(50,21)*view_scale
	queue_redraw()

func caption(at,text):
	draw_string(ThemeDB.fallback_font,project(at)+Vector2(-42,-9),text,HORIZONTAL_ALIGNMENT_CENTER,84,13,Color.WHITE)

func _draw():
	var bay = hole
	if not bay: return
	draw_rect(Rect2(Vector2.ZERO,size),Color("135469"))
	draw_colored_polygon(quad(0,0,100,44,Vector2(0,6)),Color("b18a61"))
	draw_colored_polygon(quad(0,0,100,44),Color("468663"))
	draw_colored_polygon(quad(1,1,99,14),Color("609c71"))
	draw_colored_polygon(quad(51,17,70,44),Color("35705c"))
	caption(Vector2(60,23),"Gefälle ↓")
	caption(Vector2(19,9),"Nordweg")
	for i in range(15,45,2):
		var pos = project(Vector2(44,i))
		draw_circle(pos,view_scale*2,Color("663f36"))
		draw_circle(pos+Vector2.UP*2.6*view_scale,view_scale*1.85,Color("ce9863"))
	caption(Vector2(44,14),"Steg")
	if not bay.found:
		draw_circle(project(bay.shell),view_scale*2,Color("ffd984"))
		caption(bay.shell,"Muschel")
	if not bay.chain.gone.has("orb.v1"):
		draw_circle(project(Vector2(35,9)),view_scale*1.7,Color.CYAN)
	for id in bay.EXITS:
		var pos = project(bay.EXITS[id])
		if id=="main.v1":
			draw_rect(Rect2(pos+Vector2(-26,-34),Vector2(13,34)),Color.FLORAL_WHITE)
			for y in [-32,-15]: draw_rect(Rect2(pos+Vector2(-26,y),Vector2(13,7)),Color.CORAL)
			draw_circle(pos+Vector2(-19,-36),4,Color.GOLD)
		draw_circle(pos,view_scale*3.5,Color("194537"))
		draw_line(pos,pos+Vector2.UP*22,Color.WHITE,2)
		draw_rect(Rect2(pos+Vector2(0,-23),Vector2(13,8)),Color.CORAL if id=="main.v1" else Color.GOLD)
		caption(bay.EXITS[id]+Vector2(0,8),"Leuchtturm" if id=="main.v1" else "Boje")
	if bay.crab: draw_crab(bay)
	for pt in trail:
		draw_circle(project(pt[0])+Vector2.UP*pt[1]*view_scale,2,Color.GOLD if pt[1]>0 else Color.WHITE)
	draw_circle(project(bay.ball),6,Color(0,0,0,0.4))
	draw_circle(project(bay.ball)+Vector2.UP*(4+bay.z*view_scale),6,Color.WHITE)

func draw_crab(bay):
	var c = bay.crab
	var p = project(c.pos)
	var r = c.SPEC.radius*view_scale
	if not c.hp:
		if c.SPEC.loot not in bay.finds:
			draw_circle(p,r*0.55,Color.GOLD)
			caption(c.pos,"Messing")
		caption(c.pos+Vector2.DOWN*6,"Besiegt")
		return
	var color = Color.CORAL
	var label = "Patrouille"
	if c.warning:
		label = "Stoß!"
		color = Color.RED
		draw_arc(p,c.SPEC.reach*view_scale,0,TAU,48,color,3)
	elif c.flash:
		color = Color.WHITE if c.damage==1 else Color.GOLD
		label = "Treffer −%d"%c.damage
	for side in [-1,1]:
		var claw = p+Vector2(side,-0.6)*r
		draw_line(p,claw,color,4)
		draw_circle(claw,r*0.38,color)
		draw_circle(claw,r*0.17,Color.BLACK)
	draw_circle(p,r,color)
	for side in [-1,1]: draw_circle(p+Vector2(0.36*side,-0.22)*r,r*0.14,Color.BLACK)
	draw_arc(p,r,PI-acos(c.HIT.cone),PI+acos(c.HIT.cone),16,Color.GOLD,6)
	caption(c.pos+Vector2.UP*5,label)
	caption(c.pos+Vector2.DOWN*8,"Krabbe %d/5"%c.hp)
