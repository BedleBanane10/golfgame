extends SceneTree
const Sim=preload("res://app/hole_simulation.gd")
const Preview=preload("res://app/trajectory_preview.gd")
const Aim=preload("res://app/aim_state.gd")

func _initialize():
	for drag in [45.0,51.75]:
		var previous=0.0
		for percent in [10,25,45,50,75,100]:
			var h=Sim.new()
			h.configure("yard")
			h.surfaces.clear()
			h.cups.clear()
			h.drag=drag
			var start=h.ball
			var aim=Aim.new()
			aim.set_aim(0,percent,drag)
			var power=aim.speed/h.SPEED
			var p=Preview.predict(h,Vector2.RIGHT,power)
			assert(p.guide>previous and p.guide<28)
			previous=p.guide
			assert(h.shoot(Vector2.RIGHT,power))
			while h.state==h.State.ROLL: h.step(1.0/120)
			print("POWER ",[drag,percent,aim.speed,start.distance_to(h.ball),p.guide])
			assert(absf(start.distance_to(h.ball)-aim.distance)<0.05)
	for gear in [Sim.GLOVE,Sim.REBOUND]:
		for compass in [false,true]:
			var h=Sim.new()
			h.configure("green")
			h.choose(gear)
			h.compass=compass
			h.ball=Vector2(4,8)
			var p=Preview.predict(h,Vector2(-1,-1).normalized(),1)
			assert(p.guide<4 and p.banks.size()==int(compass)+int(gear==Sim.REBOUND))
	quit()
