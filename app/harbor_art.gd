extends Control
var reduced := false
var time := 0.0
var last_draw := 0.0

func _ready():
	mouse_filter = MOUSE_FILTER_IGNORE
	clip_contents = true
	custom_minimum_size.y = 55
	size_flags_vertical = SIZE_EXPAND_FILL

func _process(dt):
	if reduced: return
	time += dt
	if time-last_draw>=0.066:
		last_draw=time
		queue_redraw()

func polygon(points,color):
	draw_colored_polygon(PackedVector2Array(points),Color(color))

func _draw():
	var w := size.x
	var h := size.y
	var y := h*0.68
	var x := w*0.68
	draw_rect(Rect2(0,0,w,h),Color("#205966"))
	for i in 36:
		draw_rect(Rect2(0,y*i/36.0,w,y/36+1),Color("#5ca7a0").lerp(Color("#ffe3a6"),i/35.0))
	draw_circle(Vector2(x,y*0.72),y*0.24,Color("#fff3c0"))
	for i in 14:
		var p := w*i/13
		polygon([[p-w/8,y],[p,y-h*(0.08+0.04*cos(i*3.6))],[p+w/8,y]].map(func(v):return Vector2(v[0],v[1])),"59968a")
	for i in 40:
		var p := Vector2(fposmod(i*79.2,w)+4*sin(time+i),y+fposmod(i*21.3,h-y))
		draw_line(p,p+Vector2(6+i%19,0),Color("#42858a"),1.5)
	for i in 6:
		var p := Vector2(x+4*sin(i+time)-y*0.18,y+i*h*0.044+2)
		draw_line(p,p+Vector2(y*(0.36-0.04*i),0),Color("#e8bd78"),2)
	var base := Vector2(w*0.23,y)
	draw_set_transform(base,0,Vector2.ONE*y/100)
	polygon([Vector2(-105,3),Vector2(-45,-16),Vector2(29,-12),Vector2(63,3)],"143841")
	polygon([Vector2(-15,-10),Vector2(-8,-68),Vector2(8,-68),Vector2(15,-10)],"fff0c5")
	for i in 2:
		var z := 10.0+i*24
		draw_line(Vector2(0,-z-6),Vector2(0,-z-17),Color("#d86444"),27-i*5)
	draw_rect(Rect2(-9,-82,18,15),Color("#183848"))
	draw_rect(Rect2(-6,-79,12,9),Color("#ffda87"))
	draw_rect(Rect2(-13,-68,26,4),Color("#183848"))
	polygon([Vector2(-13,-82),Vector2(0,-94),Vector2(13,-82)],"bb4939")
	draw_set_transform(Vector2(w*0.81,y+5+sin(time)*1.4),0,Vector2.ONE*y/100)
	polygon([Vector2(-32,-3),Vector2(33,-3),Vector2(23,6),Vector2(-22,6)],"142f40")
	polygon([Vector2(-3,-64),Vector2(-3,-7),Vector2(-29,-7)],"ffebbf")
	polygon([Vector2(1,-50),Vector2(1,-7),Vector2(27,-7)],"df714d")
