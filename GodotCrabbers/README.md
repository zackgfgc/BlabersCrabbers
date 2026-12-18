# Godot project

Open `project.godot` in Godot 4 and press F5 to play. No .NET SDK or internet connection is needed after installing Godot.

For the Windows test build and gameplay instructions, see the [repository README](../README.md).

Scores are saved locally in Godot's per-user application data (`user://leaderboard.json`).

To run the focused checks from this directory, with Godot on your path:

```powershell
godot --headless --path . --script res://tests/self_test.gd
```