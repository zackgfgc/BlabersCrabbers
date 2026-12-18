extends SceneTree

const Game = preload("res://scripts/game.gd")
const Leaderboard = preload("res://scripts/leaderboard.gd")


func _initialize() -> void:
	var game = Game.new()
	root.add_child(game)
	game.set_process(false)
	game.start_game()
	assert(game.crab != game.player and game.crab != game.inspired)
	game.player = Vector2i.ZERO
	game._move_player(Vector2i(-1, 0))
	assert(game.player == Vector2i.ZERO)
	for i in range(20):
		game.player = Vector2i.ZERO
		game.crab = Vector2i(1, 0)
		game._move_player(Vector2i.RIGHT)
		assert(game.captures == i + 1)
	assert(not game.running)
	game.start_game()
	game.inspired = Vector2i.ZERO
	game.crab = Vector2i(1, 0)
	game._move_inspired()
	assert(game.steals == 1 and game.captures == 0)
	game._process(150.0)
	assert(not game.running and game.time_remaining == 0.0)
	assert(Leaderboard._valid_score("Blaber", 12.5))
	assert(not Leaderboard._valid_score("", 12.5))
	assert(not Leaderboard._valid_score("Blaber", -1.0))
	var entries: Array = []
	for i in range(12, 0, -1):
		Leaderboard._insert_score(entries, {"name": "Player", "seconds": i})
	assert(entries.size() == 10 and entries[0].seconds == 1 and entries[9].seconds == 10)
	game.queue_free()
	print("All Godot self-tests passed.")
	quit()