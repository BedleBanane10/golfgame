extends Control

const Run = preload("res://app/run.gd")
const Inv = Run.Inventory
const Hole = Run.Hole
const MODS = ["precision","brass","hardened","cork"]
var paths := []
var rails := []
var cups := []
var zone := Rect2()

static func title(s,id):
	if Run.Trial.Data.data.items.has(id): return Run.Trial.Data.data.items[id].name
	return "Hafenkasse" if id=="cash" and s.rules==1 else Run.Rules.data.stock[id][0]

static func category(id):
	if id in MODS: return "Modifikation · dauerhaft"
	if id=="cash": return "Risiko · nur mit Auftrag"
	return "Verbesserung"

static func describe(s,id):
	if Run.Trial.Data.data.items.has(id): return Run.Trial.Data.data.items[id].text
	var gear=Hole.GLOVE if s.gear!="rebound_ball" else Hole.REBOUND
	var items=s.items.duplicate()
	items.erase(id)
	var a=Inv.values(gear,items,s.rules)
	var b=Inv.values(gear,items+[id],s.rules)
	match id:
		"brass","hardened": return "Bande %.0f → %.0f %% · längere Abpraller, schwerer zu stoppen" % [100*a.wall,100*b.wall]
		"cork": return "Freier Rollweg 100 → %.1f m · kurze Stopps, weniger Reichweite" % (100/b.drag)
		"precision": return "Bremse %.0f → %.0f %% Resttempo · früherer Stopp" % [a.brake*100,b.brake*100]
		"net": return "Mittig einlochen bis %.1f → %.1f m/s" % [Hole.CAPTURE_SPEED,Hole.CAPTURE_SPEED*b.catch]
		"cash": return "Nächster Auftrag erfüllt → einmal +1 Schlag" if s.rules>=2 else "+1 Münze pro Auftrag"
		"compass": return "+1 Abprall · maximal 2, zusammen bis 25 m"
		"ring": return "Einmal bei 0 Schlägen → 1 Schlag"
		"stroke": return "Einmalig · %d → %d Schläge" % [s.strokes,mini(s.strokes+1,Run.Rules.data.cap)]
	return ""

static func detail(id):
	match id:
		"brass","hardened": return "Nur senkrecht zur Bande, höchstens 99 %. Hilft beim Hafenmeister und mit Bandenkompass."
		"precision": return "Einmal pro Bahn. Mit Korkkern noch kürzerer Restweg. Für Zonenstopps später bremsen."
		"cork": return "Mehr Reibung bei jedem Schlag. Gut für Zonenstopps, auch nach einer Bremse."
		"net": return "Am Lochrand ist weniger Tempo erlaubt. Hilft auch nach Bandenschlägen."
		"cash": return "Ohne erfüllten Auftrag kein Bonus. Die Reserve wirkt sofort."
		"ring": return "Erst nach allen regulären Prämien. Kann den zweiten Schlag an der Schleuse retten."
		"compass": return "Bei statischen Banden. Zusammen mit Messingrand wird der längere Abprall sichtbar."
	return "Du kannst die Reserve einmal im Shop kaufen. Maximal zwölf Schläge."

func compare(run,id,example):
	var s=run.s
	var course="lock" if s.phase=="REWARD" else ("yard" if s.route=="shop" else "lagoon")
	if example==1: course="green"
	if example==2: course="yard"
	for extra in [[],[id]]:
		var h=Hole.new()
		h.choose(Hole.GLOVE if s.gear!="rebound_ball" else Hole.REBOUND)
		h.configure(course,run.plan.variant.get(course,run.plan.attack))
		Inv.apply({"gear":s.gear,"items":s.items+extra,"rules":s.rules},h)
		rails=h.rails.duplicate()
		cups=h.cups.values()
		if h.boss:
			rails.append(h.boss.plate)
			cups=[]
		var line=PackedVector2Array([h.ball])
		var dir=Vector2(1,-0.6) if course=="yard" else Vector2(1,0.42)
		if example==1: dir=Vector2.RIGHT
		h.shoot(dir,0.21 if example==1 else 0.82)
		for tick in 900:
			if id=="precision" and tick==(12 if example==1 else 60): h.brake()
			h.step(1.0/120)
			if tick%3==0: line.append(h.ball)
			if h.state!=Hole.State.ROLL: break
		line.append(h.ball)
		paths.append(line)
	custom_minimum_size.y=100
	size_flags_vertical=SIZE_EXPAND_FILL

func _draw():
	var scale_factor=minf(size.x/148,size.y/64)
	draw_set_transform((size-Vector2(148,64)*scale_factor)/2,0,Vector2.ONE*scale_factor)
	draw_rect(Rect2(0,0,148,64),Color("#236054"))
	for rail in rails: draw_line(rail[0],rail[1],Color("#ab8052"),2)
	for cup in cups: draw_circle(cup,4,Color("#143737"))
	for i in paths.size():
		var ink=Color("#fff2d6") if i==0 else Color("#ffc459")
		draw_polyline(paths[i],ink,2.4 if i==0 else 1.1,true)
		draw_circle(paths[i][-1],2.8 if i==0 else 2,ink)
