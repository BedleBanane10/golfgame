extends "res://app/hole.gd"

const Sweep = preload("res://app/sweep.gd")
const RULE = "bay.v1"
const COMBAT = "bay.v2"
const Crab = preload("res://app/crab.gd")
const FINDS = {"shell.v1":"Muschel","brass.v1":"Messing","copper":"Kupfer","amber":"Bernstein","gear":"Zahnrad","gold":"Goldkern","bonus":"Hauptlochbonus","coast_bonus":"Küstenbonus"}
var crab
var events := []
var secured := []
var waiting := 0

func record(kind,id,value=0):
	events.append([crab.clock if crab else 0,kind,id,value])

func collect(id,at):
	if id not in finds and ball.distance_to(at)<=radius():
		finds.append(id)
		record("pickup",id)

func rescue(id):
	if not crab or result!="empty" or secured or id not in finds: return false
	secured.append(id)
	history.append(["rescue",id])
	record("rescue",id)
	return true

const CLUBS = {
	"putter.v1":["Putter",1,32.0],
	"wedge.v1":["Wedge",2,36.0],
	"driver.v1":["Driver",3,69.0]
}
const EXITS = {"main.v1":Vector2(89,27),"side.v1":Vector2(72,7)}
const WALL = {"id":"pier.v1","a":Vector2(44,15),"b":Vector2(44,44),"height":2.6}
const DT = 1.0/120
var chain = preload("res://app/chain.gd").new()
var practice := false
var free_stamina := false
const TEST_RULE = "bay.camera76"
const EXPLORE = "bay.explore77"
var exploring := false
var safe_ball := Vector2.ZERO
var splash := Vector2.INF

const Motion81 = preload("res://app/contact81.gd")
const FEEL = "bay.feel82"
const Motion82 = preload("res://app/contact82.gd")
var feel := false
var preset := 0
var hit_point = null

func select_preset(index):
	if not feel or state!=State.AIM or result or index not in [0,1,2]: return false
	preset = index
	if history and history.back()[0]=="physics": history.pop_back()
	history.append(["physics",index])
	return true

const STABLE = "bay.contact81"
var stable := false
var rolling := true
var landed := false
const FLIGHT = "bay.flight80"
var flight := false
var tangent_speed := 0.0
var tracking_slope := false
const VERTICAL = "bay.vertical79"
const CAPTURE_RADIUS = 3.5
const DECK = Rect2(28,21,8,4)
const TOP = 3.0
const CEILING = TOP-0.25-1.1
var vertical := false
var deck := false
var safe_deck := false
var safe_z := 0.0
var cup := ""
var cup_start := Vector2.ZERO
var cup_ticks := 0
var water_cost := 0

func on_bridge(p):
	return vertical and DECK.has_point(p)

func grade(p):
	var bank = minf(absf(p.x-32)-1,minf((p.x-20)*0.5,40-p.x))
	return clampf(minf(bank,minf(p.y-15,31-p.y)*0.5),0,TOP)

const COAST = "bay.coast78"
var natural := false
var sink_ticks := 0
var falling := false

# Piecewise linear sections. Mesh vertices and rolling acceleration share knots.
func ground(p):
	if not natural: return 0.0
	return maxf(grade(p) if vertical else 0.0,maxf(0,2.0-absf(p.x-12)*0.125))+maxf(0,1.5-absf(p.x-72)*0.15)

