extends RefCounted

const MANIFEST = {"tide.grass.v1":"589860","tide.sand.v1":"ddbd80","tide.pier.v1":"855138",
	"tide.grade.v1":"579564","tide.cache.v1":"669d62","tide.rock.v1":"524d50"}

static func paint(board,area,key):
	var art = RandomNumberGenerator.new()
	art.seed = key ^ 0x695ea
	for m in area.modules:
		var r = m.footprint
		var x = r.position.x
		var u = r.end.x
		board.draw_colored_polygon(board.quad(x,r.position.y,u,r.end.y),Color(MANIFEST[m.asset]))
		if m.asset=="tide.pier.v1":
			for y in range(0,44,2):
				board.draw_colored_polygon(board.quad(x,y,u,y+1.75),Color("d39b63" if y%4 else "bf8656"))
		elif m.asset=="tide.grass.v1":
			for i in 18:
				var p = Vector2(art.randf_range(2,x+r.size.x-2),art.randf_range(1,42))
				board.draw_line(board.project(p),board.project(p+Vector2(0.4,-0.9)),Color("84b975"),1.5)
			for i in range(0,int(u)-2,3):
				board.draw_colored_polygon(board.quad(i,42,i+2.8,44),Color("718186" if i%2 else "849799"))
