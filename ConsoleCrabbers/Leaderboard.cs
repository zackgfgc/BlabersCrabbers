using System.Text.Json;

namespace ConsoleCrabbers;

internal sealed record Score(string Name, double Seconds);

internal sealed class Leaderboard(string path)
{
    private static readonly JsonSerializerOptions Options = new() { WriteIndented = true };
    public string? Error { get; private set; }

    public List<Score> Load()
    {
        Error = null;
        try
        {
            if (!File.Exists(path)) return [];
            var scores = JsonSerializer.Deserialize<List<Score>>(File.ReadAllText(path));
            if (scores == null || scores.Any(s => s == null || string.IsNullOrWhiteSpace(s.Name) || s.Name.Length > 24 || s.Name.Any(char.IsControl) || !double.IsFinite(s.Seconds) || s.Seconds < 0 || s.Seconds > 150))
                throw new JsonException("Invalid score data.");
            return scores.OrderBy(s => s.Seconds).Take(10).ToList();
        }
        catch (Exception ex) when (ex is IOException or UnauthorizedAccessException or JsonException or NotSupportedException or System.Security.SecurityException)
        {
            Error = $"Leaderboard unavailable: {ex.Message}";
            return [];
        }
    }

    public bool Add(string name, double seconds)
    {
        var scores = Load();
        if (Error != null) return false; // Do not overwrite an unreadable or corrupt board.
        scores.Add(new Score(name, seconds));
        return Save(scores.OrderBy(s => s.Seconds).Take(10).ToList());
    }

    public bool Reset() => Save([]);

    private bool Save(List<Score> scores)
    {
        try
        {
            Directory.CreateDirectory(Path.GetDirectoryName(Path.GetFullPath(path))!);
            File.WriteAllText(path, JsonSerializer.Serialize(scores, Options));
            Error = null;
            return true;
        }
        catch (Exception ex) when (ex is IOException or UnauthorizedAccessException or NotSupportedException or System.Security.SecurityException)
        {
            Error = $"Leaderboard unavailable: {ex.Message}";
            return false;
        }
    }
}