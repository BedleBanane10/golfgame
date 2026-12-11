extends SceneTree

const Hole := preload("res://app/hole.gd")
const Checkpoint := preload("res://app/hole_checkpoint.gd")
const Main := preload("res://app/main.tscn")
const DT := 1.0 / 120.0
var issues := 0
var checks := 0

func _initialize() -> void:
	call_deferred("run")

func expect(value: bool, message: String) -> void:
	checks += 1
	if not value:
		issues += 1
		push_error(message)

func land(hole: Hole, power: float) -> void:
	expect(hole.shoot(Vector2.from_angle(deg_to_rad(-12)), power), "shot accepted")
	for i in 500:
		hole.step(DT)
		if hole.state != Hole.State.ROLL:
			return
	expect(false, "shot failed to settle")

func run() -> void:
	var hole := Hole.new()
	expect(not hole.select_contract("unknown"), "unknown offer rejected")
	hole.select_contract("zone.coins")
	land(hole, 0.68)
	expect(not hole.paid and hole.coins == 0 and hole.state == Hole.State.HOLED, "crossing zone and holing pays nothing")
	hole = Hole.new()
	land(hole, 0.42)
	expect(hole.contracts.zone.has_point(hole.ball) and not hole.paid, "no contract, no payout")
	for id: String in ["zone.coins", "zone.stroke"]:
		hole = Hole.new()
		hole.select_contract(id)
		hole.strokes_taken = 3
		hole.strokes_left = 1
		land(hole, 0.42)
		expect(hole.paid and hole.strokes_taken == 4, "paid on last stroke")
		if id == "zone.coins":
			expect(hole.coins == 2 and hole.strokes_left == 0 and hole.state == Hole.State.EMPTY, "coins cannot save the last stroke")
		else:
			expect(hole.coins == 0 and hole.strokes_left == 1 and hole.state == Hole.State.AIM, "stroke reward precedes loss")
		var path := "user://qa-contract-%d.cfg" % OS.get_process_id()
		expect(Checkpoint.save(hole, path) == OK, "save settled contract")
		var restored := Checkpoint.restore(path)
		expect(restored != null, "restore settled contract")
		if restored != null:
			restored.settle_contract()
			expect(restored.coins == hole.coins and restored.strokes_left == hole.strokes_left and restored.paid, "reload cannot pay twice")
		Checkpoint.clear(path)
	hole = Hole.new()
	hole.select_contract("zone.stroke")
	land(hole, 0.42)
	expect(hole.strokes_left == Hole.STROKES and not hole.choose(Hole.REBOUND) and not hole.select_contract("zone.coins"), "refunded stroke cannot reopen equipment or contracts")

	var scene_path := "user://qa-scene-%d-%d.cfg" % [OS.get_process_id(), Time.get_ticks_usec()]
	var game = Main.instantiate()
	game.checkpoint_path = scene_path
	root.add_child(game)
	game.contract_pick.select(1)
	game.contract_pick.item_selected.emit(1)
	game.set_launch_power(0.42)
	game.activate()
	for i in 400:
		if game.hole.state != Hole.State.ROLL:
			break
		game._physics_process(DT)
	expect(game.hole.paid and game.hole.coins == 2 and game.status.text.contains("Erhalten"), "visible reward in the main scene")
	game.free()
	game = Main.instantiate()
	game.checkpoint_path = scene_path
	root.add_child(game)
	expect(game.hole.paid and game.hole.coins == 2 and game.contract_pick.disabled, "reopening restores reward and locks selection")
	game.restart()
	expect(game.hole.coins == 0 and game.hole.contract_id.is_empty(), "new hole clears saved reward")
	game.free()
	print("CONTRACTS ", checks - issues, "/", checks)
	quit(0 if issues == 0 else 1)
