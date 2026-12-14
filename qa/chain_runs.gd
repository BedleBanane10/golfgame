extends SceneTree
const Run = preload("res://app/run.gd")

func _initialize():
	var args = OS.get_cmdline_user_args()
	var count = 1000 if not args else int(args[0])
	var data = preload("res://content/chain.json").data
	for gear in data.balls:
		var total = {"wins":0,"shots":0,"gain":0,"spent":0,"coins":0,"brake":0,"core":0,"boost":0,"detours":0,"chains":0,"invalid":0,"ticks":0}
		var start = Time.get_ticks_usec()
		for seed_id in count:
			var rng = RandomNumberGenerator.new()
			rng.seed = seed_id
			var r = Run.new()
			r.start_chain(gear,[data.balls[gear].start],1,false,seed_id)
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
				if r.s.course==1 and seed_id%5==0 and h.strokes_taken==0:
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
				if r.s.phase=="CR_REWARD":
					r.chain_choice("boost" if gear=="stop" and r.s.course==1 else r.s.offers.back())
					r.chain_choice("skip")
			total.wins += int(r.s.phase=="VICTORY")
			total.shots += r.s.shots
		print(gear," ",count," ",total," elapsed_us=",Time.get_ticks_usec()-start)
	quit()
