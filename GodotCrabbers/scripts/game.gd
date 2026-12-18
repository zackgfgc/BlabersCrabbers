extends Node2D

signal game_started
signal state_changed(captures: int, steals: int, time_remaining: float)
signal game_finished(won: bool, elapsed: float)

const GRID_WIDTH := 24
const GRID_HEIGHT := 12
const TARGET_CAPTURES := 20
const GAME_DURATION := 150.0
const PLAYER_INTERVAL := 0.12
const INSPIRED_INTERVAL := 0.35
const CELL_SIZE := 32.0

var player := Vector2i(3, 6)
var inspired := Vector2i(20, 6)
var crab := Vector2i.ZERO
var captures := 0
var steals := 0
var time_remaining := GAME_DURATION
var running := false

var _player_clock := 0.0
var _inspired_clock := 0.0
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	_rng.randomize()
	start_game()


func start_game() -> void:
	player = Vector2i(3, 6)
	inspired = Vector2i(20, 6)
	captures = 0
	steals = 0
	time_remaining = GAME_DURATION
	_player_clock = PLAYER_INTERVAL
	_inspired_clock = 0.0
	running = true
	_spawn_crab()
	queue_redraw()
	game_started.emit()
	state_changed.emit(captures, steals, time_remaining)


func replay() -> void:
	start_game()


func abandon_game() -> void:
	if running:
		running = false
		game_finished.emit(false, GAME_DURATION - time_remaining)


func _process(delta: float) -> void:
	if not running:
		return

	time_remaining = maxf(0.0, time_remaining - delta)
	if time_remaining <= 0.0:
		_finish_game(false)
		return

	_player_clock += delta
	_inspired_clock += delta
	var direction := Vector2i(
		int(Input.is_physical_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT)) - int(Input.is_physical_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT)),
		int(Input.is_physical_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN)) - int(Input.is_physical_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP))
	)
	if direction != Vector2i.ZERO and _player_clock >= PLAYER_INTERVAL:
		_player_clock = 0.0
		# Match the console's cardinal movement; horizontal wins on a diagonal.
		if direction.x != 0:
			direction.y = 0
		_move_player(direction)
	if not running:
		return
	if _inspired_clock >= INSPIRED_INTERVAL:
		_inspired_clock = 0.0
		_move_inspired()
	queue_redraw()
	state_changed.emit(captures, steals, time_remaining)


func _move_player(direction: Vector2i) -> void:
	player = Vector2i(clampi(player.x + direction.x, 0, GRID_WIDTH - 1), clampi(player.y + direction.y, 0, GRID_HEIGHT - 1))
	if player == crab:
		captures += 1
		if captures >= TARGET_CAPTURES:
			_finish_game(true)
		else:
			_spawn_crab()


func _move_inspired() -> void:
	var direction := Vector2i(signi(crab.x - inspired.x), signi(crab.y - inspired.y))
	if direction.x != 0 and direction.y != 0:
		if _rng.randi_range(0, 1) == 0:
			direction.x = 0
		else:
			direction.y = 0
	inspired += direction
	if inspired == crab:
		steals += 1
		_spawn_crab()


func _spawn_crab() -> void:
	var cells: Array[Vector2i] = []
	for y in range(GRID_HEIGHT):
		for x in range(GRID_WIDTH):
			var cell := Vector2i(x, y)
			if cell != player and cell != inspired:
				cells.append(cell)
	crab = cells[_rng.randi_range(0, cells.size() - 1)]


func _finish_game(won: bool) -> void:
	running = false
	queue_redraw()
	state_changed.emit(captures, steals, time_remaining)
	game_finished.emit(won, GAME_DURATION - time_remaining)


func _draw() -> void:
	var arena := Rect2(Vector2.ZERO, Vector2(GRID_WIDTH, GRID_HEIGHT) * CELL_SIZE)
	draw_texture_rect(preload("res://river-arena.svg"), arena, false)
	_draw_entity(crab, Color("68c878"), "C")
	_draw_entity(inspired, Color("e0b15a"), "I")
	_draw_entity(player, Color("00aeef"), "B")


func _draw_entity(cell: Vector2i, color: Color, label: String) -> void:
	var center := (Vector2(cell) + Vector2(0.5, 0.5)) * CELL_SIZE
	if label == "C":
		draw_arc(center, 7.0, 0.0, TAU, 24, color, 2.0, true)
		for side in [-1.0, 1.0]:
			draw_line(center + Vector2(side * 6.0, -3.0), center + Vector2(side * 10.0, -7.0), color, 2.0, true)
			draw_line(center + Vector2(side * 10.0, -7.0), center + Vector2(side * 12.0, -4.0), color, 2.0, true)
			for offset in [-1.0, 3.0, 6.0]:
				draw_line(center + Vector2(side * 6.0, offset), center + Vector2(side * 11.0, offset + 3.0), color, 2.0, true)
			draw_circle(center + Vector2(side * 3.0, -3.0), 1.0, color)
	else:
		if label == "B":
			draw_circle(center, CELL_SIZE * 0.38 + 2.0, Color.WHITE)
		draw_circle(center, CELL_SIZE * 0.38, color)