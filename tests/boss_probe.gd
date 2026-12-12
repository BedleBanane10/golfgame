extends SceneTree
const Sim = preload("res://app/hole_simulation.gd")
func _initialize():
	assert(abs(Sim.Sweep.circle(Vector2(-50,0),Vector2(100,0),4)-0.46)<0.0001)
	assert(Sim.Sweep.rail(Vector2(-50,1),Vector2(100,0),Vector2.ZERO,Vector2.UP*10,2).x<0.5)
	for gear in [Sim.GLOVE,Sim.REBOUND]:
		for variant in 2:
			for method in ["return","bank"]:
				var h = Sim.new()
				h.choose(gear)
				h.configure("lock",variant)
				assert(not h.boss.active)
				var dir = h.boss.origin-h.ball if method=="return" else Vector2(103,-60)
				h.shoot(dir,0.9)
				for t in 800:
					h.step(1.0/120)
					if h.state!=Sim.State.ROLL: break
				print(gear.id," ",variant," ",method," ",h.boss.solution," ",h.ball)
				assert(h.boss.solution==method and h.state==Sim.State.AIM)
	quit()
