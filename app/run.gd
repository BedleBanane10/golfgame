extends RefCounted

const Hole = preload("res://app/hole_simulation.gd")
const State = preload("res://app/run_state.gd")
const Rewards = preload("res://app/rewards.gd")
var plan
var s := State.new()
var hole := Hole.new()
var history := []
var ticks := 0
const Trial = preload("res://app/trial.gd")
var trial
var chain
const Catalog = preload("res://app/content_catalog.gd")
const Route = preload("res://app/run_plan.gd")
var run_id := ""
const JOBS = {
	"first_three":{"label":"Bahn 1 ≤ 3 Schläge","target":3},
	"five_coins":{"label":"5 Münzen sammeln","target":5},
	"win_run":{"label":"Run gewinnen","target":1}
}
var job := ""
var first_cup := 0
var boost_start := false
var playback := false

func collected():
	var total := 0
	for event in s.events: total += maxi(0,event.coins)
	return total

func fulfilled():
	if job=="" or s.abandoned: return false
	match job:
		"first_three": return first_cup>0 and first_cup<=JOBS[job].target
		"five_coins": return collected()>=JOBS[job].target
		"win_run": return s.phase=="VICTORY"
	return false

func job_text():
	if not job: return ""
	var status = "offen"
	if s.abandoned: status = "abgebrochen"
	elif fulfilled(): status = "erfüllt"
	elif s.phase in ["DEFEAT","VICTORY"] or (job=="first_three" and s.phase!="ROLLING" and s.shots>=JOBS[job].target): status = "verfehlt"
	elif job=="first_three": status = "%d/3"%s.shots
	elif job=="five_coins": status = "%d/5"%collected()
	return JOBS[job].label+" · "+status

var dock_pilot := false
const DockGround = preload("res://app/lab/dock_ground.gd")
var tracing = ProjectSettings.get_setting("application/config/test_metrics",false) or "--script" in OS.get_cmdline_args()
var checks := []

func checkpoint():
	if tracing and s.rules==7 and not chain.sandbox:
		checks.append(digest(snapshot()))

static func digest(state):
	var sha = HashingContext.new()
	sha.start(HashingContext.HASH_SHA256)
	sha.update(var_to_bytes(state))
	return sha.finish().hex_encode()

func start_foundation(ball_id:String,seed_id:int,identity:="", pilot:=false, contacts:=false, task:="", boost:=false) -> bool:
	var cfg = Catalog.get_data()
	if not history.is_empty() or ball_id not in cfg.balls: return false
	if identity and (identity.length()!=32 or not identity.is_valid_hex_number()): return false
	if task or boost:
		if not pilot or not contacts or (task and not JOBS.has(task)) or (boost and ball_id!="plain"): return false
	job = task
	boost_start = boost
	dock_pilot = pilot
	var route = Route.new()
	s.rules = 7
	run_id = Crypto.new().generate_random_bytes(16).hex_encode() if identity=="" else identity
	if not start_chain(ball_id,["boost" if boost else cfg.balls[ball_id].start],route.course_index(cfg),false,seed_id,route): return false
	if pilot and contacts:
		chain.contacts = true
		history[0][0] = "dock62"
		if job or boost_start: history[0] = ["dock64",ball_id,seed_id,run_id,job,boost_start]
	return true

func start_sandbox(ball_id:String,skills:Array,index:int,items:Array,levels:Dictionary,seed_id:int,coins:int,strokes:int,unlimited:=false) -> bool:
	if not history.is_empty() or (skills.size()>3 and not unlimited): return false
	if coins<0 or coins>99999 or strokes<1 or strokes>99: return false
	var cfg = Catalog.get_data()
	var seen = {}
	for id in items:
		if id in seen or id not in cfg.items: return false
		seen[id] = true
	for id in skills:
		if id in seen or id not in cfg.skills: return false
		seen[id] = true
	for id in levels:
		if id not in seen or levels[id] not in [1,2,3]: return false
	if ball_id not in cfg.balls or index<0 or index>=cfg.courses.size(): return false
	s.rules = 7
	if not start_chain(ball_id,skills,index,true,seed_id): return false
	s.items = items.duplicate()
	s.coins = coins
	s.strokes = strokes
	hole.strokes_left = strokes
	chain.levels = levels.duplicate()
	chain.equip()
	return true

