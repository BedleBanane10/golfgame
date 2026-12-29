extends "res://app/harbor_art.gd"
var board := false
var workshop := false
var restored := false

func _draw():
	super._draw()
	var scale_factor = minf(size.x/530,size.y/120)
	draw_set_transform(Vector2(size.x*0.5,size.y),0,Vector2.ONE*scale_factor)
	polygon([Vector2(-262,0),Vector2(-164,-43),Vector2(230,-43),Vector2(260,0)],"efc389")
	for i in 6:
		draw_line(Vector2(-230+i*86,0),Vector2(-149+i*70,-43),Color("ce9964"),1)
	# Beach bar with striped awning and stools
	for x in [-145,-22]:
		draw_rect(Rect2(x,-80,5,60),Color("543843"))
	draw_rect(Rect2(-151,-43,143,24),Color("126667"))
	draw_rect(Rect2(-156,-46,153,6),Color("fff0c5"))
	for i in 9:
		var x = -166+i*18
		polygon([Vector2(x,-65),Vector2(x+18,-65),Vector2(x+38,-92),Vector2(x+20,-92)],"ed785d" if i%2 else "fff0c5")
		draw_circle(Vector2(x+9,-65),9,Color("cd5541" if i%2 else "ffdca0"))
	for x in [-120,-78,-36]:
		draw_rect(Rect2(x,-27,4,18),Color("493845"))
		draw_circle(Vector2(x+2,-27),7,Color("ff9567"))
	draw_line(Vector2(27,-24),Vector2(27,-103),Color.WHITE,3)
	polygon([Vector2(27,-103),Vector2(67,-93),Vector2(27,-82)],"e95141")
	draw_circle(Vector2(42,-16),6,Color.WHITE)
	polygon([Vector2(95,-16),Vector2(95,-65),Vector2(136,-94),Vector2(177,-65),Vector2(177,-16)],"fff3ca" if restored else "97755d")
	polygon([Vector2(177,-16),Vector2(217,-32),Vector2(217,-77),Vector2(177,-65)],"286965" if restored else "634c42")
	polygon([Vector2(133,-94),Vector2(175,-106),Vector2(223,-76),Vector2(177,-62)],"18947f" if restored else "493845")
	draw_rect(Rect2(120,-58,32,42),Color("134652"))
	if restored:
		draw_circle(Vector2(136,-73),9,Color("ffb245"))
		draw_circle(Vector2(146,-36),3,Color.WHITE)
	else:
		for signum in [-1,1]:
			draw_line(Vector2(111,-37+17*signum),Vector2(160,-37-17*signum),Color("dbac77"),7)
	if board:
		for x in [-233,-191]:
			draw_rect(Rect2(x,-65,5,52),Color("634c42"))
		draw_rect(Rect2(-240,-72,60,39),Color("543843"))
		draw_rect(Rect2(-237,-69,54,33),Color("dbac77"))
		for x in [-233,-210]:
			draw_rect(Rect2(x,-65,17,23),Color("fff3ca"))
			draw_circle(Vector2(x+8,-63),2,Color("e95141"))
	if workshop:
		draw_rect(Rect2(49,-48,43,32),Color("126667"))
		draw_rect(Rect2(45,-51,51,6),Color("ed785d"))
		draw_line(Vector2(61,-22),Vector2(78,-39),Color("fff3ca"),5)
		draw_circle(Vector2(78,-38),6,Color("ffb245"))
		draw_circle(Vector2(80,-40),4,Color("126667"))
