extends RefCounted
const Sweep = preload("res://app/sweep.gd")
const SPEC = {"id":"scrap_crab.v1","hp":5,"radius":3.0,"height":2.4,"loot":"brass.v1",
	"reach":9.0,"warning":42,"push":14.0}
const HIT = {"id":"shell_hit.v1","base":1,"strong":24.0,"weak":Vector2.LEFT,"cone":0.86,"bonus":1,"cap":3}
const R = SPEC.radius+1.0
var hp = SPEC.hp
var patrol_offset := Vector2.ZERO
var instance_id := "scrap_crab.v1"
var pos := Vector2(29,28)
var clock := 0
var flash := 0
var damage := 0
var warning := 0
var cooldown := 0
var touching := false
var reflected := false
var recoil := Vector2.ZERO

func copy():
	var other = get_script().new()
	for key in get_property_list():
		if key.usage & PROPERTY_USAGE_SCRIPT_VARIABLE: other.set(key.name,get(key.name))
	return other

func advance(ball,rolling):
	clock += 1
	flash = maxi(0,flash-1)
	cooldown = maxi(0,cooldown-1)
	var target = patrol_offset+Vector2(29,24+absf((clock+120)%480-240)/30.0)
	var next = pos.move_toward(target,0.04)+recoil
	recoil = recoil.move_toward(Vector2.ZERO,0.006)
	if not rolling and next.distance_to(ball)<R:
		next = ball+(next-ball).normalized()*(R+0.001)
	pos = next
	if pos.distance_to(ball)>R+0.08: touching = false
	if not rolling: warning = 0

func collide(b,old_ball,old_pos):
	reflected = false
	var reach = SPEC.radius+b.Motion81.R if b.stable else R
	var foot = b.ground(b.ball)+b.z-b.ground(pos) if b.stable else b.z
	if foot>SPEC.height or (b.stable and (b.deck or foot < -2*b.Motion81.R)):
		touching = false
		warning = 0
		return
	var offset = old_ball-old_pos
	var step = b.ball-pos-offset
	var t = Sweep.circle(offset,step,reach)
	var delta = b.ball-pos
	if t<=1 or delta.length()<reach:
		var n = (offset+step*t if t<=1 else delta).normalized()
		if n==Vector2.ZERO: n = Vector2.LEFT
		b.ball = pos+n*(reach+0.001)
		if b.stable and not b.rolling:
			b.z = maxf(0,foot+b.ground(pos)-b.ground(b.ball))
		var impact = -b.velocity.dot(n)
		if impact>0:
			reflected = true
			b.velocity += n*impact*1.62
		if not touching and impact>0:
			damage = mini(HIT.cap,HIT.base+int(impact>=HIT.strong)+HIT.bonus*int(n.dot(HIT.weak)>=HIT.cone))
			damage += b.level("cap")
			hp = maxi(0,hp-damage)
			recoil = -n*(0.08+damage*0.03)
			flash = 32
			warning = 0
			b.record(HIT.id,SPEC.id,damage)
			if hp==0:
				b.record("defeat",SPEC.id)
				b.record("drop",b.drop_id())
		touching = true
	elif delta.length()>SPEC.reach:
		warning = 0
	elif not cooldown and not flash:
		if not warning: warning = SPEC.warning
		else:
			warning -= 1
			if not warning:
				b.velocity += delta.normalized()*SPEC.push
				if not b.free_stamina: b.stamina = maxi(0,b.stamina-1)
				cooldown = 240
				b.record("push",SPEC.id)