func start_chain(ball_id:String, skills:Array, index:=0, sandbox:=true, seed_id:=0,route=null) -> bool:
	var c = preload("res://app/chain49.gd").new() if s.rules==5 else preload("res://app/chain.gd").new()
	if s.rules==7:
		if not sandbox and not route: return false
		c.cfg = Catalog.get_data()
		c.route = route
	if not history.is_empty() or not c.cfg.balls.has(ball_id) or index<0 or index>=c.cfg.courses.size(): return false
	for id in skills:
		if not c.cfg.skills.has(id): return false
	if not sandbox and ((not route and index!=1) or skills!=["boost" if boost_start else c.cfg.balls[ball_id].start]): return false
	chain = c
	c.s = s
	c.skills = skills.duplicate()
	c.sandbox = sandbox
	if s.rules!=5:
		if s.rules!=7: s.rules = 6
		c.seed_id = seed_id
	s.gear = ball_id
	s.strokes = 99 if sandbox else int(c.cfg.strokes)
	s.coins = 0
	s.course = index+1 if sandbox else (1 if route else index)
	c.configure(hole,index)
	if dock_pilot and route and route.current=="dock": hole.ground = DockGround
	history.append(["chain",ball_id,skills.duplicate(),index])
	if s.rules==6: history[0].append(seed_id)
	if route:
		history[0] = ["dock_pilot" if dock_pilot else "foundation",ball_id,seed_id,run_id]
		checkpoint()
	return true

func start_trial(gear: String, contract: String) -> bool:
	if not history.is_empty() or not Trial.Data.data.gear.has(gear): return false
	var previous = s.rules
	s.rules = 4
	trial = Trial.new()
	if not start(int(Trial.Data.data.seed),gear,contract):
		s.rules = previous
		trial = null
		return false
	history[0][0] = "trial"
	trial.roll = Trial.BRAKE if gear == "brake_glove" else ""
	trial.buoy = gear == "pilot"
	plan.offers = Trial.Data.data.offers.duplicate(true)
	s.phase = "FIRST"
	s.offers = Trial.Data.data.first.duplicate()
	return true

func prepare(distance: int, side: int) -> bool:
	if not trial or s.phase not in ["AIM","BOSS"] or not trial.prepare(distance,side): return false
	history.append(["prepare",distance,side])
	return true

func trial_choice(id: String) -> bool:
	if id not in s.offers: return false
	match s.phase:
		"FIRST":
			s.items.append(id)
			s.offers = []
			Inventory.apply(s,hole)
			trial.configure(s,hole)
			s.phase = "AIM"
		"HALT":
			s.items.append(id)
			s.phase = "MANEUVER"
			s.offers = [Trial.BRAKE,Trial.ANCHOR,Trial.RUDDER]
		"MANEUVER":
			trial.roll = id
			s.phase = "BUOY"
			s.offers = ["equip_buoy","skip"]
		"BUOY":
			trial.buoy = id == "equip_buoy"
			s.phase = "PLANNING"
			s.offers = []
		_: return false
	history.append(["choice",id])
	return true

const Inventory = preload("res://app/inventory.gd")
const Rules = Inventory.Rules

func start(key: int, gear: String, contract: String) -> bool:
	if not history.is_empty() or (s.rules == 4 and not trial) or (not trial and gear not in ["brake_glove","rebound_ball"]) or not hole.select_contract(contract):
		return false
	s.strokes = int(Rules.data.start)
	s.coins = int(Rules.data.coins)
	s.key = key
	plan = preload("res://app/route_plan.gd").new(key,s.rules)
	hole.legacy = s.rules==1
	hole.configure("green")
	s.gear = gear
	hole.choose(Hole.GLOVE if gear != "rebound_ball" else Hole.REBOUND)
	hole.strokes_left = s.strokes
	history.append(["start",key,gear,contract])
	return true

func shoot(direction: Vector2, power: float) -> bool:
	if history.is_empty() or s.phase not in ["AIM","BOSS"] or not direction.is_finite() or not is_finite(power) or power > 1 or not hole.shoot(direction,power):
		return false
	if s.rules >= 3:
		history.append(["shot2", direction, power, []])
	else:
		history.append(["shot2", direction, power, -1])
	if trial: trial.launch(hole,power)
	ticks = 0
	s.strokes -= 1
	s.shots += 1
	s.phase = "ROLLING"
	if chain: chain.begin(hole)
	return true

func brake() -> bool:
	return activate_ability("brake" if chain else "ability.brake")

func activate_ability(id: String) -> bool:
	if s.phase != "ROLLING": return false
	if s.rules==7 and history.back()[3].size()>=64: return false
	if chain:
		if not chain.activate(hole,id): return false
	elif trial:
		if not trial.activate(hole,id): return false
	elif id != "ability.brake" or not hole.brake():
		return false
	if s.rules >= 3:
		history.back()[3].append([ticks, id])
	else:
		history.back()[3] = ticks
	return true

