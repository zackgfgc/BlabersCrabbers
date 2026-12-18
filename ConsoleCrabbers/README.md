# Console Crabbers

Requires the .NET 11 SDK/runtime and an interactive terminal. From the repository root:

```
dotnet run --project ConsoleCrabbers
```

Choose P to play, L to view scores, R to reset (with confirmation), or Q to quit. Move Blaber (B) with the arrow keys or WASD onto the crab (C). Capture 20 within 150 seconds; Inspired (I) chases and steals crabs, which respawn without reducing your captures. Q or Escape abandons a run. Return to the menu to replay.

Completed runs can be saved by name (up to 24 characters); the ten fastest are stored in `leaderboard.json` beside the executable. Storage errors are reported without ending the game. A corrupt board is not overwritten by adding a score; reset explicitly replaces it. Scores are local to that executable directory. Writes are not coordinated across simultaneous instances.

Run the dependency-free deterministic checks with:

```
dotnet run --project ConsoleCrabbers -- --self-test
```

The grid is a simplified adaptation, not a pixel-perfect port. A terminal with enough room for at least 50 columns and 18 rows is recommended. Redirected input or output is not supported for play; the application exits with a diagnostic instead of hanging.