func explore(coastal=false,layers=false,physics80=false,physics81=false,physics82=false):
	feel = physics82
	stable = physics81
	flight = physics80
	vertical = layers
	natural = coastal
	camera_rules = true
	exploring = true
	if not tide: return
	zones = Tide.world(seed_id,ZONES)
	var area = zones.bay
	if vertical:
		area.loot["amber:hollow"] = DECK.get_center()
		# Keep the full patrol and its contact radius clear of both portals.
		area.offset = Vector2(-8,-4)
		crab = Crab.new()
		place_enemy()
	area.region = "bay.estuary.v1"
	area.next = ""
	area.wall.b.y = 31
	area.modules[5].footprint.size.y = area.wall.b.y-area.wall.a.y
	area.loot["shell.v1:bay1"] = Vector2(86,6)
	area.inlets = [Rect2(14,0,7,14),Rect2(79,0,4,20),Rect2(90,0,6,20)]
	var parts = []
	for m in area.modules:
		var rect = m.footprint
		var start = rect.position.x
		for inlet in area.inlets:
			if not rect.encloses(inlet): continue
			parts.append(Tide.module(m.tags[0],Rect2(start,0,inlet.position.x-start,44)))
			parts.append(Tide.module(m.tags[0],Rect2(inlet.position.x,inlet.end.y,inlet.size.x,44-inlet.end.y)))
			start = inlet.end.x
		if start!=rect.position.x:
			parts.append(Tide.module(m.tags[0],Rect2(start,0,rect.end.x-start,44)))
		else: parts.append(m)
	area.modules = parts
	var ids = ["meadow","cove","orchard","harbour","beach","bank","fork","west","spit","east","headland","pass"]
	for i in parts.size(): parts[i].id = area.region+"/"+ids[i]

# Half-metre cells are also the rendered shoreline.
func water(at):
	if natural:
		var p = (at*2).floor()*0.5+Vector2.ONE*0.25
		var x = p.x
		var y = p.y
		if x<1.2+sin(y*0.43) or x>98.6+sin(y*0.34): return true
		var north = 1.7+sin(x*0.39)+0.65*cos(x*0.9)
		var south = 42+sin(x*0.3)+0.8*cos(x*0.64)
		south -= 5*maxf(0,1-absf(x-58)/8)
		for inlet in zones[zone].inlets:
			var center = inlet.get_center().x+0.48*sin(y*0.55)
			var half = inlet.size.x/2+0.55*cos(y*0.64)+maxf(0,5-y)*0.18
			if absf(x-center)<half and y<inlet.end.y-0.38*absf(x-center): return true
		return y<north or y>south
	for inlet in zones[zone].get("inlets",[]):
		if inlet.has_point(at): return true
	return not Rect2(0,0,100,44).has_point(at)

var camera_rules := false
var boundary_hit := false
var stamina := 10
var result := ""
var finds := []
var found: bool:
	get: return FIND_ID in finds
var seed_id: int
const FIND_ID = "shell.v1"
var shell: Vector2
var history := []
var z := 0.0
var vz := 0.0
var impacts := 0

const Tide = preload("res://app/tide.gd")
var tide := false
var zones = ZONES

func place_enemy():
	crab.instance_id = zones[zone].enemy
	crab.patrol_offset = zones[zone].offset
	crab.pos += crab.patrol_offset
	ball = zones[zone].spawn

func _init(key:=65,combat:=false, expedition:=false, variable:=false):
	tide = variable
	multi = expedition or tide
	if combat or multi: crab = Crab.new()
	seed_id = key
	shell = Vector2(61,32+key%6)
	ball = Vector2(10,27)
	if tide:
		zones = Tide.world(key,ZONES)
		shell = zones.bay.shell
		place_enemy()
	chain.s = {"phase":"AIM","shots":0,"gear":"plain","items":[]}
	chain.skills = ["brake","boost"]
	chain.equip()
	chain.energy = chain.value("start")
	chain.pickups = [["orb.v1","orb",35,9]]

const MULTI = "bay.v3"
const VALUES = {"amber":2,"gear":2,"gold":4,"copper":2,"bonus":2,"coast_bonus":4}
const ITEMS = {"cap":"Stoßkappe +1 Schaden/Treffer","cell":"Energiezelle +1 Energie/Schlag","mag":"Bergungsmagnet +3 Fundradius"}
const CACHE = Vector2(35,9)
const ZONES = {
	"bay":{"name":"Gezeitenbucht","next":"coast","wall":WALL,"exits":EXITS,"slope":Rect2(51,17,19,27),"gravity":9,"loot":{}},
	"coast":{"name":"Schrottküste","next":"","wall":{"a":Vector2(48,0),"b":Vector2(48,26),"height":3.4},
		"exits":{"main.v1":Vector2(88,12),"side.v1":Vector2(71,38)},"slope":Rect2(54,0,22,28),"gravity":-9,
		"loot":{"amber":Vector2(41,36),"gear":Vector2(65,31),"gold":Vector2(74,12)}}
}
var multi := false
var zone := "bay"
var visited := ["bay"]
var bag := {}
var cache_taken := false
var cache_pending := false
var defeated := 0

