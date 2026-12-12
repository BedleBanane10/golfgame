extends SceneTree
const Sim=preload("res://app/hole_simulation.gd")
const Inventory=preload("res://app/inventory.gd")
const Preview=preload("res://app/trajectory_preview.gd")
const Board=preload("res://app/pull_aim.gd")
var samples=[]
var failures=0

func _initialize(): call_deferred("run")

func run():
	var board=Board.new()
	root.add_child(board)
	board.aim_changed.connect(func(d,_p): samples.append(d.angle()))
	for length in [5,80]:
		samples.clear()
		for i in 101:
			board.update_pull(Vector2(length,i*0.01))
		var changes=0
		for i in range(1,101):
			if samples[i]!=samples[i-1]: changes+=1
		print("pull ",length," changes ",changes)
		if changes!=100: failures+=1
	board.free()
	var alpha=1.0
	for i in 3001:
		var d=i*0.01
		var value=Preview.opacity(d)
		if value>alpha or alpha-value>0.0013 or (d<=12 and value!=1) or (d>=24 and value!=0): failures+=1
		alpha=value
	assert(Preview.opacity(36,2.0)==0.5)
	for speed in [36,58]:
		var skip=Sim.new()
		skip.configure("green")
		skip.ball=skip.CUP-Vector2(4.1,0)
		skip.shoot(Vector2.RIGHT,speed/148.0)
		assert(Preview.predict(skip,Vector2.RIGHT,0.1).alpha==0)
		skip.step(0.32)
		assert((skip.state==skip.State.HOLED)==(speed==36))
	for speed in [14,28,36,42,58]:
		var counts={}
		for offset in [0,1,3.5,4.1]:
			var hits=0
			for items in [[],["net"],["cork"],["net","cork"]]:
				for i in 8:
					for gap in [0.01,1.0,4.0]:
						for phase in [0.1,0.5,1.0]:
							var h=Sim.new()
							h.configure("green")
							Inventory.apply({"items":items,"gear":"brake_glove","rules":2},h)
							var dir=Vector2.from_angle(i*TAU/8)
							var entry=sqrt(maxf(0,16-offset*offset))
							h.ball=h.CUP-dir*(entry+gap)+dir.orthogonal()*offset
							var power=sqrt(speed*speed+2*h.drag*gap)/h.SPEED
							var prediction=Preview.predict(h,dir,power)
							h.shoot(dir,power)
							h.step(phase/120)
							for tick in 240:
								if h.state!=h.State.ROLL: break
								h.step(1.0/120)
							var hit=h.state==h.State.HOLED
							if hit: hits+=1
							var expected=(offset<=1 and (speed<=36 or (speed==42 and "net" in items))) or (offset==3.5 and speed==14)
							if hit!=expected or (prediction.kind=="cup")!=hit: failures+=1
			counts[offset]=hits
		print(speed," ",counts)
	print("failures ",failures)
	quit(int(failures>0))
