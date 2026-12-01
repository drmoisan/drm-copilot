namespace HarnessFixture;

/// <summary>Builds the greeting that the harness self-test fixture exercises.</summary>
public static class Greeting
{
    /// <summary>Returns a greeting for a name.</summary>
    /// <param name="name">The name to greet; blank names are greeted as "world".</param>
    /// <returns>The greeting text.</returns>
    public static string For(string? name)
    {
        return string.IsNullOrWhiteSpace(name) ? "Hello, world." : $"Hello, {name.Trim()}.";
    }
}