func level(id):
	return bag.get(id,0)

func radius():
	return 4+3*level("mag")

func drop_id():
	return "brass.v1" if zone=="bay" else "copper"

func secure(exit):
	result = exit
	if practice: return
	if multi and exit=="main.v1":
		var bonus = "bonus" if zone=="bay" else "coast_bonus"
		finds.append(bonus)
		record("bonus",bonus)
	secured = finds.duplicate()
	for item in secured: record("secure",item)

func decide(id):
	if not multi: return false
	if result=="route":
		if id=="home": secure("main.v1")
		elif id=="continue": result = "upgrade"
		else: return false
	elif result in ["cache","upgrade"] and (id in ITEMS or id=="skip"):
		if id!="skip":
			bag[id] = level(id)+1
			if id=="cell":
				chain.stats.start.value += 1
				chain.stats.capacity.value += 1
		if result=="upgrade":
			defeated += int(crab.hp==0)
			zone = zones[zone].next
			visited.append(zone)
			stamina = mini(10,stamina+5)
			crab = Crab.new()
			ball = Vector2(10,34)
			if tide: place_enemy()
			chain.pickups.clear()
		else:
			cache_taken = true
			cache_pending = false
		result = ""
		state = State.AIM
		chain.energy = chain.value("start")
	else: return false
	history.append(["choose",id])
	return true

func launch(id,dir:Vector2,p:float):
	if state!=State.AIM or result or not CLUBS.has(id) or not dir.is_finite() or not dir.is_normalized() or not is_finite(p) or p<0.01 or p>1: return false
	var spec = CLUBS[id]
	if not free_stamina and stamina<spec[1]: return false
	if waiting:
		history.append(["wait",waiting])
		waiting = 0
	history.append([id,dir,p])
	if not free_stamina: stamina -= spec[1]
	state = State.ROLL
	chain.s.phase = "ROLLING"
	chain.s.shots += 1
	chain.begin(self)
	safe_ball = ball
	safe_deck = deck
	safe_z = z
	water_cost = 0
	tracking_slope = false
	rolling = id=="putter.v1"
	if id=="wedge.v1" or (flight and id=="driver.v1"): deck = false
	splash = Vector2.INF
	velocity = dir*p*spec[2]
	if feel: velocity *= Motion82.MODE[preset].launch if not rolling else Motion82.MODE[preset].putt
	vz = 14*p if id=="wedge.v1" else 8*p if flight and id=="driver.v1" else 0.0
	if feel: vz *= Motion82.MODE[preset].lift
	return true

func ability(id):
	if cup or falling or sink_ticks: return false
	if not chain.activate(self,id): return false
	history.append([id,chain.ticks])
	return true

