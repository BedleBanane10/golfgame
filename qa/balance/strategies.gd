extends SceneTree
const Run=preload("res://app/run.gd")
const Aim=preload("res://app/aim_state.gd")
const Profiles=["beginner","collector","risk","defense","builder","precision","reference"]
var rng=RandomNumberGenerator.new()
var profile=""
var direct_shop=false
var rng_angle=1.0
var rng_power=0.02

func stroke(r,target,force=0.0):
	var h=r.hole
	var dir=target-h.ball
	var power=force if force>0 else sqrt(2*h.drag*dir.length())/h.SPEED
	if profile!="reference":
		dir=dir.rotated(deg_to_rad(rng.randfn(0,rng_angle)))
		var lo=0.01
		var hi=1.0
		for i in 18:
			var mid=(lo+hi)/2
			if Aim.launch_power(mid)<power: lo=mid
			else: hi=mid
		power=Aim.launch_power(clampf(rng.randfn(hi,rng_power),0.01,1))
	var brake_tick=rng.randi_range(25,180) if profile=="beginner" and rng.randf()<0.15 and h.brake_ready else -1
	assert(r.shoot(dir,clampf(power,0.01,1)))
	while r.s.phase=="ROLLING":
		if r.ticks==brake_tick: r.brake()
		r.tick()

func pick(r):
	var priority=["ring","net","compass","cash","precision","hardened","brass","cork"]
	if profile=="builder": priority=["brass","precision","hardened","cork","net","compass","cash","ring"]
	if profile=="risk": priority=["cash","brass","hardened","net","ring","compass","cork","precision"]
	if profile=="beginner": return r.s.offers.front()
	for id in priority:
		if id in r.s.offers: return id
	return "decline"

func play(key,gear,route):
	var r=Run.new()
	var s=r.s
	rng.seed=key*37+Profiles.find(profile)
	var job="zone.coins" if profile in ["collector","builder"] else "zone.stroke" if profile=="defense" else "master" if profile=="risk" else ""
	assert(r.start(key,gear,job))
	var attempts=[0,0,0,0]
	var wallet=-1
	var boss_method=""
	while s.phase not in ["VICTORY","DEFEAT"]:
		if s.shots>30 or (s.phase in ["AIM","BOSS"] and r.hole.state!=r.Hole.State.AIM):
			push_error(str([key,profile,gear,route,r.snapshot()]))
			quit(1)
			return []
		match s.phase:
			"PLANNING": assert(r.decide("0" if profile in ["reference","defense","precision"] or (direct_shop and route=="shop") else str(key%3)))
			"SHOP":
				wallet=s.coins
				if profile in ["defense","precision","beginner"]: r.decide("stroke")
				if profile!="collector": r.decide(pick(r))
				if profile=="builder": r.decide("stroke")
				assert(r.decide("leave"))
			"CHEST","REWARD":
				var id=pick(r)
				assert(r.decide("decline" if profile=="reference" else id))
			"CONTRACT":
				var choice="zone.stroke" if profile in ["defense","reference","precision"] else r.plan.contracts[2]
				assert(r.decide(choice))
			"AIM","BOSS":
				var h=r.hole
				var n=attempts[s.course-1]
				attempts[s.course-1]+=1
				if n==0 and h.contract_id.begins_with("zone"):
					stroke(r,h.contracts.zone.get_center() if profile!="reference" else Vector2(62,11) if s.route=="shop" else Vector2(60,41))
				elif s.course==4 and s.armor:
					if profile=="risk" and n==0: stroke(r,h.ball+Vector2(103,-60),0.9)
					else: stroke(r,h.boss.origin,0.9)
					boss_method=h.boss.solution
				elif s.course==3 and s.route=="shop" and n==0 and profile!="risk":
					stroke(r,Vector2(62,11))
				elif h.contract_id=="master" and n==0:
					var cup=h.cups.values()[0]
					stroke(r,Vector2(cup.x,-cup.y),0.82)
				else:
					var goal=h.cups[route] if s.course==2 else h.cups.values()[0]
					if n>=2 and profile!="reference": goal+=Vector2(0,rng.randf_range(-6,6))
					stroke(r,goal)
			_: assert(false)
	if profile=="reference": assert(s.phase=="VICTORY")
	var brakes=0
	for cmd in r.history:
		if cmd[0] not in ["shot","shot2"]: continue
		if cmd[3] is Array:
			for action in cmd[3]:
				if action[1] == "ability.brake": brakes += 1
		elif cmd[3] >= 0: brakes += 1
	return [key,profile,gear,route,s.route,s.phase,s.course,s.shots,attempts[0],attempts[1],attempts[2],attempts[3],wallet,s.coins,int(s.paid.has("item.stroke")),s.boss_entry,boss_method,int(s.rescued),brakes,int(s.paid.has("contract1")),int(s.paid.has("contract3")),"+".join(s.items)]

func _initialize():
	var args=OS.get_cmdline_user_args()
	direct_shop=args.size()>2 and args[2]=="direct-shop"
	var count=int(args[0]) if args.size() else 10
	var file=FileAccess.open(args[1] if args.size()>1 else "user://balance.csv",FileAccess.WRITE)
	file.store_csv_line(["seed","profile","gear","plan","route","outcome","course","shots","green","quay","third","boss","wallet","coins","reserve","entry","method","rescued","brakes","first_job","late_job","items"])
	for key in count:
		for name in Profiles:
			if direct_shop and name in ["reference","defense","precision"]: continue
			profile=name
			rng_angle=2.5 if name=="beginner" else 0.25 if name=="precision" else 1.0
			rng_power=0.04 if name=="beginner" else 0.0075 if name=="precision" else 0.02
			for gear in ["brake_glove","rebound_ball"]:
				for route in ["shop","chest"]:
					if direct_shop and route=="chest": continue
					file.store_csv_line(PackedStringArray(play(key,gear,route)))
		if key%20==0: file.flush()
	file.close()
	print("STRATEGIES ",(8 if direct_shop else 28)*count)
	quit()