func tick() -> void:
	if s.phase != "ROLLING":
		return
	ticks += 1
	hole.step(1.0/120)
	if hole.state == Hole.State.ROLL:
		return
	if chain:
		if job=="first_three" and s.course==1 and hole.state==Hole.State.HOLED: first_cup = s.shots
		chain.finish(hole)
		if s.phase=="ADVANCE": chain.route.advance(self)
		checkpoint()
		return
	s.phase = "RESOLVING"
	if trial:
		trial.anchor_ticks = 0
		trial.deployed = false
	if hole.boss and "plate" in hole.events and hole.boss.armored: s.event("plate")
	var holed := hole.state == Hole.State.HOLED
	if hole.boss:
		s.armor = hole.boss.armored
		if holed:
			s.phase = "VICTORY"
			return
	if holed and hole.contract_id=="master" and hole.banks>0:
		hole.paid = true
	if hole.paid and not s.paid.has("contract%d" % s.course):
		var offer = hole.contracts.offers[hole.contract_id]
		if s.course==3 and s.rules>=2:
			var award = int(hole.contract_id!="zone.coins")
			if hole.contract_id!="zone.stroke":
				s.extra_choice = can_expand()
				if not s.extra_choice: award += 1
			Rewards.grant(s,"contract3",0,award)
			if s.rules >= 3:
				Inventory.Effects.trigger(s,"contract_completed")
			elif "cash" in s.items:
				Rewards.grant(s,"bonus",0,1)
		else:
			Rewards.grant(s,"contract%d" % s.course,(int(offer.amount) if offer.reward == "coins" else 0)+int("cash" in s.items),int(offer.amount) if offer.reward == "strokes" else 0)
	if holed:
		if trial: trial.payout(s,hole)
		Rewards.grant(s,"cup%d" % s.course,int(Rules.data.opening) if s.course == 1 else 0,int(Rules.data.cup))
	if s.strokes==0 and not s.rescued:
		if s.rules >= 3:
			s.rescued = Inventory.Effects.trigger(s,"budget_empty")
		elif "ring" in s.items:
			s.rescued = Rewards.grant(s,"rescue",0,1)
		if s.rescued: hole.state = Hole.State.AIM
	hole.strokes_left = s.strokes
	if hole.state==Hole.State.EMPTY and s.strokes>0: hole.state=Hole.State.AIM
	s.phase = "DEFEAT" if s.strokes == 0 else "AIM"
	if hole.boss and s.strokes>0: s.phase = "BOSS"
	if holed:
		if s.course == 1:
			s.phase = "HALT" if trial else "PLANNING"
			if trial: s.offers = Trial.Data.data.halt.duplicate()
		elif s.course == 2:
			s.route = hole.exit_id
			s.phase = s.route.to_upper()
			Inventory.offer(s,plan.offers[s.phase])
		else:
			s.phase = "REWARD"
			Inventory.offer(s,plan.offers.REWARD)

func can_expand():
	var available = 0
	for id in plan.offers.REWARD:
		if id!="cash" and Inventory.useful(s,id): available+=1
	return available>=3

func decide(id: String) -> bool:
	if id=="abandon" and not history.is_empty(): return abandon()
	if trial and s.phase in ["FIRST","HALT","MANEUVER","BUOY"]: return trial_choice(id)
	if s.phase in ["SHOP","CHEST","REWARD"]:
		var leave := id=="leave" and s.phase=="SHOP"
		var decline = id=="decline" and s.rules>=2 and s.phase!="SHOP"
		if not leave and not decline and not Inventory.take(s,id): return false
		if decline: s.event("decline")
		if leave: s.event("leave")
		history.append(["choice",id])
		if leave or s.phase!="SHOP":
			s.offers = []
			if s.phase=="REWARD":
				s.boss_entry = s.strokes
				new_hole("lock",plan.attack,"")
				s.phase = "BOSS"
			else: s.phase = "CONTRACT"
		return true
	if s.phase=="CONTRACT":
		if id not in plan.contracts: return false
		var name := "yard" if s.route=="shop" else "lagoon"
		new_hole(name,plan.variant[name],id)
		history.append(["choice",id])
		return true
	if s.phase != "PLANNING" or id not in ["0","1","2"] or not hole.depart(int(id)):
		return false
	s.course += 1
	s.layout = int(id)
	hole.configure("quay",0,s.layout)
	if trial:
		Inventory.apply(s,hole)
		trial.configure(s,hole)
	hole.strokes_left = s.strokes
	s.phase = "AIM"
	history.append(["choice",id])
	return true

