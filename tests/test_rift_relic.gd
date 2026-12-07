extends SceneTree

var failed := false

func check(ok: bool, label: String) -> void:
	if not ok:
		push_error(label)
		failed = true

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	game.select_class(0)
	game.coop_host_pressed()
	game.start_sortie()
	var site: Vector2 = game.RELIC.SITE
	var starting_coins: int = game.coins
	game.relic_action(false, 0)
	check(game.coins == starting_coins, "Cannot collect from camp")
	game.player = site
	game.relic_action(false, 1)
	game.tick_relic(4)
	check(game.relic_stage == "charging", "Solo amplification requires eight seconds")
	game.player = Vector2.ZERO
	game.tick_relic(0.1)
	check(game.relic_stage == "spent", "Abandoned crystal is lost")

	game.relic_stage = "ready"
	game.player = site
	game.coop.peer_id = 2
	game.coop_guest_pos = site + Vector2(30, 0)
	game.coop_guest_hp = 100
	game.relic_action(true, 1)
	game.tick_relic(4)
	check(game.relic_stage == "charged", "Two players amplify in four seconds")
	game.relic_action(true, 0)
	game.relic_action(false, 0)
	check(game.coins == starting_coins + 60 and game.coop_guest_coins == 60, "One payout per participant")
	game.relic_stage = "ready"
	game.relic_action(false, 2)
	check(game.relic_stage == "ready", "One vote cannot start a duel")
	game.relic_action(true, 2)
	check(game.relic_stage == "duel", "Two votes start a duel")
	game.aim_angle = PI
	game.relic_action(false, 0)
	check(game.relic_score[0] == 0, "Aim matters")
	game.aim_angle = 0
	for i in range(3):
		game.tick_relic(1)
		game.relic_action(false, 0)
		game.relic_action(false, 0)
	check(game.relic_stage == "spent" and game.coins == starting_coins + 120 and game.coop_guest_coins == 60, "Only duel winner receives prize")
	game.coop.close_game()
	game.queue_free()
	await process_frame
	quit(int(failed))
