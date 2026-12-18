extends Control

const Game = preload("res://scripts/game.gd")
const Leaderboard = preload("res://scripts/leaderboard.gd")

var root: VBoxContainer
var game
var stats: Label
var score_name: LineEdit
var feedback: Label
var winning_time := 0.0
var score_saved := false
var is_leaderboard := false
const BLUE := Color("00aeef")
const INK := Color("003347")
const PANEL := Color("101b20")


func _ready() -> void:
	show_menu()


func clear_screen(leaderboard_view: bool = false) -> void:
	is_leaderboard = leaderboard_view
	for child in get_children():
		remove_child(child)
		child.queue_free()
	game = null
	var gradient := Gradient.new()
	gradient.set_color(0, Color.WHITE)
	gradient.set_color(1, Color.WHITE if leaderboard_view else BLUE)
	gradient.add_point(0.2, Color.WHITE)
	var texture := GradientTexture2D.new()
	texture.gradient = gradient
	texture.fill_from = Vector2(0, 0)
	texture.fill_to = Vector2(0, 1)
	var background := TextureRect.new()
	background.texture = texture
	background.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(background)
	var scroll := ScrollContainer.new()
	scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(scroll)
	root = VBoxContainer.new()
	root.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root.add_theme_constant_override("separation", 12)
	scroll.add_child(root)
	var header := HBoxContainer.new()
	header.alignment = BoxContainer.ALIGNMENT_CENTER
	header.add_theme_constant_override("separation", 18)
	if leaderboard_view:
		var header_panel := PanelContainer.new()
		var header_style := StyleBoxFlat.new()
		header_style.bg_color = Color.BLACK
		header_panel.add_theme_stylebox_override("panel", header_style)
		root.add_child(header_panel)
		header_panel.add_child(header)
	else:
		root.add_child(header)
	var logo := TextureRect.new()
	logo.texture = load("res://cloud9-logo.png")
	logo.custom_minimum_size = Vector2(90, 90)
	logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	header.add_child(logo)
	var title := Label.new()
	title.text = "BLABER'S CRABBERS"
	title.add_theme_font_size_override("font_size", 34)
	title.add_theme_color_override("font_color", BLUE)
	header.add_child(title)


func add_label(text: String, size: int = 20) -> Label:
	var label := Label.new()
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", BLUE if is_leaderboard else INK)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	root.add_child(label)
	return label


func add_button(text: String, action: Callable) -> Button:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size = Vector2(220, 42)
	button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var normal := StyleBoxFlat.new()
	normal.bg_color = PANEL
	normal.set_corner_radius_all(5)
	normal.set_border_width_all(1)
	normal.border_color = BLUE
	button.add_theme_stylebox_override("normal", normal)
	var hover: StyleBoxFlat = normal.duplicate()
	hover.bg_color = Color("003347")
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_color_override("font_color", Color.WHITE)
	button.add_theme_color_override("font_hover_color", Color.WHITE)
	button.pressed.connect(action)
	root.add_child(button)
	return button


func show_menu() -> void:
	clear_screen()
	add_label("THE RIVER", 38).add_theme_color_override("font_color", BLUE)
	add_label("IS YOURS.", 38).add_theme_color_override("font_color", Color.BLACK)
	add_label("Secure 20 crabs in 150 seconds before time runs out.")
	add_label("Move with WASD or the arrow keys. Inspired can steal crabs!")
	add_button("Play", start_match)
	add_button("Leaderboard", show_leaderboard)
	add_button("Quit", func(): get_tree().quit())


func start_match() -> void:
	clear_screen()
	var heading := HBoxContainer.new()
	heading.alignment = BoxContainer.ALIGNMENT_CENTER
	root.add_child(heading)
	var river := Label.new()
	river.text = "THE RIVER "
	river.add_theme_font_size_override("font_size", 30)
	river.add_theme_color_override("font_color", BLUE)
	heading.add_child(river)
	var yours := Label.new()
	yours.text = "IS YOURS."
	yours.add_theme_font_size_override("font_size", 30)
	yours.add_theme_color_override("font_color", Color.BLACK)
	heading.add_child(yours)
	var columns := HBoxContainer.new()
	columns.alignment = BoxContainer.ALIGNMENT_CENTER
	columns.add_theme_constant_override("separation", 10)
	root.add_child(columns)
	var page_root := root
	root = make_panel(columns, 150)
	panel_label("LOCAL LEADERBOARD", 16)
	var scores: Dictionary = Leaderboard.load_scores()
	if not scores.ok:
		panel_label("Scores unavailable", 13)
	elif scores.entries.is_empty():
		panel_label("No scores yet.", 14)
	else:
		for i in range(scores.entries.size()):
			var entry: Dictionary = scores.entries[i]
			panel_label("%d. %s\n%.3f s" % [i + 1, entry.name, entry.seconds], 13)
	var middle := VBoxContainer.new()
	columns.add_child(middle)
	var center := CenterContainer.new()
	center.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	middle.add_child(center)
	var arena := Control.new()
	arena.custom_minimum_size = Vector2(768, 384)
	center.add_child(arena)
	game = Game.new()
	game.state_changed.connect(update_stats)
	game.game_finished.connect(finish_match)
	root = make_panel(columns, 150)
	panel_label("THE CLOCK", 17)
	stats = panel_label("", 16)
	panel_label("GAME PLAN", 17)
	panel_label("Secure 20 crabs before time runs out. Inspired can steal them!", 14)
	root = page_root
	arena.add_child(game)
	add_label("Move with WASD or the arrow keys  |  Blue: Blaber   Gold: Inspired", 17)
	add_button("Restart", start_match)
	add_button("Return to menu", show_menu)


