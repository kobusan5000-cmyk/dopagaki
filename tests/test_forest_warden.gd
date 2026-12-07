extends SceneTree

var failures := 0

func _initialize() -> void:
	call_deferred("run")

func check(value: bool, message: String) -> void:
	if not value:
		failures += 1
		push_error(message)

func run() -> void:
	var game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	game.select_class(0)
	game.start_sortie()
	var wardens: Array = game.enemies.filter(func(e): return e.get("kind") == "forest_warden")
	check(wardens.size() == 1, "Exactly one forest warden per sortie")
	var warden: Dictionary = wardens.front()
	game.enemies.clear()
	game.enemies.append(warden)
	game.player = warden.pos + Vector2(60, 0)
	var initial_hp: float = game.hp
	game.update_enemies(0.01)
	check(warden.windup > 0 and game.hp == initial_hp, "Raised sword telegraphs before damage")
	game.player = warden.pos + Vector2(0, 65)
	game.update_enemies(0.8)
	check(game.hp == initial_hp, "Side step avoids locked strike")
	game.player = warden.pos + Vector2(60, 0)
	game.update_enemies(1.1)
	game.aim_angle = PI
	game.guard_active = true
	game.guard_parry_clock = game.PARRY_WINDOW
	game.update_enemies(0.8)
	check(game.successful_parries == 1 and warden.stun > 0, "Correctly facing parry staggers warden")
	game.deal_enemy_damage(warden, 1000, warden.pos, 0)
	game.cleanup_defeated_enemies()
	game.player = warden.pos
	game.pickup_nearby()
	game.equip_backpack_item(0)
	check(game.equipped.get("unique") == "echo_sword", "Guaranteed sword can be picked up and equipped")
	game.guard_parry_clock = game.PARRY_WINDOW
	game.receive_enemy_hit(5, game.player + Vector2.LEFT * 30)
	game.attack()
	check(game.projectiles.size() == 1 and game.projectiles[0].kind == "echo", "Parry releases one flying slash")
	game.attack()
	check(game.projectiles.size() == 1, "Ordinary follow-up cannot release a second slash")
	game.guard_parry_clock = game.PARRY_WINDOW
	game.receive_enemy_hit(5, game.player + Vector2.LEFT * 30)
	game.elapsed += 3.1
	game.attack()
	check(game.projectiles.size() == 1, "Unused charge expires")
	game.player = game.EXTRACTION_RULES.EXITS[0]
	game.active_exit = 0
	game.extraction_clock = 0
	game.extract_alive()
	check(game.phase == "hub" and game.equipped.get("unique") == "echo_sword", "Extraction preserves unique gear")
	game.start_sortie()
	check(game.equipped.get("unique") == "echo_sword", "Sword can be carried into another sortie")
	game.queue_free()
	await process_frame
	print("Forest warden checks: ", failures, " failed")
	quit(int(failures > 0))
