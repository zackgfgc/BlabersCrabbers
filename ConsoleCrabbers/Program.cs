using System.Diagnostics;
using ConsoleCrabbers;

if (args.Contains("--self-test")) return SelfTests.Run();
if (Console.IsInputRedirected || Console.IsOutputRedirected)
{
    Console.Error.WriteLine("Console Crabbers requires an interactive terminal for real-time controls.");
    return 1;
}

try
{
    var board = new Leaderboard(Path.Combine(AppContext.BaseDirectory, "leaderboard.json"));
    while (true)
    {
        Console.Clear();
        Console.WriteLine("BLABER'S CRABBERS\nP: Play  L: Leaderboard  R: Reset leaderboard  Q: Quit");
        switch (Console.ReadKey(true).Key)
        {
            case ConsoleKey.P: Play(board); break;
            case ConsoleKey.L: ShowBoard(board); break;
            case ConsoleKey.R:
                Console.Write("Reset all scores? (Y/N) ");
                if (Console.ReadKey(true).Key == ConsoleKey.Y)
                    Console.WriteLine(board.Reset() ? "Leaderboard reset." : board.Error);
                else Console.WriteLine("Cancelled.");
                Pause();
                break;
            case ConsoleKey.Q: return 0;
        }
    }
}
catch (Exception ex) when (ex is IOException or InvalidOperationException or PlatformNotSupportedException)
{
    Console.Error.WriteLine($"Terminal unavailable: {ex.Message}");
    return 1;
}

static void Play(Leaderboard board)
{
    var game = new Game(Random.Shared);
    var watch = Stopwatch.StartNew();
    var nextCpu = TimeSpan.FromMilliseconds(350);
    var nextDraw = TimeSpan.Zero;
    bool quit = false;
    TimeSpan? winningTime = null;
    Console.Clear();
    while (watch.Elapsed < Game.Duration && !game.Won && !quit)
    {
        // Limit input processing so held keys cannot starve the clock or CPU.
        for (int i = 0; i < 10 && Console.KeyAvailable && watch.Elapsed < Game.Duration && !game.Won; i++)
        {
            var inputTime = watch.Elapsed;
            if (inputTime >= Game.Duration) break;
            switch (Console.ReadKey(true).Key)
            {
                case ConsoleKey.UpArrow or ConsoleKey.W: game.Move(0, -1); break;
                case ConsoleKey.DownArrow or ConsoleKey.S: game.Move(0, 1); break;
                case ConsoleKey.LeftArrow or ConsoleKey.A: game.Move(-1, 0); break;
                case ConsoleKey.RightArrow or ConsoleKey.D: game.Move(1, 0); break;
                case ConsoleKey.Escape or ConsoleKey.Q: quit = true; break;
            }
            if (game.Won) winningTime = inputTime;
            if (quit) break;
        }
        var elapsed = watch.Elapsed;
        if (elapsed >= Game.Duration || game.Won || quit) break;
        if (elapsed >= nextCpu)
        {
            game.MoveInspired();
            nextCpu = elapsed + TimeSpan.FromMilliseconds(350);
        }
        if (elapsed >= nextDraw)
        {
            Draw(game, elapsed);
            nextDraw = elapsed + TimeSpan.FromMilliseconds(100);
        }
        Thread.Sleep(10);
    }
    watch.Stop();
    Draw(game, watch.Elapsed);
    if (quit) Console.WriteLine("Run abandoned.");
    else if (!game.Won) Console.WriteLine("Time is up!");
    else
    {
        Console.WriteLine($"You won in {winningTime!.Value.TotalSeconds:F3} seconds!");
        Console.Write("Name for leaderboard (blank to skip): ");
        var name = Console.ReadLine()?.Trim() ?? "";
        name = new string(name.Where(c => !char.IsControl(c)).Take(24).ToArray()).Trim();
        if (name.Length > 0) Console.WriteLine(board.Add(name, winningTime.Value.TotalSeconds) ? "Score saved." : board.Error);
    }
    Pause();
}

static void Draw(Game game, TimeSpan elapsed)
{
    Console.SetCursorPosition(0, 0);
    Console.WriteLine($"BLABER'S CRABBERS  {Math.Max(0, (int)Math.Ceiling((Game.Duration - elapsed).TotalSeconds)),3}s left     ");
    Console.WriteLine($"Captures: {game.Captures,2}/{Game.Target}  Inspired steals: {game.Steals,3}     ");
    Console.WriteLine("+" + new string('-', Game.Width) + "+");
    for (int y = 0; y < Game.Height; y++)
    {
        Console.Write('|');
        for (int x = 0; x < Game.Width; x++)
        {
            var p = new Point(x, y);
            Console.Write(p == game.Player ? 'B' : p == game.Inspired ? 'I' : p == game.Crab ? 'C' : '.');
        }
        Console.WriteLine('|');
    }
    Console.WriteLine("+" + new string('-', Game.Width) + "+");
    Console.WriteLine("B=Blaber I=Inspired C=Crab  Arrows/WASD; Q=quit");
}

static void ShowBoard(Leaderboard board)
{
    Console.Clear();
    Console.WriteLine("FASTEST COMPLETED RUNS - TOP 10");
    var scores = board.Load();
    if (board.Error != null) Console.WriteLine(board.Error);
    else if (scores.Count == 0) Console.WriteLine("No scores yet.");
    else for (int i = 0; i < scores.Count; i++) Console.WriteLine($"{i + 1,2}. {scores[i].Name} - {scores[i].Seconds:F3}s");
    Pause();
}

static void Pause()
{
    Console.WriteLine("Press any key to return to the menu.");
    Console.ReadKey(true);
}