func update_stats(captures: int, steals: int, remaining: float) -> void:
	stats.text = "%d:%02d\n\nCaptures: %d / 20\nInspired steals: %d" % [ceili(remaining) / 60, ceili(remaining) % 60, captures, steals]


func make_panel(parent: Control, width: float) -> VBoxContainer:
	var panel := PanelContainer.new()
	panel.custom_minimum_size.x = width
	var style := StyleBoxFlat.new()
	style.bg_color = PANEL
	style.border_color = Color(0, 0.682, 0.937, 0.3)
	style.set_border_width_all(1)
	style.set_corner_radius_all(8)
	style.content_margin_left = 10
	style.content_margin_right = 10
	style.content_margin_top = 12
	style.content_margin_bottom = 12
	panel.add_theme_stylebox_override("panel", style)
	parent.add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 12)
	panel.add_child(box)
	return box


func panel_label(text: String, size: int) -> Label:
	var label := add_label(text, size)
	label.add_theme_color_override("font_color", Color.WHITE)
	return label


func finish_match(won: bool, elapsed: float) -> void:
	winning_time = elapsed
	score_saved = false
	clear_screen()
	if won:
		add_label("MISSION COMPLETE!", 36)
		add_label("You captured 20 crabs in %.3f seconds." % elapsed)
		add_label("Enter your name to save your time (or play again).")
		score_name = LineEdit.new()
		score_name.placeholder_text = "Player name"
		score_name.max_length = 24
		score_name.custom_minimum_size = Vector2(260, 42)
		score_name.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		root.add_child(score_name)
		add_button("Save score", save_score)
		feedback = add_label("", 16)
	else:
		add_label("TIME IS UP", 36)
		add_label("Inspired got away this time. Try again!")
	add_button("Play again", start_match)
	add_button("Leaderboard", show_leaderboard)
	add_button("Main menu", show_menu)


func save_score() -> void:
	if score_saved:
		return
	var result: Dictionary = Leaderboard.add_score(score_name.text.strip_edges(), winning_time)
	if result.ok:
		score_saved = true
		feedback.text = "Score saved!"
	else:
		feedback.text = result.error


func show_leaderboard() -> void:
	clear_screen(true)
	add_label("LOCAL LEADERBOARD", 36).add_theme_color_override("font_color", Color("00aeef"))
	add_label("Top 10 fastest completed runs", 18)
	var page_root := root
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 36)
	root.add_child(row)
	add_leaderboard_logo(row)
	root = VBoxContainer.new()
	root.custom_minimum_size.x = 280
	row.add_child(root)
	var result: Dictionary = Leaderboard.load_scores()
	if not result.ok:
		add_label(result.error, 16)
	elif result.entries.is_empty():
		add_label("No scores yet.")
	else:
		for i in range(result.entries.size()):
			var entry: Dictionary = result.entries[i]
			add_label("%d.  %s  —  %.3f s" % [i + 1, entry.name, entry.seconds], 18)
	root = page_root
	add_leaderboard_logo(row)
	add_button("Reset leaderboard", confirm_reset)
	add_button("Main menu", show_menu)


func add_leaderboard_logo(parent: Control) -> void:
	var logo := TextureRect.new()
	logo.texture = load("res://cloud9-logo.png")
	logo.custom_minimum_size = Vector2(130, 130)
	logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	parent.add_child(logo)


func confirm_reset() -> void:
	var dialog := ConfirmationDialog.new()
	dialog.title = "Reset leaderboard?"
	dialog.dialog_text = "Delete all locally saved scores? This cannot be undone."
	dialog.confirmed.connect(func():
		var result: Dictionary = Leaderboard.reset()
		show_leaderboard()
		if not result.ok:
			add_label(result.error, 16)
	)
	add_child(dialog)
	dialog.popup_centered()