func chain_change(op:String,id:String) -> bool:
	if not chain or s.rules not in [6,7] or history.size()>=490: return false
	if op not in ["on","off","sell","upgrade"]: return false
	var q = chain.preview(op,id)
	if not q or q.cost>s.coins: return false
	chain.apply(q)
	history.append(["bag",op,id])
	checkpoint()
	return true

func chain_choice(id:String,replace_id:="") -> bool:
	if s.rules==7:
		if not chain or not chain.route or s.phase not in ["CR_REWARD","CR_SHOP"]: return false
		if id=="skip":
			if replace_id!="": return false
		else:
			var op = "buy" if s.phase=="CR_SHOP" else "take"
			var quote = chain.preview(op,id,replace_id)
			if not quote or quote.cost>s.coins: return false
			chain.apply(quote)
		history.append(["choose",chain.route.current,id,replace_id])
		chain.route.advance(self)
		checkpoint()
		return true
	if replace_id!="": return false
	if s.rules==5: return legacy_choice(id)
	if not chain or id not in s.offers or s.phase not in ["CR_REWARD","CR_SHOP"]: return false
	var shop = s.phase=="CR_SHOP"
	if id!="skip":
		var q = chain.preview("buy" if shop else "take",id)
		if not q or q.cost>s.coins: return false
		chain.apply(q)
	history.append(["pick",id])
	if not shop:
		s.phase = "CR_SHOP"
		s.offers = chain.offers(true)
	else:
		s.offers = []
		hole = Hole.new()
		s.course += 1
		chain.configure(hole,s.course)
		s.phase = "AIM"
	return true

func legacy_choice(id:String) -> bool:
	if not chain or id not in s.offers or s.phase not in ["CR_REWARD","CR_SHOP"]: return false
	var shop = s.phase=="CR_SHOP"
	if shop and id!="skip":
		if s.coins<chain.cfg.shop_price: return false
		s.coins -= int(chain.cfg.shop_price)
	if id in chain.cfg.skills: chain.skills.append(id)
	elif id in chain.cfg.items: s.items.append(id)
	elif id in chain.cfg.balls: s.gear = id
	history.append(["pick",id])
	s.offers = []
	if not shop:
		s.phase = "CR_SHOP"
		for key in chain.cfg.balls:
			if key!=s.gear: s.offers.append(key)
		for key in chain.cfg.items:
			if key not in s.items: s.offers.append(key)
		s.offers.append("skip")
	else:
		hole = Hole.new()
		s.course += 1
		chain.configure(hole,s.course)
		s.phase = "AIM"
	return true