func tick():
	landed = false
	if cup:
		if state!=State.ROLL: return
		cup_ticks += 1
		var target = zones[zone].exits[cup]
		ball = cup_start.lerp(target,smoothstep(0,24,cup_ticks))
		z = -2.5*pow(maxf(0,cup_ticks-24)/42.0,2)
		if cup_ticks>=66:
			secure(cup)
			state = State.HOLED
			chain.s.phase = "REST"
		return
	boundary_hit = false
	if crab: crab.reflected = false
	var area = zones[zone]
	var wall = area.wall
	var old_ball = ball
	var old_pos = Vector2.ZERO
	if crab and crab.hp and not result:
		old_pos = crab.pos
		crab.advance(ball,state==State.ROLL)
		if state==State.AIM: waiting += 1
	if state!=State.ROLL: return
	chain.ticks += 1
	if falling:
		if sink_ticks:
			sink_ticks += 1
			z -= 0.055
			if sink_ticks<42: return
			ball = safe_ball
			deck = safe_deck
			z = safe_z if stable else (TOP-ground(ball) if deck else 0.0)
			falling = false
			rolling = true
			sink_ticks = 0
		else:
			vz -= 20*DT
			z = maxf(-2-ground(ball),z+vz*DT)
			if z+ground(ball)<=-1.9999:
				splash = ball
				sink_ticks = 1
				if vertical and not free_stamina:
					water_cost = mini(1,stamina)
					stamina -= water_cost
				vz = 0
			return
	if feel:
		Motion82.advance(self,wall)
	elif stable:
		Motion81.step(self,wall)
	else:
		legacy_step(area,wall,old_ball)
	if crab and crab.hp: crab.collide(self,old_ball,old_pos)
	if exploring and z==0 and water(ball):
		if natural:
			falling = true
			velocity = Vector2.ZERO
			return
		splash = ball
		ball = safe_ball
		velocity = Vector2.ZERO
	for axis in (0 if exploring else 2):
		var limit = 99 if axis==0 else 43
		if ball[axis]<1 or ball[axis]>limit:
			ball[axis] = clampf(ball[axis],1,limit)
			# No vertical rail at the shoreline. Keep tangential motion and
			# retain the outward component for the first grounded contact.
			if camera_rules and z>0: continue
			boundary_hit = true
			velocity[axis] *= -0.48
	if z==0 and not deck and (not stable or rolling):
		chain.collect(ball,chain.value("radius"))
		if zone=="bay":
			collect(FIND_ID,shell)
			if multi and not cache_taken and ball.distance_to(CACHE)<=4: cache_pending = true
		for key in area.loot:
			if key=="amber:hollow" and not on_bridge(ball): continue
			collect(key,area.loot[key])
		if crab and not crab.hp: collect(drop_id(),crab.pos)
		for id in area.exits:
			if ball.distance_to(area.exits[id])<=CAPTURE_RADIUS and velocity.length()<=CAPTURE_SPEED:
				if vertical:
					cup = id
					cup_start = ball
					velocity = Vector2.ZERO
					return
				if multi and id=="main.v1" and area.next: result = "route"
				else: secure(id)
				ball = area.exits[id]
				velocity = Vector2.ZERO
	if (rolling if stable else (z==0 or deck)):
		if velocity.is_zero_approx():
			if not result and not free_stamina and stamina==0: result = "empty"
			if not result and cache_pending: result = "cache"
			if crab: crab.warning = 0
			state = State.HOLED if result else State.AIM
			chain.s.phase = "REST"

func predict(id,dir,p,first_contact=false,show_bounce=false,render_contacts=false):
	var sim = snapshot()
	var bounced = false
	var points = []
	if sim.launch(id,dir,p):
		while sim.state==State.ROLL:
			var airborne = not sim.deck and (sim.z>0 or sim.vz!=0)
			var impacts_before = sim.impacts
			var cooldown = sim.crab.cooldown if sim.crab else 0
			sim.tick()
			if sim.splash.is_finite():
				points.append([sim.splash,sim.z])
				break
			if first_contact:
				var exact = render_contacts and feel and sim.hit_point!=null
				points.append(sim.hit_point if exact else [sim.ball,sim.z])
				var enemy = sim.crab and (sim.crab.reflected or sim.crab.cooldown>cooldown)
				if enemy or sim.impacts>impacts_before or sim.boundary_hit:
					if bounced: break
					if enemy or show_bounce: points.back().append(sim.crab.pos if enemy else null)
					if not show_bounce: break
					bounced = true
				if exact and not sim.landed: points.append([sim.ball,sim.z])
				if sim.cup or (stable and (sim.landed or sim.falling)): break
				if not stable and airborne and (sim.z==0 or sim.deck) and not sim.falling: break
			elif sim.chain.ticks%8==0 or sim.state!=State.ROLL: points.append([sim.ball,sim.z])
	return points

