extends SceneTree

const Run=preload("res://app/run.gd")
const Inv=Run.Inventory
const Preview=preload("res://app/trajectory_preview.gd")
const Map=preload("res://app/run_map.gd")
const Saves=preload("res://app/save_repository.gd")
const Aim=preload("res://app/aim_state.gd")
var checks=0
var issues=0

func expect(ok,context):
	checks+=1
	if not ok:
		issues+=1
		if issues<10: push_error(str(context))

func putt(r,target):
	var h=r.hole
	var d=target-h.ball
	var force=sqrt(2*h.drag*d.length())/h.SPEED
	expect(r.shoot(d,force),[h.course,target])
	while r.s.phase=="ROLLING": r.tick()
	expect(r.s.strokes>=0 and r.s.strokes<=12,r.snapshot())

func migration():
	var repo=Saves.new("user://old-"+str(Time.get_ticks_usec()))
	var old=repo.read("res://tests/shop_09.bin")
	expect(old!=null and old.s.rules==1,"old fixture")
	expect(old.decide("leave") and old.decide("zone.coins"),"old choice")
	putt(old,Vector2(62,11))
	expect(old.s.coins==4 and not old.s.extra_choice,"old payout")
	expect(repo.save(old) and repo.resume().snapshot()==old.snapshot(),"old save")
	var r=Run.new()
	r.start(1,"rebound_ball","")
	putt(r,r.Hole.CUP)
	r.decide("0")
	putt(r,r.hole.cups.chest)
	expect(r.decide("decline") and r.decide("zone.coins"),"free decline")
	putt(r,Vector2(60,41))
	putt(r,r.hole.cups.fund)
	expect(r.s.offers.size()==3 and r.s.coins==2,"extra choice")
	expect(repo.save(r) and repo.resume().snapshot()==r.snapshot(),"new save")
	expect(r.decide("decline") and r.s.items.is_empty(),"no forced changes")

func routes():
	for gear in ["brake_glove","rebound_ball"]:
		for layout in 3:
			for route in ["shop","chest"]:
				var r=Run.new()
				r.start(1,gear,"")
				putt(r,r.Hole.CUP)
				r.decide(str(layout))
				if route=="shop":
					putt(r,Vector2(64,5))
					putt(r,Vector2(94,22))
				else: putt(r,Vector2(86,55))
				putt(r,r.hole.cups[route])
				expect(r.s.route==route,[gear,layout,route,r.hole.ball])
				var map=Map.new()
				map.configure(r.s,"")
				expect(map.status(3 if route=="shop" else 4)=="Hier" and map.status(4 if route=="shop" else 3)=="Verpasst","map")
				map.free()

func economy():
	var r=Run.new()
	r.start(1,"rebound_ball","")
	r.s.phase="SHOP"
	r.s.coins=4
	Inv.offer(r.s,["brass","cash"])
	expect(r.decide("hardened") and "brass" not in r.s.offers,"cap")
	expect(r.decide("cash") and r.decide("stroke") and r.s.coins==0,"prices")
	r.s.course=2
	r.s.strokes=1
	r.new_hole("yard",0,"zone.coins")
	putt(r,Vector2(62,11))
	expect(r.s.strokes==1 and r.hole.state==r.Hole.State.AIM and r.s.paid.has("bonus"),"last shot bonus")
	putt(r,r.hole.cups.fund)
	expect(r.s.strokes==1 and r.s.coins==0,"no double bonus")
	r.s.items=["brass"]
	r.s.phase="SHOP"
	Inv.offer(r.s,["ring","net"])
	expect("hardened" not in r.s.offers,"reverse cap")
	r.s.strokes=12
	r.s.coins=2
	expect(not r.decide("stroke") and r.s.coins==2,"cap purchase")

func preview():
	var aim=Aim.new()
	for i in 7200:
		aim.set_aim(179+i*0.0005,25,45)
		expect(absf(angle_difference(deg_to_rad(179+i*0.0005),aim.direction.angle()))<0.000001,"angular continuity")
	for course in ["green","quay","yard","lagoon","lock"]:
		for v in 2:
			var h=Run.Hole.new()
			h.configure(course,v)
			var p=Preview.predict(h,Vector2.RIGHT,0.1)
			expect(p.kind==("dynamic" if course=="lock" else "stop"),course)
			var start=h.ball
			for angle in range(0,360,15):
				for power in [0.1,0.3,0.58,1.0]:
					var dir=Vector2.from_angle(deg_to_rad(angle))
					h.ball=start
					h.state=h.State.AIM
					var prediction=Preview.predict(h,dir,power)
					if prediction.kind!="stop": continue
					h.shoot(dir,power)
					while h.state==h.State.ROLL: h.step(1.0/120)
					expect(h.ball.distance_to(prediction.point)<0.05,[course,angle,power])
			h.ball=start
			if course!="lock":
				h.compass=true
				var bank=Preview.predict(h,Vector2.LEFT,0.7)
				expect(bank.kind=="bank" and bank.reflection.distance_to(bank.point)<=25.001,"compass")

