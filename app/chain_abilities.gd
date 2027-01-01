extends RefCounted

static func can(c,h,id) -> bool:
	if c.s.phase!="ROLLING" or id not in c.skills or id in c.off or h.velocity.is_zero_approx(): return false
	var handler = c.cfg.skills[id].get("handler",id)
	if (handler=="core" and c.core>0) or (handler=="jump" and c.jump>0): return false
	return c.free_energy or c.energy>=c.cfg.skills[id].cost

static func activate(c,h,id) -> bool:
	if not can(c,h,id): return false
	if not c.free_energy:
		c.energy -= int(c.cfg.skills[id].cost)
		c.event("cost",id,h.ball,-int(c.cfg.skills[id].cost))
	var amount = c.strength(id)
	match c.cfg.skills[id].get("handler",id):
		"brake": h.velocity *= (100-amount)/100.0
		"boost": h.velocity = h.velocity.normalized()*minf(c.cfg.speed_cap,h.velocity.length()+amount)
		"core": c.core = roundi(amount*120)
		"magnet": c.collect(h.ball,c.value("radius")+amount)
		"steer":
			var angle = h.velocity.angle_to(h.cups.finish-h.ball)
			h.velocity = h.velocity.rotated(clampf(angle,-deg_to_rad(amount),deg_to_rad(amount)))
		"jump": c.jump = roundi(amount*120)
	c.event("ability",id,h.ball)
	return true
