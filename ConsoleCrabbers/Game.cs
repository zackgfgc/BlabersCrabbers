namespace ConsoleCrabbers;

internal readonly record struct Point(int X, int Y);

internal sealed class Game
{
    public const int Width = 24, Height = 12, Target = 20;
    public static readonly TimeSpan Duration = TimeSpan.FromSeconds(150);
    private readonly Random random;
    public Point Player { get; private set; } = new(3, 6);
    public Point Inspired { get; private set; } = new(20, 6);
    public Point Crab { get; private set; }
    public int Captures { get; private set; }
    public int Steals { get; private set; }
    public bool Won => Captures >= Target;

    public Game(Random random)
    {
        this.random = random;
        Spawn();
    }

    private void Spawn()
    {
        // Choose from every unoccupied cell, avoiding unbounded random retries.
        var cells = new List<Point>();
        for (int y = 0; y < Height; y++)
        for (int x = 0; x < Width; x++)
        {
            var point = new Point(x, y);
            if (point != Player && point != Inspired) cells.Add(point);
        }
        Crab = cells[random.Next(cells.Count)];
    }

    public void Move(int dx, int dy)
    {
        if (Won) return;
        Player = new Point(Math.Clamp(Player.X + dx, 0, Width - 1), Math.Clamp(Player.Y + dy, 0, Height - 1));
        if (Player == Crab)
        {
            Captures++;
            if (!Won) Spawn();
        }
    }

    public void MoveInspired()
    {
        if (Won) return;
        int dx = Math.Sign(Crab.X - Inspired.X), dy = Math.Sign(Crab.Y - Inspired.Y);
        // Alternate axes randomly when both are available.
        if (dx != 0 && dy != 0)
        {
            if (random.Next(2) == 0) dx = 0; else dy = 0;
        }
        Inspired = new Point(Inspired.X + dx, Inspired.Y + dy);
        if (Inspired == Crab)
        {
            Steals++;
            Spawn();
        }
    }
}