func matrix():
	var builds=0
	var bank_wins=0
	for gear in ["brake_glove","rebound_ball"]:
		var pool=Inv.PASSIVES+["precision" if gear=="brake_glove" else "hardened"]
		for mask in (1<<pool.size()):
			var items=[]
			for i in pool.size():
				if mask&(1<<i): items.append(pool[i])
			if items.size()>3 or ("brass" in items and "hardened" in items): continue
			builds+=1
			var base=Run.Hole.GLOVE if gear=="brake_glove" else Run.Hole.REBOUND
			var v=Inv.values(base,items)
			items.reverse()
			expect(v==Inv.values(base,items),"order")
			for distance in [4,8,12,24]:
				var h=Run.Hole.new()
				h.configure("yard")
				Inv.apply({"gear":gear,"items":items,"rules":2},h)
				var target=h.ball+Vector2.RIGHT*distance
				h.shoot(Vector2.RIGHT,sqrt(2*h.drag*distance)/h.SPEED)
				while h.state==h.State.ROLL: h.step(1.0/120)
				expect(h.ball.distance_to(target)<0.05,[items,distance])
			for brake_tick in [12,60,120]:
				var h=Run.Hole.new()
				h.choose(base)
				h.configure("yard")
				Inv.apply({"gear":gear,"items":items,"rules":2},h)
				h.shoot(Vector2(1,-0.4),0.90)
				for tick in brake_tick: h.step(1.0/120)
				var before=h.velocity.length()
				expect(h.brake()==(gear=="brake_glove"),"brake eligibility")
				expect(is_equal_approx(h.velocity.length(),before*v.brake) and not h.brake(),"single brake")
			for variant in 2:
				var boss=Run.Hole.new()
				boss.choose(base)
				boss.configure("lock",variant)
				Inv.apply({"gear":gear,"items":items,"rules":2},boss)
				boss.shoot(Vector2(103,-60),0.9)
				while boss.state==boss.State.ROLL: boss.step(1.0/120)
				if boss.boss.solution=="bank": bank_wins+=1
				for course in ["yard","lagoon","lock"]:
					if course!="lock":
						for job in ["","zone.coins","master"]:
							var trial=Run.new()
							trial.start(1,gear,"")
							trial.s.items=items
							trial.s.course=2
							trial.new_hole(course,variant,job)
							if job=="master":
								# Start near the right wall to isolate the successful bank condition.
								var h=trial.hole
								h.ball=Vector2(141,h.cups.fund.y)
								var wall=h.SIZE.x-h.RADIUS
								var distance=wall-h.ball.x+(wall-h.cups.fund.x)/pow(v.wall,2)
								trial.shoot(Vector2.RIGHT,sqrt(2*h.drag*distance)/h.SPEED)
								while trial.s.phase=="ROLLING": trial.tick()
								expect(h.paid and h.banks==1 and trial.s.phase=="REWARD",[gear,course,items,job])
							else:
								putt(trial,Vector2(62,11) if course=="yard" else Vector2(60,41))
								expect(trial.hole.paid==(job!=""),job)
							expect(trial.s.coins==1 and trial.s.extra_choice==(job!="" and trial.can_expand()),"late rewards")
					var r=Run.new()
					r.start(1,gear,"")
					r.s.items=items
					r.s.course=3 if course=="lock" else 2
					r.new_hole(course,variant,"" if course=="lock" else "zone.stroke")
					if course=="lock":
						r.s.phase="BOSS"
						expect(r.shoot(r.hole.boss.origin-r.hole.ball,0.9),"boss shot")
						while r.s.phase=="ROLLING": r.tick()
						expect(not r.s.armor,[gear,variant,items])
						putt(r,r.hole.cups.exit)
						expect(r.s.phase=="VICTORY",[gear,items,variant])
					else:
						putt(r,Vector2(62,11) if course=="yard" else Vector2(60,41))
						expect(r.hole.paid,"zone")
						putt(r,r.hole.cups.fund)
						expect(r.s.phase=="REWARD",[gear,course,items,variant])
	print("BUILD MATRIX ",builds," · fixed bank opening ",bank_wins,"/",2*builds)

func checks_performance():
	var metrics=preload("res://app/run_metrics.gd").new()
	var h=Run.Hole.new()
	h.configure("yard",1)
	h.compass=true
	for i in 4000:
		var start=Time.get_ticks_usec()
		Preview.predict(h,Vector2.from_angle(i*0.01),0.95)
		metrics.measure("preview",start)
	print("PREVIEW p95 / p99 ",metrics.summary(metrics.timings.preview))

func _initialize():
	checks_performance()
	migration()
	routes()
	economy()
	preview()
	matrix()
	print("MILESTONE checks=",checks," failures=",issues)
	quit(int(issues>0))
