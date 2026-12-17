extends RefCounted

# p is the bottom of the ball. Keep gravity and drag in simulation units.
const MATERIALS = {
	"grass":{"drag":2.8,"bounce":0.0,"tangent":1.0,"bank":false},
	"wood":{"drag":2.8,"bounce":0.0,"tangent":1.0,"bank":false},
	"rail":{"drag":0.0,"bounce":0.78,"tangent":1.0,"bank":true}
}

static func integrate(s,gradient:Vector3):
	if s.surface=="air":
		s.v.y -= s.G*s.DT
		return
	var h := Vector3(s.v.x,0,s.v.z)
	if s.surface=="basin":
		h -= gradient*(s.G/(1+gradient.length_squared())*s.DT)
	else:
		h.x -= s.G*gradient.x/(1+gradient.x*gradient.x)*s.DT
	var material = MATERIALS.wood if s.surface=="bridge" else MATERIALS.grass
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
