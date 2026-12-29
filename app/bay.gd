extends "res://app/hole.gd"

const Sweep = preload("res://app/sweep.gd")
const RULE = "bay.v1"
const COMBAT = "bay.v2"
const Crab = preload("res://app/crab.gd")
const FINDS = {"shell.v1":"Muschel","brass.v1":"Messing"}
var crab
var events := []
var secured := []
var waiting := 0

func record(kind,id,value=0):
	events.append([crab.clock if crab else 0,kind,id,value])

func collect(id,at):
	if id not in finds and ball.distance_to(at)<=4:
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

func _init(key:=65,combat:=false):
	if combat: crab = Crab.new()
	seed_id = key
	shell = Vector2(61,32+key%6)
	ball = Vector2(10,27)
	chain.s = {"phase":"AIM","shots":0,"gear":"plain","items":[]}
	chain.skills = ["brake","boost"]
	chain.equip()
	chain.energy = chain.value("start")
	chain.pickups = [["orb.v1","orb",35,9]]

func launch(id,dir:Vector2,p:float):
	if state!=State.AIM or result or not CLUBS.has(id) or not dir.is_finite() or not dir.is_normalized() or not is_finite(p) or p<0.01 or p>1: return false
	var spec = CLUBS[id]
	if stamina<spec[1]: return false
	if waiting:
		history.append(["wait",waiting])
		waiting = 0
	history.append([id,dir,p])
	stamina -= spec[1]
	state = State.ROLL
	chain.s.phase = "ROLLING"
	chain.s.shots += 1
	chain.begin(self)
	velocity = dir*p*spec[2]
	vz = 14*p if id=="wedge.v1" else 0.0
	return true

func ability(id):
	if not chain.activate(self,id): return false
	history.append([id,chain.ticks])
	return true

func tick():
	var old_ball = ball
	var old_pos = Vector2.ZERO
	if crab and crab.hp and not result:
		old_pos = crab.pos
		crab.advance(ball,state==State.ROLL)
		if state==State.AIM: waiting += 1
	if state!=State.ROLL: return
	chain.ticks += 1
	var airborne = vz!=0 or z>0
	if airborne:
		z = maxf(0,z+vz*DT-10*DT*DT)
		vz = vz-20*DT if z>0 else 0.0
		if z==0: velocity *= 0.62
	else:
		if ball.x>51 and ball.x<70 and ball.y>17: velocity.y += 9*DT
		velocity = velocity.move_toward(Vector2.ZERO,23*DT)
	var d = velocity*DT
	var hit = Sweep.capsule(ball,d,WALL.a,WALL.b,2.0)
	if hit.x<=1 and z<=WALL.height:
		ball += d*hit.x
		velocity = velocity.bounce(Vector2(hit.y,hit.z))*0.55
		impacts += 1
	else:
		ball += d
	if crab and crab.hp: crab.collide(self,old_ball,old_pos)
	for axis in 2:
		var limit = 99 if axis==0 else 43
		if ball[axis]<1 or ball[axis]>limit:
			ball[axis] = clampf(ball[axis],1,limit)
			velocity[axis] *= -0.48
	if z==0:
		chain.collect(ball,chain.value("radius"))
		collect(FIND_ID,shell)
		if crab and not crab.hp: collect(crab.SPEC.loot,crab.pos)
		for id in EXITS:
			if ball.distance_to(EXITS[id])<=3.5 and velocity.length()<=CAPTURE_SPEED:
				result = id
				secured = finds.duplicate()
				for item in secured: record("secure",item)
				ball = EXITS[id]
				velocity = Vector2.ZERO
		if velocity.is_zero_approx():
			if not result and stamina==0: result = "empty"
			if crab: crab.warning = 0
			state = State.HOLED if result else State.AIM
			chain.s.phase = "REST"

func predict(id,dir,p):
	var sim = get_script().new(seed_id)
	if crab: sim.crab = crab.copy()
	sim.ball = ball
	sim.stamina = stamina
	var points = []
	if sim.launch(id,dir,p):
		while sim.state==State.ROLL:
			sim.tick()
			if sim.chain.ticks%8==0 or sim.state!=State.ROLL: points.append([sim.ball,sim.z])
	return points

# Only commands are durable. Rebuild at most ten completed shots.
func checkpoint(path):
	if state==State.ROLL: return false
	var f = FileAccess.open(path+".tmp",FileAccess.WRITE)
	if not f: return false
	var commands = history.duplicate()
	if waiting: commands.append(["wait",waiting])
	f.store_var([COMBAT if crab else RULE,seed_id,commands])
	f.flush()
	var ok = f.get_error()==OK
	f.close()
	return ok and DirAccess.rename_absolute(ProjectSettings.globalize_path(path+".tmp"),ProjectSettings.globalize_path(path))==OK

static func replay(data):
	if not data is Array or data.size()!=3 or data[0] not in [RULE,COMBAT] or not data[1] is int or not data[2] is Array or data[2].size()>200: return null
	var sim = load("res://app/bay.gd").new(data[1],data[0]==COMBAT)
	for cmd in data[2]:
		if not cmd is Array: return null
		if cmd.size()==3 and cmd[0] is String and cmd[1] is Vector2 and cmd[2] is float:
			while sim.state==State.ROLL: sim.tick()
			if not sim.launch(cmd[0],cmd[1],cmd[2]): return null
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
		elif sim.crab and cmd.size()==2 and cmd[0]=="rescue":
			while sim.state==State.ROLL: sim.tick()
			if not sim.rescue(cmd[1]): return null
		elif cmd.size()==2 and cmd[0] is String and cmd[1] is int:
			while sim.state==State.ROLL and sim.chain.ticks<cmd[1]: sim.tick()
			if sim.chain.ticks!=cmd[1] or not sim.ability(cmd[0]): return null
		else: return null
	while sim.state==State.ROLL: sim.tick()
	return sim
