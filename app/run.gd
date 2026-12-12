extends RefCounted

const Hole = preload("res://app/hole_simulation.gd")
const State = preload("res://app/run_state.gd")
const Rewards = preload("res://app/rewards.gd")
var plan
var s := State.new()
var hole := Hole.new()
var history := []
var ticks := 0
const Inventory = preload("res://app/inventory.gd")
const Rules = Inventory.Rules

func start(key: int, gear: String, contract: String) -> bool:
	if not history.is_empty() or gear not in ["brake_glove","rebound_ball"] or not hole.select_contract(contract):
		return false
	s.strokes = int(Rules.data.start)
	s.coins = int(Rules.data.coins)
	s.key = key
	plan = preload("res://app/route_plan.gd").new(key)
	hole.legacy = s.rules==1
	hole.configure("green")
	s.gear = gear
	hole.choose(Hole.GLOVE if gear == "brake_glove" else Hole.REBOUND)
	hole.strokes_left = s.strokes
	history.append(["start",key,gear,contract])
	return true

func shoot(direction: Vector2, power: float) -> bool:
	if history.is_empty() or s.phase not in ["AIM","BOSS"] or not direction.is_finite() or not is_finite(power) or power > 1 or not hole.shoot(direction,power):
		return false
	history.append(["shot2", direction, power, -1])
	ticks = 0
	s.strokes -= 1
	s.shots += 1
	s.phase = "ROLLING"
	return true

func brake() -> bool:
	if s.phase != "ROLLING" or not hole.brake():
		return false
	history.back()[3] = ticks
	return true

func tick() -> void:
	if s.phase != "ROLLING":
		return
	ticks += 1
	hole.step(1.0/120)
	if hole.state == Hole.State.ROLL:
		return
	s.phase = "RESOLVING"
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
			if "cash" in s.items: Rewards.grant(s,"bonus",0,1)
		else:
			Rewards.grant(s,"contract%d" % s.course,(int(offer.amount) if offer.reward == "coins" else 0)+int("cash" in s.items),int(offer.amount) if offer.reward == "strokes" else 0)
	if holed:
		Rewards.grant(s,"cup%d" % s.course,int(Rules.data.opening) if s.course == 1 else 0,int(Rules.data.cup))
	if s.strokes==0 and "ring" in s.items and not s.rescued:
		s.rescued = Rewards.grant(s,"rescue",0,1)
		hole.state = Hole.State.AIM
	hole.strokes_left = s.strokes
	if hole.state==Hole.State.EMPTY and s.strokes>0: hole.state=Hole.State.AIM
	s.phase = "DEFEAT" if s.strokes == 0 else "AIM"
	if hole.boss and s.strokes>0: s.phase = "BOSS"
	if holed:
		if s.course == 1:
			s.phase = "PLANNING"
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
	hole.strokes_left = s.strokes
	s.phase = "AIM"
	history.append(["choice",id])
	return true

func replay(cmd: Array) -> bool:
	if cmd.size() == 4 and cmd[0] == "start" and cmd[1] is int and cmd[2] is String and cmd[3] is String:
		return start(cmd[1],cmd[2],cmd[3])
	if cmd.size() == 2 and cmd[0] == "choice" and cmd[1] is String:
		return decide(cmd[1])
	if cmd.size() != 4 or cmd[0] not in ["shot","shot2"] or not cmd[1] is Vector2 or not cmd[2] is float or not cmd[3] is int or not shoot(cmd[1],cmd[2]):
		return false
	# Preserve the physics of every historical stroke across subsequent saves.
	var replay_hole = hole
	replay_hole.old_contact = cmd[0]=="shot"
	history.back()[0] = cmd[0]
	while s.phase == "ROLLING" and ticks < 1200:
		if ticks == cmd[3] and not brake():
			return false
		tick()
	replay_hole.old_contact = false
	return s.phase != "ROLLING" and history.back()[3] == cmd[3]

func snapshot() -> Array:
	var data = [plan.snapshot(),s.phase,s.course,s.route,s.strokes,s.coins,s.gear,s.items,s.offers,s.layout,s.armor,s.rescued,s.paid,hole.ball,hole.brake_ready,hole.contract_id,hole.paid]
	if s.rules>=2: data.append([s.extra_choice,s.abandoned,s.boss_entry,s.events])
	return data

func new_hole(name: String, variant: int, contract: String):
	s.course += 1
	hole = Hole.new()
	hole.choose(Hole.GLOVE if s.gear=="brake_glove" else Hole.REBOUND)
	hole.configure(name,variant)
	hole.select_contract(contract)
	Inventory.apply(s,hole)
	hole.strokes_left = s.strokes
	s.phase = "AIM"

func abandon():
	if s.phase in ["ROLLING","VICTORY","DEFEAT"] or history.is_empty(): return false
	s.phase = "DEFEAT"
	s.abandoned = true
	history.append(["choice","abandon"])
	return true
