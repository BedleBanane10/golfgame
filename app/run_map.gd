extends Control

signal inspect(index:int)
const NAMES = ["Grün","Halt","Kai","Shop","Truhe","Werft","Lagune","Fund","Boss"]
const LINKS = [[0,1],[1,2],[2,3],[2,4],[3,5],[4,6],[5,7],[6,7],[7,8]]
const GRID = [[0,0],[1,0],[2,0],[3,-1],[3,1],[4,-1],[4,1],[5,0],[6,0]]
const GOLD = Color("#ffda8b")
const CREAM = Color("#fff2d6")
const TEAL = Color("#86d9b8")
var current := 0
var selected := 0
var route := ""
var plan := ""
var metrics
var nodes := []

func configure(s,planned):
	route=s.route
	plan=planned
	current=[0,2,5 if route=="shop" else 6,8][s.course-1]
	match s.phase:
		"PLANNING": current=1
		"SHOP","CHEST","CONTRACT": current=3 if route=="shop" else 4
		"REWARD": current=7
	selected=current

func status(i):
	if (route=="shop" and i in [4,6]) or (route=="chest" and i in [3,5]): return "Verpasst"
	if i==current: return "Hier"
	if i<current: return "Besucht"
	if [current,i] in LINKS: return "Nächstes Ziel"
	return "Später"

func _ready():
	custom_minimum_size=Vector2(490,148)
	size_flags_horizontal=SIZE_EXPAND_FILL
	size_flags_vertical=SIZE_EXPAND_FILL
	for i in NAMES.size():
		var b = Button.new()
		b.flat=true
		b.tooltip_text=NAMES[i]+" · "+status(i)
		b.custom_minimum_size=Vector2(60,62)
		b.size=b.custom_minimum_size
		b.pressed.connect(select.bind(i))
		add_child(b)
		nodes.append(b)
	resized.connect(arrange)
	arrange()
	nodes[current].grab_focus()

func select(i):
	selected=i
	queue_redraw()
	inspect.emit(i)

func point(i):
	return Vector2(37+GRID[i][0]*(size.x-74)/6,size.y*(0.5+GRID[i][1]*0.255)-6)

func arrange():
	for i in nodes.size(): nodes[i].position=point(i)-Vector2(30,24)
	queue_redraw()

func _draw():
	var start=Time.get_ticks_usec()
	draw_rect(Rect2(Vector2.ZERO,size),Color("#103c47"))
	for i in 5:
		draw_arc(Vector2(size.x*0.79,-30),40+i*9,0,PI,50,Color("#22545b"),1.2,true)
		draw_arc(Vector2(size.x*0.17,size.y+22),35+i*8,-PI,0,50,Color("#22545b"),1.2,true)
	for link in LINKS:
		var a=point(link[0])
		var b=point(link[1])
		var lost=status(link[1])=="Verpasst" or status(link[0])=="Verpasst"
		var planned=plan!="" and (link[1] in ([3,5] if plan=="shop" else [4,6]))
		if link[1]<=current and not lost: draw_line(a,b,TEAL,3,true)
		else: draw_dashed_line(a,b,Color("#40636a") if lost else (GOLD if planned else Color("#94b9b1")),2,5)
	for i in NAMES.size():
		var p=point(i)
		var state=status(i)
		var ink=GOLD if i==current else (TEAL if state=="Besucht" else CREAM)
		if state=="Verpasst": ink=Color("#819b9c")
		draw_circle(p+Vector2(0,3),18,Color("#082e37"))
		draw_circle(p,17,Color("#326e67") if state!="Verpasst" else Color("#294a52"))
		draw_arc(p,17,0,TAU,36,ink,2,true)
		if selected==i: draw_arc(p,21,0,TAU,40,GOLD,1.5,true)
		match i:
			3,4,7:
				draw_rect(Rect2(p-Vector2(9,5),Vector2(18,13)),ink,false,2)
				draw_line(p+Vector2(-10,0),p+Vector2(10,0),ink,2)
				draw_line(p+Vector2(0,-2),p+Vector2(0,4),ink,3)
				if i==3: draw_polyline(PackedVector2Array([p+Vector2(-11,-5),p+Vector2(0,-11),p+Vector2(11,-5)]),ink,2)
			8:
				for x in [-8,-3,3,8]: draw_line(p+Vector2(x,-9),p+Vector2(x,9),ink,3)
				draw_line(p+Vector2(-11,-5),p+Vector2(11,-5),ink,2)
			_:
				draw_line(p+Vector2(-4,10),p+Vector2(-4,-10),ink,2)
				draw_colored_polygon(PackedVector2Array([p+Vector2(-4,-10),p+Vector2(10,-6),p+Vector2(-4,-2)]),ink)
		if state=="Verpasst": draw_line(p-Vector2(13,-13),p+Vector2(13,-13),CREAM,2)
		var title=("✓ " if state=="Besucht" else "• " if i==current else "")+NAMES[i]
		draw_string(get_theme_default_font(),p+Vector2(-34,34),title,HORIZONTAL_ALIGNMENT_CENTER,68,13,ink)
	if metrics: metrics.measure("map",start)
