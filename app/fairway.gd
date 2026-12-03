extends Control

const Hole := preload("res://app/hole.gd")
const TURF := Color("#67af79")
const SUN := Color("#fbda93")
var hole: Hole
var direction := Vector2.RIGHT
var origin := Vector2.ZERO
var view_scale := 1.0

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	resized.connect(queue_redraw)

func project(point: Vector2) -> Vector2:
	# Slight sideways shear and foreshortening preserve a clear playing surface.
	return origin + Vector2(point.x - point.y * 0.21, point.y * 0.72) * view_scale

func quad(left: float, top: float, right: float, bottom: float, offset := Vector2.ZERO) -> PackedVector2Array:
	return PackedVector2Array([project(Vector2(left, top)) + offset, project(Vector2(right, top)) + offset,
		project(Vector2(right, bottom)) + offset, project(Vector2(left, bottom)) + offset])

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("#184552"))
	if hole == null or size.x <= 1 or size.y <= 1:
		return
	view_scale = minf((size.x - 32.0) / 164.0, (size.y - 22.0) / 51.0)
	view_scale = maxf(view_scale, 0.05)
	origin = (size - Vector2(134.6, 46.1) * view_scale) / 2.0
	for column in range(8):
		for row in range(3):
			var wave := Vector2(size.x * (column + 0.35 * (row % 2)) / 8.0, size.y * (row + 0.6) / 3.0)
			draw_line(wave, wave + Vector2(10, 0), Color("#29606b"), 1.0, true)
	var platform := quad(-1.4, -1.4, 149.4, 65.4)
	draw_colored_polygon(quad(-1.4, -1.4, 149.4, 65.4, Vector2(0, 3.0 * view_scale)), Color("#423f37"))
	draw_colored_polygon(platform, Color("#dbbc82"))
	draw_colored_polygon(quad(0, 0, Hole.SIZE.x, Hole.SIZE.y), TURF)
	for stripe in range(0, 8, 2):
		draw_colored_polygon(quad(stripe * 18.5, 0, (stripe + 1) * 18.5, Hole.SIZE.y), Color("#78bd86"))
	if not hole.contract_id.is_empty():
		var zone := hole.contracts.zone
		var corners := quad(zone.position.x, zone.position.y, zone.end.x, zone.end.y)
		var tint := Color("#f1cd78") if not hole.paid else Color("#c4dcc5")
		draw_colored_polygon(corners, Color(tint, 0.45))
		corners.append(corners[0])
		draw_polyline(corners, tint, 2, true)
	var cup := project(Hole.CUP)
	draw_circle(cup, 3.7 * view_scale, Color("#e8ecd1"), true, -1, true)
	draw_circle(cup, 2.6 * view_scale, Color("#274e45"), true, -1, true)
	var pole_top := cup - Vector2(0, 11 * view_scale)
	draw_line(cup, pole_top, Color("#fff2d4"), maxf(1.2, view_scale * 0.7), true)
	draw_colored_polygon(PackedVector2Array([pole_top, pole_top + Vector2(7.2, 2.1) * view_scale,
		pole_top + Vector2(0, 4.0) * view_scale]), Color("#ec6e50"))
	if hole.state == Hole.State.HOLED:
		return
	var center := project(hole.ball)
	if hole.state == Hole.State.AIM:
		for i in range(1, 5):
			var dot := hole.ball + direction * (2.8 + 2 * i)
			if Rect2(Vector2.ZERO, Hole.SIZE).has_point(dot):
				draw_circle(project(dot), maxf(1.0, view_scale * 0.55), Color("#fff6cc"), true, -1, true)
	draw_circle(center + Vector2(1.1, 1.3) * view_scale, (Hole.RADIUS + 0.1) * view_scale, Color("#4a7953"), true, -1, true)
	draw_circle(center, Hole.RADIUS * view_scale, hole.equipment.ball_color, true, -1, true)
