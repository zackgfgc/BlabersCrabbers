namespace ConsoleCrabbers;

internal static class SelfTests
{
    public static int Run()
    {
        string directory = Path.Combine(AppContext.BaseDirectory, "selftest-" + Guid.NewGuid().ToString("N"));
        try
        {
            var game = new Game(new Random(123));
            game.Move(-100, -100);
            Check(game.Player == new Point(0, 0), "movement bounds");
            for (int i = 0; i < Game.Target; i++)
            {
                var target = game.Crab;
                while (game.Player.X != target.X) game.Move(Math.Sign(target.X - game.Player.X), 0);
                while (game.Player.Y != target.Y) game.Move(0, Math.Sign(target.Y - game.Player.Y));
                Check(game.Captures == i + 1, "capture");
                if (!game.Won) Check(game.Crab != game.Player && game.Crab != game.Inspired, "spawn");
            }
            Check(game.Won, "win");
            game.MoveInspired();
            Check(game.Steals == 0, "won game stops");
            var cpuGame = new Game(new Random(456));
            for (int i = 0; i < Game.Width + Game.Height && cpuGame.Steals == 0; i++) cpuGame.MoveInspired();
            Check(cpuGame.Steals == 1 && cpuGame.Captures == 0, "CPU steal");

            Directory.CreateDirectory(directory);
            string path = Path.Combine(directory, "scores.json");
            var board = new Leaderboard(path);
            for (int i = 12; i >= 1; i--) Check(board.Add("player" + i, i), "save");
            var scores = new Leaderboard(path).Load();
            Check(scores.Count == 10 && scores[0].Seconds == 1 && scores[9].Seconds == 10, "top ten persistence");
            File.WriteAllText(path, "not json");
            Check(!board.Add("player", 1) && board.Error != null && File.ReadAllText(path) == "not json", "corruption protection");
            Check(board.Reset() && board.Load().Count == 0, "reset");
            var invalid = new Leaderboard(Path.Combine(path, "scores.json"));
            Check(!invalid.Add("player", 1) && invalid.Error != null, "storage failure");
            Console.WriteLine("All self-tests passed.");
            return 0;
        }
        catch (Exception ex)
        {
            Console.Error.WriteLine($"Self-test failed: {ex}");
            return 1;
        }
        finally
        {
            if (Directory.Exists(directory)) Directory.Delete(directory, true);
        }
    }

    private static void Check(bool condition, string name)
    {
        if (!condition) throw new InvalidOperationException(name);
    }
}