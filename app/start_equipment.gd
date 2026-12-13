extends Resource

@export var id: StringName
@export var display_name: String
## Fraction of the wall-normal speed retained on a rebound.
@export_range(0.0, 1.0) var wall_retention := 0.75
## One is a passive ball with no brake. A smaller value enables a single brake.
@export_range(0.01, 1.0) var brake_retention := 1.0
@export var ball_color := Color("#fff7dd")
@export_range(0, 2) var preview_banks := 0
