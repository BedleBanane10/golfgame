extends SceneTree
const Run = preload("res://app/run.gd")

func _initialize():
	var args = OS.get_cmdline_user_args()
	var count = 1000 if not args else int(args[0])
	var strategy = args[1] if args.size()>1 else "legacy"
	var data = preload("res://content/chain.json").data if strategy=="legacy" else Run.Catalog.get_data()
	var failures = 0
	for gear in data.balls:
		var total = {"wins":0,"shots":0,"gain":0,"spent":0,"coins":0,"brake":0,"core":0,"boost":0,"detours":0,"chains":0,"invalid":0,"ticks":0}
		for id in data.skills: total[id] = 0
		for key in ["buys","upgrades","swaps","finds"]: total[key] = 0
		var start = Time.get_ticks_usec()
		for seed_id in count:
			var rng = RandomNumberGenerator.new()
			rng.seed = seed_id
			var r = Run.new()
			if strategy=="legacy": r.start_chain(gear,[data.balls[gear].start],1,false,seed_id)
			else: r.start_foundation(gear,seed_id,"%032x"%seed_id)
			while r.s.phase=="AIM":
				var h = r.hole
				var c = r.chain
				var target = h.cups.finish
				var skill = ""
				if r.s.course==2 and "tor" not in c.gone:
					target = Vector2(56,40) if h.ball.x<70 else Vector2(103,53)
				if r.s.course==3 and "lager" not in c.gone and h.ball.x<64:
					if gear=="break": skill = ""
					elif seed_id%4==0 and h.strokes_taken==0: target = Vector2(57,48)
					else: target = Vector2(72,12)
				if r.s.course==1 and (strategy=="resources" or (strategy!="direct" and seed_id%5==0)) and h.strokes_taken==0:
					target = Vector2(51,7)
				var delta = target-h.ball
				if delta.length()<1: delta = h.cups.finish-h.ball
				var speed = sqrt(2*h.drag*(delta.length()+3))*rng.randf_range(0.94,1.06)
				if gear=="stop" and r.s.course==2 and target.x==56:
					skill = "brake"
					speed = 93
				if "boost" in c.skills and delta.length()>75:
					skill = "boost"
					speed -= c.strength("boost")
				if not r.shoot(delta.rotated(rng.randf_range(-0.042,0.042)),clampf(speed/148.0,0.01,1)):
					total.invalid += 1
					break
				if strategy=="abilities" and c.skills:
					r.activate_ability(c.skills[seed_id%c.skills.size()])
				while r.s.phase=="ROLLING":
					if skill=="brake" and h.ball.distance_to(target)<6: r.brake(); skill = ""
					if skill not in ["","brake"] and r.ticks==0:
						r.activate_ability(skill)
					r.tick()
				total.ticks += r.ticks
				var destroyed = 0
				var detour = false
				for e in c.log_events:
					match e[3]:
						"ability": total[e[4]]+=1
						"energy": total.gain+=e[6]
						"cost": total.spent-=e[6]
						"coin": total.coins+=e[6]
						"destroy": destroyed+=1
						"bank","switch","bumper","blast": detour=true
				if detour: total.detours+=1
				if destroyed>1: total.chains+=1
				if r.s.strokes<0 or r.ticks>2400 or not h.ball.is_finite(): total.invalid+=1
				if strategy not in ["legacy","reference"]:
					while r.s.phase in ["CR_REWARD","CR_SHOP"]:
						var shop = r.s.phase=="CR_SHOP"
						var ids = r.s.offers.duplicate()
						if strategy=="random":
							ids.append("skip")
							for i in ids.size():
								var j = rng.randi_range(i,ids.size()-1)
								var a = ids[i]
								ids[i] = ids[j]
								ids[j] = a
						if shop and strategy=="upgrade" and c.skills and r.chain_change("upgrade",c.skills[0]):
							total.upgrades+=1
						var chosen = false
						for id in ids:
							if strategy=="direct" or (shop and strategy in ["upgrade","resources"]): break
							if strategy=="abilities" and id not in data.skills: continue
							var swap = c.skills[0] if c.Loadout.needs_swap(c,id) else ""
							if r.chain_choice(id,swap):
								if id!="skip": total["buys" if shop else "finds"]+=1
								if swap: total.swaps+=1
								chosen = true
								break
						if not chosen and not r.chain_choice("skip"):
							total.invalid+=1
							break
				elif r.s.phase=="CR_REWARD":
					r.chain_choice("boost" if gear=="stop" and r.s.course==1 else r.s.offers.back())
					r.chain_choice("skip")
			if r.s.phase not in ["VICTORY","DEFEAT"]: total.invalid+=1
			total.wins += int(r.s.phase=="VICTORY")
			total.shots += r.s.shots
		print(gear," ",count," ",total," elapsed_us=",Time.get_ticks_usec()-start)
		failures+=total.invalid
	quit(int(failures>0))
