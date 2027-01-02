extends RefCounted
const Bay = preload("res://app/bay.gd")
const CASES = {
	"flat":Vector2(51,12), "up":Vector2(23,23), "down":Vector2(25,23),
	"crest":Vector2(25.98,23), "edge":Vector2(32,24.98),
	"wall":Vector2(42.43,24), "top":Vector2(32,23),
	"bottom":Vector2(32,23), "side":Vector2(32,20.43),
	"angle":Vector2(32,20.43), "fast":Vector2(41,24),
	"water":Vector2(13.98,6), "pier":Vector2(30,20.38)
}

static func sample(id,speed):
	var b = Bay.new(7029,true,true,true)
	b.explore(true,true,true,true)
	b.ball = CASES[id]
	b.crab.hp = 0
	var dir = Vector2.RIGHT
	if id=="down": dir = Vector2.LEFT
	if id in ["side","edge","pier"]: dir = Vector2.DOWN
	if id=="angle": dir = Vector2(0.6,0.8)
	assert(b.launch("putter.v1",dir,speed/32.0))
	if id=="edge":
		b.deck = true
		b.z = b.TOP
	if id in ["top","bottom","angle","side"]:
		b.rolling = false
		b.z = {"top":3.02,"bottom":1.63,"angle":2.32,"side":2.32}[id]
		if id in ["top","bottom"]:
			b.vz = speed if id=="bottom" else -speed
			b.velocity = Vector2.ZERO
	if id=="fast": b.velocity *= 120
	b.tick()
	print(id," ",speed," ",b.ball," ",b.z," ",b.velocity," ",b.vz)
	match id:
		"flat": assert(b.rolling and is_equal_approx(b.velocity.x,speed-23*b.DT))
		"up": assert(b.rolling and b.vz>0 and b.velocity.length()<speed)
		"down": assert(b.rolling and b.vz<0 and b.velocity.x<0)
		"crest": assert(not b.rolling and b.vz>0)
		"edge": assert(not b.rolling and not b.deck and b.z>2.99)
		"wall","fast": assert(b.impacts and b.ball.x<43 and b.velocity.x<0)
		"top": assert(b.landed and b.z>=2.999 and b.vz>=0)
		"bottom": assert(b.impacts and b.vz<0 and b.z<=1.651)
		"side","pier": assert(b.impacts and b.velocity.y<0)
		"angle": assert(b.velocity.y<0 and is_equal_approx(b.velocity.x,0.6*speed))
		"water": assert(b.falling)
	return b
