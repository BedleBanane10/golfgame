extends RefCounted

# p is the bottom of the ball. Keep gravity and drag in simulation units.
const FLOORS = {
	"grass":{"drag":2.8,"rebound":0.20,"cap":1.1,"retain":0.96},
	"wood":{"drag":2.8/1.15,"rebound":0.24,"cap":1.32,"retain":0.97},
	"stone":{"drag":2.8/1.30,"rebound":0.32,"cap":1.76,"retain":0.99},
	"sand":{"drag":2.8/0.30,"rebound":0.03,"cap":0.15,"retain":0.60}
}

const MATERIALS = {
	"grass":{"drag":2.8,"bounce":0.0,"tangent":1.0,"bank":false},
	"wood":{"drag":2.8,"bounce":0.0,"tangent":1.0,"bank":false},
	"rail":{"drag":0.0,"bounce":0.78,"tangent":1.0,"bank":true}
}

static func grade_impulse(gradient: Vector3, gravity: float, dt: float) -> Vector3:
	return gradient * (gravity / (1.0 + gradient.length_squared()) * dt)

static func integrate(s,gradient:Vector3):
	if s.surface=="air":
		s.v.y -= s.G*s.DT
		return
	var h := Vector3(s.v.x,0,s.v.z)
	if s.surface=="basin":
		h -= grade_impulse(gradient,s.G,s.DT)
	else:
		h.x -= s.G*gradient.x/(1+gradient.x*gradient.x)*s.DT
	var material = FLOORS[s.floor_id(s.surface)]
	s.v = h.move_toward(Vector3.ZERO,material.drag*s.DT)
	s.v.y = gradient.dot(s.v)

static func reflect(s,contact):
	var material = MATERIALS[contact.material_id]
	var relative:Vector3 = s.v-contact.velocity
	var speed := relative.dot(contact.normal)
	if speed>=0: return
	var bounce = 1.0 if s.bank and material.bank else material.bounce
	var perpendicular:Vector3 = contact.normal*speed
	s.v = contact.velocity+(relative-perpendicular)*material.tangent-perpendicular*bounce
	if material.bank: s.record("rail")
