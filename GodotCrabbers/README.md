# Blaber's Crabbers — Godot

Open `project.godot` in Godot 4 and press F6 or F5 to play. No .NET SDK or internet connection is needed after installing Godot.

Use WASD or the arrow keys to capture 20 crabs in 150 seconds. Inspired chases the same crabs and can steal them. Save a completed run to the local top-ten leaderboard, reset it from the leaderboard screen, or play again.

Scores are saved in Godot's per-user application data (`user://leaderboard.json`), separately from the console version. The original console project and its test build remain in the repository.

With the Godot executable available on your path, run the focused checks from this directory with `godot --headless --path . --script res://tests/self_test.gd`.