# Only commands are durable. Rebuild at most fifteen completed shots.
func checkpoint(path):
	if practice: return false
	if state==State.ROLL: return false
	var f = FileAccess.open(path+".tmp",FileAccess.WRITE)
	if not f: return false
	var commands = history.duplicate()
	if waiting: commands.append(["wait",waiting])
	var data = [MULTI if multi else COMBAT if crab else RULE,seed_id,commands]
	if tide: data = [FEEL if feel else STABLE if stable else FLIGHT if flight else VERTICAL if vertical else COAST if natural else EXPLORE if exploring else TEST_RULE if camera_rules else Tide.VERSION,seed_id,commands,zones]
	f.store_var(data)
	f.flush()
	var ok = f.get_error()==OK
	f.close()
	return ok and DirAccess.rename_absolute(ProjectSettings.globalize_path(path+".tmp"),ProjectSettings.globalize_path(path))==OK

static func replay(data):
	if not data is Array or data.is_empty() or data.size()!=(4 if data[0] in [Tide.VERSION,TEST_RULE,EXPLORE,COAST,VERTICAL,FLIGHT,STABLE,FEEL] else 3) or data[0] not in [RULE,COMBAT,MULTI,Tide.VERSION,TEST_RULE,EXPLORE,COAST,VERTICAL,FLIGHT,STABLE,FEEL] or not data[1] is int or not data[2] is Array or data[2].size()>200: return null
	var sim = load("res://app/bay.gd").new(data[1],data[0]==COMBAT,data[0]==MULTI,data[0] in [Tide.VERSION,TEST_RULE,EXPLORE,COAST,VERTICAL,FLIGHT,STABLE,FEEL])
	sim.camera_rules = data[0]==TEST_RULE
	if data[0] in [EXPLORE,COAST,VERTICAL,FLIGHT,STABLE,FEEL]: sim.explore(data[0]!=EXPLORE,data[0] in [VERTICAL,FLIGHT,STABLE,FEEL],data[0] in [FLIGHT,STABLE,FEEL],data[0] in [STABLE,FEEL],data[0]==FEEL)
	if sim.tide and sim.zones!=data[3]: return null
	for cmd in data[2]:
		if not cmd is Array: return null
		if cmd.size()==3 and cmd[0] is String and cmd[1] is Vector2 and cmd[2] is float:
			while sim.state==State.ROLL: sim.tick()
			if not sim.launch(cmd[0],cmd[1],cmd[2]): return null
		elif sim.feel and cmd.size()==2 and cmd[0]=="physics" and cmd[1] is int:
			while sim.state==State.ROLL: sim.tick()
			if not sim.select_preset(cmd[1]): return null
		elif sim.crab and cmd.size()==2 and cmd[0]=="wait" and cmd[1] is int:
			while sim.state==State.ROLL: sim.tick()
			if sim.result or sim.waiting or cmd[1]<1 or not sim.crab.hp: return null
			# Skip only identical complete patrol cycles, including contact state.
			var remaining = cmd[1]
			while remaining>0:
				var c = sim.crab
				var before = [c.pos,c.touching,c.cooldown,c.flash,c.recoil]
				var steps = mini(480,remaining)
				for i in steps: sim.tick()
				remaining -= steps
				if before==[c.pos,c.touching,c.cooldown,c.flash,c.recoil]:
					var skip = remaining-remaining%480
					c.clock += skip
					sim.waiting += skip
					remaining -= skip
				elif sim.waiting>12000 and remaining>12000: return null
		elif cmd.size()==2 and cmd[0]=="choose" and cmd[1] is String:
			while sim.state==State.ROLL: sim.tick()
			if not sim.decide(cmd[1]): return null
		elif sim.crab and cmd.size()==2 and cmd[0]=="rescue":
			while sim.state==State.ROLL: sim.tick()
			if not sim.rescue(cmd[1]): return null
		elif cmd.size()==2 and cmd[0] is String and cmd[1] is int:
			while sim.state==State.ROLL and sim.chain.ticks<cmd[1]: sim.tick()
			if sim.chain.ticks!=cmd[1] or not sim.ability(cmd[0]): return null
		else: return null
	while sim.state==State.ROLL: sim.tick()
	return sim