func replay(cmd: Array) -> bool:
	playback = s.rules==7
	if s.rules==7:
		if history.is_empty():
			if cmd.size()==6 and cmd[0]=="dock64":
				return cmd[1] is String and cmd[2] is int and cmd[3] is String and cmd[3].length()==32 and cmd[4] is String and cmd[5] is bool and (cmd[4] or cmd[5]) and start_foundation(cmd[1],cmd[2],cmd[3],true,true,cmd[4],cmd[5])
			return cmd.size()==4 and cmd[0] in ["foundation","dock_pilot","dock62"] and cmd[1] is String and cmd[2] is int and cmd[3] is String and cmd[3].length()==32 and cmd[3].is_valid_hex_number() and start_foundation(cmd[1],cmd[2],cmd[3],cmd[0]!="foundation",cmd[0]=="dock62")
		if cmd==["choice","abandon"]: return abandon()
		if cmd.size()==4 and cmd[0]=="choose" and cmd[1]==chain.route.current and cmd[2] is String and cmd[3] is String:
			return chain_choice(cmd[2],cmd[3])
		if cmd.size()==3 and cmd[0]=="bag" and cmd[1] is String and cmd[2] is String:
			return chain_change(cmd[1],cmd[2])
		if cmd.size()!=4 or cmd[0]!="shot2": return false
	if s.rules in [5,6]:
		if history.is_empty() and s.rules==6:
			return cmd.size()==5 and cmd[0]=="chain" and cmd[1] is String and cmd[2] is Array and cmd[3] is int and cmd[4] is int and start_chain(cmd[1],cmd[2],cmd[3],false,cmd[4])
		if cmd.size()==3 and cmd[0]=="bag" and cmd[1] is String and cmd[2] is String:
			return chain_change(cmd[1],cmd[2])
		if history.is_empty():
			return cmd.size()==4 and cmd[0]=="chain" and cmd[1] is String and cmd[2] is Array and cmd[3] is int and start_chain(cmd[1],cmd[2],cmd[3],false)
		if cmd.size()==2 and cmd[0]=="pick" and cmd[1] is String: return chain_choice(cmd[1])
		if cmd.size()!=4 or cmd[0]!="shot2": return false
	if cmd.size() == 4 and cmd[0] == "trial":
		return s.rules == 4 and cmd[1] is int and cmd[1] == Trial.Data.data.seed and cmd[2] is String and cmd[3] is String and start_trial(cmd[2],cmd[3])
	if cmd.size() == 3 and cmd[0] == "prepare":
		return cmd[1] is int and cmd[2] is int and prepare(cmd[1],cmd[2])
	if cmd.size() == 4 and cmd[0] == "start" and cmd[1] is int and cmd[2] is String and cmd[3] is String:
		return start(cmd[1],cmd[2],cmd[3])
	if cmd.size() == 2 and cmd[0] == "choice" and cmd[1] is String:
		return decide(cmd[1])
	if cmd.size() != 4 or cmd[0] not in ["shot","shot2"] or not cmd[1] is Vector2 or not cmd[2] is float:
		return false
	var actions := []
	if s.rules >= 3:
		if not cmd[3] is Array or cmd[3].size() > (64 if s.rules in [6,7] else (7 if chain else 1)):
			return false
		actions = cmd[3]
	elif not cmd[3] is int or cmd[3] < -1:
		return false
	elif cmd[3] >= 0:
		actions.append([cmd[3], "ability.brake"])
	for action in actions:
		if not action is Array or action.size() != 2 or not action[0] is int or action[0] < 0 or action[0] >= (chain.cfg.ticks if chain else 1200) or not action[1] is String or (not chain and action[1] != (trial.roll if trial else Trial.BRAKE)):
			return false
	if not shoot(cmd[1],cmd[2]):
		return false
	var replay_hole = hole
	replay_hole.old_contact = cmd[0]=="shot"
	history.back()[0] = cmd[0]
	var cursor := 0
	while s.phase == "ROLLING" and ticks < (chain.cfg.ticks if chain else 1200):
		while cursor < actions.size() and ticks == actions[cursor][0]:
			if not activate_ability(actions[cursor][1]):
				return false
			cursor += 1
		tick()
	replay_hole.old_contact = false
	return s.phase != "ROLLING" and history.back()[3] == cmd[3]

func snapshot() -> Array:
	if s.rules in [6,7]:
		var state = [s.phase,s.course,s.coins,s.strokes,s.shots,s.paid,s.offers,hole.ball,chain.loadout(),chain.gone,chain.used_rescues,chain.remainder,chain.protected_water,chain.seed_id]
		if s.rules==7: state.append_array([run_id,chain.route.current if chain.route else "sandbox"])
		if job or boost_start: state.append_array([job,boost_start,first_cup,collected()])
		return state
	if chain:
		return [s.phase,s.course,s.gear,s.coins,s.strokes,s.shots,s.paid,s.items,s.offers,hole.ball,chain.skills,chain.gone]
	var data = [plan.snapshot(),s.phase,s.course,s.route,s.strokes,s.coins,s.gear,s.items,s.offers,s.layout,s.armor,s.rescued,s.paid,hole.ball,hole.brake_ready,hole.contract_id,hole.paid]
	if s.rules>=2: data.append([s.extra_choice,s.abandoned,s.boss_entry,s.events])
	if s.rules >= 3: data.append(int(Inventory.Effects.Catalog.data.version))
	if trial: data.append([trial.roll,trial.buoy,trial.ready,trial.range_m,trial.side])
	return data

func new_hole(name: String, variant: int, contract: String):
	s.course += 1
	hole = Hole.new()
	hole.choose(Hole.GLOVE if s.gear!="rebound_ball" else Hole.REBOUND)
	hole.configure(name,variant)
	hole.select_contract(contract)
	Inventory.apply(s,hole)
	if trial: trial.configure(s,hole)
	hole.strokes_left = s.strokes
	s.phase = "AIM"

func abandon():
	if s.phase in ["ROLLING","VICTORY","DEFEAT"] or history.is_empty(): return false
	s.phase = "DEFEAT"
	s.abandoned = true
	history.append(["choice","abandon"])
	checkpoint()
	return true