# Detached in-memory snapshot. Preserve nested command and event arrays.
func snapshot():
	var out = get_script().new(seed_id,crab!=null,multi,tide)
	for pair in [[self,out],[chain,out.chain]]:
		for prop in pair[0].get_property_list():
			if not prop.usage & PROPERTY_USAGE_SCRIPT_VARIABLE: continue
			var value = pair[0].get(prop.name)
			if value is Object: continue
			pair[1].set(prop.name,value.duplicate(true) if value is Array or value is Dictionary else value)
	if crab: out.crab = crab.copy()
	return out

func legacy_step(area,wall,old_ball):
	var airborne = not deck and (vz!=0 or z>0)
	var altitude = ground(ball)+z if vertical else 0.0
	var next_height = altitude+vz*DT-10*DT*DT
	if airborne and vertical:
		vz -= 20*DT
	elif airborne:
		# Keep flight height in world space across the two graded ridges.
		var rise = ground(ball+velocity*DT)-ground(ball) if natural else 0.0
		z = maxf(0,z+vz*DT-10*DT*DT-rise)
		vz = vz-20*DT if z>0 else 0.0
		if z==0: velocity *= 0.62
	else:
		if ball.x>area.slope.position.x and ball.x<area.slope.end.x and (ball.y>17 if zone=="bay" else ball.y<28): velocity.y += area.gravity*DT
		if natural and not deck and velocity.length_squared()>0:
			if vertical:
				velocity.y -= 10*(grade(ball+Vector2.DOWN*0.5)-grade(ball-Vector2.DOWN*0.5))*DT
			velocity.x -= 10*(ground(ball+Vector2.RIGHT*0.5)-ground(ball-Vector2.RIGHT*0.5))*DT
		velocity = velocity.move_toward(Vector2.ZERO,23*DT)
	# Descending onto a wall can start a sweep inside its capsule.
	if vertical and airborne: z = maxf(0,next_height-ground(ball+velocity*DT))
	if camera_rules and airborne and z<=wall.height:
		var nearest = Sweep.nearest(ball,wall.a,wall.b)
		var offset = ball-nearest
		if offset.length_squared()<4:
			var n = offset.normalized() if offset!=Vector2.ZERO else Vector2.LEFT
			if absf(n.y)>0 and (nearest.y==0 or nearest.y==44):
				n = Vector2.LEFT if ball.x<=nearest.x else Vector2.RIGHT
			ball = nearest+n*2 if n.y else Vector2(nearest.x+n.x*2,ball.y)
	var d = velocity*DT
	var hit = Sweep.capsule(ball,d,wall.a,wall.b,2.0)
	if hit.x<=1 and z<=wall.height:
		ball += d*hit.x
		velocity = velocity.bounce(Vector2(hit.y,hit.z))*0.55
		impacts += 1
	else:
		ball += d
	if vertical:
		var floor_h = ground(ball)
		var above = on_bridge(ball)
		if flight and not airborne:
			var support = TOP if above and (deck or old_ball.x<=DECK.position.x or old_ball.x>=DECK.end.x) else floor_h
			# Carry the incoming slope across convex breaks, including deck edges.
			if not tracking_slope:
				tangent_speed = 0.0 if deck else (ground(old_ball+d*0.1)-altitude)/(DT*0.1)
			next_height = altitude+tangent_speed*DT-10*DT*DT
			if next_height>support+0.001:
				deck = false
				airborne = true
				vz = tangent_speed-20*DT
			tracking_slope = not airborne
			tangent_speed = (support-altitude)/DT
		if airborne:
			# Only descending crossings land on the planks.
			deck = above and altitude>=TOP and next_height<=TOP
			if above and altitude<CEILING and next_height>=CEILING:
				next_height = CEILING
				vz = -absf(vz)*0.35
			if deck or next_height<=floor_h:
				vz = 0
				velocity *= 0.62
				next_height = TOP if deck else floor_h
			z = maxf(0,next_height-floor_h)
		elif deck and not above:
			deck = false
			z = maxf(0,TOP-floor_h)
		elif above and (deck or old_ball.x<=DECK.position.x or old_ball.x>=DECK.end.x):
			deck = true
			z = TOP-floor_h
